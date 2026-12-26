import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bar_actions.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bottom_bar.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_mode_glyph.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_mode_picker.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

class _NoCrop extends CropBordersState {
  @override
  bool build() => false;
}

class _DefaultLtr extends DefaultReadingModeState {
  @override
  ReaderMode build() => ReaderMode.ltr;
}

void main() {
  setUp(openTestDb);

  Future<List<String>> pump(
    WidgetTester tester, {
    ReaderMode mode = ReaderMode.ltr,
  }) async {
    useScreen(tester, const Size(360, 780));
    final calls = <String>[];
    void call(String what) => calls.add(what);
    final manga = Manga(
      source: 'src',
      author: null,
      artist: null,
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: null,
      name: 'Pluto',
      status: Status.unknown,
      description: null,
      sourceId: 1,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          cropBordersStateProvider.overrideWith(_NoCrop.new),
          defaultReadingModeStateProvider.overrideWith(_DefaultLtr.new),
        ],
        child: testApp(
          Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Consumer(
                builder: (context, ref, _) => ReaderBottomBar(
                  opacity: 1,
                  hasPreviousChapter: false,
                  hasNextChapter: true,
                  onPreviousChapter: () => call('previous'),
                  onNextChapter: () => call('next'),
                  onSliderChanged: (page) => call('slide $page'),
                  onSliderChangeEnd: (page) => call('slid $page'),
                  currentPageListenable: ValueNotifier(3),
                  totalPages: 24,
                  currentIndexLabel: (i) => '${i + 1}',
                  onPageNumber: () => call('number'),
                  isReverseHorizontal: false,
                  actions: mangaBarActions(
                    context,
                    ref,
                    manga: manga,
                    mode: mode,
                    currentMode: AlwaysStoppedAnimation(mode),
                    doublePage: false,
                    autoScrolling: false,
                    bookmarked: false,
                    hasPages: true,
                    translating: false,
                    calls: MangaBarCalls(
                      chapters: () => call('chapters'),
                      pages: () => call('pages'),
                      modePicked: (m) => call('mode ${m.name}'),
                      setDefaultMode: (m) => call('default ${m.name}'),
                      useDefaultMode: () {},
                      pageMode: () => call('double'),
                      autoScroll: () => call('auto-scroll'),
                      lock: () => call('lock'),
                      settings: () => call('settings'),
                      bookmark: () => call('bookmark'),
                      savePage: () => call('save'),
                      sharePage: () => call('share'),
                      translate: () => call('translate'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return calls;
  }

  AppLocalizations texts(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(ReaderBottomBar)))!;

  testWidgets('one panel: the slider between the chapters, actions under it', (
    tester,
  ) async {
    final calls = await pump(tester);
    final l10n = texts(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
    expect(find.text('24'), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.chapters));
    await tester.tap(find.byTooltip(l10n.all_pages));
    // No previous chapter: that button does nothing.
    await tester.tap(find.byTooltip(l10n.previous_chapter));
    await tester.tap(find.byTooltip(l10n.next_chapter));
    await tester.tap(find.byTooltip(l10n.double_page));
    await tester.tap(find.byTooltip(l10n.settings));
    expect(calls, ['chapters', 'pages', 'next', 'double', 'settings']);
    // Off until chosen: in the menu at the top instead.
    expect(find.byTooltip(l10n.share), findsNothing);
  });

  testWidgets('the slider goes to the page it stops on, not the one before', (
    tester,
  ) async {
    final calls = await pump(tester);
    // What a 24-page slider reports for page 14: a hair under 13.
    final value = 23 * (13 / 23);
    expect(value, lessThan(13));
    final slider = tester.widget<Slider>(find.byType(Slider));
    slider.onChanged!(value);
    slider.onChangeEnd!(value);
    expect(calls, ['slide 13', 'slid 13']);
  });

  testWidgets('the mode button opens the picker; a tile picks and closes', (
    tester,
  ) async {
    final calls = await pump(tester);
    final l10n = texts(tester);
    await tester.tap(find.byTooltip(RegExp(l10n.reading_mode)));
    await tester.pumpAndSettle();
    expect(find.byType(ReaderModePicker), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(ReaderModePicker),
        matching: find.byWidgetPredicate(
          (w) => w is ReaderModeGlyph && w.mode == ReaderMode.webtoon,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, ['mode webtoon']);
    expect(find.byType(ReaderModePicker), findsNothing);
  });

  testWidgets('auto-scroll has a button where it runs, and only there', (
    tester,
  ) async {
    var calls = await pump(tester);
    final l10n = texts(tester);
    expect(find.byTooltip(l10n.auto_scroll), findsNothing);

    calls = await pump(tester, mode: ReaderMode.verticalContinuous);
    await tester.tap(find.byTooltip(l10n.auto_scroll));
    expect(calls, ['auto-scroll']);
  });
}
