import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/widgets/mobile_player_controls_layout.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/player/utils/scrub_preview.dart';
import 'package:mangayomi/modules/player/utils/temporary_playback_speed.dart';
import 'package:mangayomi/modules/player/widgets/mobile.dart';
import 'package:mangayomi/modules/player/widgets/play_or_pause_button.dart';
import 'package:mangayomi/modules/player/widgets/stall_card.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/theme_provider.dart';
import 'package:mangayomi/services/screen_brightness.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:media_kit_video/media_kit_video_controls/src/controls/extensions/duration.dart';

import '../../support/test_app.dart';

void main() {
  late _Player player;
  late double brightness, volume;
  late ValueNotifier<BoxFit> fit;

  Future<void> show(
    WidgetTester tester, {
    ValueNotifier<bool>? isLocked,
    ScrubPreview? scrubPreview,
    Size screen = const Size(800, 400),
    PlatformPlayer? mpv,
    Widget over = const SizedBox.shrink(),
  }) async {
    useScreen(tester, screen);
    player = _Player()..platform = mpv;
    fit = ValueNotifier(BoxFit.contain);
    addTearDown(fit.dispose);

    ScreenBrightness.debugSupported = true;
    addTearDown(() => ScreenBrightness.debugSupported = null);
    void answer(String channel, Object? Function(MethodCall call) handler) {
      final messenger = tester.binding.defaultBinaryMessenger;
      final on = MethodChannel(channel);
      messenger.setMockMethodCallHandler(on, (call) async => handler(call));
      addTearDown(() => messenger.setMockMethodCallHandler(on, null));
    }

    answer('com.kodjodevf.mangayomi.screen_brightness', (call) {
      if (call.method == 'set') brightness = call.arguments as double;
      return call.method == 'get' ? brightness : null;
    });
    answer('com.kurenai7968.volume_controller.method', (call) {
      if (call.method == 'setVolume') {
        volume = (call.arguments as Map)['volume'] as double;
      }
      return call.method == 'getVolume' ? volume : null;
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          defaultDoubleTapToSkipLengthStateProvider.overrideWithValue(10),
          useLibassStateProvider.overrideWithValue(true),
          rememberPlayerVolumeStateProvider.overrideWithValue(false),
          rememberPlayerBrightnessStateProvider.overrideWithValue(false),
          darkThemeProvider.overrideWithValue(
            testTheme(brightness: Brightness.dark),
          ),
        ],
        child: testApp(
          Material(
            child: Stack(
              children: [
                MobileControllerWidget(
                  videoController: _Video(player),
                  streamController: _Episodes(),
                  topButtonBarWidget: const SizedBox(),
                  bottomButtonBarWidget: const SizedBox(),
                  videoStatekey: GlobalKey(),
                  chapterMarks: ValueNotifier(const []),
                  revealControls: ValueNotifier(0),
                  openEpisode: (_) {},
                  fit: fit,
                  isLocked: isLocked ?? ValueNotifier(false),
                  scrubPreview: scrubPreview,
                ),
                over,
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  setUp(() => (brightness, volume) = (0.5, 0.5));

  /// A finger's way from [from], in steps as large as a quick swipe's.
  Future<void> swipe(WidgetTester tester, Offset from, Offset way) async {
    final finger = await tester.startGesture(from);
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await finger.moveBy(way / 4);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await finger.up();
    await tester.pump(const Duration(milliseconds: 250));
  }

  final lock = find.byKey(const ValueKey('player-lock'));
  final second = find.byKey(const ValueKey('player-lock-left'));
  final play = find.byType(CustomPlayOrPauseButton);

  Future<void> pass(WidgetTester tester, int milliseconds) async {
    await tester.pump();
    await tester.pump(Duration(milliseconds: milliseconds));
    await tester.pump();
  }

  testWidgets('locking hides all, and a tap brings a padlock up at the middle '
      'of either side', (tester) async {
    final locked = ValueNotifier(false);
    addTearDown(locked.dispose);
    await show(tester, isLocked: locked);
    void amongTheControls() {
      expect(tester.getRect(lock).right, 800 - 16);
      expect(
        tester.getCenter(lock).dy,
        closeTo(tester.getCenter(play).dy, 0.5),
      );
      expect(second, findsNothing);
    }

    amongTheControls();
    expect(tester.getCenter(lock).dy, isNot(closeTo(200, 1)));
    await tester.tap(lock);
    await pass(tester, 100);
    expect(locked.value, isTrue);
    // It goes where it is, and a second tap on it opens nothing.
    amongTheControls();
    expect(lock.hitTestable(), findsNothing);
    expect(play.hitTestable(), findsNothing);
    await pass(tester, 300);
    expect(lock, findsNothing);
    expect(play, findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(lock, findsNothing);

    Future<void> bringUp() async {
      await tester.tapAt(const Offset(400, 200));
      await tester.pump(const Duration(milliseconds: 400));
      await pass(tester, 400);
    }

    await bringUp();
    expect(play, findsNothing);
    expect(tester.getRect(lock).right, 800 - 16);
    expect(tester.getRect(second).left, 16);
    for (final tile in [lock, second]) {
      expect(tester.getCenter(tile).dy, 200);
    }
    expect(find.text('Unlock'), findsNothing);

    // They go again, also while the video is paused.
    player.state = player.state.copyWith(playing: false);
    await tester.pump(const Duration(seconds: 3));
    await pass(tester, 400);
    expect(lock, findsNothing);

    await bringUp();
    await tester.tap(second);
    await pass(tester, 500);
    expect(locked.value, isFalse);
    amongTheControls();
    player.state = player.state.copyWith(playing: true);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('upright the padlock is under the picture, open and locked', (
    tester,
  ) async {
    final locked = ValueNotifier(false);
    addTearDown(locked.dispose);
    await show(tester, isLocked: locked, screen: const Size(400, 800));
    final open = tester.getRect(lock);
    expect(open.center.dx, 200);
    // Of 16:9 in the middle of the screen.
    expect(open.top, closeTo(400 + 400 * 9 / 16 / 2 + 24, 0.5));

    await tester.tap(lock);
    await pass(tester, 500);
    expect(lock, findsNothing);
    await tester.tapAt(const Offset(200, 200));
    await tester.pump(const Duration(milliseconds: 400));
    await pass(tester, 400);
    expect(tester.getRect(lock), open);
    expect(second, findsNothing);

    // A picture as high as the screen has nothing under it: over the offers.
    fit.value = BoxFit.cover;
    await tester.pump();
    expect(tester.getRect(lock).bottom, 800 - PlayerOffers.room - 8);
    await tester.tap(lock);
    await pass(tester, 500);
    expect(locked.value, isFalse);
    expect(play, findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('under a screen reader the controls stay, and the picture says '
      'what a tap does', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final locked = ValueNotifier(false);
    addTearDown(locked.dispose);
    await show(tester, isLocked: locked);
    await tester.pump(const Duration(seconds: 10));
    expect(lock, findsOneWidget);

    tester.semantics.tap(find.semantics.byLabel('Hide controls'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(lock, findsNothing);
    tester.semantics.tap(find.semantics.byLabel('Show controls'));
    await tester.pump(const Duration(seconds: 10));
    expect(lock, findsOneWidget);

    // Locked, the way out is there to be found.
    await pass(tester, 500);
    tester.semantics.tap(find.semantics.byLabel('Lock'));
    await pass(tester, 500);
    expect(locked.value, isTrue);
    tester.semantics.tap(find.semantics.byLabel('Unlock'));
    await pass(tester, 500);
    expect(locked.value, isFalse);
    semantics.dispose();
  });

  testWidgets('subtitles rise only as far as the bar covers the picture', (
    tester,
  ) async {
    final mpv = _Mpv();
    // Upright, the picture ends far above the bar.
    await show(tester, screen: const Size(400, 800), mpv: mpv);
    expect(mpv.subPos, '100');

    // A picture of 800 high reaches the screen's end, the bar 128 of it.
    fit.value = BoxFit.cover;
    await tester.pump();
    expect(mpv.subPos, '84');

    // Turned: 16:9 of 450 high, cut by 25 at either end, and the bar.
    tester.view.physicalSize =
        const Size(800, 400) * tester.view.devicePixelRatio;
    await tester.pump();
    await tester.pump();
    expect(mpv.subPos, '66');

    // The picture's size comes to be known: a square one, of 800 high.
    player.state = player.state.copyWith(width: 720, height: 720);
    _heights.add(720);
    await tester.pump();
    await tester.pump();
    expect(mpv.subPos, '59');
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets("'No internet' stands clear of the padlock and the buttons", (
    tester,
  ) async {
    for (final screen in const [Size(375, 667), Size(667, 375)]) {
      await tester.pumpWidget(const SizedBox());
      await show(tester, screen: screen, over: const OfflineNotice());
      final said = tester.getRect(find.text('No internet'));
      for (final button in [lock, play]) {
        expect(
          said.overlaps(tester.getRect(button)),
          isFalse,
          reason: '$screen',
        );
      }
    }
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a swipe shows the picture of where it is going', (tester) async {
    final preview = ScrubPreview(
      () => (Media('https://host/one.m3u8'), 16 / 9),
      camera: (_, _) => _Camera(),
    );
    addTearDown(preview.dispose);
    await show(tester, scrubPreview: preview);
    player.state = player.state.copyWith(position: const Duration(seconds: 60));
    final finger = await tester.startGesture(const Offset(300, 200));
    for (var i = 0; i < 4; i++) {
      await finger.moveBy(const Offset(40, 0));
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(Image), findsOneWidget);
    await finger.up();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(Image), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a swipe past the start or the end stops there', (tester) async {
    await show(tester);
    const middle = Offset(400, 200);

    player.state = player.state.copyWith(position: const Duration(seconds: 5));
    await swipe(tester, middle, const Offset(-300, 0));
    expect(player.sought, [Duration.zero]);

    player.state = player.state.copyWith(
      position: const Duration(seconds: 1438),
    );
    await swipe(tester, middle, const Offset(300, 0));
    expect(player.sought.last, player.state.duration);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets(
    'a swipe lands where it showed, however long the finger is held',
    (tester) async {
      await show(tester);
      player.state = player.state.copyWith(
        position: const Duration(seconds: 60),
      );
      final finger = await tester.startGesture(const Offset(300, 200));
      for (var i = 0; i < 4; i++) {
        await finger.moveBy(const Offset(40, 0));
        await tester.pump(const Duration(milliseconds: 16));
      }
      String written() => tester
          .widgetList<RichText>(find.byType(RichText))
          .map((text) => text.text.toPlainText())
          .firstWhere((text) => text.contains('  +'));
      final shown = written();

      // The video plays on under the finger.
      player.state = player.state.copyWith(
        position: const Duration(seconds: 70),
      );
      await finger.moveBy(const Offset(0.1, 0));
      await tester.pump();
      expect(written(), shown);
      await finger.up();
      await tester.pump(const Duration(milliseconds: 250));

      final landed = player.sought.single;
      expect(shown, startsWith('${landed.label()}  +'));
      await tester.pump(const Duration(seconds: 4));
    },
  );

  testWidgets('a swipe over a long recording moves no minutes', (tester) async {
    await show(tester);
    player.state = player.state.copyWith(
      duration: const Duration(hours: 12),
      position: const Duration(hours: 1),
    );
    await swipe(tester, const Offset(400, 200), const Offset(300, 0));
    final moved = player.sought.single - const Duration(hours: 1);
    expect(moved, greaterThan(Duration.zero));
    expect(moved, lessThanOrEqualTo(const Duration(seconds: 72)));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a double tap counts though the video stops to load', (
    tester,
  ) async {
    await show(tester);
    player.state = player.state.copyWith(position: const Duration(seconds: 60));
    await tester.tapAt(const Offset(600, 200));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tapAt(const Offset(600, 200));
    await tester.pump(const Duration(milliseconds: 100));
    player.load(true);
    await tester.pump(const Duration(milliseconds: 100));
    player.load(false);
    await tester.pump(const Duration(seconds: 1));
    expect(player.sought, [const Duration(seconds: 70)]);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('the spinner takes play\'s place only where the wait is long', (
    tester,
  ) async {
    await show(tester);
    final spinner = find.byType(CircularProgressIndicator);

    // A skip waits a few milliseconds, which would flicker.
    player.load(true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(spinner, findsNothing);
    player.load(false);
    await tester.pump(const Duration(seconds: 1));
    expect(spinner, findsNothing);

    player.load(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(spinner, findsOneWidget);
    player.load(false);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(spinner, findsNothing);
  });

  testWidgets('a swipe goes on from the brightness and volume there are', (
    tester,
  ) async {
    await show(tester);
    // iOS dimmed the screen, and the phone's buttons turned the sound down.
    (brightness, volume) = (0.2, 0.1);
    await swipe(tester, const Offset(200, 300), const Offset(0, -100));
    // Three of the four steps: the first only tells that it is a swipe.
    expect(brightness, closeTo(0.35, 0.01));
    await swipe(tester, const Offset(600, 300), const Offset(0, -100));
    expect(volume, closeTo(0.25, 0.01));
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a finger held doubles the speed, slid up more, then as before', (
    tester,
  ) async {
    await show(tester);
    player.state = player.state.copyWith(rate: 1.25);
    final finger = await tester.startGesture(const Offset(200, 120));
    await tester.pump(const Duration(seconds: 1));
    await finger.moveBy(const Offset(0, -heldSpeedStepExtent));
    await tester.pump();
    await finger.up();
    await tester.pump();
    expect(player.rates, [2.5, 3.0, 1.25]);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('a screen reader steps the timeline by ten seconds', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await show(tester);
    await tester.pumpAndSettle();

    tester.semantics.increase(find.semantics.byFlag(ui.SemanticsFlag.isSlider));
    await tester.pump();

    expect(player.sought, [const Duration(seconds: 10)]);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });
}

class _Camera implements ScrubCamera {
  @override
  Future<Uint8List?> shot(Duration at) async => base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
    'YPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
  );

  @override
  Future<void> close() async {}
}

class _Video extends Fake implements VideoController {
  _Video(this.player);

  @override
  final Player player;
}

class _Episodes extends Fake implements AnimeStreamController {
  @override
  bool get hasPreviousEpisode => false;
  @override
  bool get hasNextEpisode => true;
}

class _Player extends Fake implements Player {
  final _buffering = StreamController<bool>.broadcast();
  final sought = <Duration>[];
  final rates = <double>[];

  @override
  Future<void> setRate(double rate) async => rates.add(rate);

  void load(bool buffering) => _buffering.add(buffering);

  @override
  PlayerState state = const PlayerState(
    playing: true,
    duration: Duration(minutes: 24),
  );

  @override
  late final PlayerStream stream = _Stream(_buffering.stream);

  @override
  PlatformPlayer? platform;

  @override
  Future<void> seek(Duration duration) async => sought.add(duration);

  @override
  Future<void> playOrPause() async {}
}

class _Stream extends Fake implements PlayerStream {
  _Stream(this.buffering);

  @override
  final Stream<bool> buffering;
  @override
  final Stream<bool> playing = const Stream.empty();
  @override
  final Stream<Duration> position = const Stream.empty();
  @override
  final Stream<Duration> duration = const Stream.empty();
  @override
  final Stream<Duration> buffer = const Stream.empty();
  @override
  Stream<int?> get width => const Stream.empty();
  @override
  Stream<int?> get height => _heights.stream;
}

/// mpv, which draws subtitles into the picture.
class _Mpv extends Fake implements NativePlayer {
  String? subPos;

  @override
  Future<void> setProperty(
    String property,
    String value, {
    bool waitForInitialization = true,
  }) async {
    if (property == 'sub-pos') subPos = value;
  }
}

final _heights = StreamController<int?>.broadcast();
