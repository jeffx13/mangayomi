import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/services/discovery/fetch_watch_order.dart';
import 'package:mangayomi/services/http/m_client.dart';

import '../../support/test_db.dart';

void main() {
  late final Isar db;
  setUpAll(() async {
    db = await openTestDb();
    db.writeTxnSync(
      () => db.trackPreferences.putAllSync([
        TrackPreference(syncId: 1, username: 'onmal'),
        TrackPreference(syncId: 2, username: '7', displayName: 'onanilist'),
      ]),
    );
  });
  tearDownAll(() async {
    MClient.rhttpPool.clear();
  });

  Map<String, Object?> sequel(String id, String of) => {
    'id': id,
    'anilist_id': null,
    'image_url': '',
    'episodes': '12',
    'title': 'Sequel $id',
    'group': '',
    'group_id': '',
    'period': '',
    'score': '8',
    'score_users': '1',
    'type': 'TV',
    'reason': [
      {'id': of, 'image_url': '', 'title': ''},
    ],
  };

  var down = false;
  var reshaped = false;
  var asked = '';
  Future<List<String>> sequelsOf(Track track) {
    MClient.rhttpPool.clear();
    MClient.rhttpPool[(
      'dart',
      false,
      MClient.defaultRequestTimeout,
      MClient.defaultConnectTimeout,
      true,
      null,
    )] = MockClient((request) async {
      asked = request.body;
      if (down) return http.Response('<html>', 503);
      if (reshaped) return http.Response('{"data":[{"id":2}]}', 200);
      return http.Response(
        jsonEncode({
          'data': [sequel('2', '55'), sequel('3', '100')],
        }),
        200,
      );
    });
    // AniList knows its 100 as MyAnimeList's 55.
    final anilist = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'data': {
            'Media': {'idMal': 55},
          },
        }),
        200,
      ),
    );
    return http.runWithClient(
      () async => [for (final s in await fetchSequelsOf(track)) s.title],
      () => anilist,
    );
  }

  Track link(int syncId, int mediaId) =>
      Track(syncId: syncId, mediaId: mediaId, status: TrackStatus.completed);

  test('an AniList link is compared by its MyAnimeList id', () async {
    expect(await sequelsOf(link(2, 100)), ['Sequel 2']);
    expect(asked, startsWith('user=onanilist&list_source=anilist&'));

    expect(await sequelsOf(link(1, 55)), ['Sequel 2']);
    expect(asked, startsWith('user=onmal&list_source=mal&'));
  });

  test('what the list knows to come next is added where the order knows '
      'nothing', () async {
    WatchOrderItem item(int mal, WatchOrderRole role) => WatchOrderItem(
      key: '$mal',
      kind: WatchOrderItemKind.entry,
      image: '',
      name: 'Item $mal',
      nameEnglish: null,
      searchTarget: null,
      role: role,
      ids: [(1, mal)],
    );
    Future<WatchOrderPlan> after(List<WatchOrderItem> items) async {
      down = false;
      await sequelsOf(link(1, 55));
      return withListedSequels(
        WatchOrderPlan(
          source: const WatchOrderSource(
            kind: WatchOrderSourceKind.animeReleaseOrder,
            service: 'AniList',
          ),
          items: items,
        ),
        link(1, 55),
      );
    }

    // Sequel 2 goes on from 55; the list's 3 goes on from another title.
    final plan = await after([item(55, WatchOrderRole.current)]);
    expect([for (final i in plan.items) i.name], ['Item 55', 'Sequel 2']);
    expect(plan.items.last.role, WatchOrderRole.next);

    final full = await after([
      item(55, WatchOrderRole.current),
      item(9, WatchOrderRole.next),
    ]);
    expect([for (final i in full.items) i.name], ['Item 55', 'Item 9']);

    down = true;
    final cut = await withListedSequels(
      WatchOrderPlan(source: full.source, items: const []),
      link(1, 55),
    );
    expect(cut.partial, isTrue);

    down = false;
    reshaped = true;
    final other = await withListedSequels(
      WatchOrderPlan(source: full.source, items: const []),
      link(1, 55),
    );
    expect(other.partial, isTrue);
    reshaped = false;
  });

  test('a site that is down is no empty result', () async {
    down = true;
    await expectLater(sequelsOf(link(1, 55)), throwsA(anything));
  });
}
