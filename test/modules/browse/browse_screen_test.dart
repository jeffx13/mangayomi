import 'package:mangayomi/modules/tracker_library/discover_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/browse_screen.dart';
import 'package:mangayomi/modules/browse/extension/extension_screen.dart';
import 'package:mangayomi/modules/browse/extension/widgets/extension_list_tile_widget.dart';
import 'package:mangayomi/modules/browse/providers/browse_initial_tab_provider.dart';
import 'package:mangayomi/modules/main_view/current_kind.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUp(() async {
    db = await openTestDb();
    await db.writeTxn(
      () => db.sources.putAll([
        for (final (id, name, kind) in const [
          (1, 'Demo manga', ItemType.manga),
          (2, 'Demo anime', ItemType.anime),
        ])
          Source(
            id: id,
            name: name,
            lang: 'en',
            isAdded: true,
            isActive: true,
            itemType: kind,
            // Only the manga one has an update, and so a count.
            version: '0.0.1',
            versionLast: kind == ItemType.manga ? '0.0.2' : '0.0.1',
          ),
      ]),
    );
  });

  late ProviderContainer container;
  late AppLocalizations l10n;

  Finder shown(String text) => find.text(text).hitTestable();

  /// Lets transitions end. Not pumpAndSettle: a spinner over a list still
  /// being read needs real time and would keep it waiting.
  Future<void> rest(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    await pumpUntil(tester, () => finder.evaluate().isNotEmpty);
    await rest(tester);
  }

  /// A row of the Extensions part, once it is read.
  final listed = find.byType(ExtensionListTileWidget).hitTestable();

  /// Taps [word] and waits for [then].
  Future<void> tap(WidgetTester tester, String word, Finder then) async {
    await tester.tap(shown(word));
    await tester.pump();
    await waitFor(tester, then);
  }

  Future<void> open(WidgetTester tester, {BrowseTab? asked}) async {
    useScreen(tester, const Size(400, 860));
    container = ProviderContainer();
    if (asked != null) {
      container.read(browseInitialTabProvider.notifier).request(asked);
    }
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const BrowseScreen()),
        GoRoute(
          path: '/globalSearch',
          builder: (_, state) => Scaffold(
            body: Text(
              'search all ${(state.extra! as (String?, ItemType)).$2}',
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: testRouterApp(router),
      ),
    );
    // Until the list is read its spinner never settles.
    await waitFor(tester, find.textContaining('Demo').hitTestable());
    l10n = AppLocalizations.of(tester.element(find.byType(BrowseScreen)))!;
  }

  /// A test of the page, whose reads end before its database does.
  void onPage(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        try {
          await body(tester);
        } finally {
          await tester.pumpWidget(const SizedBox());
          container.dispose();
          await unmountAndClose(tester, db);
        }
      });

  onPage('a finger turns through the parts and on to the next kind, two turn '
      'the kind, under a head that stays', (tester) async {
    await open(tester);
    await waitFor(tester, shown('Demo manga'));
    // The count of updates lies outside its word's box, where nothing hits it.
    await waitFor(tester, find.text('1'));
    final last = tester.getTopLeft(shown(l10n.discover));
    final field = tester.getTopLeft(shown(l10n.creator_search_all));
    final manga = tester.getTopLeft(shown('Manga'));

    final fingers = [
      await tester.startGesture(const Offset(300, 600), pointer: 11),
      await tester.startGesture(const Offset(340, 640), pointer: 12),
    ];
    for (var i = 0; i < 30; i++) {
      for (final finger in fingers) {
        await finger.moveBy(const Offset(-9, 0));
      }
      await tester.pump(const Duration(milliseconds: 8));
      expect(tester.getTopLeft(find.text('Manga')), manga);
      expect(tester.getTopLeft(find.text(l10n.creator_search_all)), field);
    }
    for (final finger in fingers) {
      await finger.up();
    }
    await tester.pump();
    await waitFor(tester, shown('Demo anime'));
    expect(container.read(currentKindProvider), ItemType.anime);
    // The word after the count stands where it did without one.
    expect(tester.getTopLeft(shown(l10n.discover)), last);
    // The Library tab opens the kind one turned to here.
    expect(
      resolveNavDestination(
        NavGroup.library,
        visible: const ['/MangaLibrary', '/AnimeLibrary'],
        lastVisited: container.read(lastNavMemberProvider)[NavGroup.library],
      ),
      '/AnimeLibrary',
    );

    // Back past the first part comes the last one of the kind before.
    await tester.flingFrom(const Offset(50, 600), const Offset(250, 0), 900);
    await waitFor(tester, find.byType(DiscoverView).hitTestable());
    expect(container.read(currentKindProvider), ItemType.manga);
    await tester.flingFrom(const Offset(50, 600), const Offset(250, 0), 900);
    await waitFor(tester, listed);
    expect(container.read(currentKindProvider), ItemType.manga);
  });

  onPage('the parts change by a tap and stay from kind to kind', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, l10n.extensions, listed);
    expect(find.byType(ExtensionScreen).hitTestable(), findsOneWidget);
    // For a mouse or a remote, which cannot pull the list down.
    expect(find.byTooltip('Refresh'), findsOneWidget);

    await tap(tester, 'Anime', shown('Demo anime'));
    expect(container.read(currentKindProvider), ItemType.anime);
    expect(find.byType(ExtensionScreen).hitTestable(), findsOneWidget);

    final material = MaterialLocalizations.of(
      tester.element(find.byType(BrowseScreen)),
    );
    await tester.tap(find.byTooltip(material.moreButtonTooltip).hitTestable());
    await rest(tester);
    for (final row in [
      l10n.filter_languages,
      l10n.manage_repositories,
      l10n.source_check_title,
      l10n.sourceless_title,
    ]) {
      expect(find.text(row), findsOneWidget, reason: row);
    }
  });

  onPage('a part that asks the web is built once it is wanted', (tester) async {
    await open(tester);
    await tap(tester, 'Anime', shown('Demo anime'));
    await tap(tester, l10n.extensions, listed);
    expect(find.byType(ExtensionScreen, skipOffstage: false), findsOneWidget);

    await tap(tester, 'Manga', shown('Demo manga'));
    expect(find.byType(ExtensionScreen).hitTestable(), findsOneWidget);
  });

  onPage('the search of the extensions is the only field', (tester) async {
    await open(tester);
    await tap(tester, l10n.extensions, listed);
    final material = MaterialLocalizations.of(
      tester.element(find.byType(BrowseScreen)),
    );
    await tester.tap(find.byTooltip(material.searchFieldLabel).hitTestable());
    await rest(tester);
    expect(find.byType(TextField).hitTestable(), findsOneWidget);
    expect(shown(l10n.creator_search_all), findsNothing);

    await tap(tester, l10n.sources, shown(l10n.creator_search_all));
    expect(find.byType(TextField).hitTestable(), findsNothing);
  });

  onPage('the field searches all sources of the kind shown', (tester) async {
    await open(tester);
    await tap(tester, 'Anime', shown('Demo anime'));
    await tester.tap(shown(l10n.creator_search_all));
    await rest(tester);
    expect(find.text('search all ${ItemType.anime}'), findsOneWidget);
  });

  onPage('a tab asked for opens, on the way in and while there', (
    tester,
  ) async {
    await open(
      tester,
      asked: const BrowseTab(ItemType.anime, BrowseTabKind.extensions),
    );
    expect(container.read(currentKindProvider), ItemType.anime);
    expect(find.byType(ExtensionScreen).hitTestable(), findsOneWidget);
    expect(container.read(browseInitialTabProvider), isNull);

    container
        .read(browseInitialTabProvider.notifier)
        .request(const BrowseTab(ItemType.manga, BrowseTabKind.sources));
    await waitFor(tester, shown('Demo manga'));
    expect(container.read(browseInitialTabProvider), isNull);
  });

  onPage('a kind hidden in the settings leaves the titles at once', (
    tester,
  ) async {
    await open(tester);
    container.read(hideItemsStateProvider.notifier).set(['/MangaLibrary']);
    await waitFor(tester, shown('Demo anime'));
    expect(shown('Manga'), findsNothing);
    expect(shown('Novel'), findsOneWidget);

    container.read(hideItemsStateProvider.notifier).set([]);
    await rest(tester);
    expect(shown('Manga'), findsOneWidget);
  });

  onPage('Discover has lists for novels too', (tester) async {
    await open(tester);
    await tap(tester, 'Novel', shown(l10n.no_sources_installed));
    await tap(
      tester,
      l10n.discover,
      find.bySemanticsLabel(l10n.shelf_trending_novels),
    );
  });
}
