import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/modules/title/widgets/related_screen.dart';
import 'package:mangayomi/services/discovery/anilist_limit.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

Map<String, Object?> _media(
  int id,
  String title, {
  String type = 'ANIME',
  String format = 'TV',
  int? episodes,
  int year = 2023,
  int month = 9,
}) => {
  'id': id,
  'title': {'romaji': title, 'english': title},
  'type': type,
  'format': format,
  'episodes': episodes,
  'startDate': {'year': year, 'month': month},
};

Map<String, Object?> _edge(String relation, Map<String, Object?> node) => {
  'relationType': relation,
  'node': node,
};

http.Response _json(Object body) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  late Isar db;

  setUpAll(() async {
    db = await openTestDb();
  });

  tearDownAll(() async {
    clearAnilistLimit();
    ServiceAvailability.forget();
  });

  void title(int id, String name, {ItemType type = ItemType.anime}) {
    db.mangas.putSync(
      Manga(
        id: id,
        source: 's',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '/$id',
        name: name,
        status: Status.ongoing,
        description: '',
        sourceId: 1,
        favorite: true,
        itemType: type,
      ),
    );
  }

  final season1 = _media(100, 'Frieren', episodes: 28);
  final season2 = _media(101, 'Frieren 2nd Season', episodes: 10, year: 2026);
  final movie = _media(102, 'Frieren Movie', format: 'MOVIE', year: 2027);

  testWidgets('one page shows the order, the other forms and what is alike, '
      'marks what the library holds, and a failed part keeps to itself', (
    tester,
  ) async {
    db.writeTxnSync(() {
      title(1, 'Frieren');
      // Under a name of its own: only the tracker's link finds it.
      title(2, '葬送的芙莉莲 第二季');
      title(3, 'Frieren', type: ItemType.manga);
      for (var i = 1; i <= 2; i++) {
        final chapter = Chapter(mangaId: 1, name: 'Episode $i', isRead: true)
          ..manga.value = db.mangas.getSync(1);
        db.chapters.putSync(chapter);
        chapter.manga.saveSync();
      }
      db.tracks.putAllSync([
        Track(
          mangaId: 1,
          syncId: 2,
          mediaId: 100,
          itemType: ItemType.anime,
          status: TrackStatus.watching,
        ),
        Track(
          mangaId: 2,
          syncId: 2,
          mediaId: 101,
          itemType: ItemType.anime,
          status: TrackStatus.planToWatch,
        ),
      ]);
    });

    var recommendationsDown = true;
    final client = MockClient((request) async {
      if (request.url.host == 'kitsu.app') {
        if (request.url.path.endsWith('/media-relationships')) {
          return _json({
            'data': [
              {
                'attributes': {'role': 'adaptation'},
                'relationships': {
                  'destination': {
                    'data': {'type': 'manga', 'id': '5'},
                  },
                },
              },
            ],
            'included': [
              {
                'type': 'manga',
                'id': '5',
                'attributes': {'canonicalTitle': 'Frieren'},
              },
            ],
          });
        }
        final entry = {
          'id': '1',
          'type': 'anime',
          'attributes': {'canonicalTitle': 'Frieren'},
        };
        return _json({
          'data': request.url.path.endsWith('/1') ? entry : [entry],
        });
      }
      final body = jsonDecode(request.body) as Map;
      final id = (body['variables'] as Map)['id'];
      if ('${body['query']}'.contains('recommendations(')) {
        if (recommendationsDown) {
          return _json({
            'errors': [
              {'message': 'no list today'},
            ],
          });
        }
        return _json({
          'data': {
            'Media': {
              'recommendations': {
                'nodes': [
                  {'mediaRecommendation': _media(7, 'Mushishi')},
                ],
              },
            },
          },
        });
      }
      final (self, relations) = switch (id) {
        100 => (
          season1,
          [_edge('SEQUEL', season2), _edge('SIDE_STORY', movie)],
        ),
        _ => (season2, [_edge('PREQUEL', season1)]),
      };
      return _json({
        'data': {
          'Media': {
            ...self,
            'relations': {'edges': relations},
          },
        },
      });
    });

    useScreen(tester, const Size(400, 1600));

    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Object? opened;
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const RelatedScreen(mangaId: 1)),
        for (final path in ['/findTitle', '/manga-reader/detail'])
          GoRoute(
            path: path,
            builder: (_, state) {
              opened = state.extra;
              return const Scaffold(body: Text('elsewhere'));
            },
          ),
      ],
    );
    addTearDown(router.dispose);

    await http.runWithClient(() async {
      await tester.pumpWidget(
        testRouterApp(router, theme: testTheme(brightness: Brightness.dark)),
      );
      await settle();

      expect(tester.takeException(), isNull);
      expect(find.text('IN ORDER'), findsOneWidget);
      expect(find.text('28 episodes · 2 seen'), findsOneWidget);
      expect(find.text('You are here'), findsOneWidget);
      // Only the movie is missing from the library.
      expect(find.byIcon(Symbols.add_rounded), findsOneWidget);
      expect(find.text('THE SAME STORY'), findsOneWidget);
      expect(find.text('Manga'), findsWidgets);
      expect(find.text('in your library'), findsOneWidget);
      // The failed part is one line, under its own heading.
      expect(find.text('IF YOU LIKE THIS'), findsOneWidget);
      expect(find.textContaining('no list today'), findsOneWidget);

      recommendationsDown = false;
      await tester.tap(find.text('Retry'));
      await settle();
      expect(find.text('Mushishi'), findsWidgets);
      expect(find.textContaining('no list today'), findsNothing);

      await tester.tap(find.text('Frieren 2nd Season'));
      await settle();
      expect(opened, 2);
      router.pop();
      await settle();

      await tester.tap(find.text('Frieren Movie'));
      await settle();
      final (target, names) = opened! as (SearchTarget, TitleNames);
      expect(target.query, 'Frieren Movie');
      expect(names.english, 'Frieren Movie');
      router.pop();
      await settle();

      // One that is only alike tells what it is about before the search.
      opened = null;
      await tester.tap(find.bySemanticsLabel('Mushishi').first);
      await settle();
      expect(find.text('Search all sources'), findsOneWidget);
      expect(opened, isNull);
      await tester.tap(find.text('Search all sources'));
      await settle();
      expect((opened! as (SearchTarget, TitleNames)).$1.query, 'Mushishi');
    }, () => client);
    await tester.pumpWidget(const SizedBox());
    await settle();
  }, timeout: const Timeout(Duration(minutes: 1)));

  testWidgets('the order shows while the site asked for sequels is still '
      'answering', (tester) async {
    db.writeTxnSync(() {
      db.mangas.clearSync();
      db.chapters.clearSync();
      db.tracks.clearSync();
      title(1, 'Frieren 2nd Season');
      db.trackPreferences.putSync(TrackPreference(syncId: 1, username: 'me'));
      db.tracks.putAllSync([
        for (final (syncId, mediaId) in [(1, 55), (2, 101)])
          Track(
            mangaId: 1,
            syncId: syncId,
            mediaId: mediaId,
            itemType: ItemType.anime,
            status: TrackStatus.watching,
          ),
      ]);
    });
    final site = Completer<http.Response>();
    MClient.rhttpPool[(
      'dart',
      false,
      MClient.defaultRequestTimeout,
      MClient.defaultConnectTimeout,
      true,
      null,
    )] = MockClient(
      (_) => site.future,
    );
    addTearDown(MClient.rhttpPool.clear);
    final client = MockClient((request) async {
      if (request.url.host == 'kitsu.app') return _json({'data': []});
      final body = jsonDecode(request.body) as Map;
      final id = (body['variables'] as Map)['id'];
      final (self, relations) = id == 101
          ? (season2, [_edge('PREQUEL', season1)])
          : (season1, [_edge('SEQUEL', season2)]);
      return _json({
        'data': {
          'Media': {
            ...self,
            'relations': {'edges': relations},
            'recommendations': {'nodes': []},
          },
        },
      });
    });
    Future<void> settle() async {
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await http.runWithClient(() async {
      await tester.pumpWidget(
        testApp(
          const RelatedScreen(mangaId: 1),
          theme: testTheme(brightness: Brightness.dark),
        ),
      );
      await settle();
      expect(find.text('You are here'), findsOneWidget);

      site.complete(
        _json({
          'data': [
            {
              'id': '56',
              'anilist_id': null,
              'image_url': '',
              'episodes': '12',
              'title': 'Frieren 3rd Season',
              'group': '',
              'group_id': '',
              'period': '',
              'score': '8',
              'score_users': '1',
              'type': 'TV',
              'reason': [
                {'id': '55', 'image_url': '', 'title': ''},
              ],
            },
          ],
        }),
      );
      await settle();
      // Its cover, which nothing serves here.
      tester.takeException();
      expect(find.text('Frieren 3rd Season'), findsOneWidget);
    }, () => client);
    await tester.pumpWidget(const SizedBox());
    await settle();
  }, timeout: const Timeout(Duration(minutes: 1)));
}
