import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/anime/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/anime/widgets/mobile.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/screen_brightness.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

void main() {
  late _Player player;
  late double brightness, volume;

  Future<void> show(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    player = _Player();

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
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Material(
            child: MobileControllerWidget(
              videoController: _Video(player),
              streamController: _Episodes(),
              topButtonBarWidget: const SizedBox(),
              bottomButtonBarWidget: const SizedBox(),
              videoStatekey: GlobalKey(),
              chapterMarks: ValueNotifier(const []),
              revealControls: ValueNotifier(0),
              openEpisode: (_) {},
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

  void load(bool buffering) => _buffering.add(buffering);

  @override
  PlayerState state = const PlayerState(
    playing: true,
    duration: Duration(minutes: 24),
  );

  @override
  late final PlayerStream stream = _Stream(_buffering.stream);

  @override
  PlatformPlayer? get platform => null;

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
}
