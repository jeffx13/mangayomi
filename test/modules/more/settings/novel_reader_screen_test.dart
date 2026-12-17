// Settings' Novel reader page on a phone, where books open in the book reader:
// it sets that reader's options, and its tabs' names show whole.
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/more/settings/reader/novel_reader_screen.dart';
import 'package:mangayomi/modules/novel/book_reader/book_options_sheet.dart';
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
  final dir = Directory.systemTemp.createTempSync('novel_reader_screen');
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    // An answer kept from one test's clock never comes in another's.
    for (final font in chineseFonts) {
      await font.file?.file;
    }
  });
  tearDownAll(() => dir.deleteSync(recursive: true));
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

  testWidgets('a font for Chinese books is downloaded when it is picked', (
    tester,
  ) async {
    await tester.runAsync(loadShotFonts);
    tester.view
      ..physicalSize = const Size(393, 852)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final kai = chineseFonts.singleWhere((f) => f.id == 'kai').file!;
    const key = ValueKey('shot');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [bookReaderOptionsProvider.overrideWith(_Options.new)],
        child: shotApp(
          const RepaintBoundary(
            key: key,
            child: Scaffold(body: BookOptions()),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final name = find.descendant(
      of: find.byType(InputChip),
      matching: find.textContaining('楷体'),
    );
    String picked() =>
        ProviderScope.containerOf(tester.element(find.byType(BookOptions)))
            .read(bookReaderOptionsProvider)
            .fontZh;

    String label() => tester.widget<Text>(name).data!;

    /// Taps [finder] and waits for the font to come or go.
    Future<void> tap(Finder finder, String then) async {
      await tester.tap(finder);
      for (var i = 0; i < 60 && label() != then; i++) {
        await settle(tester, times: 1);
      }
      await tester.pumpAndSettle();
      expect(label(), then);
    }

    await tester.ensureVisible(name);
    await tester.pumpAndSettle();
    expect(label(), '楷体 · 13.9 MB');
    if (shots case final dir?) {
      await saveShot(tester, key, '$dir/chinese-fonts.png');
    }
    await http.runWithClient(
      () => tap(name, '楷体'),
      () => MockClient(
        (_) async => http.Response.bytes(Uint8List(kai.downloadBytes), 200),
      ),
    );
    expect(picked(), 'kai');
    await tester.ensureVisible(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    if (shots case final dir?) {
      await saveShot(tester, key, '$dir/chinese-fonts-picked.png');
    }
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tap(find.text('Delete').last, '楷体 · 13.9 MB');
    expect(picked(), 'original');
  });
}
