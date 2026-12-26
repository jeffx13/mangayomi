import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/sync/sync_change_collector.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

void main() {
  Map<String, dynamic> manga(int clientId, String name, String link) => {
    'clientId': clientId,
    'source': 'Demo',
    'link': link,
    'itemType': 'MANGA',
    'name': name,
    'description': 'd' * 12000,
    'updatedAt': 10,
  };

  ChangedRows rows(List<Map<String, dynamic>> manga) => ChangedRows.fromRows(
    categories: const [],
    manga: manga,
    chapters: const [],
    tracks: const [],
    histories: const [],
    updates: const [],
    settings: null,
  );

  test(
    'uploads are chosen on this device clock, the host one only as a start',
    () {
      const window = 10 * 60 * 1000;
      const now = 1100000;
      // The host's clock runs 15 minutes ahead of this device's.
      expect(uploadFloor(1000000, 1900000, now: now), 1000000 - window);
      expect(uploadFloor(null, 1900000, now: now), 1900000 - window);
      expect(uploadFloor(null, null, now: now), 0);
      // This device's own was ahead, and has been put right since.
      expect(uploadFloor(1200000, 1900000, now: now), 0);
    },
  );

  test('a row too long to send is left out, and the rest still goes', () {
    final changed = rows([
      manga(1, 'Fits', '/fits'),
      manga(2, 'Too long', 'x' * 70000),
    ]);

    expect([for (final m in changed.manga) m['clientId']], [1]);
    expect(changed.unsent.single.toString(), '"Too long" (link)');

    // What is sent passes the other end's checks: it is not refused whole.
    for (final chunk in changed.chunked(5000)) {
      expect(
        () => validateSyncRequest({'since': 0, ...chunk}),
        returnsNormally,
      );
    }
  });

  // The hub drops a row whose parent it doesn't have yet: a history must not go
  // up in an earlier request than its episode.
  test('a row goes out with or after its parent', () {
    final changed = ChangedRows.fromRows(
      categories: const [],
      manga: [for (var i = 1; i <= 3; i++) manga(i, 'T$i', '/t$i')],
      chapters: [
        for (var i = 1; i <= 3; i++)
          {
            'clientId': 10 + i,
            'mangaClientId': 1,
            'name': 'Chapter $i',
            'url': '/c$i',
            'updatedAt': 10,
          },
      ],
      tracks: const [],
      histories: [
        {
          'clientId': 20,
          'mangaClientId': 1,
          'chapterClientId': 13,
          'itemType': 'MANGA',
          'date': 10,
          'updatedAt': 10,
        },
      ],
      updates: const [],
      settings: null,
    );
    expect(changed.chapters, hasLength(3));
    expect(changed.histories, hasLength(1));

    final chunks = changed.chunked(2);
    int first(String key) => chunks.indexWhere((c) => c.containsKey(key));
    int last(String key) => chunks.lastIndexWhere((c) => c.containsKey(key));
    expect(first('chapters'), greaterThanOrEqualTo(last('manga')));
    expect(first('histories'), greaterThanOrEqualTo(last('chapters')));
    for (final chunk in chunks) {
      expect(
        () => validateSyncRequest({'since': 0, ...chunk}),
        returnsNormally,
      );
    }
  });

  test('a request stays under the size the other end takes', () {
    final changed = rows([
      for (var i = 1; i <= 5; i++) manga(i, 'T$i' * 300, '/t$i'),
    ]);
    final chunks = changed.chunked(5000, maxBytes: 25000);
    expect(chunks.length, greaterThan(1));
    for (final chunk in chunks) {
      expect(utf8.encode(jsonEncode(chunk)).length, lessThan(26000));
    }
    expect(
      [
        for (final chunk in chunks)
          for (final row in chunk['manga'] as List) (row as Map)['clientId'],
      ],
      [1, 2, 3, 4, 5],
    );
  });

  test('a long description is shortened, not a reason to leave out', () {
    final changed = rows([manga(1, 'Fits', '/fits')]);
    expect(changed.unsent, isEmpty);
    expect((changed.manga.single['description'] as String).length, 10000);
  });
}
