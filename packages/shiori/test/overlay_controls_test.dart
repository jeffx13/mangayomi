import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiori/shiori.dart';

import 'support/host.dart';

void main() {
  testWidgets('an overlay label is white on the scrim in any theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      pageHost(const Center(child: ShioriOverlayLabel('3 / 20'))),
    );
    expect(tester.widget<Text>(find.text('3 / 20')).style!.color, Colors.white);
    final box = tester.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.text('3 / 20'),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((box.decoration as BoxDecoration).color, ShioriScrim.underText);
  });

  group('ShioriOverlayPill', () {
    testWidgets('names its value and reacts to a tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        pageHost(
          ShioriOverlayPill(
            icon: Symbols.speed_rounded,
            label: '1.5×',
            tooltip: 'Playback speed',
            onTap: () => taps++,
          ),
        ),
      );

      expect(find.text('1.5×'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Playback speed')),
        matchesSemantics(
          label: 'Playback speed',
          value: '1.5×',
          isButton: true,
          hasTapAction: true,
          isFocusable: true,
          hasFocusAction: true,
        ),
      );
      await tester.tap(find.text('1.5×'));
      expect(taps, 1);
    });

    testWidgets('takes a target of the density size', (tester) async {
      await tester.pumpWidget(
        pageHost(
          Center(
            child: ShioriOverlayPill(label: 'FR', onTap: () {}),
          ),
        ),
      );

      final size = tester.getSize(find.byType(InkWell));
      expect(size.height, greaterThanOrEqualTo(ShioriDensity.phone.minTarget));
      expect(size.width, greaterThanOrEqualTo(ShioriDensity.phone.minTarget));
    });

    testWidgets('an emphasized pill sits on the accent', (tester) async {
      await tester.pumpWidget(
        pageHost(
          ShioriOverlayPill(label: 'Next', emphasized: true, onTap: () {}),
        ),
      );
      final box = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );

      expect(
        (box.decoration! as BoxDecoration).color,
        testTheme().extension<ShioriTokens>()!.color.accent,
      );
    });
  });

  group('ShioriOverlayIconButton', () {
    testWidgets('a disabled button says so and ignores taps', (tester) async {
      await tester.pumpWidget(
        pageHost(
          const ShioriOverlayIconButton(
            icon: Icon(Symbols.skip_next_rounded),
            tooltip: 'Next episode',
            onPressed: null,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(ShioriOverlayIconButton)),
        matchesSemantics(
          label: 'Next episode',
          isButton: true,
          hasEnabledState: true,
        ),
      );
    });

    testWidgets('a disabled disc is faint as the buttons beside it', (
      tester,
    ) async {
      await tester.pumpWidget(
        pageHost(
          const ShioriOverlayIconButton(
            icon: Icon(Symbols.play_arrow_rounded),
            tooltip: 'Play',
            emphasized: true,
            onPressed: null,
          ),
        ),
      );
      final box = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      expect((box.decoration! as BoxDecoration).color!.a, lessThan(0.5));
    });

    testWidgets('the emphasized one is a disc of twice its glyph', (
      tester,
    ) async {
      await tester.pumpWidget(
        pageHost(
          Center(
            child: ShioriOverlayIconButton(
              icon: const Icon(Symbols.play_arrow_rounded),
              tooltip: 'Play',
              emphasized: true,
              size: 32,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(AnimatedContainer)),
        const Size(64, 64),
      );
    });
  });

  testWidgets('ShioriGestureGauge reads its level in percent', (tester) async {
    await tester.pumpWidget(
      pageHost(
        const Center(
          child: ShioriGestureGauge(
            value: 0.42,
            icon: Symbols.volume_up_rounded,
            label: 'Volume',
          ),
        ),
      ),
    );

    expect(find.text('42'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(ShioriGestureGauge)),
      matchesSemantics(label: 'Volume', value: '42%'),
    );
  });

  testWidgets('ShioriOverlayPanel draws on the panel scrim', (tester) async {
    await tester.pumpWidget(
      pageHost(const ShioriOverlayPanel(child: Text('12:04'))),
    );
    final box = tester.widget<DecoratedBox>(
      find
          .ancestor(of: find.text('12:04'), matching: find.byType(DecoratedBox))
          .last,
    );

    expect((box.decoration as BoxDecoration).color, ShioriScrim.panel);
  });
}
