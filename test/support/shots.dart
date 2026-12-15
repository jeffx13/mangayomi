// For tests that draw widgets as they look on a phone: the app's theme and
// fonts, several frames on one sheet, and PNGs of them with SHOTS=<dir>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:bot_toast/bot_toast.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Where to save what a test draws; null saves nothing.
final shots = Platform.environment['SHOTS'];

/// The room around a frame of [shotGrid], and over it for its name.
const shotGap = 24.0, shotLabel = 28.0;

/// The app's fonts and, for what they lack, the system's: text is boxes
/// without them.
Future<void> loadShotFonts() async {
  final manifest =
      jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(f['family'] as String);
    for (final a in (f['fonts'] as List).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(a['asset'] as String));
    }
    await loader.load();
  }
  // Chinese, which iOS draws in PingFang, and a serif for the page.
  Future<void> family(String name, List<List<String>> choices) async {
    for (final files in choices) {
      if (!files.every((f) => File(f).existsSync())) continue;
      final loader = FontLoader(name);
      for (final f in files) {
        loader.addFont(
          Future.value(ByteData.sublistView(File(f).readAsBytesSync())),
        );
      }
      return loader.load();
    }
  }

  await family('CJK', [
    [r'C:\Windows\Fonts\msyh.ttc', r'C:\Windows\Fonts\msyhbd.ttc'],
    [r'C:\Windows\Fonts\NotoSansSC-VF.ttf'],
    ['/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc'],
  ]);
  // IPA, which the app's font lacks and iOS falls back for.
  await family('Symbols', [
    [r'C:\Windows\Fonts\segoeui.ttf'],
    ['/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'],
  ]);
  await family('Serif', [
    [r'C:\Windows\Fonts\georgia.ttf', r'C:\Windows\Fonts\georgiab.ttf'],
  ]);
}

/// [theme] with Chinese glyphs wherever its own font has none: the test
/// has no system fallback, which iOS has.
ThemeData _withChinese(ThemeData theme) {
  const cjk = ['CJK', 'Symbols'];
  TextStyle? add(TextStyle? s) => s?.copyWith(fontFamilyFallback: cjk);
  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamilyFallback: cjk),
    primaryTextTheme: theme.primaryTextTheme.apply(fontFamilyFallback: cjk),
    chipTheme: theme.chipTheme.copyWith(
      labelStyle: add(theme.chipTheme.labelStyle),
      secondaryLabelStyle: add(theme.chipTheme.secondaryLabelStyle),
    ),
    listTileTheme: theme.listTileTheme.copyWith(
      titleTextStyle: add(theme.listTileTheme.titleTextStyle),
      subtitleTextStyle: add(theme.listTileTheme.subtitleTextStyle),
      leadingAndTrailingTextStyle: add(
        theme.listTileTheme.leadingAndTrailingTextStyle,
      ),
    ),
  );
}

Future<void> saveShot(WidgetTester tester, Key key, String path) async {
  // Shadows, where tests draw outlines.
  debugDisableShadows = false;
  for (final view in tester.binding.renderViews) {
    view.reassemble();
  }
  await tester.pump();
  debugDisableShadows = true;
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
}

Future<void> settle(WidgetTester tester, {int times = 12}) async {
  for (var i = 0; i < times; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The app around [child], in its theme with Chinese glyphs.
Widget shotApp(Widget child, {ShioriDensity density = ShioriDensity.phone}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _withChinese(
        buildShioriTheme(
          brightness: Brightness.light,
          colors: FlexColor.schemesList[2].light,
          tintSurfaces: false,
          blendLevel: 10,
          density: density,
        ),
      ),
      locale: const Locale('en'),
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: BotToastInit(),
      home: child,
    );

/// [frames] side by side, each under its name, on grey.
Widget shotGrid(Key key, List<(String, Widget)> frames) => RepaintBoundary(
  key: key,
  child: Material(
    color: const Color(0xFF8E8E93),
    child: Padding(
      padding: const EdgeInsets.all(shotGap / 2),
      child: Wrap(
        children: [
          for (final (name, frame) in frames)
            Padding(
              padding: const EdgeInsets.all(shotGap / 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: shotLabel,
                    child: Text(
                      name,
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  frame,
                ],
              ),
            ),
        ],
      ),
    ),
  ),
);
