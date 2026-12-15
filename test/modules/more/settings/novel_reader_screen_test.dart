// Settings' Novel reader page on a phone, where books open in the book reader:
// it sets that reader's options, and its tabs' names show whole.
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/more/settings/reader/novel_reader_screen.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/utils/platform_utils.dart';

import '../../../support/shots.dart';

class _Options extends BookReaderOptionsNotifier {
  @override
  BookReaderOptions build() => BookReaderOptions();
  @override
  void set(void Function(BookReaderOptions o) change) {
    final next = state.copy();
    change(next);
    state = next;
  }
}

void main() {
  setUp(() => debugPlatformOverride = TargetPlatform.iOS);
  tearDown(() => debugPlatformOverride = null);

  testWidgets("sets the book reader's options", (tester) async {
    await tester.runAsync(loadShotFonts);
    tester.view
      ..physicalSize = const Size(393, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bookReaderOptionsProvider.overrideWith(_Options.new)],
        child: shotApp(const NovelReaderScreen()),
      ),
    );
    await tester.pumpAndSettle();
    for (final tab in tester.widgetList<Tab>(find.byType(Tab))) {
      final text = tester.renderObject<RenderParagraph>(find.text(tab.text!));
      expect(
        text.getMaxIntrinsicWidth(double.infinity),
        lessThanOrEqualTo(text.size.width + 1),
        reason: tab.text,
      );
    }

    BookReaderOptions options() => ProviderScope.containerOf(
      tester.element(find.byType(NovelReaderScreen)),
    ).read(bookReaderOptionsProvider);
    await tester.tap(find.text('Paper'));
    await tester.tap(find.byTooltip('Increase'));
    // Books turn pages and web novels scroll, each with its own choice.
    expect((options().bookView, options().webView), ('paged', 'scrolled'));
    await tester.tap(find.text('Scroll').first);
    await tester.tap(find.text('Pages').last);
    await tester.pumpAndSettle();
    expect((options().theme, options().fontSize), ('paper', 110));
    expect((options().bookView, options().webView), ('scrolled', 'paged'));
  });

  testWidgets('Auto goes between the two themes chosen', (tester) async {
    tester.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bookReaderOptionsProvider.overrideWith(_Options.new)],
        child: shotApp(const NovelReaderScreen()),
      ),
    );
    await tester.pumpAndSettle();
    String page(Brightness system) {
      tester.platformDispatcher.platformBrightnessTestValue = system;
      return ProviderScope.containerOf(
        tester.element(find.byType(NovelReaderScreen)),
      ).read(bookReaderOptionsProvider).copy().colors.id;
    }

    expect([page(Brightness.light), page(Brightness.dark)], ['white', 'night']);
    for (final (menu, theme) in [('Light', 'Paper'), ('Dark', 'Quiet')]) {
      await tester.tap(find.byTooltip(menu));
      await tester.pumpAndSettle();
      // Over the swatch of the same name.
      await tester.tap(find.text(theme).last);
      await tester.pumpAndSettle();
    }
    expect([page(Brightness.light), page(Brightness.dark)], ['paper', 'quiet']);
  });
}
