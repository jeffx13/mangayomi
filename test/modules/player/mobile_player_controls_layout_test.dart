import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/widgets/indicator_builder.dart';
import 'package:mangayomi/modules/player/widgets/mobile_player_controls_layout.dart';
import 'package:mangayomi/modules/player/widgets/mobile_seek_indicator.dart';
import 'package:mangayomi/modules/player/widgets/player_lock.dart';
import 'package:mangayomi/modules/player/widgets/skip_pill.dart';
import 'package:mangayomi/modules/player/widgets/unified_settings_sheet.dart';
import 'package:mangayomi/modules/player/widgets/up_next_card.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('keeps the mobile top bar below the safe inset', (tester) async {
    const size = Size(320, 568);
    const insets = EdgeInsets.only(top: 44, bottom: 34);
    await _setSurfaceSize(tester, size);

    await tester.pumpWidget(
      _testApp(
        size: size,
        insets: insets,
        child: const Align(
          alignment: Alignment.topCenter,
          child: MobilePlayerTopSafeArea(
            isDesktop: false,
            child: SizedBox(
              key: ValueKey('top-bar-content'),
              width: 320,
              height: 48,
            ),
          ),
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.byKey(const ValueKey('top-bar-content'))).dy,
      insets.top,
    );
  });

  testWidgets('the top row keeps its order, upright and sideways', (
    tester,
  ) async {
    for (final (size, compact) in const [
      (Size(320, 568), true),
      (Size(568, 320), false),
    ]) {
      await _setSurfaceSize(tester, size);
      Widget box(String key, double width) =>
          SizedBox(key: ValueKey(key), width: width, height: 48);
      await tester.pumpWidget(
        _testApp(
          size: size,
          textScaler: TextScaler.linear(compact ? 2 : 1),
          child: Align(
            alignment: Alignment.topCenter,
            child: MobilePlayerTopControlsLayout(
              compactPortrait: compact,
              backButton: box('back', 48),
              title: const SizedBox(key: ValueKey('title'), height: 48),
              wideActions: box('actions', 160),
              portraitActions: box('actions', 196),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull, reason: '$size');
      var right = 0.0;
      double? middle;
      for (final name in const ['back', 'title', 'actions']) {
        final rect = tester.getRect(find.byKey(ValueKey(name)));
        expect(rect.left, greaterThanOrEqualTo(right - 0.1), reason: name);
        expect(rect.center.dy, closeTo(middle ??= rect.center.dy, 1));
        right = rect.right;
      }
      expect(right, lessThanOrEqualTo(size.width), reason: '$size');
    }
  });

  testWidgets('centers compact primary controls on the full player surface', (
    tester,
  ) async {
    const size = Size(320, 568);
    const insets = EdgeInsets.only(left: 5, right: 7, bottom: 34);
    await _setSurfaceSize(tester, size);

    await tester.pumpWidget(
      _testApp(
        size: size,
        insets: insets,
        child: MobilePlayerControlsOverlayLayout(
          motion: _motion(),
          locked: false,
          onLock: () {},
          pictureHeight: 180,
          compactPortrait: true,
          safeInsets: insets,
          topControls: SizedBox(
            key: ValueKey('asymmetric-top-controls'),
            height: 112,
          ),
          primaryControls: Center(
            child: SizedBox(
              key: ValueKey('centered-primary-controls'),
              width: 120,
              height: 56,
            ),
          ),
          bottomControls: SizedBox(
            key: ValueKey('asymmetric-bottom-controls'),
            height: 72,
          ),
        ),
      ),
    );

    final primary = tester.getRect(
      find.byKey(const ValueKey('centered-primary-controls')),
    );
    final top = tester.getRect(
      find.byKey(const ValueKey('asymmetric-top-controls')),
    );
    final bottom = tester.getRect(
      find.byKey(const ValueKey('asymmetric-bottom-controls')),
    );
    expect(primary.center.dx, closeTo(size.width / 2, 0.1));
    expect(primary.center.dy, closeTo(size.height / 2, 0.1));
    expect(top.left, insets.left);
    expect(top.right, size.width - insets.right);
    expect(bottom.left, insets.left);
    expect(bottom.right, size.width - insets.right);
    expect(bottom.bottom, size.height - insets.bottom);
    expect(tester.takeException(), isNull);
  });

  testWidgets('centers landscape controls between the title and seek rows', (
    tester,
  ) async {
    const size = Size(568, 320);
    const insets = EdgeInsets.only(left: 47, right: 21, bottom: 9);
    await _setSurfaceSize(tester, size);

    await tester.pumpWidget(
      _testApp(
        size: size,
        insets: insets,
        child: MobilePlayerControlsOverlayLayout(
          motion: _motion(),
          locked: false,
          onLock: () {},
          pictureHeight: 180,
          compactPortrait: false,
          safeInsets: insets,
          topControls: SizedBox(
            key: ValueKey('wide-overlay-top'),
            width: double.infinity,
            height: 48,
          ),
          primaryControls: Center(
            child: SizedBox(
              key: ValueKey('wide-overlay-primary'),
              width: 120,
              height: 56,
            ),
          ),
          bottomControls: SizedBox(
            key: ValueKey('wide-overlay-bottom'),
            width: double.infinity,
            height: 72,
          ),
        ),
      ),
    );

    expect(
      find.byKey(const ValueKey('mobile-player-controls-overlay-wide')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('mobile-player-controls-overlay-portrait')),
      findsNothing,
    );
    final top = tester.getRect(find.byKey(const ValueKey('wide-overlay-top')));
    final primary = tester.getRect(
      find.byKey(const ValueKey('wide-overlay-primary')),
    );
    final bottom = tester.getRect(
      find.byKey(const ValueKey('wide-overlay-bottom')),
    );
    expect(top.left, insets.left);
    expect(top.right, size.width - insets.right);
    expect(primary.center.dx, closeTo(size.width / 2, 0.1));
    expect(primary.center.dy, closeTo((top.bottom + bottom.top) / 2, 0.1));
    expect(primary.center.dy, lessThan(size.height / 2));
    expect(bottom.left, insets.left);
    expect(bottom.right, size.width - insets.right);
    expect(bottom.bottom, size.height - insets.bottom);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the padlock at the right edge, clear of all else', (
    tester,
  ) async {
    const size = Size(852, 393);
    const insets = EdgeInsets.only(left: 59, right: 59, bottom: 21);
    await _setSurfaceSize(tester, size);
    final volume = ValueNotifier(0.5);
    addTearDown(volume.dispose);

    Future<void> show(Widget padlock) => tester.pumpWidget(
      testApp(
        MediaQuery(
          data: const MediaQueryData(
            size: size,
            padding: insets,
            viewPadding: insets,
          ),
          child: Scaffold(
            body: Stack(
              children: [
                padlock,
                PlayerOffers(
                  besidePadlock: true,
                  skip: SkipPill(
                    label: 'Skip opening',
                    seconds: 5,
                    onTap: () {},
                  ),
                  upNext: UpNextCard(
                    secondsLeft: 12,
                    onPlayNow: () {},
                    onCancel: () {},
                  ),
                ),
                MediaIndicatorBuilder(
                  value: volume,
                  isVolumeIndicator: true,
                  adaptiveMobilePlacement: true,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: SizedBox(
                    width: size.width / 2,
                    child: MobileSeekIndicator(
                      forward: true,
                      compactPortrait: false,
                      skipDuration: 10,
                      onTap: () {},
                      onDone: () {},
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await show(
      MobilePlayerControlsOverlayLayout(
        compactPortrait: false,
        safeInsets: EdgeInsets.zero,
        topControls: const SizedBox(height: 48),
        primaryControls: const SizedBox(),
        bottomControls: const SizedBox(height: 128),
        motion: _motion(),
        locked: false,
        onLock: () {},
        pictureHeight: size.height,
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    final lock = tester.getRect(find.byKey(const ValueKey('player-lock')));
    expect(lock.right, size.width - insets.right);
    final skip = find.descendant(
      of: find.byType(SkipPill),
      matching: find.byType(Material),
    );
    for (final other in [
      skip,
      find.byType(UpNextCard),
      find.byKey(const ValueKey('volume-indicator-card')),
      find.byKey(const ValueKey('mobile-seek-value')),
      find.byKey(const ValueKey('mobile-seek-forward-chevron-1')),
    ]) {
      final rect = tester.getRect(other);
      expect(rect.overlaps(lock), isFalse, reason: '$other $rect on $lock');
    }
    // Side by side: stacked, the upper one reaches the buttons over the video.
    final pill = tester.getRect(skip);
    final chip = tester.getRect(find.byType(UpNextCard));
    expect(chip.right, lessThanOrEqualTo(pill.left));
    expect(chip.bottom, closeTo(pill.bottom, 1));
    // White over the video in the light theme too.
    final label = tester.element(find.text('Skip opening'));
    expect(DefaultTextStyle.of(label).style.color, Colors.white);
    await tester.pumpWidget(const SizedBox());
  });

  test('a custom button titled with seconds shows them as its value', () {
    expect(titleSeconds('+85 s'), 85);
    expect(titleSeconds('+120s'), 120);
    expect(titleSeconds(' 90 '), 90);
    expect(titleSeconds('Skip OP'), isNull);
    expect(titleSeconds('+1:30'), isNull);
  });

  testWidgets('a compact shortcut pill stays small in a full-size target', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: PlayerPillButton(
              isCompact: true,
              icon: Icons.speed,
              label: '1×',
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    // Shiori's overlay pill: the pill keeps its size; only the tap target
    // around it grows.
    final button = find.byType(PlayerPillButton);
    final pill = find.descendant(
      of: button,
      matching: find.byType(AnimatedContainer),
    );
    expect(find.byType(ShioriOverlayPill), findsOneWidget);
    expect(tester.getSize(pill).height, lessThan(44));
    expect(tester.getSize(button).height, greaterThanOrEqualTo(44));
  });

  test('lays out for a phone held upright only below 600', () {
    expect(
      usesCompactPortraitPlayerControls(
        orientation: Orientation.portrait,
        width: 390,
      ),
      isTrue,
    );
    expect(
      usesCompactPortraitPlayerControls(
        orientation: Orientation.portrait,
        width: 600,
      ),
      isFalse,
    );
    expect(
      usesCompactPortraitPlayerControls(
        orientation: Orientation.landscape,
        width: 390,
      ),
      isFalse,
    );
  });
}

PlayerLockMotion _motion({bool locked = false}) {
  final motion = PlayerLockMotion(const TestVSync(), locked: locked);
  addTearDown(motion.dispose);
  return motion;
}

Widget _testApp({
  required Size size,
  required Widget child,
  EdgeInsets insets = EdgeInsets.zero,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  return testApp(
    MediaQuery(
      data: MediaQueryData(
        size: size,
        padding: insets,
        viewPadding: insets,
        textScaler: textScaler,
      ),
      child: Scaffold(body: child),
    ),
  );
}

Future<void> _setSurfaceSize(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(() {
    tester.view.resetDevicePixelRatio();
    tester.view.resetPhysicalSize();
  });
}
