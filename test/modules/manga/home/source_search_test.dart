import 'dart:io';

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/interface.dart';
import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/eval/model/filter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/eval/model/m_pages.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/browse/global_search/global_search_screen.dart';
import 'package:mangayomi/modules/manga/home/manga_home_screen.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/get_latest_updates.dart';
import 'package:mangayomi/services/get_popular.dart';
import 'package:mangayomi/services/search.dart';
import 'package:mangayomi/services/supports_latest.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A source with nothing to add: what it lists comes from the overrides.
class _Service implements ExtensionService {
  @override
  FilterList getFilterList() => FilterList([]);

  @override
  void dispose() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory dir;
  late Isar db;
  final source = Source(
    id: 1,
    name: 'Demo',
    lang: 'en',
    isAdded: true,
    itemType: ItemType.manga,
  );

  setUpAll(() async {
    createExtensionService = (_, _) => _Service();
    await Isar.initializeIsarCore(download: true);
    dir = await Directory.systemTemp.createTemp('source-search-');
    db = app.isar = await StorageProvider().initDB(dir.path);
    await db.writeTxn(() => db.sources.put(source));
  });

  tearDownAll(() async {
    createExtensionService = getExtensionService;
    await db.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  MPages page(List<String> names, {bool more = false}) => MPages(
    list: [for (final name in names) MManga(name: name, link: '/$name')],
    hasNextPage: more,
  );

  /// What the source was asked, in order.
  final asked = <String>[];

  Future<void> show(
    WidgetTester tester,
    Widget screen, {
    bool latest = true,
    Map<int, MPages> popular = const {},
  }) async {
    asked.clear();
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          headersProvider.overrideWith((ref, _) => const {}),
          supportsLatestProvider.overrideWith((ref, _) => latest),
          getPopularProvider.overrideWith((ref, args) async {
            asked.add('popular ${args.page}');
            return popular[args.page] ?? page(['Popular title']);
          }),
          getLatestUpdatesProvider.overrideWith((ref, args) async {
            asked.add('latest ${args.page}');
            return page(['Latest title']);
          }),
          searchProvider.overrideWith((ref, args) async {
            asked.add('search ${args.query}');
            if (args.query == 'down') throw Exception('HTTP 503');
            return page(['Found ${args.query}']);
          }),
        ],
        child: MaterialApp(
          theme: buildShioriTheme(
            brightness: Brightness.dark,
            colors: FlexColor.schemesList[2].dark,
            tintSurfaces: false,
            blendLevel: 10,
            density: ShioriDensity.phone,
          ),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: screen,
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> submit(WidgetTester tester, String query) async {
    await tester.enterText(find.byType(TextField), query);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
  }

  testWidgets('a source without a Latest list opens on Popular', (
    tester,
  ) async {
    await show(
      tester,
      MangaHomeScreen(source: source, isLatest: true),
      latest: false,
    );
    expect(find.text('Popular title'), findsOneWidget);
    expect(asked, ['popular 1']);
  });

  testWidgets('a search opened and closed unused leaves the list alone', (
    tester,
  ) async {
    await show(tester, MangaHomeScreen(source: source, isLatest: true));
    final material = MaterialLocalizations.of(
      tester.element(find.byType(MangaHomeScreen)),
    );
    await tester.tap(find.byTooltip(material.searchFieldLabel));
    await settle(tester);
    expect(find.text('Latest title'), findsOneWidget);
    await submit(tester, '  ');
    await tester.tap(find.byTooltip(material.backButtonTooltip));
    await settle(tester);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Latest title'), findsOneWidget);
    expect(asked, ['latest 1']);

    // One that was run goes back to Popular.
    await tester.tap(find.byTooltip(material.searchFieldLabel));
    await settle(tester);
    await submit(tester, ' slime ');
    expect(find.text('Found slime'), findsOneWidget);
    await tester.tap(find.byTooltip(material.backButtonTooltip));
    await settle(tester);
    expect(find.text('Popular title'), findsOneWidget);
  });

  testWidgets('a page that repeats the last one adds only what is new', (
    tester,
  ) async {
    await show(
      tester,
      MangaHomeScreen(source: source),
      popular: {
        1: page(['A', 'B'], more: true),
        2: page(['B', 'C'], more: true),
        3: page(['C'], more: true),
      },
    );
    final l10n = AppLocalizations.of(
      tester.element(find.byType(MangaHomeScreen)),
    )!;
    for (final (shown, more) in [
      (['A', 'B', 'C'], true),
      (['A', 'B', 'C'], false),
    ]) {
      await tester.ensureVisible(find.text(l10n.load_more));
      await tester.tap(find.text(l10n.load_more));
      await settle(tester);
      for (final name in shown) {
        expect(find.text(name, skipOffstage: false), findsOneWidget);
      }
      expect(
        find.text(l10n.load_more, skipOffstage: false),
        more ? findsOneWidget : findsNothing,
      );
    }
    expect(asked, ['popular 1', 'popular 2', 'popular 3']);
  });

  testWidgets('a global search asks again for the same words', (tester) async {
    await show(tester, const GlobalSearchScreen(itemType: ItemType.manga));
    expect(asked, ['popular 1']);
    await submit(tester, ' down ');
    await submit(tester, 'down');
    expect(asked, ['popular 1', 'search down', 'search down']);
    await submit(tester, 'slime');
    expect(find.text('Found slime'), findsOneWidget);
    await submit(tester, 'slime');
    expect(asked.where((a) => a == 'search slime'), hasLength(2));
  });
}
