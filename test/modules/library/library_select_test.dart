// Holding a series selects it where it is: the library neither moves nor goes
// back to the top, then or when the selection ends.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/library_screen.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/models/download.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUp(() async {
    db = await openTestDb();
    await db.writeTxn(
      () => db.mangas.putAll([
        for (var i = 10; i < 50; i++)
          Manga(
            source: 'Demo',
            author: '',
            artist: '',
            genre: const [],
            imageUrl: null,
            lang: 'en',
            link: '/$i',
            name: 'Series $i',
            status: Status.ongoing,
            description: '',
            sourceId: null,
            favorite: true,
          ),
      ]),
    );
  });

  testWidgets('a tab keeps its category when the categories are reordered', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 860));
    final first = Category(name: 'First', forItemType: ItemType.manga, pos: 0);
    final second = Category(
      name: 'Second',
      forItemType: ItemType.manga,
      pos: 1,
    );
    db.writeTxnSync(() {
      db.categorys.putAllSync([first, second]);
      db.mangas.putAllSync([
        for (final (i, category) in [first, second].indexed)
          db.mangas.where().offset(i).findFirstSync()!
            ..categories = [category.id!],
      ]);
      db.settings.putSync(
        db.settings.getSync(227)!..libraryShowCategoryTabs = true,
      );
    });
    await tester.pumpWidget(
      ProviderScope(
        child: testRouterApp(
          GoRouter(
            initialLocation: '/MangaLibrary',
            routes: [
              GoRoute(
                path: '/MangaLibrary',
                builder: (_, _) =>
                    const LibraryScreen(itemType: ItemType.manga, search: null),
              ),
            ],
          ),
        ),
      ),
    );
    Finder title(String name) => find.text(name).hitTestable();
    await pumpUntil(tester, () => find.text('Second').evaluate().isNotEmpty);
    await tester.tap(find.text('Second'));
    await pumpUntil(tester, () => title('Series 11').evaluate().isNotEmpty);

    db.writeTxnSync(
      () => db.categorys.putAllSync([first..pos = 1, second..pos = 0]),
    );
    await pumpUntil(
      tester,
      () =>
          tester.getCenter(find.text('Second')).dx <
          tester.getCenter(find.text('First')).dx,
    );
    await tester.pumpAndSettle();
    expect(title('Series 11'), findsOneWidget);
    expect(title('Series 10'), findsNothing);
    await unmountAndClose(tester, db);
  });

  testWidgets('Download > Unread says where nothing is left', (tester) async {
    useScreen(tester, const Size(400, 860));
    final series = db.mangas.where().findFirstSync()!;
    db.writeTxnSync(
      () => db.chapters.putSync(
        Chapter(mangaId: series.id, name: 'Chapter 1', isRead: true)
          ..manga.value = series,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: testRouterApp(
          GoRouter(
            initialLocation: '/MangaLibrary',
            routes: [
              GoRoute(
                path: '/MangaLibrary',
                builder: (_, _) =>
                    const LibraryScreen(itemType: ItemType.manga, search: null),
              ),
            ],
          ),
        ),
      ),
    );
    Future<void> shows(String text) => pumpUntil(
      tester,
      () => find.text(text).evaluate().isNotEmpty,
      what: text,
    );
    await shows('Series 10');
    await tester.longPress(find.text('Series 10'));
    await shows('1 selected');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Download'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unread'));
    await shows('Nothing unread to download');
    // The message's own time, or its timer outlives the test.
    await tester.pump(const Duration(seconds: 5));
    await unmountAndClose(tester, db);
  });

  testWidgets('Download says what it queued, and Undo takes it back', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 860));
    // Nothing starts, so nothing asks a source.
    downloadsPaused.value = true;
    addTearDown(() => downloadsPaused.value = false);
    final series = db.mangas.where().findFirstSync()!;
    db.writeTxnSync(() {
      for (final name in ['Chapter 1', 'Chapter 2']) {
        db.chapters.putSync(
          Chapter(mangaId: series.id, name: name, url: name)
            ..manga.value = series,
        );
      }
    });
    await tester.pumpWidget(
      ProviderScope(
        child: testRouterApp(
          GoRouter(
            initialLocation: '/MangaLibrary',
            routes: [
              GoRoute(
                path: '/MangaLibrary',
                builder: (_, _) =>
                    const LibraryScreen(itemType: ItemType.manga, search: null),
              ),
            ],
          ),
        ),
      ),
    );
    Future<void> shows(String text) => pumpUntil(
      tester,
      () => find.textContaining(text).evaluate().isNotEmpty,
      what: text,
    );
    await shows('Series 10');
    await tester.longPress(find.text('Series 10'));
    await shows('1 selected');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Download'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All chapters'));
    await shows('2 chapters of 1 title queued');
    expect(db.downloads.countSync(), 2);
    // A queue that waits spins its mark, so the page never settles.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Undo'));
    await pumpUntil(tester, () => db.downloads.countSync() == 0);
    await tester.pump(const Duration(seconds: 11));
    await unmountAndClose(tester, db);
  });

  testWidgets('the library stays where it is', (tester) async {
    useScreen(tester, const Size(400, 860));
    tester.view.padding = const FakeViewPadding(top: 47);
    await tester.pumpWidget(
      ProviderScope(
        child: testRouterApp(
          GoRouter(
            initialLocation: '/MangaLibrary',
            routes: [
              GoRoute(
                path: '/MangaLibrary',
                builder: (_, _) =>
                    const LibraryScreen(itemType: ItemType.manga, search: null),
              ),
            ],
          ),
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> selectsInPlace(String name) async {
      final series = find.text(name);
      final at = tester.getCenter(series);
      await tester.longPress(series);
      await settle();
      expect(find.text('1 selected'), findsOneWidget);
      expect(tester.getCenter(series), at, reason: 'while $name is held');
      await tester.tap(find.byTooltip('Close'));
      await settle();
      expect(find.text('1 selected'), findsNothing);
      expect(tester.getCenter(series), at, reason: 'after $name is let go');
    }

    await pumpUntil(tester, () => find.text('Series 10').evaluate().isNotEmpty);
    await selectsInPlace('Series 10');
    await tester.drag(find.text('Series 10'), const Offset(0, -700));
    await settle();
    expect(find.text('Series 10').hitTestable(), findsNothing);
    await selectsInPlace('Series 22');
    // The tap on the iPhone's clock.
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.statusBar.name,
      SystemChannels.statusBar.codec.encodeMethodCall(
        const MethodCall('handleScrollToTop'),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
    expect(find.text('Series 10').hitTestable(), findsOneWidget);
    await unmountAndClose(tester, db);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
