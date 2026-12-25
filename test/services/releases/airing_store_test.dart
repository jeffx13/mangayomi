import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/releases/airing_store.dart';

import '../../support/test_db.dart';

Manga _title(int id, String name) => Manga(
  id: id,
  source: 'Demo',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: '/show',
  name: name,
  status: Status.ongoing,
  description: '',
  sourceId: null,
  itemType: ItemType.anime,
);

/// AniList's shows, with MyAnimeList's number ten times theirs.
const _shows = {1: 'Weekly', 2: 'Finished', 3: 'Third'};

void main() {
  late Isar db;
  late Directory dir;
  late DateTime now;
  var offline = false;

  /// What was asked: names, or numbers.
  final asked = <Object>[];

  setUp(() async {
    db = await openTestDb();
    ServiceAvailability.forget();
    dir = await Directory.systemTemp.createTemp('airing-');
    now = DateTime.utc(2026, 4, 3, 12);
    offline = false;
    asked.clear();
  });
  tearDown(() => dir.delete(recursive: true));

  Map<String, dynamic> media(int id) => {
    'id': id,
    'idMal': id * 10,
    'title': {'romaji': _shows[id]},
    'status': id == 2 ? 'FINISHED' : 'RELEASING',
    'episodes': 12,
    'airingSchedule': {
      'nodes': [
        if (id != 2 && now.isBefore(DateTime.utc(2026, 4, 8)))
          {
            'episode': 5,
            'airingAt': DateTime.utc(2026, 4, 8).millisecondsSinceEpoch ~/ 1000,
          },
      ],
    },
  };

  Future<T> online<T>(Future<T> Function() body) => http.runWithClient(
    body,
    () => MockClient((request) async {
      if (offline) throw const SocketException('offline');
      final Map<String, dynamic> body = jsonDecode(request.body);
      final variables = body['variables'] as Map;
      final ids = variables['ids'] as List?;
      final mal = '${body['query']}'.contains('idMal_in');
      asked.add(ids ?? variables.values.toList());
      return http.Response(
        jsonEncode({
          'data': ids != null
              ? {
                  'Page': {
                    'media': [
                      for (final id in _shows.keys)
                        if (ids.contains(mal ? id * 10 : id)) media(id),
                    ],
                  },
                }
              : {
                  for (final MapEntry(:key, :value) in variables.entries)
                    key: {
                      'media': [
                        for (final MapEntry(key: id, value: name)
                            in _shows.entries)
                          if (name == value) media(id),
                      ],
                    },
                },
        }),
        200,
      );
    }),
  );

  AiringStore store() =>
      AiringStore(directory: () async => dir, now: () => now);

  test(
    'many are asked about in one go, by name, then by number, and kept',
    () async {
      final shows = [
        _title(1, 'Weekly'),
        _title(2, 'Finished'),
        _title(3, 'Home videos'),
      ];
      final first = store();
      expect(await online(() => first.refresh(shows)), isTrue);
      expect(asked, [
        ['Weekly', 'Finished', 'Home videos'],
        [1, 2],
      ]);

      // Another run of the app reads them back and asks nothing within the day.
      asked.clear();
      final next = store();
      now = now.add(const Duration(hours: 23));
      expect(await online(() => next.refresh(shows)), isFalse);
      expect(asked, isEmpty);
      final weekly = next.peek(shows[0])!.show!;
      expect((weekly.malId, weekly.over, weekly.total), (10, false, 12));
      expect(weekly.ahead.single, (
        episode: 5,
        at: DateTime.utc(2026, 4, 8).millisecondsSinceEpoch,
      ));
      expect(next.peek(shows[1])!.show!.over, isTrue);
      expect(next.peek(shows[2])!.show, isNull);
      // Under the id of a deleted title, another one gets nothing of it.
      expect(next.peek(_title(1, 'Else')), isNull);

      // The running one after a day, the finished one after a week, the one
      // that is no show after a month.
      now = now.add(const Duration(hours: 2));
      await online(() => next.refresh(shows));
      expect(asked, [
        [1],
      ]);
      asked.clear();
      now = now.add(const Duration(days: 8));
      await online(() => next.refresh(shows));
      expect(asked, [
        [1, 2],
      ]);
    },
  );

  test(
    'a link goes before what the source says, and a pick before both',
    () async {
      final show = _title(1, 'Weekly')..trackerIds = '{"anilist": 2}';
      final one = store();
      await online(() => one.refresh([show]));
      expect(one.peek(show)!.show!.id, 2);

      db.writeTxnSync(
        () => db.tracks.putSync(
          Track(
            mangaId: 1,
            syncId: 2,
            mediaId: 1,
            status: TrackStatus.watching,
          ),
        ),
      );
      await online(() => one.refresh([show]));
      expect(one.peek(show)!.show!.id, 1);

      // The last of the seasons linked is the one that goes on.
      db.writeTxnSync(
        () => db.tracks.putSync(
          Track(
            mangaId: 1,
            syncId: 2,
            mediaId: 3,
            season: 2,
            status: TrackStatus.watching,
          ),
        ),
      );
      await online(() => one.refresh([show]));
      expect(one.peek(show)!.show!.id, 3);

      one.pickOf = (_) => (malId: 10, title: 'Weekly');
      await online(() => one.refresh([show]));
      expect(one.peek(show)!.show!.id, 1);
    },
  );

  test('one that has just aired is kept for three days', () async {
    final show = _title(1, 'Weekly');
    final one = store();
    await online(() => one.refresh([show]));
    Future<List<int>> episodes(DateTime at) async {
      now = at;
      await online(() => one.refresh([show]));
      return [for (final e in one.peek(show)!.show!.ahead) e.episode];
    }

    expect(await episodes(DateTime.utc(2026, 4, 9)), [5]);
    expect(await episodes(DateTime.utc(2026, 4, 12)), isEmpty);
  });

  test('one of several seasons goes by the numbers the title has', () async {
    final show = _title(1, 'Weekly')
      ..seasons = ListedSeason.encode(const [
        ListedSeason(aniListId: 9, name: 'First', begins: 1, episodes: 24),
        ListedSeason(aniListId: 1, name: 'Weekly', begins: 25),
      ]);
    final one = store();
    await online(() => one.refresh([show]));
    expect(one.peek(show)!.show!.ahead.single.episode, 5);
    final counted = one.peekCounted(show)!.show!;
    expect((counted.ahead.single.episode, counted.total), (29, 36));
  });

  test('offline, what was kept stays and nothing is thrown', () async {
    final show = _title(1, 'Weekly');
    final one = store();
    offline = true;
    expect(await online(() => one.refresh([show])), isFalse);
    expect(one.peek(show), isNull);
    offline = false;
    ServiceAvailability.forget();
    await online(() => one.refresh([show]));
    offline = true;
    now = now.add(const Duration(days: 9));
    await online(() => one.refresh([show]));
    expect(one.peek(show)!.show!.id, 1);
  });
}
