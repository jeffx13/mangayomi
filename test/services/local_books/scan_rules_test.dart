import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/local_books/scan_rules.dart';

Manga title({
  required String source,
  required ItemType type,
  bool? favorite = true,
  int updatedAt = localNovelsAskedFrom - 1,
}) => Manga(
  source: source,
  itemType: type,
  favorite: favorite,
  author: '',
  artist: '',
  genre: [],
  imageUrl: '',
  lang: '',
  link: 'local/Title',
  name: 'Title',
  status: Status.unknown,
  description: '',
  sourceId: null,
)..updatedAt = updatedAt;

void main() {
  test('one row per title: the one in the library or read stays', () {
    TitleRow row(
      int id,
      String link, {
      bool favorite = false,
      bool used = false,
    }) => (id: id, link: link, favorite: favorite, used: used);
    final r = oneRowPerTitle([
      row(1, 'Books/Dune.epub'),
      row(2, 'Books/Dune.epub', favorite: true),
      row(3, 'Books/Emma.epub', used: true),
      row(4, 'Books/Emma.epub'),
      row(5, 'Books/Emma.epub', used: true),
      row(6, 'Books/Solo.epub'),
      row(7, ''),
      row(8, ''),
    ]);
    expect(r.keep, {
      'Books/Dune.epub': 2,
      'Books/Emma.epub': 3,
      'Books/Solo.epub': 6,
    });
    expect(r.drop, unorderedEquals([1, 4]));
    expect(r.shadowed, {5});
  });

  group('ScanGate', () {
    test('requests made during a scan share one more scan', () async {
      final gate = ScanGate<int>();
      final first = Completer<int>();
      var started = 0;
      Future<int> scan() {
        started++;
        return started == 1 ? first.future : Future.value(started);
      }

      final running = gate.run(scan);
      final second = gate.run(scan);
      final third = gate.run(scan);
      expect(started, 1);
      expect(identical(second, third), isTrue);

      first.complete(1);
      expect(await running, 1);
      expect(await second, 2);
      expect(await third, 2);
      expect(started, 2);
    });

    test('a scan starts at once when none runs, and after a failure', () async {
      final gate = ScanGate<int>();
      expect(await gate.run(() async => 1), 1);
      expect(await gate.run(() async => 2), 2);

      final failing = Completer<int>();
      final broken = gate.run(() => failing.future);
      final next = gate.run(() async => 3);
      failing.completeError('boom');
      expect(await next, 3);
      var failed = false;
      await broken.then(
        (_) {},
        onError: (_) {
          failed = true;
        },
      );
      expect(failed, isTrue);
    });
  });

  test('a row the constructor made is not stored yet', () {
    final fresh = title(source: 'local', type: ItemType.novel);
    expect(isStoredId(fresh.id), isFalse);
    expect(isStoredId(null), isFalse);
    expect(isStoredId(7), isTrue);
  });

  test('only a local novel in the library since before the change leaves', () {
    expect(leftInLibrary(title(source: 'local', type: ItemType.novel)), isTrue);
    expect(
      leftInLibrary(title(source: 'local', type: ItemType.manga)),
      isFalse,
    );
    expect(
      leftInLibrary(title(source: 'archive', type: ItemType.novel)),
      isFalse,
    );
    expect(
      leftInLibrary(
        title(source: 'local', type: ItemType.novel, favorite: false),
      ),
      isFalse,
    );
    expect(
      leftInLibrary(
        title(
          source: 'local',
          type: ItemType.novel,
          updatedAt: localNovelsAskedFrom,
        ),
      ),
      isFalse,
      reason: 'added or changed since',
    );
  });

  test('a chapter takes the date of its file when it differs', () {
    final stale = staleChapterDates(
      {'local/A/1.cbz': 1000, 'local/A/2.cbz': 2000},
      [
        (id: 1, path: 'local/A/1.cbz', dateUpload: '1000'),
        (id: 2, path: 'local/A/2.cbz', dateUpload: '1700000000000'),
        (id: 3, path: 'local/A/gone.cbz', dateUpload: ''),
      ],
    );
    expect(stale, {2: '2000'});
  });

  test('a listing replaces what was waiting in its folder only', () {
    final waiting = {
      '/Books/Gone.epub',
      '/Books/Still.epub',
      '/Other/Else.epub',
      '/Books/Sub/Deep.epub',
    };
    refreshNotDownloaded(waiting, '/Books', ['/Books/Still.epub']);
    expect(waiting, {
      '/Books/Still.epub',
      '/Other/Else.epub',
      '/Books/Sub/Deep.epub',
    });
  });
}
