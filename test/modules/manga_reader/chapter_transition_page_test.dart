import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/modules/reader_common/widgets/chapter_transition_page.dart';
import 'package:shiori/shiori.dart';

import '../../support/test_app.dart';

class _ByTitle extends ChapterNumberDisplay {
  @override
  Set<int> build() => {};
}

void main() {
  Future<AppLocalizations> pump(
    WidgetTester tester, {
    required String current,
    String? next,
    ReaderMode mode = ReaderMode.vertical,
    double textScale = 1,
    Size size = const Size(400, 900),
  }) async {
    useScreen(tester, size);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [chapterNumberDisplayProvider.overrideWith(_ByTitle.new)],
        child: MaterialApp(
          theme: testTheme(brightness: Brightness.dark),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: Scaffold(
            body: ChapterTransitionPage(
              currentChapter: Chapter(mangaId: 1, name: current),
              nextChapter: next == null
                  ? null
                  : Chapter(mangaId: 1, name: next),
              mangaName: 'Frieren',
              readerMode: mode,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return AppLocalizations.of(
      tester.element(find.byType(ChapterTransitionPage)),
    )!;
  }

  testWidgets('offers the next chapter as a button', (tester) async {
    final l10n = await pump(tester, current: 'Chapter 12', next: 'Chapter 13');
    expect(tester.takeException(), isNull);
    expect(
      find.widgetWithText(ShioriButton, l10n.next_chapter),
      findsOneWidget,
    );
    expect(find.text(l10n.missing_chapters(1)), findsNothing);
  });

  testWidgets('fits a phone on its side in a strip', (tester) async {
    final l10n = await pump(
      tester,
      current: 'Chapter 12',
      next: 'Chapter 13',
      size: const Size(852, 393),
    );
    expect(tester.takeException(), isNull);
    final last = tester.getRect(find.text(l10n.continue_to_next_chapter));
    expect(last.bottom, lessThan(393));
  });

  testWidgets('sets the chapters side by side, or one below the other when '
      'the text is large', (tester) async {
    Rect card(String name) => tester.getRect(find.text(name));
    await pump(
      tester,
      current: 'Chapter 12',
      next: 'Chapter 13',
      mode: ReaderMode.rtl,
    );
    expect(card('Chapter 13').right, lessThan(card('Chapter 12').left));

    await pump(
      tester,
      current: 'Chapter 12',
      next: 'Chapter 13',
      mode: ReaderMode.rtl,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    expect(card('Chapter 12').bottom, lessThan(card('Chapter 13').top));
  });

  testWidgets('flags chapters missing between the two', (tester) async {
    final l10n = await pump(tester, current: 'Chapter 12', next: 'Chapter 15');
    expect(find.text(l10n.missing_chapters(2)), findsOneWidget);
  });

  testWidgets('at the end of a series, leads back to it, also where the '
      'swipe back is held for the page turn', (tester) async {
    final l10n = await pump(tester, current: 'Chapter 12');
    expect(find.text(l10n.no_next_chapter), findsOneWidget);
    final end = tester.widget(find.byType(ChapterTransitionPage));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => PopScope(canPop: false, child: Scaffold(body: end)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ShioriButton, l10n.back_to_series));
    await tester.pumpAndSettle();
    expect(navigator.canPop(), isFalse);
  });
}
