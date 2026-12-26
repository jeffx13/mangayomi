import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/history_filters.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/activity/activity_part.dart';
import 'package:mangayomi/modules/activity/activity_screen.dart';
import 'package:mangayomi/modules/activity/activity_selection.dart';
import 'package:mangayomi/modules/history/history_feed.dart';
import 'package:mangayomi/modules/history/history_tab.dart';
import 'package:mangayomi/modules/main_view/current_kind.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_titles.dart';
import 'package:mangayomi/modules/updates/updates_tab.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/titles.dart';

/// The chapters [first] to [last] of [manga], those before [unread] read.
void _chapters(Isar db, Manga manga, int first, int last, {int unread = 0}) {
  for (var n = first; n <= last; n++) {
    final chapter = Chapter(
      id: manga.id! * 1000 + n,
      mangaId: manga.id,
      name: 'Chapter $n',
      isRead: n < unread,
    )..manga.value = manga;
    db.chapters.putSync(chapter);
  }
}

final _now = DateTime.now().millisecondsSinceEpoch;

void _read(Isar db, Manga manga, int chapter, int ago) {
  db.historys.putSync(
    History(
      mangaId: manga.id,
      itemType: manga.itemType,
      chapterId: manga.id! * 1000 + chapter,
      date: '${_now - ago}',
    )..chapter.value = db.chapters.getSync(manga.id! * 1000 + chapter),
  );
}

/// Lets motion end. Not pumpAndSettle: a page beside, still being read, needs
/// real time and would keep it waiting.
Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

class _Server extends SyncServer {
  var syncs = 0;

  @override
  void build({required int syncId}) {}

  @override
  Future<bool> startSync(
    AppLocalizations? l10n,
    bool silent, {
    bool upload = false,
    bool download = false,
    bool bypassRestoreGuard = false,
  }) async {
    syncs++;
    return true;
  }
}

