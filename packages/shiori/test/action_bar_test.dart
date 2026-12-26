import 'dart:io';

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

void main() {
  // The interface's own face, so that names are as wide as on a device.
  setUpAll(() async {
    final bytes = await File('assets/fonts/Figtree/Figtree-Variable.ttf')
        .readAsBytes();
    await (FontLoader(
      shioriFontFamily,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  });

  ShioriBarAction action(String label, {VoidCallback? onPressed}) =>
      ShioriBarAction(
        id: label,
        icon: const Icon(Symbols.grid_view_rounded),
        label: label,
        onPressed: onPressed ?? () {},
      );

  Future<void> pumpBar(
    WidgetTester tester,
    List<ShioriBarAction> actions, {
    double width = 360,
    double textScale = 1,
    bool names = true,
    VoidCallback? onHold,
  }) => tester.pumpWidget(
    MaterialApp(
      theme: buildShioriTheme(
        brightness: Brightness.light,
        colors: FlexColor.schemesList[2].light,
        tintSurfaces: false,
        blendLevel: 10,
        density: ShioriDensity.phone,
      ),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.bottomLeft,
          child: SizedBox(
            width: width,
            child: ShioriActionBar(
              actions: actions,
              names: names,
              onHold: onHold,
            ),
          ),
        ),
      ),
    ),
  );

  double sizeOf(WidgetTester tester, String name) =>
      tester.widget<Text>(find.text(name)).style!.fontSize!;

  bool cut(WidgetTester tester, String name) =>
      tester.renderObject<RenderParagraph>(find.text(name)).didExceedMaxLines;

  for (final (language, names) in [
    (
      'English',
      ['Chapters', 'Pages', 'Mode', 'Crop', 'Double', 'Lock', 'Settings'],
    ),
    (
      'German',
      [
        'Kapitel',
        'Seiten',
        'Modus',
        'Zuschneiden',
        'Doppelseite',
        'Sperren',
        'Einstellungen',
      ],
    ),
  ]) {
    testWidgets('seven $language names are read whole on 360 points', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpBar(tester, [for (final name in names) action(name)]);
      for (final name in names) {
        expect(cut(tester, name), isFalse, reason: name);
        expect(sizeOf(tester, name), inInclusiveRange(9, 11), reason: name);
      }
    });
  }

  testWidgets('a name too long even at its smallest is cut', (tester) async {
    await pumpBar(tester, [
      for (var i = 0; i < 6; i++) action('Name $i'),
      action('Benachrichtigungseinstellungen'),
    ]);
    expect(sizeOf(tester, 'Benachrichtigungseinstellungen'), 9);
    expect(cut(tester, 'Benachrichtigungseinstellungen'), isTrue);
  });

  testWidgets('a larger text size grows the names by half at most', (
    tester,
  ) async {
    await pumpBar(tester, [action('Lock')]);
    final low = tester.getSize(find.byType(ShioriActionBar)).height;
    await pumpBar(tester, [action('Lock')], textScale: 3);
    expect(sizeOf(tester, 'Lock'), 16.5);
    expect(
      tester.getSize(find.byType(ShioriActionBar)).height,
      greaterThan(low),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('every button is a finger wide and high, more of them scroll', (
    tester,
  ) async {
    var pressed = '';
    await pumpBar(tester, [
      for (var i = 0; i < 12; i++)
        action('B$i', onPressed: () => pressed = 'B$i'),
    ], names: false);
    final first = tester.getSize(find.byType(InkWell).first);
    expect(first.width, greaterThanOrEqualTo(44));
    expect(first.height, greaterThanOrEqualTo(44));
    expect(find.text('B0'), findsNothing);
    await tester.drag(find.byType(ShioriActionBar), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(InkWell).last);
    expect(pressed, 'B11');
  });

  testWidgets('a tap presses, a hold anywhere is the bar\'s', (tester) async {
    var taps = 0, holds = 0;
    await pumpBar(tester, [
      action('Lock', onPressed: () => taps++),
      const ShioriBarAction(id: 'x', icon: Icon(Icons.close), label: 'Off'),
    ], onHold: () => holds++);
    await tester.tap(find.text('Lock'));
    await tester.longPress(find.text('Lock'));
    await tester.longPress(find.text('Off'));
    await tester.pumpAndSettle();
    expect((taps, holds), (1, 2));
  });

  testWidgets('a button with a hold of its own takes it from the bar', (
    tester,
  ) async {
    var own = 0, holds = 0;
    await pumpBar(tester, [
      ShioriBarAction(
        id: 'skip',
        icon: const Icon(Icons.fast_forward),
        label: 'Skip',
        onPressed: () {},
        onHold: () => own++,
      ),
    ], onHold: () => holds++);
    await tester.longPress(find.text('Skip'));
    await tester.pumpAndSettle();
    expect((own, holds), (1, 0));
    await tester.tap(find.text('Skip'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    expect((own, holds), (2, 0));
  });

  testWidgets('a button says its full name, its value and its switch', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpBar(tester, [
      ShioriBarAction(
        id: 'speed',
        icon: const Icon(Icons.speed),
        label: 'Speed',
        tooltip: 'Playback speed',
        value: '1.25×',
        onPressed: () {},
      ),
      ShioriBarAction(
        id: 'crop',
        icon: const Icon(Icons.crop),
        label: 'Crop',
        on: true,
        onPressed: () {},
      ),
    ]);
    expect(find.text('1.25×'), findsOneWidget);
    expect(find.byIcon(Icons.speed), findsNothing);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Playback speed')),
      isSemantics(value: '1.25×', isButton: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Crop')),
      isSemantics(isToggled: true, isButton: true),
    );
    handle.dispose();
  });

  testWidgets('what a bar leaves out is offered as menu entries', (
    tester,
  ) async {
    var pressed = 0;
    final items = shioriBarMenuItems([
      action('Bookmark', onPressed: () => pressed++),
      ShioriBarAction(
        id: 'crop',
        icon: const Icon(Icons.crop),
        label: 'Crop',
        tooltip: 'Crop borders',
        on: true,
        onPressed: () {},
      ),
    ]);
    expect([for (final i in items) i.label], ['Bookmark', 'Crop borders']);
    expect([for (final i in items) i.checked], [null, true]);
    items.first.onSelected();
    expect(pressed, 1);
  });
}
