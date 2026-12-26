import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/widgets/mobile_player_controls_layout.dart';
import 'package:mangayomi/modules/player/widgets/mobile_seek_indicator.dart';

void main() {
  const surfaceSize = Size(320, 568);

  testWidgets('shows what is skipped at the outer edge of its side', (
    tester,
  ) async {
    await _setSurfaceSize(tester, surfaceSize);
    for (final (forward, side, text) in const [
      (true, 'forward', '+10'),
      (false, 'backward', '-10'),
    ]) {
      await tester.pumpWidget(
        KeyedSubtree(
          key: ValueKey(side),
          child: _indicatorApp(forward: forward),
        ),
      );

      expect(find.text(text), findsOneWidget);
      for (final chevron in [0, 1]) {
        expect(
          find.byKey(ValueKey('mobile-seek-$side-chevron-$chevron')),
          findsOneWidget,
        );
      }
      final at = tester.getCenter(find.text(text));
      expect(at.dx, forward ? greaterThan(210) : lessThan(110), reason: side);
      expect(at.dy, closeTo(surfaceSize.height / 2, 0.1), reason: side);
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('keeps landscape feedback outside display cutouts', (
    tester,
  ) async {
    const landscapeSize = Size(844, 390);
    const insets = EdgeInsets.only(left: 59, right: 47);
    await _setSurfaceSize(tester, landscapeSize);

    await tester.pumpWidget(
      _indicatorApp(
        forward: false,
        compactPortrait: false,
        indicatorWidth: landscapeSize.width / 2,
        viewPadding: insets,
      ),
    );
    await tester.pump(const Duration(milliseconds: 220));

    for (var index = 0; index < 2; index++) {
      final chevron = tester.getRect(
        find.byKey(ValueKey('mobile-seek-backward-chevron-$index')),
      );
      expect(chevron.left, greaterThanOrEqualTo(insets.left));
    }

    await tester.pumpWidget(
      _indicatorApp(
        forward: true,
        compactPortrait: false,
        indicatorWidth: landscapeSize.width / 2,
        viewPadding: insets,
      ),
    );
    await tester.pump(const Duration(milliseconds: 220));

    for (var index = 0; index < 2; index++) {
      final chevron = tester.getRect(
        find.byKey(ValueKey('mobile-seek-forward-chevron-$index')),
      );
      expect(
        chevron.right,
        lessThanOrEqualTo(landscapeSize.width - insets.right),
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('aligns landscape feedback with the player control band', (
    tester,
  ) async {
    const landscapeSize = Size(844, 390);
    const insets = EdgeInsets.only(left: 59, right: 47, bottom: 21);
    await _setSurfaceSize(tester, landscapeSize);

    await tester.pumpWidget(
      _indicatorApp(
        forward: true,
        compactPortrait: false,
        indicatorWidth: landscapeSize.width / 2,
        viewPadding: insets,
      ),
    );

    final expectedCenter =
        (insets.top +
            landscapeSize.height -
            insets.bottom -
            mobilePlayerBottomControlsBottomPadding) /
        2;
    final feedbackCenter = tester.getCenter(find.text('+10')).dy;
    expect(feedbackCenter, closeTo(expectedCenter, 0.1));
    expect(feedbackCenter, lessThan(landscapeSize.height / 2));
    expect(tester.getSize(_gestureSurface).height, landscapeSize.height);
    expect(tester.takeException(), isNull);
  });

  testWidgets('counts up with every tap, and leaves a moment after the last', (
    tester,
  ) async {
    await _setSurfaceSize(tester, surfaceSize);
    var taps = 0, done = 0;
    await tester.pumpWidget(
      _indicatorApp(forward: true, onTap: () => taps++, onDone: () => done++),
    );
    const almost = Duration(milliseconds: 549);

    for (var tap = 1; tap <= 3; tap++) {
      await tester.pump(almost);
      await tester.tap(_gestureSurface);
      await tester.pump();
      expect((taps, done), (tap, 0));
      expect(find.text('+${10 * (tap + 1)}'), findsOneWidget);
    }

    await tester.pump(almost);
    expect(done, 0);
    await tester.pump(const Duration(milliseconds: 1));
    expect(done, 1);
    // On its way out it counts no more.
    await tester.tap(_gestureSurface);
    await tester.pump(MobileSeekIndicator.stays);
    expect((taps, done), (3, 1));
  });

  testWidgets('says nothing once it is gone', (tester) async {
    await _setSurfaceSize(tester, surfaceSize);
    var done = 0;
    await tester.pumpWidget(_indicatorApp(forward: true, onDone: () => done++));
    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump(MobileSeekIndicator.stays);
    expect(done, 0);
  });

  testWidgets('respects a custom seek interval without overflowing', (
    tester,
  ) async {
    await _setSurfaceSize(tester, surfaceSize);
    await tester.pumpWidget(
      _indicatorApp(
        forward: true,
        skipDuration: 5,
        textScaler: const TextScaler.linear(2),
      ),
    );

    expect(find.text('+5'), findsOneWidget);
    expect(
      MediaQuery.textScalerOf(tester.element(find.text('+5'))).scale(10),
      20,
    );
    await tester.tap(_gestureSurface);
    await tester.pump();
    expect(find.text('+10'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the tap surface clear and restarts the chevron pulse', (
    tester,
  ) async {
    await _setSurfaceSize(tester, surfaceSize);
    await tester.pumpWidget(_indicatorApp(forward: true));

    expect(find.byType(InkWell), findsNothing);
    await tester.pump(const Duration(milliseconds: 220));
    expect(_opacity(tester, 'mobile-seek-forward-chevron-0'), 0);

    await tester.tap(_gestureSurface);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(_opacity(tester, 'mobile-seek-forward-chevron-0'), greaterThan(0.8));
    expect(find.text('+20'), findsOneWidget);
  });
}

final _gestureSurface = find.byKey(
  const ValueKey('mobile-seek-gesture-surface'),
);

double _opacity(WidgetTester tester, String key) {
  return tester.widget<Opacity>(find.byKey(ValueKey(key))).opacity;
}

Widget _indicatorApp({
  required bool forward,
  VoidCallback? onTap,
  VoidCallback? onDone,
  int skipDuration = 10,
  TextScaler textScaler = TextScaler.noScaling,
  EdgeInsets viewPadding = EdgeInsets.zero,
  double indicatorWidth = 160,
  bool compactPortrait = true,
}) {
  final indicator = SizedBox(
    width: indicatorWidth,
    child: MobileSeekIndicator(
      forward: forward,
      compactPortrait: compactPortrait,
      skipDuration: skipDuration,
      onTap: onTap ?? () {},
      onDone: onDone ?? () {},
    ),
  );

  return MaterialApp(
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: textScaler, viewPadding: viewPadding),
      child: child!,
    ),
    home: Scaffold(
      backgroundColor: Colors.black,
      body: Row(
        children: forward
            ? [const Spacer(), indicator]
            : [indicator, const Spacer()],
      ),
    ),
  );
}

Future<void> _setSurfaceSize(WidgetTester tester, Size size) async {
  await TestWidgetsFlutterBinding.ensureInitialized().setSurfaceSize(size);
  addTearDown(
    () => TestWidgetsFlutterBinding.ensureInitialized().setSurfaceSize(null),
  );
}