void main() {
  late Isar db;
  setUp(() async => db = await openTestDb());

  test('history is read a page at a time', () async {
    db.writeTxnSync(() {
      for (var i = 1; i <= historyPageSize + 50; i++) {
        final manga = testManga(id: i, name: 'Series $i');
        db.mangas.putSync(manga);
        _chapters(db, manga, 1, 1);
        _read(db, manga, 1, i);
      }
    });
    final first = readHistory(ItemType.manga);
    expect(first.lines, hasLength(historyPageSize));
    expect(first.lines.first.manga.name, 'Series 1');
    expect(first.more, isTrue);
    final all = readHistory(ItemType.manga, count: 2 * historyPageSize);
    expect(all.lines, hasLength(historyPageSize + 50));
    expect(all.more, isFalse);
    expect(readHistory(ItemType.manga, search: 'es 150').lines, hasLength(1));
    // What the filters keep is found behind what they leave out.
    db.writeTxnSync(
      () => db.mangas.putSync(db.mangas.getSync(150)!..source = 'Last'),
    );
    final kept = readHistory(
      ItemType.manga,
      filters: const HistoryFilters(sources: {'Last'}),
    );
    expect(kept.lines.single.manga.name, 'Series 150');
    expect(kept.more, isFalse);
    await db.close(deleteFromDisk: true);
  });

  test('a tap on new chapters reads the next unread one', () async {
    final begun = testManga(id: 1, name: 'Begun');
    final fresh = testManga(id: 2, name: 'Fresh');
    db.writeTxnSync(() {
      db.mangas.putAllSync([begun, fresh]);
      _chapters(db, begun, 1, 6, unread: 2);
      _chapters(db, fresh, 1, 6);
      _read(db, begun, 1, 0);
    });
    Chapter tapped(Manga manga) =>
        chapterToRead(db.mangas.getSync(manga.id!)!, [
          for (final n in [6, 5]) db.chapters.getSync(manga.id! * 1000 + n)!,
        ], incognito: false);
    // Not the new ones: what comes after the last one read.
    expect(tapped(begun).name, 'Chapter 2');
    // Never begun: the oldest of the new ones, not the first of all.
    expect(tapped(fresh).name, 'Chapter 5');
    await db.close(deleteFromDisk: true);
  });

  test('the news decide which kind Updates opens on', () async {
    void found(int id, ItemType kind, int date) {
      final manga = testManga(id: id, name: 'Series $id', itemType: kind);
      db.mangas.putSync(manga);
      _chapters(db, manga, 1, 1);
      db.updates.putSync(
        Update(mangaId: id, chapterName: 'Chapter 1', date: '$date')
          ..chapter.value = db.chapters.getSync(id * 1000 + 1),
      );
    }

    db.writeTxnSync(() {
      found(1, ItemType.manga, 100);
      found(2, ItemType.anime, 300);
    });
    const kinds = ItemType.values;
    expect(kindWithNews(kinds, ItemType.manga, 200), ItemType.anime);
    // The kind shown has news of its own, or there are none: it stays.
    expect(kindWithNews(kinds, ItemType.manga, 50), ItemType.manga);
    expect(kindWithNews(kinds, ItemType.novel, 400), ItemType.novel);
    await db.close(deleteFromDisk: true);
  });

  testWidgets('news turn Activity alone, a pick is shared', (tester) async {
    db.writeTxnSync(() {
      final anime = testManga(id: 1, name: 'Show', itemType: ItemType.anime);
      db.mangas.putSync(anime);
      _chapters(db, anime, 1, 1);
      db.updates.putSync(
        Update(mangaId: 1, chapterName: 'Chapter 1', date: '$_now')
          ..chapter.value = db.chapters.getSync(1001),
      );
    });
    useScreen(tester, const Size(400, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const ActivityScreen(part: ActivityPart.updates, pushed: true),
        ),
      ),
    );
    ItemType shown() =>
        tester.widget<KindTitles>(find.byType(KindTitles)).selected;
    await pumpUntil(tester, () => shown() == ItemType.anime, what: 'the news');
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ActivityScreen)),
    );
    // What Library and Browse open on, and the Library tab leads to.
    expect(container.read(currentKindProvider), ItemType.manga);

    // Beside a back arrow and three buttons the line scrolls.
    await tester.ensureVisible(find.text('Novel'));
    await tester.pump();
    await tester.tap(find.text('Novel'));
    await tester.pump();
    expect(container.read(currentKindProvider), ItemType.novel);
    expect(shown(), ItemType.novel);
    await unmountAndClose(tester, db);
  });

  testWidgets('history reads on as its end comes into sight', (tester) async {
    db.writeTxnSync(() {
      for (var i = 1; i <= historyPageSize + 20; i++) {
        final manga = testManga(id: i, name: 'Series $i');
        db.mangas.putSync(manga);
        _chapters(db, manga, 1, 1);
        _read(db, manga, 1, i);
      }
    });
    useScreen(tester, const Size(400, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const Scaffold(
            body: HistoryTab(itemType: ItemType.manga, query: ''),
          ),
        ),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('Series ${historyPageSize + 20}'),
      600,
      maxScrolls: 40,
    );
    await unmountAndClose(tester, db);
  });

  testWidgets('a swipe shows Delete, a tap on it removes the line', (
    tester,
  ) async {
    db.writeTxnSync(() {
      final manga = testManga(id: 1, name: 'Series');
      db.mangas.putSync(manga);
      _chapters(db, manga, 1, 2, unread: 2);
      _read(db, manga, 1, 0);
    });
    useScreen(tester, const Size(400, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: testRouterApp(
          GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const ActivityScreen(
                  part: ActivityPart.history,
                  pushed: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final line = find.text('Chapter 1, next: Chapter 2');
    await pumpUntil(tester, () => line.evaluate().isNotEmpty, what: 'the line');

    final remove = find.byTooltip('Remove').hitTestable();
    await tester.drag(find.text('Series'), const Offset(-380, 0));
    await _rest(tester);
    expect(line, findsOneWidget);
    expect(remove, findsOneWidget);
    // A touch elsewhere puts the line back and does nothing else.
    await tester.tapAt(const Offset(200, 600));
    await _rest(tester);
    expect(remove, findsNothing);

    await tester.drag(find.text('Series'), const Offset(-120, 0));
    await _rest(tester);
    await tester.tap(remove);
    final undo = find.text('Undo');
    await pumpUntil(tester, () => undo.evaluate().isNotEmpty, what: 'Undo');
    expect(line, findsNothing);
    // The message slides in first.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(undo);
    await pumpUntil(tester, () => line.evaluate().isNotEmpty, what: 'Undo');
    expect(db.historys.countSync(), 1);

    ProviderScope.containerOf(tester.element(find.byType(ActivityScreen)))
        .read(hideItemsStateProvider.notifier)
        .set(['/MangaLibrary']);
    List<ItemType> titles() =>
        tester.widget<KindTitles>(find.byType(KindTitles)).kinds;
    await pumpUntil(tester, () => titles().length == 2, what: 'two kinds');
    expect(line, findsNothing);

    // A link opened the hidden library.
    ProviderScope.containerOf(tester.element(find.byType(ActivityScreen)))
        .read(currentKindProvider.notifier)
        .set(ItemType.manga);
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Upcoming'));
    await pumpUntil(
      tester,
      () => find.text('Nothing expected yet').evaluate().isNotEmpty,
      what: 'Upcoming',
    );
    await tester.pump(const Duration(seconds: 1));
    await unmountAndClose(tester, db);
  });

  testWidgets('marking a held finished line marks the chapter it names', (
    tester,
  ) async {
    db.writeTxnSync(() {
      final manga = testManga(id: 1, name: 'Series');
      db.mangas.putSync(manga);
      _chapters(db, manga, 1, 2, unread: 2);
      _read(db, manga, 1, 0);
    });
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          navigatorKey: navigatorKey,
          const Scaffold(
            body: HistoryTab(itemType: ItemType.manga, query: ''),
          ),
        ),
      ),
    );
    final line = find.text('Series');
    await pumpUntil(tester, () => line.evaluate().isNotEmpty);
    await tester.longPress(line);
    await tester.pumpAndSettle();
    final tab = tester.state(find.byType(HistoryTab)) as ActivitySelection;
    tab
        .selectionActions(tester.element(find.byType(HistoryTab)))
        .firstWhere((action) => action.id == 'read')
        .onPressed!();
    await pumpUntil(
      tester,
      () => !(db.chapters.getSync(1001)!.isRead ?? false),
      what: 'chapter 1 unread',
    );
    expect(db.chapters.getSync(1002)!.isRead, isFalse);
    await tester.pump(const Duration(seconds: 10));
    await unmountAndClose(tester, db);
  });

  testWidgets('Undo brings back every line removed one after the other', (
    tester,
  ) async {
    db.writeTxnSync(() {
      for (var i = 1; i <= 3; i++) {
        final manga = testManga(id: i, name: 'Series $i');
        db.mangas.putSync(manga);
        _chapters(db, manga, 1, 1);
        _read(db, manga, 1, i);
      }
    });
    useScreen(tester, const Size(400, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          navigatorKey: navigatorKey,
          const Scaffold(
            body: HistoryTab(itemType: ItemType.manga, query: ''),
          ),
        ),
      ),
    );
    Finder line(int i) => find.text('Series $i');
    Future<void> remove(int i) async {
      await tester.drag(line(i), const Offset(-120, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove').hitTestable());
      await tester.pumpAndSettle();
      expect(line(i), findsNothing);
    }

    await pumpUntil(tester, () => line(1).evaluate().isNotEmpty);
    await remove(1);
    await remove(2);
    expect(find.text('2 removed from history'), findsOneWidget);
    await tester.tap(find.text('Undo').hitTestable());
    await pumpUntil(tester, () => line(1).evaluate().isNotEmpty);
    expect(line(2), findsOneWidget);
    expect(db.historys.countSync(), 3);

    // The list gone, what it took off goes for good.
    await remove(3);
    await tester.pumpWidget(const SizedBox());
    await pumpUntil(tester, () => db.historys.countSync() == 2);
    await unmountAndClose(tester, db);
  });

  testWidgets('a list out of sight keeps its place', (tester) async {
    db.writeTxnSync(() {
      for (var i = 1; i <= 40; i++) {
        final manga = testManga(id: i, name: 'Series $i');
        db.mangas.putSync(manga);
        _chapters(db, manga, 1, 1);
        _read(db, manga, 1, i);
      }
    });
    useScreen(tester, const Size(400, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: testRouterApp(
          GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const ActivityScreen(
                  part: ActivityPart.history,
                  pushed: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    final first = find.text('Series 1');
    await pumpUntil(tester, () => first.evaluate().isNotEmpty, what: 'lines');
    await tester.drag(first, const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(first, findsNothing);

    await tester.tap(find.text('Upcoming'));
    await tester.pump(const Duration(seconds: 1));
    // A tap on the iPhone's clock.
    final page = tester.element(find.byType(ActivityScreen));
    final clock = PrimaryScrollController.of(page);
    if (clock.hasClients) clock.jumpTo(0);
    await tester.tap(find.text('History'));
    await tester.pump(const Duration(seconds: 1));
    expect(first, findsNothing);
    await unmountAndClose(tester, db);
  });

  testWidgets('a list out of sight works nothing out', (tester) async {
    db.writeTxnSync(() {
      final manga = testManga(id: 1, name: 'Series');
      db.mangas.putSync(manga);
      _chapters(db, manga, 1, 4, unread: 2);
      _read(db, manga, 1, 0);
      db.updates.putSync(
        Update(mangaId: 1, chapterName: 'Chapter 4', date: '$_now')
          ..chapter.value = db.chapters.getSync(1004),
      );
    });
    final seen = ValueNotifier(true);
    useScreen(tester, const Size(400, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: ValueListenableBuilder(
              valueListenable: seen,
              builder: (context, enabled, child) =>
                  TickerMode(enabled: enabled, child: child!),
              child: UpdateTab(
                itemType: ItemType.manga,
                query: '',
                onRefresh: () {},
              ),
            ),
          ),
        ),
      ),
    );
    Finder next(int n) => find.text('Chapter 4 · next: Chapter $n');
    await pumpUntil(tester, () => next(2).evaluate().isNotEmpty, what: 'row');

    seen.value = false;
    await tester.pump();
    await tester.runAsync(() async {
      db.writeTxnSync(
        () => db.chapters.putSync(db.chapters.getSync(1002)!..isRead = true),
      );
      // Nothing is to happen, so only time tells that the list was told.
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump();
    await tester.pump();
    expect(next(2), findsOneWidget);
    seen.value = true;
    await pumpUntil(tester, () => next(3).evaluate().isNotEmpty, what: 'next');
    await unmountAndClose(tester, db);
  });

  testWidgets('a selection ends as a link leads away', (tester) async {
    db.writeTxnSync(() {
      final manga = testManga(id: 1, name: 'Series');
      db.mangas.putSync(manga);
      _chapters(db, manga, 1, 1);
      _read(db, manga, 1, 0);
    });
    useScreen(tester, const Size(400, 860));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          routerCurrentLocationStateProvider.overrideWith(_Location.new),
        ],
        child: testApp(const ActivityScreen(part: ActivityPart.history)),
      ),
    );
    await pumpUntil(
      tester,
      () => find.text('Series').evaluate().isNotEmpty,
      what: 'the line',
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(ActivityScreen)),
    );
    // The navigation watches it, and hides its tabs.
    container.listen(isLongPressedStateProvider, (_, _) {});
    await tester.longPress(find.text('Series'));
    await tester.pump();
    expect(container.read(isLongPressedStateProvider), isTrue);

    (container.read(routerCurrentLocationStateProvider.notifier) as _Location)
        .go('/MangaLibrary');
    await tester.pump();
    expect(container.read(isLongPressedStateProvider), isFalse);
    await unmountAndClose(tester, db);
  });

  testWidgets('history pulled down syncs', (tester) async {
    db.writeTxnSync(() {
      final manga = testManga(id: 1, name: 'Series');
      db.mangas.putSync(manga);
      _chapters(db, manga, 1, 1);
      _read(db, manga, 1, 0);
      db.syncPreferences.putSync(
        SyncPreference(
          syncId: 1,
          syncOn: true,
          server: SyncPreference.thisDeviceHost,
        ),
      );
    });
    final server = _Server();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [syncServerProvider(syncId: 1).overrideWith(() => server)],
        child: testApp(
          const Scaffold(
            body: HistoryTab(itemType: ItemType.manga, query: ''),
          ),
        ),
      ),
    );
    await tester.fling(find.text('Series'), const Offset(0, 300), 1000);
    await pumpUntil(tester, () => server.syncs > 0, what: 'a sync');
    await _rest(tester);
    expect(server.syncs, 1);
    await unmountAndClose(tester, db);
  });
}

class _Location extends RouterCurrentLocationState {
  @override
  String? build() => '/history';

  void go(String location) => state = location;
}
