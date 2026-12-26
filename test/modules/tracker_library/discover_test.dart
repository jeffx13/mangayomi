import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/widgets/in_library_badge.dart';
import 'package:mangayomi/modules/tracker_library/discover_view.dart';
import 'package:mangayomi/modules/tracker_library/tracker_library_card.dart';
import 'package:mangayomi/modules/tracker_library/discover_sections.dart';
import 'package:mangayomi/repositories/tracker_library_cache_repository.dart';
import 'package:mangayomi/services/discovery/anilist_limit.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;
  final theme = testTheme(brightness: Brightness.dark);

  setUpAll(() async {
    db = await openTestDb();
  });

  tearDownAll(() async {
    clearAnilistLimit();
  });

  testWidgets(
    'the public lists show, are kept, and a tap looks for the title in the '
    'sources',
    (tester) async {
      var requests = 0;
      var down = false;
      final client = MockClient((request) async {
        requests++;
        if (down) return http.Response('', 500);
        // The one title a tap asks about.
        if (request.body.contains('Media(id:')) {
          return http.Response(
            jsonEncode({
              'data': {
                'Media': {
                  'id': 1,
                  'title': {'romaji': 'Pluto'},
                  'genres': ['Mystery', 'Sci-Fi'],
                  'startDate': {'year': 2023},
                  'averageScore': 85,
                  'description': 'Robots <i>and</i><br>a detective.',
                },
              },
            }),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'data': {
              'Page': {
                'media': [
                  {
                    'id': 1,
                    'title': {'romaji': 'Pluto', 'english': 'PLUTO'},
                    'episodes': 8,
                  },
                ],
              },
            },
          }),
          200,
        );
      });
      useScreen(tester, const Size(400, 1300));

      Future<void> settle() async {
        // The shelves are cached one after another, a few turns each.
        for (var i = 0; i < 30; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> open() async {
        final router = GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const DiscoverScreen()),
            GoRoute(
              path: '/manga-reader/detail',
              builder: (_, state) =>
                  Scaffold(body: Text('title ${state.extra}')),
            ),
            GoRoute(
              path: '/findTracked',
              builder: (_, state) {
                final (found, type) = state.extra! as (TrackSearch, ItemType);
                return Scaffold(
                  body: Text(
                    'search ${found.title} ${found.mediaId} ${type.name} '
                    '${found.totalChapter}',
                  ),
                );
              },
            ),
          ],
        );
        addTearDown(router.dispose);
        await http.runWithClient(() async {
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp.router(
                theme: theme,
                localizationsDelegates: appLocalizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                routerConfig: router,
              ),
            ),
          );
          await settle();
        }, () => client);
      }

      await open();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(DiscoverScreen)),
      )!;
      // One request a shelf.
      expect(requests, 4);
      expect(find.bySemanticsLabel(l10n.shelf_this_season), findsOneWidget);
      expect(find.text('Pluto'), findsNWidgets(4));

      // Kept: opened again, nothing is asked.
      await open();
      expect(requests, 4);

      // Due again and AniList down: the kept titles stay up.
      down = true;
      // On the test's clock, as the writes before it in the queue were.
      final expired = trackerLibraryCacheRepository.expire(
        discoverCachePrefix(ItemType.anime),
      );
      await settle();
      await expired;
      await open();
      expect(requests, greaterThan(4));
      expect(find.text('Pluto'), findsNWidgets(4));

      expect(find.byType(InLibraryBadge), findsNothing);
      // AniList is back.
      down = false;
      ServiceAvailability.forget();
      await http.runWithClient(() async {
        await tester.tap(find.byType(TrackerLibraryImageCard).first);
        await settle();
      }, () => client);
      // What it is about comes first.
      expect(find.text('2023 \u00b7 \u2605 8.5'), findsOneWidget);
      expect(find.text('Mystery, Sci-Fi'), findsOneWidget);
      expect(find.text('Robots and a detective.'), findsOneWidget);
      await tester.tap(find.text(l10n.creator_search_all));
      await settle();
      // With its length, which a link to it completes at.
      expect(find.text('search Pluto 1 anime 8'), findsOneWidget);

      // Held by the library, under its name: marked, and opened there.
      db.writeTxnSync(
        () => db.mangas.putSync(
          Manga(
            id: 5,
            source: 's',
            author: '',
            artist: '',
            genre: const [],
            imageUrl: '',
            lang: 'en',
            link: '/5',
            name: 'PLUTO (Dub)',
            status: Status.ongoing,
            description: '',
            sourceId: 1,
            favorite: true,
            itemType: ItemType.anime,
          ),
        ),
      );
      await open();
      expect(find.byType(InLibraryBadge), findsNWidgets(4));
      await tester.tap(find.byType(TrackerLibraryImageCard).first);
      await settle();
      expect(find.text('title 5'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await settle();
    },
    timeout: const Timeout(Duration(minutes: 1)),
  );

  testWidgets('a site that fails says so once, and one tap asks for all its '
      'shelves', (tester) async {
    ServiceAvailability.forget();
    var down = true;
    final client = MockClient((request) async {
      return down
          ? http.Response('', 500)
          : http.Response(
              jsonEncode({
                'data': {
                  'Page': {
                    'media': [
                      {
                        'id': 1,
                        'title': {'romaji': 'Mushishi'},
                      },
                    ],
                  },
                },
              }),
              200,
            );
    });
    useScreen(tester, const Size(400, 1300));
    Future<void> settle() async {
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await http.runWithClient(() async {
      await tester.pumpWidget(
        ProviderScope(
          child: testApp(const DiscoverView(itemType: ItemType.manga)),
        ),
      );
      await settle();
      expect(find.text("AniList isn't answering"), findsOneWidget);
      expect(find.bySemanticsLabel('Trending manga'), findsOneWidget);
      expect(find.bySemanticsLabel('Popular manga'), findsNothing);

      down = false;
      await tester.tap(find.text('Retry'));
      await settle();
    }, () => client);
    expect(find.text("AniList isn't answering"), findsNothing);
    expect(find.text('Mushishi'), findsNWidgets(4));
    await tester.pumpWidget(const SizedBox());
    await settle();
  });

  testWidgets(
    "the novels keep MangaUpdates' shelves while AniList is down, and one is "
    'searched under its names',
    (tester) async {
      ServiceAvailability.forget();
      final asked = <String>[];
      final novel = {
        'series_id': 17690897220,
        'title': 'Ookami to Koushinryou (Novel)',
        'year': '2006',
        'bayesian_rating': 8.7,
        'genres': [
          {'genre': 'Fantasy'},
        ],
        'description': 'A wolf.',
      };
      final client = MockClient((request) async {
        asked.add(request.url.host);
        if (request.url.host != 'api.mangaupdates.com') {
          return http.Response('', 500);
        }
        return http.Response(
          jsonEncode(
            request.method == 'POST'
                ? {
                    'results': [
                      {'record': novel},
                    ],
                  }
                : {
                    ...novel,
                    'associated': [
                      {'title': 'Spice and Wolf (Novel)'},
                    ],
                  },
          ),
          200,
        );
      });
      useScreen(tester, const Size(400, 1300));
      Future<void> settle() async {
        for (var i = 0; i < 30; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      TitleNames? names;
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const DiscoverScreen()),
          GoRoute(
            path: '/findTitle',
            builder: (_, state) {
              final (target, known) =
                  state.extra! as (SearchTarget, TitleNames);
              names = known;
              return Scaffold(
                body: Text('search ${target.query} ${target.itemType.name}'),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      await http.runWithClient(() async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          ProviderScope(child: testRouterApp(router, theme: theme)),
        );
        await settle();
        await tester.tap(find.text('Novel'));
        await settle();
        expect(find.bySemanticsLabel('Best rated'), findsOneWidget);
        expect(find.bySemanticsLabel('Most read'), findsOneWidget);
        expect(find.bySemanticsLabel('This season'), findsNothing);
        expect(find.text('Ookami to Koushinryou'), findsNWidgets(2));
        await tester.tap(find.byType(TrackerLibraryImageCard).first);
        await settle();
        expect(find.text('2006 \u00b7 \u2605 8.7'), findsOneWidget);
        expect(find.text('Fantasy'), findsOneWidget);
        await tester.tap(find.text('Search all sources'));
        await settle();
      }, () => client);
      expect(find.text('search Ookami to Koushinryou novel'), findsOneWidget);
      expect((await names!.later!).english, 'Spice and Wolf');
      expect(asked, contains('graphql.anilist.co'));
      await tester.pumpWidget(const SizedBox());
      ServiceAvailability.forget();
    },
  );
}
