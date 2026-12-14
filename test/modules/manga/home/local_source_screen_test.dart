import 'dart:async';
import 'dart:convert';

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart' show DisplayType;
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/manga/home/local_source_screen.dart';
import 'package:mangayomi/modules/manga/home/providers/state_provider.dart';
import 'package:mangayomi/modules/manga/home/widget/local_title_card.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/local_titles.dart';
import 'package:mangayomi/modules/widgets/in_library_badge.dart';
import 'package:shiori/shiori.dart';

final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

class _Display extends MangaHomeDisplayTypeState {
  @override
  DisplayType build() => DisplayType.comfortableGrid;
}

class _GridSize extends LibraryGridSizeState {
  @override
  int? build({required ItemType itemType}) => 3;
}

Manga _book(int id, String name, String folder, {bool inLibrary = false}) =>
    Manga(
      id: id,
      source: 'local',
      itemType: ItemType.novel,
      favorite: inLibrary,
      isLocalArchive: true,
      author: '',
      artist: '',
      genre: [],
      imageUrl: '',
      lang: '',
      link: '$folder/$name',
      name: name,
      status: Status.unknown,
      description: '',
      lastUpdate: id,
      sourceId: null,
    )..customCoverImage = _pixel;

void main() {
  final source = Source(name: 'local', lang: '', itemType: ItemType.novel);

  Future<StreamController<List<Manga>>> pump(
    WidgetTester tester,
    List<Manga> first, {
    List<String> folders = const ['local', 'Books'],
  }) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final titles = StreamController<List<Manga>>();
    addTearDown(titles.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mangaHomeDisplayTypeStateProvider.overrideWith(_Display.new),
          libraryGridSizeStateProvider.overrideWith2((_) => _GridSize()),
          localScanProvider.overrideWithValue(
            ({asked = false}) async => const [],
          ),
          localFolderNamesProvider.overrideWithValue(folders),
          localTitlesProvider(ItemType.novel)
              .overrideWith((ref) => titles.stream),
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
          home: LocalSourceScreen(source: source),
        ),
      ),
    );
    titles.add(first);
    await tester.pump();
    await tester.pump();
    return titles;
  }

  testWidgets('lists the titles A-Z with their marks and folders', (
    tester,
  ) async {
    await pump(tester, [
      _book(1, 'Zen', 'local'),
      _book(2, 'Alpha', 'Books', inLibrary: true),
      _book(3, 'Away', 'Elsewhere'),
    ]);
    final names = tester
        .widgetList<LocalTitleCard>(find.byType(LocalTitleCard))
        .map((c) => c.manga.name)
        .toList();
    expect(names, ['Alpha', 'Zen']);
    expect(find.byType(InLibraryBadge), findsOneWidget);
    expect(find.byTooltip('Add to library'), findsNothing);
    expect(find.text('Books'), findsOneWidget);
    expect(find.text('On this device'), findsOneWidget);
  });

  testWidgets('a chip that goes takes its filter with it', (tester) async {
    List<String?> names() => [
      for (final c in tester.widgetList<LocalTitleCard>(
        find.byType(LocalTitleCard),
      ))
        c.manga.name,
    ];
    // ignore: close_sinks
    final titles = await pump(tester, [
      _book(1, 'Zen', 'local'),
      _book(2, 'Alpha', 'Books'),
    ]);
    await tester.ensureVisible(find.text('Books'));
    await tester.pump();
    await tester.tap(find.text('Books'));
    await tester.pump();
    expect(names(), ['Alpha']);

    titles.add([_book(1, 'Zen', 'local')]);
    await tester.pump();
    await tester.pump();

    expect(names(), ['Zen'], reason: 'the last Books title left');
  });

  testWidgets('a scan that adds titles keeps the page where it was', (
    tester,
  ) async {
    final many = [
      for (var i = 1; i <= 60; i++) _book(i, 'T${i + 100}', 'local'),
    ];
    // ignore: close_sinks
    final titles = await pump(tester, many);
    final scroll = find.descendant(
      of: find.byType(GridView),
      matching: find.byType(Scrollable),
    );
    await tester.drag(scroll, const Offset(0, -900));
    await tester.pump();
    final offset = tester.state<ScrollableState>(scroll).position.pixels;
    expect(offset, greaterThan(0));

    titles.add([...many, _book(61, 'T999', 'local')]);
    await tester.pump();
    await tester.pump();

    expect(tester.state<ScrollableState>(scroll).position.pixels, offset);
  });

  testWidgets('with no folder added the page says how to add one', (
    tester,
  ) async {
    await pump(tester, const [], folders: const ['local']);
    expect(find.text('No folders yet'), findsOneWidget);
    expect(find.text('Add local folder'), findsOneWidget);
  });

  testWidgets('a search with no match says no result and offers nothing', (
    tester,
  ) async {
    await pump(tester, [_book(1, 'Zen', 'local')]);
    await tester.tap(find.byTooltip('Search'));
    await tester.pump();
    await tester.enterText(find.byType(TextFormField), 'qq');
    await tester.pump();
    expect(find.text('No result'), findsOneWidget);
    expect(find.byType(ShioriButton), findsNothing);
  });
}
