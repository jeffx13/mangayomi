import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/title/manga_detail_main.dart';
import 'package:mangayomi/modules/title/widgets/chapter_count_header.dart';
import 'package:mangayomi/modules/title/widgets/chapter_list_tile_widget.dart';
import 'package:mangayomi/modules/title/widgets/download_quick_menu.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/titles.dart';

void main() {
  late Isar db;

  setUp(() async {
    db = await openTestDb();
    final manga = Manga(
      source: 'Demo',
      author: 'Author',
      artist: '',
      genre: const ['Drama'],
      imageUrl: null,
      lang: 'en',
      link: '/series',
      name: 'Series',
      status: Status.ongoing,
      description: 'A description.',
      sourceId: null,
      favorite: true,
    );
    await db.writeTxn(() async {
      await db.mangas.put(manga);
      for (var i = 3; i >= 1; i--) {
        final chapter = Chapter(
          mangaId: manga.id,
          name: 'Chapter $i',
          isRead: i == 1,
        );
        await db.chapters.put(chapter);
        chapter.manga.value = manga;
        await chapter.manga.save();
      }
    });
  });

  Future<void> open(
    WidgetTester tester,
    Size size, {
    List<Override> overrides = const [],
  }) async {
    useScreen(tester, size);
    final manga = await tester.runAsync(() => db.mangas.where().findFirst());
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: overrides,
        child: testApp(
          MangaReaderDetail(mangaId: manga!.id!),
          theme: testTheme(brightness: Brightness.dark)
              .copyWith(platform: TargetPlatform.iOS),
        ),
      ),
    );
    await pumpUntil(
      tester,
      () => find.byType(CustomScrollView).evaluate().isNotEmpty,
    );
  }

  /// An installed source for the seeded title, and its chapters as they were
  /// loaded [lastUpdate].
  Future<void> withSource(WidgetTester tester, {required int lastUpdate}) =>
      tester.runAsync(
        () => db.writeTxn(() async {
          await db.sources.put(
            Source(
              id: 1,
              name: 'Demo',
              lang: 'en',
              baseUrl: 'https://demo.test',
              isAdded: true,
              sourceCode: '',
            ),
          );
          final manga = (await db.mangas.where().findFirst())!;
          await db.mangas.put(manga..lastUpdate = lastUpdate);
        }),
      );

  /// The source's answer: the first [count] chapters.
  MManga answer(int count) => MManga(
    name: 'Series',
    link: '/series',
    chapters: [
      for (var i = count; i >= 1; i--)
        MChapter(name: 'Chapter $i', url: '/series/$i'),
    ],
  );

  testWidgets('opens on a fresh database and offers the next chapter', (
    tester,
  ) async {
    await withSource(tester, lastUpdate: DateTime.now().millisecondsSinceEpoch);
    await open(tester, const Size(400, 900));
    expect(tester.takeException(), isNull);
    expect(find.text('Series'), findsWidgets);
    double top(Finder found) =>
        found.evaluate().isEmpty ? -1 : tester.getTopLeft(found.first).dy;
    await pumpUntil(tester, () => find.text('Chapter 3').evaluate().isNotEmpty);
    // The reading button, the named actions, the description, the chapters.
    final order = [
      top(find.text('Continue · Chapter 2')),
      top(find.text('In library')),
      top(find.byType(SelectableText)),
      top(find.text('Drama')),
      top(find.text('3 chapters')),
      top(find.text('Chapter 3')),
    ];
    // The row of four stands without a tracker signed in to.
    final row = [top(find.text('In library')), top(find.text('Tracking'))];
    final found = [
      for (final finder in [
        find.text('Website'),
        find.text('Go to 2'),
        find.text('More filters'),
        find.byIcon(Symbols.swap_vert_rounded),
      ])
        finder.evaluate().length,
    ];
    await unmountAndClose(tester, db);
    expect(order, everyElement(greaterThan(0)));
    expect(order, orderedEquals([...order]..sort()));
    expect(found, [1, 1, 0, 1]);
    expect(row.last, row.first);
  });

  testWidgets('the Groups chip leaves a scanlation group out', (tester) async {
    await withSource(tester, lastUpdate: DateTime.now().millisecondsSinceEpoch);
    await tester.runAsync(
      () => db.writeTxn(() async {
        for (final chapter in await db.chapters.where().findAll()) {
          await db.chapters.put(
            chapter..scanlator = chapter.name == 'Chapter 3' ? 'Owl' : 'Fox',
          );
        }
      }),
    );
    await open(tester, const Size(400, 900));
    // Past a phone's width.
    final chip = find.text('Groups', skipOffstage: false);
    await pumpUntil(tester, () => chip.evaluate().isNotEmpty);
    await tester.ensureVisible(chip);
    await tester.pump();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    // The list's, over the chapter row that names it too.
    await tester.tap(find.text('Owl').last);
    await tester.pump();
    await tester.tap(find.text('Filter'));
    await pumpUntil(
      tester,
      () => find
          .text('Groups \u00b7 1/2', skipOffstage: false)
          .evaluate()
          .isNotEmpty,
      what: 'the chip to count them',
    );
    final left = find.text('Chapter 3').evaluate().length;
    await unmountAndClose(tester, db);
    expect(left, 0);
  });

  testWidgets('Go to names the chapter the button opens, and follows it', (
    tester,
  ) async {
    await withSource(tester, lastUpdate: DateTime.now().millisecondsSinceEpoch);
    await tester.runAsync(
      () => db.writeTxn(() async {
        final manga = (await db.mangas.where().findFirst())!;
        final last = (await db.chapters
            .filter()
            .nameEqualTo('Chapter 3')
            .findFirst())!;
        for (final chapter in await db.chapters.where().findAll()) {
          await db.chapters.put(chapter..isRead = true);
        }
        final history = History(
          mangaId: manga.id,
          chapterId: last.id,
          itemType: ItemType.manga,
          date: '1',
        )..chapter.value = last;
        await db.historys.put(history);
        await history.chapter.save();
      }),
    );
    await open(tester, const Size(400, 900));
    await pumpUntil(tester, () => find.text('Go to 1').evaluate().isNotEmpty);
    final again = find.text('Read again · Chapter 1').evaluate().length;
    // Read from the reader again: the chapter is unread and in progress.
    await whilePumping(
      tester,
      () => db.writeTxn(() async {
        final second = (await db.chapters
            .filter()
            .nameEqualTo('Chapter 2')
            .findFirst())!;
        await db.chapters.put(second..isRead = false);
        final history = (await db.historys.where().findFirst())!;
        history
          ..chapterId = second.id
          ..date = '2'
          ..chapter.value = second;
        await db.historys.put(history);
        await history.chapter.save();
      }),
    );
    await pumpUntil(tester, () => find.text('Go to 2').evaluate().isNotEmpty);
    final label = find.text('Continue · Chapter 2').evaluate().length;
    await unmountAndClose(tester, db);
    expect((again, label), (1, 1));
  });

  testWidgets('the order stands in the count row and gives way in turn', (
    tester,
  ) async {
    useScreen(tester, const Size(800, 600));
    final manga = (await tester.runAsync(() => db.mangas.where().findFirst()))!;
    manga.chapters.loadSync();
    final current = manga.chapters.firstWhere((c) => c.name == 'Chapter 2');
    var sorts = 0;
    final words = find.textContaining(RegExp('(First|Last|Newest|Oldest) '));
    final arrows = find.byIcon(Symbols.swap_vert_rounded);
    final count = find.text('3 chapters').last;

    /// 0 words in the row, 1 arrows in the row, 2 below the count; with the
    /// chapter being read hidden by a filter or not.
    Future<int> shape(double width, {bool listed = true}) async {
      await tester.pumpWidget(
        ProviderScope(
          child: testApp(
            Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  width: width,
                  child: ChapterCountHeader(
                    manga: manga,
                    chapterLength: listed ? 3 : 0,
                    isLocalArchive: false,
                    current: current,
                    onJumpToCurrent: listed ? () {} : null,
                    onSort: () => sorts++,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(arrows, findsOneWidget);
      final below =
          tester.getCenter(arrows).dy > tester.getBottomLeft(count).dy;
      return below ? 2 : (words.evaluate().isEmpty ? 1 : 0);
    }

    final shapes = <int>[];
    for (var width = 700.0; width >= 200; width -= 10) {
      final all = await shape(width);
      shapes.add(all);
      if (width % 40 == 20) {
        expect(await shape(width, listed: false), all, reason: '$width');
      }
    }
    expect(shapes, orderedEquals([...shapes]..sort()));
    expect(shapes.toSet(), {0, 1, 2});

    await tester.tap(arrows);
    await shape(700);
    await tester.tap(words);
    expect(sorts, 2);
    await unmountAndClose(tester, db);
  });

  testWidgets('the order opens the sheet and is off while selecting', (
    tester,
  ) async {
    await open(tester, const Size(400, 900));
    final order = find.byIcon(Symbols.swap_vert_rounded);
    await pumpUntil(tester, () => find.text('Chapter 2').evaluate().isNotEmpty);
    await tester.tap(order);
    await tester.pumpAndSettle();
    final sheet =
        find.text('By name').evaluate().length +
        find.text('In order').evaluate().length;
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Chapter 2'));
    await tester.pump(const Duration(seconds: 1));
    final off = order.hitTestable().evaluate().length;
    await unmountAndClose(tester, db);
    expect(sheet, greaterThan(0));
    expect(off, 0);
  });

  testWidgets('"Unread" with nothing unread says so', (tester) async {
    await withSource(tester, lastUpdate: DateTime.now().millisecondsSinceEpoch);
    await tester.runAsync(
      () => db.writeTxn(() async {
        for (final chapter in await db.chapters.where().findAll()) {
          await db.chapters.put(chapter..isRead = true);
        }
      }),
    );
    await open(tester, const Size(400, 900));
    await pumpUntil(tester, () => find.text('Chapter 2').evaluate().isNotEmpty);
    await tester.tap(find.byType(DownloadQuickMenu));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unread').last);
    await tester.pumpAndSettle();
    final said = find.text('Nothing unread to download').evaluate().length;
    // Gone before the next test: messages outlive a test's app.
    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();
    await unmountAndClose(tester, db);
    expect(said, 1);
  });

  testWidgets('a title whose source is gone does not say to pull', (
    tester,
  ) async {
    await tester.runAsync(() => db.writeTxn(() => db.chapters.clear()));
    await open(tester, const Size(400, 900));
    await pumpUntil(
      tester,
      () => find.textContaining("isn't installed").evaluate().isNotEmpty,
    );
    final pull = find.text('Pull down to ask the source again.').evaluate();
    await unmountAndClose(tester, db);
    expect(pull, isEmpty);
  });

  testWidgets('a pull shows one spinner', (tester) async {
    await withSource(tester, lastUpdate: DateTime.now().millisecondsSinceEpoch);
    final gate = Completer<MManga>();
    var asked = 0;
    await open(
      tester,
      const Size(400, 900),
      overrides: [
        getDetailProvider.overrideWith((ref, args) {
          asked++;
          return gate.future;
        }),
      ],
    );
    await pumpUntil(tester, () => find.text('Chapter 3').evaluate().isNotEmpty);
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 400),
      1000,
    );
    await pumpUntil(tester, () => asked > 0);
    await tester.pump(const Duration(seconds: 1));
    final spinners = find.byType(RefreshProgressIndicator).evaluate().length;
    gate.complete(answer(4));
    await pumpUntil(tester, () => find.text('Chapter 4').evaluate().isNotEmpty);
    await unmountAndClose(tester, db);
    expect(spinners, 1);
  });

  testWidgets("the TV's anime page says why a title did not load", (
    tester,
  ) async {
    debugIsTvOverride = true;
    addTearDown(() => debugIsTvOverride = null);
    await tester.runAsync(
      () => db.writeTxn(() async {
        await db.chapters.clear();
        final manga = (await db.mangas.where().findFirst())!;
        await db.mangas.put(manga..itemType = ItemType.anime);
        await db.sources.put(
          Source(
            id: 1,
            name: 'Demo',
            lang: 'en',
            itemType: ItemType.anime,
            isAdded: true,
            sourceCode: '',
          ),
        );
      }),
    );
    final gate = Completer<MManga>();
    useScreen(tester, const Size(960, 540));
    final manga = await tester.runAsync(() => db.mangas.where().findFirst());
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [getDetailProvider.overrideWith((ref, args) => gate.future)],
        child: testApp(MangaReaderDetail(mangaId: manga!.id!)),
      ),
    );
    await pumpUntil(
      tester,
      () => find.byType(RefreshProgressIndicator).evaluate().isNotEmpty,
    );
    gate.completeError(Exception('HTTP 503'));
    await pumpUntil(
      tester,
      () => find.textContaining('HTTP 503').evaluate().isNotEmpty,
    );
    await tester.pump(const Duration(seconds: 30));
    await unmountAndClose(tester, db);
  });

  testWidgets('an imported title takes its page along, with Undo left', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 900));
    final id = await tester.runAsync(
      () => db.writeTxn(
        () => db.mangas.put(testManga(name: 'Import', isLocalArchive: true)),
      ),
    );
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('Library page')),
        GoRoute(
          path: '/title',
          builder: (_, _) => MangaReaderDetail(mangaId: id!),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(child: testRouterApp(router)));
    unawaited(router.push('/title'));
    final kept = find.text('In library');
    await pumpUntil(tester, () => kept.evaluate().isNotEmpty);
    await tester.tap(kept);
    final undo = find.text('Undo').hitTestable();
    await pumpUntil(
      tester,
      () => kept.evaluate().isEmpty && undo.evaluate().isNotEmpty,
    );
    expect(find.text('Library page').hitTestable(), findsOneWidget);
    await tester.tap(undo);
    await pumpUntil(tester, () => db.mangas.getSync(id!)?.favorite == true);
    await unmountAndClose(tester, db);
  });

  testWidgets('selecting moves nothing and keeps every way to select', (
    tester,
  ) async {
    await open(tester, const Size(400, 900));
    await pumpUntil(tester, () => find.text('Chapter 2').evaluate().isNotEmpty);
    List<double> places() => [
      for (final text in ['Related', 'Chapter 2', 'Chapter 3'])
        tester.getTopLeft(find.text(text)).dy,
    ];
    final before = places();
    await tester.longPress(find.text('Chapter 2'));
    await tester.pump(const Duration(seconds: 1));
    final selecting = places();
    final one = find.text('1 selected').evaluate().length;
    await tester.tap(find.text('All'));
    await tester.pump(const Duration(seconds: 1));
    final all = find.text('3 selected').evaluate().length;
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    final ways = [
      for (final way in ['Select between', 'Invert selection'])
        find.text(way).evaluate().length,
    ];
    await unmountAndClose(tester, db);
    expect(selecting, before);
    expect([one, all, ...ways], [1, 1, 1, 1]);
  });

  testWidgets('a title never loaded shows why, and Retry loads it', (
    tester,
  ) async {
    await tester.runAsync(
      () => db.writeTxn(() async {
        await db.chapters.clear();
        final manga = (await db.mangas.where().findFirst())!;
        await db.mangas.put(
          manga
            ..description = null
            ..genre = [],
        );
      }),
    );
    await withSource(tester, lastUpdate: 0);
    var asked = 0;
    await open(
      tester,
      const Size(400, 900),
      overrides: [
        getDetailProvider.overrideWith((ref, args) async {
          if (++asked == 1) throw Exception('HTTP 503');
          return answer(2);
        }),
      ],
    );
    await pumpUntil(tester, () => find.text('Retry').evaluate().isNotEmpty);
    final webView = find.text('Web view').evaluate().length;
    final count = find.text('0 chapters').evaluate().length;
    // Right under the header, however little that holds.
    final gap =
        tester.getTopLeft(find.byType(ShioriFace)).dy -
        tester.getBottomLeft(find.text('Related')).dy;
    await tester.tap(find.text('Retry'));
    await pumpUntil(tester, () => find.text('Chapter 2').evaluate().isNotEmpty);
    final left = find.text('Retry').evaluate().length;
    await unmountAndClose(tester, db);
    expect((webView, count, left), (1, 0, 0));
    expect(gap, lessThan(60));
  });

  testWidgets('opening a title long unasked looks for new chapters quietly', (
    tester,
  ) async {
    await withSource(tester, lastUpdate: 1);
    final gate = Completer<MManga>();
    await open(
      tester,
      const Size(400, 900),
      overrides: [getDetailProvider.overrideWith((ref, args) => gate.future)],
    );
    await pumpUntil(tester, () => find.text('Chapter 3').evaluate().isNotEmpty);
    // The stored list shows at once, with nothing to wait for.
    final spinners = find.byType(RefreshProgressIndicator).evaluate().length;
    gate.complete(answer(4));
    await pumpUntil(tester, () => find.text('Chapter 4').evaluate().isNotEmpty);
    await unmountAndClose(tester, db);
    expect(spinners, 0);
  });

  testWidgets('a quiet look that fails says nothing', (tester) async {
    await withSource(tester, lastUpdate: 1);
    var asked = 0;
    await open(
      tester,
      const Size(400, 900),
      overrides: [
        getDetailProvider.overrideWith((ref, args) async {
          asked++;
          throw Exception('HTTP 503');
        }),
      ],
    );
    await pumpUntil(tester, () => asked > 0);
    await tester.pump(const Duration(seconds: 1));
    final said = [
      for (final text in ['Retry', 'HTTP 503'])
        find.textContaining(text).evaluate().length,
    ];
    final listed = find.text('Chapter 3').evaluate().length;
    await unmountAndClose(tester, db);
    expect([...said, listed], [0, 0, 1]);
  });

  testWidgets('chapters arriving above the list leave its top row in place', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final manga = (await db.mangas.where().findFirst())!;
      final settings = (await db.settings.get(227))!
        ..defaultMangaChapterSort = SortChapter(reverse: false);
      await db.writeTxn(() async {
        await db.settings.put(settings);
        // Nothing read, so the page opens at its top.
        final first = await db.chapters
            .filter()
            .nameEqualTo('Chapter 1')
            .findFirst();
        await db.chapters.put(first!..isRead = false);
        for (var i = 4; i <= 60; i++) {
          final chapter = Chapter(mangaId: manga.id, name: 'Chapter $i')
            ..place = i;
          await db.chapters.put(chapter);
          chapter.manga.value = manga;
          await chapter.manga.save();
        }
      });
    });
    await open(tester, const Size(400, 900));
    await pumpUntil(
      tester,
      () => find.text('Chapter 60').evaluate().isNotEmpty,
    );
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    final list = tester.widget<CustomScrollView>(find.byType(CustomScrollView));
    final scrolled = list.controller!.offset;
    String? topRow() => tester
        .widgetList<ChapterListTileWidget>(find.byType(ChapterListTileWidget))
        .where(
          (row) =>
              tester.getBottomLeft(find.byWidget(row)).dy >
              tester.getTopLeft(find.byType(CustomScrollView)).dy,
        )
        .firstOrNull
        ?.chapter
        .name;
    final before = topRow();
    final place = tester.getTopLeft(find.text(before!)).dy;
    await whilePumping(
      tester,
      () => db.writeTxn(() async {
        final manga = (await db.mangas.where().findFirst())!;
        for (var i = 61; i <= 65; i++) {
          final chapter = Chapter(mangaId: manga.id, name: 'Chapter $i')
            ..place = i;
          await db.chapters.put(chapter);
          chapter.manga.value = manga;
          await chapter.manga.save();
        }
      }),
    );
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    final after = topRow();
    final moved = tester.getTopLeft(find.text(before)).dy - place;
    await unmountAndClose(tester, db);
    expect(scrolled, greaterThan(500));
    expect(after, before);
    expect(moved, closeTo(0, 0.5));
  });

  testWidgets("Bangumi's name stands under the number, and gives way to what "
      'is left', (tester) async {
    late int id;
    await tester.runAsync(() async {
      final manga = (await db.mangas.where().findFirst())!;
      await db.writeTxn(() async {
        await db.mangas.put(
          manga
            ..name = '仙途'
            ..itemType = ItemType.anime,
        );
        await db.chapters.where().deleteAll();
        final chapter = Chapter(
          mangaId: manga.id,
          name: '202',
          lastPageRead: '600000',
          duration: '1080000',
          scanlator:
              'A group whose name is far too long for one line of a phone',
        );
        id = await db.chapters.put(chapter);
        chapter.manga.value = manga;
        await chapter.manga.save();
      });
    });
    final manga = (await tester.runAsync(() => db.mangas.where().findFirst()))!;
    final facts = StateProvider<ChapterFacts>(
      (ref) => (bangumi: const {}, filler: const {}),
    );
    await open(
      tester,
      const Size(320, 900),
      overrides: [
        chapterFactsProvider(manga.id!).overrideWith((ref) => ref.watch(facts)),
      ],
    );
    await pumpUntil(
      tester,
      () => find.byType(ChapterListTileWidget).evaluate().isNotEmpty,
    );
    double height() =>
        tester.getSize(find.byType(ChapterListTileWidget)).height;
    final before = height();

    const name = '慕兰之战26，一个长得放不下的标题，一个长得放不下的标题';
    ProviderScope.containerOf(
      tester.element(find.byType(ChapterListTileWidget)),
    ).read(facts.notifier).state = (
      bangumi: {id: (day: DateTime(2025, 11, 29), name: name)},
      filler: {id},
    );
    await tester.pump();

    final row = find.byType(ChapterListTileWidget);
    Finder inRow(String text) =>
        find.descendant(of: row, matching: find.textContaining(text));
    final grown = height() - before;
    final named = inRow('11/29/2025 · 慕兰之战26').evaluate().length;
    final filler = inRow('Filler').evaluate().length;
    // All of it, at the end of the row.
    final left = inRow('8 min left');
    final said = left.evaluate().length;
    // Not cut off, as the name is.
    final fits =
        said == 1 &&
        !tester
            .renderObject<RenderParagraph>(
              find.descendant(of: left, matching: find.byType(RichText)),
            )
            .didExceedMaxLines;
    final episode = inRow('Episode 202').evaluate().length;
    // A long group after them takes nothing from the date and name.
    final dated = tester.getSize(inRow('11/29/2025').first).width;
    await unmountAndClose(tester, db);
    expect((episode, named, filler, said, fits), (1, 1, 1, 1, true));
    expect(grown, 0);
    expect(dated, greaterThan(100));
  });

  testWidgets('a long list jumps to the part picked, as it is ordered', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final manga = (await db.mangas.where().findFirst())!;
      await db.writeTxn(() async {
        // Nothing read, so the page opens at its top, where the chips are.
        final first = await db.chapters
            .filter()
            .nameEqualTo('Chapter 1')
            .findFirst();
        await db.chapters.put(first!..isRead = false);
        for (var i = 4; i <= 250; i++) {
          final chapter = Chapter(mangaId: manga.id, name: 'Chapter $i');
          await db.chapters.put(chapter);
          chapter.manga.value = manga;
          await chapter.manga.save();
        }
      });
    });
    await open(tester, const Size(400, 900));
    // First to last, as the list is.
    await pumpUntil(tester, () => find.text('1–100').evaluate().isNotEmpty);
    expect(find.text('101–200'), findsOneWidget);
    await tester.tap(find.text('101–200'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final shown = find.text('Chapter 101');
    final there = shown.evaluate().isNotEmpty;
    final top = there ? tester.getTopLeft(shown).dy : null;
    // First, or a failure would leave the database's close waiting forever.
    await unmountAndClose(tester, db);
    expect(there, isTrue);
    expect(top, lessThan(200));
  });

  testWidgets("a tap on the iPhone's clock goes back to the top", (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 47);
    await open(tester, const Size(400, 500));
    final list = find.byType(CustomScrollView).first;
    final place = tester.widget<CustomScrollView>(list).controller!;
    await tester.drag(list, const Offset(0, -300));
    await tester.pump(const Duration(seconds: 1));
    final scrolled = place.offset;

    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.statusBar.name,
      SystemChannels.statusBar.codec.encodeMethodCall(
        const MethodCall('handleScrollToTop'),
      ),
      (_) {},
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final afterTap = place.offset;
    // First, or a failure would leave the database's close waiting forever.
    await unmountAndClose(tester, db);
    expect(scrolled, greaterThan(100));
    expect(afterTap, 0);
  });
}
