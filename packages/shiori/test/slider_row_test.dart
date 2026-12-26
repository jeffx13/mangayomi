import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import 'support/host.dart';

void main() {
  group('ShioriSliderRow', () {
    testWidgets('shows its value in the row', (tester) async {
      await tester.pumpWidget(
        host(
          ShioriSliderRow(
            title: 'Speed',
            value: 1.5,
            min: 0.5,
            max: 3,
            valueLabel: (v) => '${v}x',
            onChanged: (_) {},
          ),
        ),
      );

      expect(find.text('1.5x'), findsOneWidget);
    });

    testWidgets('a screen reader hears its name and value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          ShioriSliderRow(
            title: 'Speed',
            value: 1.25,
            min: 0.5,
            max: 3,
            valueLabel: (v) => '${v}x',
            onChanged: (_) {},
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(ShioriSliderSemantics)),
        isSemantics(
          label: 'Speed',
          value: '1.25x',
          isSlider: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      expect(find.bySemanticsLabel('Speed'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('saveOnEnd reports the value once, when the drag ends', (
      tester,
    ) async {
      final saved = <double>[];
      await tester.pumpWidget(
        host(
          ShioriSliderRow(
            title: 'Speed',
            value: 1,
            min: 0,
            max: 10,
            saveOnEnd: true,
            onChanged: saved.add,
          ),
        ),
      );

      await tester.drag(find.byType(Slider), const Offset(120, 0));
      await tester.pump();

      expect(saved, hasLength(1));
      expect(saved.single, greaterThan(1));
    });

    testWidgets('offers a reset only away from the default', (tester) async {
      var resets = 0;
      Widget row(double value) => host(
        ShioriSliderRow(
          title: 'Speed',
          value: value,
          min: 0.5,
          max: 3,
          onChanged: (_) {},
          defaultValue: 1,
          onReset: () => resets++,
          resetTooltip: 'Reset',
        ),
      );

      await tester.pumpWidget(row(1));
      expect(find.byTooltip('Reset'), findsNothing);
      final slider = find.byType(Slider);
      final restingY = tester.getTopLeft(slider).dy;

      await tester.pumpWidget(row(2));
      expect(tester.getTopLeft(slider).dy, restingY);
      await tester.tap(find.byTooltip('Reset'));

      expect(resets, 1);
    });
  });

  testWidgets('ShioriSliderRow steps with the remote on TV and lets go', (
    tester,
  ) async {
    var value = 5.0;
    await tester.pumpWidget(
      host(
        Column(
          children: [
            StatefulBuilder(
              builder: (context, setState) => ShioriSliderRow(
                title: 'Preload',
                value: value,
                min: 1,
                max: 20,
                divisions: 19,
                onChanged: (v) => setState(() => value = v),
              ),
            ),
            ShioriSettingRow(title: 'Next', onTap: () {}),
          ],
        ),
        density: ShioriDensity.tv,
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(value, 7);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    final focused = FocusManager.instance.primaryFocus!.context!;
    expect(
      find.ancestor(
        of: find.byWidget(focused.widget),
        matching: find.widgetWithText(ListTile, 'Next'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('ShioriSliderRow steps one division with − and +', (
    tester,
  ) async {
    var value = 16.0;
    await tester.pumpWidget(
      host(
        StatefulBuilder(
          builder: (context, setState) => ShioriSliderRow(
            title: 'Font size',
            value: value,
            min: 8,
            max: 40,
            divisions: 32,
            stepTooltips: ('Smaller', 'Larger'),
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Larger'));
    await tester.pump();
    await tester.tap(find.byTooltip('Larger'));
    await tester.pump();
    await tester.tap(find.byTooltip('Smaller'));
    await tester.pump();

    expect(value, 17);
  });

  // The player hands its sheets white icons, on a light theme too.
  testWidgets('a slider row keeps its buttons to its own color', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        IconTheme(
          data: const IconThemeData(color: Colors.white),
          child: ShioriSliderRow(
            title: 'Delay',
            value: 1,
            min: 0,
            max: 2,
            defaultValue: 0,
            onReset: () {},
            resetTooltip: 'Reset',
            stepTooltips: ('Smaller', 'Larger'),
            onChanged: (_) {},
          ),
        ),
      ),
    );

    for (final tooltip in ['Smaller', 'Larger', 'Reset']) {
      final icon = find.descendant(
        of: find.byTooltip(tooltip),
        matching: find.byType(RichText),
      );
      expect(
        tester.widget<RichText>(icon).text.style?.color,
        isNot(Colors.white),
        reason: tooltip,
      );
    }
  });
}
