import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/detail/widgets/local_missing_banner.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';
import 'package:shiori/shiori.dart';

class _Report extends LocalScanReportState {
  _Report(this.initial);
  final LocalScanReport initial;

  @override
  LocalScanReport build() => initial;
}

Manga _book({required bool inLibrary}) => Manga(
  id: 7,
  source: 'local',
  itemType: ItemType.novel,
  favorite: inLibrary,
  isLocalArchive: true,
  author: '',
  artist: '',
  genre: [],
  imageUrl: '',
  lang: '',
  link: 'Books/Dune',
  name: 'Dune',
  status: Status.unknown,
  description: '',
  sourceId: null,
);

Future<void> _pump(
  WidgetTester tester,
  Manga manga, {
  Set<int> missing = const {7},
}) => tester.pumpWidget(
  ProviderScope(
    overrides: [
      localScanReportStateProvider.overrideWith(
        () => _Report(LocalScanReport(missingIds: missing)),
      ),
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
      home: Scaffold(body: LocalMissingBanner(manga: manga)),
    ),
  ),
);

void main() {
  testWidgets('a title the scan found missing says so and can leave', (
    tester,
  ) async {
    await _pump(tester, _book(inLibrary: true));
    expect(find.textContaining('“Books”'), findsOneWidget);
    expect(find.text('Remove from library'), findsOneWidget);
  });

  testWidgets('a title outside the library has nothing to remove', (
    tester,
  ) async {
    await _pump(tester, _book(inLibrary: false));
    expect(find.textContaining('“Books”'), findsOneWidget);
    expect(find.text('Remove from library'), findsNothing);
  });

  testWidgets('a title that is there shows nothing', (tester) async {
    await _pump(tester, _book(inLibrary: true), missing: const {});
    expect(find.byType(Text), findsNothing);
  });
}
