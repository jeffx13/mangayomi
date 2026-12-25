import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/widgets/library_settings_sheet.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:material_ui/material_ui.dart';

import '../support/test_app.dart';
import '../support/test_db.dart';

Manga _manga(String source) => Manga(
  source: source,
  author: null,
  artist: null,
  genre: const [],
  imageUrl: null,
  lang: 'en',
  link: '/$source',
  name: 'A title from $source',
  status: Status.ongoing,
  description: null,
  sourceId: null,
  favorite: true,
);

class _Opener extends StatefulWidget {
  const _Opener(this.settings, this.entries);
  final Settings settings;
  final List<Manga> entries;

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(
      onPressed: () => showLibrarySettingsSheet(
        context: context,
        settings: widget.settings,
        itemType: ItemType.manga,
        entries: widget.entries,
      ),
      child: const Text('open'),
    ),
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The binding answers every request with a 400: step out of it for the
    // one download of the Isar core.
  });

  setUp(() async {
    await openTestDb();
    isar.writeTxnSync(() => isar.settings.putSync(Settings()..id = 227));
  });

  Future<AppLocalizations> open(
    WidgetTester tester, {
    required List<String> picked,
    required List<Manga> library,
  }) async {
    useScreen(tester, const Size(1200, 2400));
    final settings = isar.settings.getSync(227)!
      ..libraryFilterMangasSourceIds = picked;
    isar.writeTxnSync(() => isar.settings.putSync(settings));
    await tester.pumpWidget(
      ProviderScope(
        // A watch of the database never ends on the test's clock.
        overrides: [
          getSettingsStreamProvider.overrideWith((ref) => const Stream.empty()),
        ],
        child: testApp(
          _Opener(settings, library),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return AppLocalizations.of(tester.element(find.byType(_Opener)))!;
  }

  String title(AppLocalizations l10n) => l10n.extensions;

  testWidgets('every extension of the library is offered again, the picked '
      'one ticked, in order', (tester) async {
    final l10n = await open(
      tester,
      picked: ['Beta'],
      library: [_manga('gamma'), _manga('Beta'), _manga('Alpha')],
    );
    await tester.tap(find.text(title(l10n)));
    await tester.pumpAndSettle();

    final offered = [
      for (final s in ['Alpha', 'Beta', 'gamma'])
        tester.getTopLeft(find.text(s).last).dy,
    ];
    expect(offered, orderedEquals([...offered]..sort()));
    final ticked = tester
        .widgetList<Checkbox>(find.byType(Checkbox))
        .map((c) => c.value)
        .toList();
    expect(ticked.where((v) => v == true), hasLength(1));
  });

  testWidgets('the filter stays there to be lifted when the library holds '
      'one extension', (tester) async {
    final l10n = await open(
      tester,
      picked: ['Alpha'],
      library: [_manga('Alpha')],
    );
    expect(find.text(title(l10n)), findsOneWidget);
  });

  testWidgets('with one extension and nothing picked, there is nothing to '
      'filter', (tester) async {
    final l10n = await open(
      tester,
      picked: const [],
      library: [_manga('Alpha')],
    );
    expect(find.text(title(l10n)), findsNothing);
  });

  test('what a running update writes does not rebuild the library', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final seen = <int?>[];
    container.listen(getSettingsStreamProvider, (_, next) {
      if (next.value case final s?) seen.add(s.libraryFilterMangasUnreadType);
    });
    final written = StreamIterator(settingsRepository.watch());
    addTearDown(written.cancel);
    await written.moveNext();

    await settingsRepository.update((s) => s.autoLibraryUpdateCursor = 5);
    await written.moveNext();
    await settingsRepository.update((s) => s.libraryFilterMangasUnreadType = 1);
    await written.moveNext();
    await pumpEventQueue();

    expect(seen, [0, 1]);
  });
}
