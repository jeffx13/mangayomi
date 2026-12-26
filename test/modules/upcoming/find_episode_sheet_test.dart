import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/upcoming/find_episode_sheet.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/services/search.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/titles.dart';

void main() {
  late Isar db;
  setUp(() async => db = await openTestDb());

  testWidgets('its own source is asked, then the others that have the title, '
      'and one with the episode opens it', (tester) async {
    useScreen(tester, const Size(400, 900));
    final manga = testManga(id: 1, name: 'Some Show', itemType: ItemType.anime);
    db.writeTxnSync(() {
      for (final (id, name) in [
        'Demo',
        'Has',
        'Behind',
        'Without',
        'Adult',
      ].indexed) {
        db.sources.putSync(
          Source(
            id: id + 1,
            name: name,
            lang: 'en',
            isAdded: true,
            isNsfw: name == 'Adult',
            itemType: ItemType.anime,
          ),
        );
      }
      db.mangas.putSync(manga);
    });
    MManga show(String link, int episodes) => MManga(
      name: 'Some Show',
      link: link,
      chapters: [
        for (var n = episodes; n > 0; n--)
          MChapter(name: 'Episode $n', url: '$link/$n'),
      ],
    );
    Chapter? opened;
    var behind = 2;
    Completer<void>? held;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => showFindEpisode(context, manga, 3),
              child: const Text('Find'),
            ),
          ),
        ),
        GoRoute(
          path: '/animePlayerView',
          builder: (_, state) {
            opened = db.chapters.getSync(state.extra! as int);
            return const Scaffold(body: Text('Player'));
          },
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          searchProvider.overrideWith(
            (ref, args) async => MPages(
              list: [
                if (args.source.name != 'Without')
                  MManga(name: 'Some Show', link: '/${args.source.name}')
                else
                  MManga(name: 'Another', link: '/another'),
              ],
            ),
          ),
          getDetailProvider.overrideWith((ref, args) async {
            await held?.future;
            return show(args.url, args.source.name == 'Has' ? 3 : behind);
          }),
        ],
        child: testRouterApp(router),
      ),
    );
    await tester.tap(find.text('Find'));
    await pumpUntil(
      tester,
      () =>
          find.textContaining('Behind ·').evaluate().isNotEmpty &&
          find.byType(ShioriLoading).evaluate().isEmpty,
      what: 'every source to have answered',
    );
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Episode 3'), findsOneWidget);
    expect(find.textContaining('Has ·'), findsOneWidget);
    expect(find.textContaining('Behind ·'), findsOneWidget);
    expect(find.textContaining('Without'), findsNothing);
    // Adult sources are not shown.
    expect(find.textContaining('Adult'), findsNothing);
    // The title's own source and the one behind.
    expect(find.text('Not available yet'), findsNWidgets(2));

    // Closed while the episode is on its way: nothing more happens.
    held = Completer();
    await tester.tap(find.textContaining('Has ·'));
    await tester.pump();
    await tester.tapAt(const Offset(10, 10));
    await tester.pump();
    held.complete();
    await handOverQueue(tester);
    await tester.pumpAndSettle();
    expect(find.text('Find'), findsOneWidget);
    expect(opened, isNull);
    held = null;

    // The episode came out meanwhile: the sheet asks again.
    behind = 3;
    await tester.tap(find.text('Find'));
    await pumpUntil(
      tester,
      () =>
          find.textContaining('Behind ·').evaluate().isNotEmpty &&
          find.byType(ShioriLoading).evaluate().isEmpty,
      what: 'the sheet again',
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Not available yet'), findsNothing);
    await tester.tap(find.textContaining('Has ·'));
    await pumpUntil(tester, () => opened != null, what: 'the player');
    expect(opened!.name, 'Episode 3');
    final stored = db.mangas.getSync(opened!.mangaId!)!;
    expect(
      (stored.source, stored.favorite, stored.standsFor),
      ('Has', false, 1),
    );
    await unmountAndClose(tester, db);
  });

  testWidgets('with no source answering, none is said to be without it', (
    tester,
  ) async {
    final manga = testManga(id: 1, name: 'Some Show', itemType: ItemType.anime);
    db.writeTxnSync(() {
      for (final (id, name) in ['Demo', 'Other'].indexed) {
        db.sources.putSync(
          Source(
            id: id + 1,
            name: name,
            lang: 'en',
            isAdded: true,
            itemType: ItemType.anime,
          ),
        );
      }
      db.mangas.putSync(manga);
    });
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          searchProvider.overrideWith(
            (ref, args) async => throw const SocketException('offline'),
          ),
          getDetailProvider.overrideWith(
            (ref, args) async => throw const SocketException('offline'),
          ),
        ],
        child: testApp(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showFindEpisode(context, manga, 3),
                child: const Text('Find'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Find'));
    await pumpUntil(
      tester,
      () => find.text('Retry').evaluate().isNotEmpty,
      what: 'every source to have failed',
    );
    expect(find.text('No other source has it'), findsNothing);
    await unmountAndClose(tester, db);
  });

  testWidgets('one that did not answer is counted and asked again', (
    tester,
  ) async {
    final manga = testManga(id: 1, name: 'Some Show', itemType: ItemType.anime);
    db.writeTxnSync(() {
      for (final (id, name) in ['Demo', 'Without', 'Down'].indexed) {
        db.sources.putSync(
          Source(
            id: id + 1,
            name: name,
            lang: 'en',
            isAdded: true,
            itemType: ItemType.anime,
          ),
        );
      }
      db.mangas.putSync(manga);
    });
    var down = true;
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          searchProvider.overrideWith((ref, args) async {
            if (args.source.name == 'Down' && down) {
              throw const SocketException('offline');
            }
            return MPages(list: []);
          }),
          getDetailProvider.overrideWith(
            (ref, args) async => MManga(chapters: []),
          ),
        ],
        child: testApp(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => showFindEpisode(context, manga, 3),
                child: const Text('Find'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Find'));
    await pumpUntil(
      tester,
      () => find.text("Down isn't answering").evaluate().isNotEmpty,
      what: 'the silent source to be counted',
    );
    expect(find.text('No other source has it'), findsNothing);
    down = false;
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Retry'));
    await pumpUntil(
      tester,
      () => find.text('No other source has it').evaluate().isNotEmpty,
      what: 'the source to answer',
    );
    await unmountAndClose(tester, db);
  });
}
