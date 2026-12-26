import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/library_screen.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/library_pages.dart';
import 'package:mangayomi/modules/library/providers/library_settings_provider.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/widgets/library_grid_layout.dart';
import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
import 'package:mangayomi/providers/category_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/titles.dart';

void main() {
  test('three covers fit a phone, and no cover gets wider than 150', () {
    expect(libraryColumns(320 - 32), 3);
    expect(libraryColumns(393 - 32), 3);
    expect(libraryColumns(852 - 32), 7);
    for (var width = 400.0; width < 2000; width++) {
      final columns = libraryColumns(width);
      final cover = (width - libraryGridGap * (columns - 1)) / columns;
      expect(cover, inInclusiveRange(110, 150), reason: '$width wide');
    }
  });

  test('a novel library nobody chose for puts the name on the cover', () {
    final stored = Settings(novelDisplayType: DisplayType.comfortableGrid);
    expect(
      libraryDisplayTypeOf(stored, ItemType.novel),
      DisplayType.compactGrid,
    );
    stored.novelDisplayChosen = true;
    expect(
      libraryDisplayTypeOf(stored, ItemType.novel),
      DisplayType.comfortableGrid,
    );
    expect(
      libraryDisplayTypeOf(Settings(), ItemType.manga),
      DisplayType.compactGrid,
    );
  });

  test('no title is listed before the hidden categories are known', () async {
    final container = ProviderContainer(
      overrides: [
        getMangaCategorieStreamProvider.overrideWith(
          (ref, args) => const Stream.empty(),
        ),
        getAllMangaStreamProvider.overrideWith(
          (ref, args) => Stream.value([testManga(id: 1)]),
        ),
      ],
    );
    addTearDown(container.dispose);
    final listed = libraryCategoryMangaProvider(
      itemType: ItemType.manga,
      categoryId: null,
      withoutCategories: false,
    );
    container.listen(listed, (_, _) {});
    await pumpEventQueue();
    expect(container.read(listed).isLoading, isTrue);
  });

  test('no tab is shown before the categories are known', () async {
    final categories = StreamController<List<Category>>();
    addTearDown(categories.close);
    final container = ProviderContainer(
      overrides: [
        librarySettingsProvider.overrideWith((ref, kind) => Settings()),
        getMangaCategorieStreamProvider.overrideWith(
          (ref, args) => categories.stream,
        ),
        getAllMangaStreamProvider.overrideWith(
          (ref, args) => Stream.value([testManga(id: 1)]),
        ),
      ],
    );
    addTearDown(container.dispose);
    final tabs = libraryTabsProvider(ItemType.manga);
    final seen = <List<Object>>[];
    container.listen(tabs, (_, now) => seen.add(now), fireImmediately: true);
    await pumpEventQueue();
    expect(seen, [
      [LibraryTab.opening],
    ]);
    final page = (
      kind: ItemType.manga,
      tab: LibraryTab.opening,
      query: '',
      ignoreFilters: false,
    );
    expect(container.read(libraryPageProvider(page)).isLoading, isTrue);

    categories.add(const []);
    await pumpEventQueue();
    expect(seen.last, [LibraryTab.all]);
  });

  testWidgets('only what the library is drawn from builds it again', (
    tester,
  ) async {
    final db = (await tester.runAsync(openTestDb))!;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var built = 0;
    container.listen(
      librarySettingsProvider(ItemType.manga),
      (_, _) => built++,
    );
    Future<void> write(void Function(Settings) change) async {
      await tester.runAsync(() async {
        await settingsRepository.update(change);
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pump();
    }

    await write((_) {});
    await pumpUntil(tester, () => built > 0);
    built = 0;
    // A page turned, a refresh running.
    await write((s) => s.novelFontSize = 20);
    await write((s) => s.sortLibraryAnime = SortLibraryManga()..index = 2);
    expect(built, 0);
    await write((s) => s.sortLibraryManga = SortLibraryManga()..index = 2);
    await pumpUntil(tester, () => built == 1);
    await unmountAndClose(tester, db);
  });

  testWidgets('a search looks through every category, of every kind', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 860));
    final db = (await tester.runAsync(() async {
      final db = await openTestDb();
      final first = Category(
        name: 'First',
        forItemType: ItemType.manga,
        pos: 0,
      );
      final second = Category(
        name: 'Second',
        forItemType: ItemType.manga,
        pos: 1,
      );
      db.writeTxnSync(() {
        db.categorys.putAllSync([first, second]);
        db.mangas.putAllSync([
          testManga(id: 1, name: 'Alpha one', categories: [first.id!]),
          testManga(id: 2, name: 'Alpha two', categories: [second.id!]),
          testManga(id: 3, name: 'Alpha show', itemType: ItemType.anime),
        ]);
        db.settings.putSync(
          db.settings.getSync(227)!..libraryShowCategoryTabs = true,
        );
      });
      return db;
    }))!;
    final router = GoRouter(
      initialLocation: '/MangaLibrary',
      routes: [
        for (final (path, kind) in const [
          ('/MangaLibrary', ItemType.manga),
          ('/AnimeLibrary', ItemType.anime),
        ])
          GoRoute(
            path: path,
            // One page for the routes of all kinds, as the app has it.
            pageBuilder: (_, state) => MaterialPage(
              key: const ValueKey('library'),
              child: LibraryScreen(
                itemType: kind,
                search: state.extra as LibrarySearch?,
              ),
            ),
          ),
        GoRoute(
          path: '/manga-reader/detail',
          builder: (_, _) => const Text('its page'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(child: testRouterApp(router)));
    Finder shown(String text) => find.text(text).hitTestable();
    Future<void> until(Finder finder) =>
        pumpUntil(tester, () => finder.evaluate().isNotEmpty);

    await until(shown('Second'));
    await tester.tap(shown('Second'));
    await until(shown('Alpha two'));
    expect(shown('Alpha one'), findsNothing);

    await tester.tap(find.byTooltip('Search'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'alpha');
    await tester.pump(const Duration(milliseconds: 300));
    await until(shown('Alpha one'));
    expect(shown('Alpha two'), findsOneWidget);
    // Every kind at once, under its name.
    await until(shown('Alpha show'));
    expect(shown('MANGA · 2'), findsOneWidget);
    expect(shown('ANIME · 1'), findsOneWidget);
    expect(find.text('Second'), findsNothing, reason: 'no tabs');

    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(shown('Alpha two'));
    await until(shown('its page'));
    router.pop();
    await until(shown('Alpha two'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.testTextInput.isVisible, isFalse, reason: 'the keyboard');

    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 300));
    await until(shown('Second'));
    expect(shown('Alpha two'), findsOneWidget, reason: 'the same tab again');
    expect(shown('Alpha one'), findsNothing);
    expect(find.text('ANIME · 1'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nothing like it');
    await tester.pump(const Duration(milliseconds: 300));
    await until(shown('No titles match'));
    expect(shown('Search all sources'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets('a search the filters leave empty says which they are', (
    tester,
  ) async {
    useScreen(tester, const Size(393, 852));
    final db = (await tester.runAsync(() async {
      final db = await openTestDb();
      db.writeTxnSync(() {
        db.mangas.putSync(testManga(id: 1, name: 'Alpha'));
        db.settings.putSync(
          db.settings.getSync(227)!..libraryFilterMangasStartedType = 1,
        );
      });
      return db;
    }))!;
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const LibraryScreen(
            itemType: ItemType.manga,
            search: LibrarySearch('alpha'),
          ),
        ),
      ),
    );
    await pumpUntil(
      tester,
      () => find.text('No titles match').evaluate().isNotEmpty,
    );
    expect(find.widgetWithText(InputChip, 'Manga · Started'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets('a name under a cover leaves every cover 2 by 3', (tester) async {
    useScreen(tester, const Size(393, 852));
    final db = (await tester.runAsync(() async {
      final db = await openTestDb();
      db.writeTxnSync(() {
        db.mangas.putAllSync([
          testManga(id: 1, name: 'Short'),
          testManga(id: 2, name: 'A name long enough to need two lines'),
        ]);
        db.settings.putSync(
          db.settings.getSync(227)!..displayType = DisplayType.comfortableGrid,
        );
      });
      return db;
    }))!;
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const LibraryScreen(itemType: ItemType.manga, search: null),
        ),
      ),
    );
    await pumpUntil(tester, () => find.text('Short').evaluate().isNotEmpty);
    final covers = find.descendant(
      of: find.byType(CoverViewWidget),
      matching: find.byType(Ink),
    );
    for (final i in [0, 1]) {
      final size = tester.getSize(covers.at(i));
      expect(size.width / size.height, closeTo(2 / 3, 0.005));
    }
    await unmountAndClose(tester, db);
  });

  testWidgets('large letters on a cover do not break a word', (tester) async {
    useScreen(tester, const Size(375, 667));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final db = (await tester.runAsync(() async {
      final db = await openTestDb();
      db.writeTxnSync(
        () => db.mangas.putSync(testManga(id: 1, name: 'Dandadan')),
      );
      return db;
    }))!;
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const LibraryScreen(itemType: ItemType.manga, search: null),
        ),
      ),
    );
    await pumpUntil(tester, () => find.text('Dandadan').evaluate().isNotEmpty);
    final name = tester.renderObject<RenderParagraph>(find.text('Dandadan'));
    expect(
      name.getMinIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(name.size.width + 1),
    );
    await unmountAndClose(tester, db);
  });

  testWidgets('each category keeps its place, and a search gives it back', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 860));
    final db = (await tester.runAsync(() async {
      final db = await openTestDb();
      final first = Category(
        name: 'First',
        forItemType: ItemType.manga,
        pos: 0,
      );
      final second = Category(
        name: 'Second',
        forItemType: ItemType.manga,
        pos: 1,
      );
      db.writeTxnSync(() {
        db.categorys.putAllSync([first, second]);
        db.mangas.putAllSync([
          for (var i = 1; i <= 60; i++)
            testManga(
              id: i,
              name: 'Title $i',
              categories: [i <= 30 ? first.id! : second.id!],
            ),
        ]);
        db.settings.putSync(
          db.settings.getSync(227)!..libraryShowCategoryTabs = true,
        );
      });
      return db;
    }))!;
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const LibraryScreen(itemType: ItemType.manga, search: null),
        ),
      ),
    );
    Finder shown(String text) => find.text(text).hitTestable();
    Future<void> until(Finder finder) =>
        pumpUntil(tester, () => finder.evaluate().isNotEmpty);
    double place() => tester
        .state<ScrollableState>(
          find
              .descendant(
                of: find.byType(CustomScrollView).hitTestable(),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position
        .pixels;

    // Until the categories are read, one page shows every title.
    await until(shown('Second'));
    await until(shown('Title 1'));
    await tester.drag(shown('Title 1'), const Offset(0, -900));
    await tester.pumpAndSettle();
    final left = place();
    expect(left, greaterThan(500));

    await tester.tap(shown('Second'));
    await until(shown('Title 31'));
    await tester.pumpAndSettle();
    expect(place(), 0);
    await tester.tap(shown('First'));
    await tester.pumpAndSettle();
    expect(place(), left);

    await tester.tap(find.byTooltip('Search'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'title 4');
    await tester.pump(const Duration(milliseconds: 300));
    await until(shown('Title 4'));
    await tester.enterText(find.byType(TextField), '');
    await tester.pump(const Duration(milliseconds: 300));
    await until(shown('Second'));
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(place(), left);
    await unmountAndClose(tester, db);
  });
}
