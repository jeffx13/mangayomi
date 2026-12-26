import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/player/widgets/player_title.dart';
import 'package:mangayomi/modules/player/widgets/settings/settings_rows.dart';
import 'package:mangayomi/modules/player/widgets/book_chapters.dart';
import 'package:mangayomi/modules/player/mixins/anime_playback_failure_mixin.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/modules/player/anime_stream_page.dart';
import 'package:mangayomi/modules/cast/anime_cast_mixin.dart';
import 'package:mangayomi/modules/cast/cast_controller.dart';
import 'package:mangayomi/modules/cast/cast_platform.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/player/mixins/anime_mpv_bridge_mixin.dart';
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/widgets/gesture_hint_overlay.dart';
import 'package:mangayomi/modules/player/widgets/player_notices.dart';
import 'package:mangayomi/modules/player/widgets/danmaku_layer.dart';
import 'package:mangayomi/modules/player/widgets/playback_failure_card.dart';
import 'package:mangayomi/modules/player/widgets/player_overlay_surface.dart';
import 'package:mangayomi/modules/player/widgets/sound_page.dart';
import 'package:mangayomi/modules/player/widgets/temporary_playback_speed_selector.dart';
import 'package:mangayomi/modules/widgets/sleep_panel.dart';
import 'package:mangayomi/modules/widgets/speed_panel.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart' hide Track;
import 'package:media_kit_video/media_kit_video.dart' as mkv;
import 'package:shiori/shiori.dart';

import '../../support/player_page.dart';
import '../../support/shots.dart';
import '../../support/test_app.dart';

/// Every way the app asked for the screen to stand.
List<List<Object?>> _orientations(WidgetTester tester) {
  final asked = <List<Object?>>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'SystemChrome.setPreferredOrientations') {
        asked.add(call.arguments as List<Object?>);
      }
      return null;
    },
  );
  return asked;
}

void main() {
  setUpAll(initPlayerPageTests);

  testWidgets('an episode that ends is marked and the next one opens', (
    tester,
  ) async {
    final page = await PlayerPage.open(tester);
    expect(page.mpv.opened, ['https://v.test/1']);

    page.mpv.plays(const Duration(minutes: 24));
    await page.settle();
    page.mpv.ends();
    await page.until(() => page.players.length == 2);
    await page.until(() => page.mpv.opened.isNotEmpty);

    expect(page.mpv.opened, ['https://v.test/2']);
    // Asked for in advance, and its page took that answer.
    expect(page.asked, [1, 2]);
    expect(page.saved(1).isRead, isTrue);
    expect(page.saved(2).isRead, isNot(isTrue));
    await page.close();
  });

  testWidgets('on a computer two quick clicks are two for a button and the '
      'full screen for the picture', (tester) async {
    useScreen(tester, const Size(1280, 720));
    final window = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('window_manager'),
      (call) async {
        if (call.method == 'setFullScreen') window.add(call.arguments);
        return false;
      },
    );
    final page = await PlayerPage.open(
      tester,
      platform: TargetPlatform.windows,
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    window.clear();
    Future<void> clickTwice(Offset at) async {
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 150));
      await tester.tapAt(at, kind: PointerDeviceKind.mouse);
      await page.settle();
    }

    await clickTwice(tester.getCenter(find.byType(AnimatedIcon)));
    expect(page.mpv.toggled, 2);
    expect(window, isEmpty);

    await clickTwice(const Offset(640, 300));
    expect(page.mpv.toggled, 2);
    expect(window, hasLength(1));
    await page.close();
  });

  testWidgets('a failed video keeps the bar up and takes the buttons under '
      'the card away', (tester) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    // Faded by itself.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    final host =
        tester.state(find.byType(AnimeStreamPage)) as AnimePlaybackFailureMixin;
    host.playbackFailure.value = (
      reason: 'gone',
      said: 'gone',
      retry: () {},
      other: null,
      playOther: null,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(BackButtonIcon).hitTestable(), findsOneWidget);
    expect(find.byType(AnimatedIcon).hitTestable(), findsNothing);
    expect(find.byTooltip('Next episode').hitTestable(), findsNothing);
    await page.close();
  });

  testWidgets('the gesture guide is shown without the controls under it', (
    tester,
  ) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(tester);
    page.mpv.plays(const Duration(minutes: 1));
    page.mpv.has(
      const Tracks(video: [VideoTrack('1', null, null, w: 1920, h: 1080)]),
    );
    await page.settle();
    expect(find.byType(GestureHintOverlay), findsOneWidget);
    expect(find.byType(AnimatedIcon), findsNothing);

    await tester.tapAt(const Offset(200, 400));
    await page.settle();
    expect(find.byType(GestureHintOverlay), findsNothing);
    expect(find.byType(AnimatedIcon), findsOneWidget);
    await page.close();
  });

  testWidgets('the count to the next episode never stands at 0', (
    tester,
  ) async {
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
    );
    page.mpv.plays(const Duration(minutes: 23, seconds: 59, milliseconds: 600));
    await page.settle();
    expect(find.text('Next in 1 s'), findsOneWidget);

    await page.away();
    page.holdVideos();
    page.mpv.ends();
    await page.settle();
    await page.back();
    expect(find.textContaining('Next episode in'), findsNothing);
    await page.close();
  });

  testWidgets('a download ending leaves the screen on under a video', (
    tester,
  ) async {
    final screen = <bool>[];
    final apply = KeepAwake.apply;
    KeepAwake.apply = (on) async => screen.add(on);
    addTearDown(() => KeepAwake.apply = apply);
    final page = await PlayerPage.open(tester);
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();

    KeepAwake.hold(KeepAwake.downloading);
    KeepAwake.release(KeepAwake.downloading);
    expect(screen.last, isTrue);

    await page.close();
    expect(screen.last, isFalse);
  });

  testWidgets('with the app hidden it goes on in the same player', (
    tester,
  ) async {
    final page = await PlayerPage.open(tester);
    page.mpv.plays(const Duration(minutes: 1));
    await page.away();
    page.mpv.plays(const Duration(minutes: 24));
    await page.settle();
    page.mpv.ends();
    await page.until(() => page.mpv.opened.length == 2);

    expect(page.players, hasLength(1));
    expect(page.mpv.opened, ['https://v.test/1', 'https://v.test/2']);
    expect(page.saved(1).isRead, isTrue);
    expect(page.searched, [1, 2]);

    // Back in front, the next one is saved as itself from then on.
    await page.back();
    page.mpv.plays(const Duration(minutes: 3));
    await page.settle();
    await page.leave();
    expect(page.saved(2).lastPageRead, '180000');
    await page.close();
  });

  testWidgets("an opening is skipped by the TV's place while casting", (
    tester,
  ) async {
    final page = await PlayerPage.open(
      tester,
      settings: Settings()
        ..enableAutoSkip = true
        ..enableAniSkip = false,
    );
    SeriesPicks.of(1).skipOpening = true;
    page.mpv.plays(const Duration(minutes: 20));
    await page.settle();
    final host = tester.state(find.byType(AnimeStreamPage)) as CastHost;
    page.mpv.seeks.clear();

    host.castAt(
      const CastStatus(position: Duration(seconds: 30), playing: true),
    );
    await page.settle();

    expect(page.mpv.seeks, [const Duration(seconds: 85)]);
    await page.close();
  });

  testWidgets('a next episode that fails while casting keeps the cast', (
    tester,
  ) async {
    CastPlatform.debugSupported = true;
    addTearDown(() => CastPlatform.debugSupported = null);
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(CastPlatform.channel, (call) async {
      // The TV answers as soon as it is told what to load.
      if (call.method == 'load') {
        Timer.run(
          () => messenger.handlePlatformMessage(
            CastPlatform.channel.name,
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall('playback', {
                'position': 60,
                'playing': true,
                'buffering': false,
                'external': true,
                'ready': true,
              }),
            ),
            null,
          ),
        );
      }
      return null;
    });
    final page = await PlayerPage.open(
      tester,
      videos: (episode) => episode.id == 2
          ? throw 'The source is down.'
          : PlayerPage.oneVideo(episode),
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    final state = tester.state(find.byType(AnimeStreamPage));
    final cast = (state as AnimeCastMixin).cast;
    unawaited(cast.startAirPlay('TV'));
    await page.settle();

    state.castNext();
    await page.until(() => page.asked.contains(2));
    await page.settle();

    expect(cast.active, isTrue);
    expect(page.players, hasLength(1));
    unawaited(cast.stop(resume: false));
    await page.settle();
    await page.close();
  });

  testWidgets('a subtitle picked for the TV is the choice for the series', (
    tester,
  ) async {
    final page = await PlayerPage.open(
      tester,
      videos: (episode) => [
        Video(
          'https://v.test/${episode.id}',
          '1080p',
          '',
          subtitles: [
            for (final name in ['English', 'Chinese'])
              vid.Track(file: 'https://v.test/$name.vtt', label: name),
          ],
        ),
      ],
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    final host = tester.state(find.byType(AnimeStreamPage)) as CastHost;
    final source = await host.castSource();
    host.castSubtitlePicked(
      source.subtitles.indexWhere((s) => s.$1 == 'Chinese'),
    );
    expect(SeriesPicks.of(1).subtitle!.title, 'Chinese');
    expect((await host.castSource()).subtitle, 1);

    host.castSubtitlePicked(null);
    expect(SeriesPicks.of(1).subtitle!.off, isTrue);
    expect((await host.castSource()).subtitle, isNull);
    await page.close();
  });

  testWidgets('N on a tablet\'s keyboard opens the next episode', (
    tester,
  ) async {
    final page = await PlayerPage.open(tester);
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await page.until(() => page.players.length == 2);
    await page.until(() => page.mpv.opened.isNotEmpty);

    expect(page.mpv.opened, ['https://v.test/2']);
    await page.close();
  });

  testWidgets('the next episode stays on the server switched to', (
    tester,
  ) async {
    final page = await PlayerPage.open(
      tester,
      videos: (episode) => [
        for (final name in ['Kwik', 'Vid'])
          Video('https://v.test/${episode.id}/$name', '$name 1080p', ''),
      ],
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    final host =
        tester.state(find.byType(AnimeStreamPage)) as AnimePlaybackFailureMixin;
    host.playServer(Video('https://v.test/1/Vid', 'Vid 1080p', ''));
    await page.settle();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyN);
    await page.until(() => page.players.length == 2);
    await page.until(() => page.mpv.opened.isNotEmpty);

    expect(page.mpv.opened, ['https://v.test/2/Vid']);
    await page.close();
    expect(SeriesPicks.of(1).heldServer, isNull);
  });

  testWidgets('another server goes on where this one was, with the subtitle', (
    tester,
  ) async {
    const at = Duration(minutes: 12);
    // Streams, which are looked through for ads before they open.
    Video server(String name) => Video(
      'https://v.test/$name.m3u8',
      '$name 1080p',
      '',
      subtitles: [vid.Track(file: 'https://v.test/en.vtt', label: 'English')],
    );
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
      videos: (_) => [server('Kwik'), server('Vid')],
    );
    page.mpv.plays(at);
    await page.settle();
    final host =
        tester.state(find.byType(AnimeStreamPage)) as AnimePlaybackFailureMixin;

    host.playServer(server('Vid'));
    await page.until(() => page.mpv.opened.length == 2);

    expect(page.mpv.opened.last, 'https://v.test/Vid.m3u8');
    expect(page.mpv.starts.last, at);
    await page.settle();
    expect(page.mpv.dropped, isEmpty);
    expect(page.mpv.state.track.subtitle.title, 'English');
    await page.close();
  });

  testWidgets('a source that fails on being asked again keeps the player', (
    tester,
  ) async {
    var answers = 0;
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
      videos: (episode) {
        if (++answers > 1) throw Exception('the source is down');
        return [
          for (final name in ['Kwik', 'Vid'])
            Video('https://v.test/${episode.id}/$name', '$name 1080p', ''),
        ];
      },
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    // Breaks off, which has the videos asked for again.
    page.mpv.ends();
    await page.until(
      () => find.byType(PlaybackFailureCard).evaluate().isNotEmpty,
    );

    expect(find.byType(AnimeStreamPage), findsOneWidget);
    expect(find.text('Vid 1080p'), findsOneWidget);
    await page.settle();
    final asked = answers;
    await tester.tap(find.text('Retry'));
    await page.settle();
    expect(answers, greaterThan(asked));
    expect(find.byType(PlaybackFailureCard), findsOneWidget);
    await page.close();
  });

  testWidgets('the bar names its buttons, and Settings holds what is not in '
      'it', (tester) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
      videos: (episode) => [
        for (final name in ['1080p', '720p'])
          Video('https://v.test/${episode.id}/$name', name, ''),
      ],
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();

    final names = ['Skip', 'Subtitle', 'Speed', 'Settings', 'Rotate'];
    for (final name in [...names, '+85', '1×']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(find.text('Quality'), findsNothing);

    await tester.tap(find.text('+85'));
    await page.settle();
    expect(page.mpv.seeks.last, const Duration(minutes: 1, seconds: 85));
    await tester.longPress(find.text('+85'));
    await page.settle();
    expect(find.text('Skip button jumps'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await page.settle();

    expect(find.byTooltip('More'), findsNothing);
    await tester.tap(find.text('Settings'));
    await page.settle();
    for (final name in ['Quality', 'Audio', 'Fit', 'Sleep timer']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    await tester.ensureVisible(find.text('Buttons in the bar'));
    await tester.tap(find.text('Buttons in the bar'));
    await page.settle();
    expect(find.text('Names under the buttons'), findsOneWidget);
    await page.close();
  });

  testWidgets('a video plays on under the panels over its bar', (tester) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
      videos: (episode) => [
        Video(
          'https://v.test/${episode.id}',
          '1080p',
          '',
          subtitles: [
            vid.Track(file: 'https://v.test/en.vtt', label: 'English'),
          ],
        ),
      ],
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();

    await tester.tap(find.text('Speed'));
    await page.settle();
    await tester.tap(find.byTooltip('Increase'));
    await tester.pump(const Duration(seconds: 10));
    expect((page.mpv.state.rate, page.mpv.state.playing), (1.1, true));
    // The bar stays under it, however long nothing is tapped.
    expect(find.text('1.1×'), findsNWidgets(2));
    await tester.tapAt(const Offset(200, 100));
    await page.settle();
    expect(find.byType(SpeedPanel), findsNothing);

    await tester.tap(find.text('Subtitle'));
    await page.settle();
    expect(find.text('Timing'), findsOneWidget);
    // The first line's; the second line's row says Off too.
    await tester.tap(find.text('Off').first);
    await page.settle();
    await tester.tap(find.text('Subtitle'));
    await page.settle();
    expect(find.text('Timing'), findsNothing);

    await tester.tap(find.text('English'));
    await page.settle();
    await tester.tap(find.text('Subtitle'));
    await page.settle();
    await tester.tap(find.text('Timing'));
    await page.settle();
    expect(find.text('Subtitle timing'), findsOneWidget);
    expect(page.mpv.state.playing, isTrue);
    await page.close();
  });

  testWidgets('a video plays on beside the panel of its filters, which gives '
      'the picture room', (tester) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    final whole = tester.getSize(find.byType(mkv.Video));

    await tester.tap(find.text('Settings'));
    await page.settle();
    await tester.tap(find.text('Video filters'));
    await page.settle();
    expect(find.byType(Slider).hitTestable(), findsWidgets);
    expect(page.mpv.state.playing, isTrue);
    expect(
      tester.getSize(find.byType(mkv.Video)).height,
      lessThan(whole.height),
    );
    expect(find.byType(AnimatedIcon).hitTestable(), findsNothing);

    await tester.tap(find.byTooltip('Close'));
    await page.settle();
    expect(tester.getSize(find.byType(mkv.Video)), whole);
    await page.close();
  });

  testWidgets('a video that loads says so, and after a while names the other '
      'servers', (tester) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
      videos: (episode) => [
        Video('https://v.test/${episode.id}', 'A', ''),
        Video('https://w.test/${episode.id}', 'B', ''),
      ],
    );
    page.mpv.plays(const Duration(minutes: 1));
    page.mpv.waits(true);
    Future<void> seconds(int count) async {
      for (var i = 0; i < count; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
    }

    await seconds(5);
    expect(find.text('Loading'), findsOneWidget);
    expect(find.text('Try another server'), findsNothing);
    await seconds(12);
    expect(find.text('Try another server'), findsOneWidget);

    page.mpv.waits(false);
    await page.settle();
    expect(find.text('Loading'), findsNothing);
    await page.close();
  });

  testWidgets('a swipe pulled up seeks nowhere, and a pinch fills the screen '
      'and fits again', (tester) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();

    final swipe = await tester.startGesture(const Offset(100, 300));
    await swipe.moveBy(const Offset(60, 0));
    await swipe.moveBy(const Offset(20, 0));
    await swipe.moveBy(const Offset(40, -100));
    await tester.pump();
    expect(find.text('Release to cancel'), findsOneWidget);
    await swipe.up();
    await page.settle();
    expect(page.mpv.seeks, isEmpty);

    final picture = find.descendant(
      of: find.byType(mkv.Video),
      matching: find.byType(FittedBox),
    );
    BoxFit fit() => tester.widget<FittedBox>(picture.first).fit;
    Future<void> pinch(double from, double to) async {
      final a = await tester.startGesture(Offset(196 - from, 300), pointer: 7);
      final b = await tester.startGesture(Offset(196 + from, 300), pointer: 8);
      await a.moveTo(Offset(196 - to, 300));
      await b.moveTo(Offset(196 + to, 300));
      await a.up();
      await b.up();
      await page.settle();
    }

    await pinch(30, 130);
    expect(fit(), BoxFit.cover);
    await pinch(130, 30);
    expect(fit(), BoxFit.contain);
    expect(page.mpv.seeks, isEmpty);
    await page.close();
  });

  testWidgets('a tap on the moon starts the time it had last, and tells when '
      'the book stops', (tester) async {
    useScreen(tester, const Size(393, 852));
    var now = DateTime(2026, 1, 1, 23);
    playerClock = () => now;
    addTearDown(() => playerClock = DateTime.now);
    final page = await PlayerPage.open(
      tester,
      settings: Settings()
        ..playerGestureHintSeen = true
        ..sleepMinutes = 45,
    );
    page.mpv.has(const Tracks(video: [], audio: [AudioTrack('1', null, null)]));
    page.mpv.plays(
      const Duration(minutes: 1),
      length: const Duration(hours: 2),
    );
    await page.settle();
    expect(find.text('45'), findsOneWidget);

    await tester.tap(find.text('Sleep'));
    await page.settle();
    expect(playerSleep.value?.length, const Duration(minutes: 45));
    final panel = find.byType(SleepPanel);
    Finder said(String text) =>
        find.descendant(of: panel, matching: find.text(text));
    for (final text in ['Time left', 'Set for', 'Stops at', '45 min']) {
      expect(said(text), findsWidgets, reason: text);
    }
    expect(said('11:45\u00a0PM'), findsOneWidget);
    // Off and on again, and to the end of the file.
    await tester.tap(find.descendant(of: panel, matching: find.byType(Switch)));
    await tester.pump();
    expect(playerSleep.value, isNull);
    await tester.tap(said('this file'));
    await page.settle();
    expect(playerSleep.value?.end, SleepEnd.file);
    expect(said('1 file'), findsOneWidget);
    expect(said('12:59\u00a0AM'), findsOneWidget);
    await tester.tapAt(const Offset(200, 100));
    await page.settle();

    await tester.tap(find.text('Sleep'));
    await page.settle();
    expect(playerSleep.value?.end, SleepEnd.file, reason: 'it runs already');
    for (var i = 0; i < 2; i++) {
      await tester.tap(
        find.descendant(of: panel, matching: find.byType(Switch)),
      );
      await tester.pump();
    }
    expect(playerSleep.value?.length, const Duration(minutes: 45));
    await tester.tapAt(const Offset(200, 100));
    await page.settle();

    // It stops the book, remembers where it was set and is set again by
    // whoever is still awake.
    page.mpv.plays(const Duration(minutes: 46));
    await tester.pump(const Duration(minutes: 45));
    expect((page.mpv.state.playing, playerSleep.value), (false, null));
    final slept = SeriesPicks.of(1).slept!;
    expect((slept.file, slept.at), (1, const Duration(minutes: 1)));
    now = now.add(const Duration(minutes: 1));
    await page.mpv.play();
    await tester.pump();
    expect(playerSleep.value?.length, const Duration(minutes: 45));
    expect(SeriesPicks.of(1).slept, isNull);
    // The message about it goes.
    await tester.pump(const Duration(seconds: 11));
    await page.close();
  });

  testWidgets('a file named as sound opens as sound, and nothing turns', (
    tester,
  ) async {
    final asked = _orientations(tester);
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      picture: false,
      settings: Settings()..fullScreenPlayer = true,
      videos: (episode) => [
        Video('https://v.test/${episode.id}.mp3?sig=1', '1080p', ''),
      ],
    );
    expect(find.byType(SoundPage), findsOneWidget);
    expect(asked.where((o) => o.length == 2), isEmpty, reason: '$asked');
    expect(find.byType(GestureHintOverlay), findsNothing);
    await page.close();
  });

  testWidgets('a file nothing tells of waits, neither as video nor as sound, '
      'and the next one opens as the last was', (tester) async {
    final asked = _orientations(tester);
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      picture: false,
      settings: Settings()..fullScreenPlayer = true,
    );
    expect(find.byType(PlayerWaiting), findsOneWidget);
    expect(find.byType(SoundPage), findsNothing);
    expect(find.text('Speed'), findsNothing);
    // One that takes long can be given another server.
    await tester.pump(const Duration(seconds: 3));
    expect(find.byType(PlayerWaiting), findsNothing);
    expect(asked, isEmpty);

    page.mpv.has(soundTracks);
    await page.settle();
    expect(find.byType(SoundPage), findsOneWidget);
    expect(find.byType(PlayerWaiting), findsNothing);
    expect(asked.where((o) => o.length == 2), isEmpty, reason: '$asked');
    await page.leave(paused: true);

    unawaited(page.router.push('/animePlayerView', extra: 2));
    await page.until(() => page.players.length == 2);
    expect(find.byType(SoundPage), findsOneWidget);
    await page.close();
  });

  List<Video> mp3(Chapter episode) => [
    Video('https://v.test/${episode.id}.mp3', 'mp3', ''),
  ];

  testWidgets('a title known for sound opens on its page, which stays as it is '
      'when the player comes', (tester) async {
    useScreen(tester, const Size(393, 852));
    await tester.runAsync(loadShotFonts);
    final page = await PlayerPage.open(
      tester,
      videos: mp3,
      picture: false,
      seed: () => isar.chapters.putSync(
        isar.chapters.getSync(2)!
          ..lastPageRead = '600000'
          ..duration = '1440000',
      ),
    );
    page.mpv.has(soundTracks);
    await page.leave(paused: true);

    final answer = page.holdVideos();
    unawaited(page.router.push('/animePlayerView', extra: 2));
    await page.settle();
    expect(find.byType(SoundPageOpening), findsOneWidget);
    expect(find.byType(PlayerBuffering), findsOneWidget);
    // Where it was left, before and after there is a player to say so.
    expect(find.text('10:00'), findsOneWidget);
    expect(find.textContaining('14 min left'), findsOneWidget);
    List<Rect> places() => [
      tester.getRect(find.byType(BackButtonIcon)),
      tester.getRect(find.text('Episode 2')),
      tester.getRect(find.byType(Slider)),
    ];
    final before = places();

    answer();
    await page.until(() => page.players.length == 2);
    await page.settle();
    expect(find.byType(SoundPageOpening), findsNothing);
    expect(find.text('Speed'), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);
    expect(places(), before);
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    expect(find.textContaining('23 min left'), findsOneWidget);
    expect(places(), before);
    await page.close();
  });

  testWidgets("a book's next file opens in the same player, at its beginning "
      'where it went on by itself', (tester) async {
    final page = await PlayerPage.open(
      tester,
      videos: mp3,
      picture: false,
      seed: () => isar.chapters.putSync(
        isar.chapters.getSync(2)!..lastPageRead = '600000',
      ),
    );
    page.mpv.plays(const Duration(minutes: 24));
    await page.settle();
    page.mpv.ends();
    await page.until(() => page.mpv.opened.length == 2);

    expect(page.players, hasLength(1));
    expect(page.mpv.opened.last, 'https://v.test/2.mp3');
    expect(page.mpv.state.position, Duration.zero);
    expect(page.mpv.starts.last, isNull);
    expect(find.byType(SoundPage), findsOneWidget);

    // Picked by the button, it opens at its place.
    page.mpv.plays(const Duration(minutes: 2));
    await page.settle();
    final mpv =
        tester.state(find.byType(AnimeStreamPage)) as AnimeMpvBridgeMixin;
    await tester.tap(find.byIcon(Symbols.skip_previous_rounded));
    await page.until(() => page.mpv.opened.length == 3);
    expect(page.players, hasLength(1));
    expect(mpv.mpvBridgePlayer.state.playing, isTrue);
    await page.close();
  });

  testWidgets('Play after a file that ended and stayed goes on to the next', (
    tester,
  ) async {
    final page = await PlayerPage.open(
      tester,
      videos: mp3,
      picture: false,
      settings: Settings()..autoPlayNextFile = false,
    );
    page.mpv.plays(const Duration(minutes: 24));
    await page.settle();
    page.mpv.ends();
    await page.settle();
    expect(page.mpv.opened, hasLength(1));

    final mpv =
        tester.state(find.byType(AnimeStreamPage)) as AnimeMpvBridgeMixin;
    await mpv.mpvBridgePlayer.playOrPause();
    await page.until(() => page.mpv.opened.length == 2);
    expect(page.mpv.opened.last, 'https://v.test/2.mp3');
    expect(page.saved(1).isRead, isTrue);
    await page.close();
  });

  testWidgets('a file of sound keeps the clock and battery, also after a '
      'double tap; a video hides them', (tester) async {
    useScreen(tester, const Size(393, 852));
    // The last word on the system's bars: whether they show.
    bool? shown;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setEnabledSystemUIOverlays') {
          shown = (call.arguments as List).isNotEmpty;
        } else if (call.method == 'SystemChrome.setEnabledSystemUIMode') {
          shown = false;
        }
        return null;
      },
    );
    final page = await PlayerPage.open(
      tester,
      picture: false,
      settings: Settings()
        ..playerGestureHintSeen = true
        ..useLibass = false,
    );
    // Nothing tells of the file yet, which is taken for a video.
    expect(shown, isFalse);
    page.mpv.has(const Tracks(video: [], audio: [AudioTrack('1', null, null)]));
    page.mpv.plays(const Duration(minutes: 5));
    await page.settle();
    expect(shown, isTrue);
    expect(
      tester
          .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find
                .ancestor(
                  of: find.byType(Slider),
                  matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
                )
                .first,
          )
          .value,
      SystemUiOverlayStyle.light,
    );

    const left = Offset(20, 250);
    await tester.tapAt(left);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(left);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 2));
    await page.settle();
    expect(page.mpv.seeks, isNotEmpty);
    expect(shown, isTrue);
    await tester.pump(const Duration(seconds: 10));
    await page.close();
  });

  testWidgets("a book goes on by itself while videos' autoplay is off, and "
      'its settings switch its own', (tester) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      videos: mp3,
      picture: false,
      settings: Settings()
        ..playerGestureHintSeen = true
        ..autoPlayNextEpisode = false,
    );
    page.mpv.has(const Tracks(video: [], audio: [AudioTrack('1', null, null)]));
    page.mpv.plays(const Duration(minutes: 24));
    await page.settle();
    page.mpv.ends();
    await page.until(() => page.mpv.opened.length == 2);

    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    await tester.tap(find.text('Settings'));
    await page.settle();
    await tester.tap(find.text('Play the next file automatically'));
    await page.settle();
    final settings = isar.settings.getSync(227)!;
    expect(
      (settings.autoPlayNextFile, settings.autoPlayNextEpisode),
      (false, false),
    );
    await page.close();
  });

  testWidgets('a next file that does not come is said, on the lock screen '
      'too, and the book stays where it ended', (tester) async {
    var there = false;
    final page = await PlayerPage.open(
      tester,
      picture: false,
      videos: (episode) => episode.id == 2 && !there
          ? throw 'The file is not in “Books”.'
          : mp3(episode),
    );
    final shown = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.kodjodevf.mangayomi.now_playing'),
      (call) async {
        if (call.method == 'update') {
          shown.add((call.arguments as Map)['title']);
        }
        return null;
      },
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.away();
    await tester.pump(const Duration(seconds: 2));
    page.mpv.plays(const Duration(minutes: 24));
    await page.settle();
    page.mpv.ends();
    await page.until(() => shown.lastOrNull == 'The file is not in “Books”.');

    expect(page.mpv.opened, ['https://v.test/1.mp3']);
    await page.back();
    expect(find.text('The file is not in “Books”.'), findsOneWidget);
    expect(page.players, hasLength(1));

    // Play asks for it again instead of starting the ended one over.
    there = true;
    final mpv =
        tester.state(find.byType(AnimeStreamPage)) as AnimeMpvBridgeMixin;
    await mpv.mpvBridgePlayer.playOrPause();
    await page.until(() => page.mpv.opened.length == 2);
    expect(page.mpv.opened.last, 'https://v.test/2.mp3');
    expect(find.text('The file is not in “Books”.'), findsNothing);
    await page.close();
  });

  testWidgets('a next file asked for without a network comes with it', (
    tester,
  ) async {
    var online = false;
    final page = await PlayerPage.open(
      tester,
      picture: false,
      videos: (episode) => episode.id == 2 && !online
          ? throw 'ClientException: Failed host lookup'
          : mp3(episode),
    );
    page.connections = const ['none'];
    page.mpv.plays(const Duration(minutes: 24));
    await page.settle();
    page.mpv.ends();
    await page.until(() => find.text('No internet').evaluate().isNotEmpty);
    expect(page.mpv.opened, hasLength(1));

    online = true;
    await page.connect();
    await page.until(() => page.mpv.opened.length == 2);
    expect(page.mpv.opened.last, 'https://v.test/2.mp3');
    await page.close();
  });

  testWidgets("the name at the top leads to the title's page, and leaves the "
      'player', (tester) async {
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
    );
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    await tester.tap(find.byType(PlayerTitle));
    await page.until(() => find.text('Page of 1').evaluate().isNotEmpty);
    await page.settle();
    expect(find.byType(AnimeStreamPage), findsNothing);
    expect(page.saved(1).lastPageRead, '60000');
    await page.close();
  });

  testWidgets('a file of sound has a page of its own, which stays', (
    tester,
  ) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..playerGestureHintSeen = true,
    );
    final spoken = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.kodjodevf.mangayomi.now_playing'),
      (call) async {
        if (call.method == 'update') {
          spoken.add((call.arguments as Map)['sound']);
        }
        return null;
      },
    );
    page.mpv.has(const Tracks(video: [], audio: [AudioTrack('1', null, null)]));
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    await tester.pump(const Duration(seconds: 10));
    // The phone is told, for the voice of a map to pause it.
    expect(spoken.last, isTrue);

    expect(find.byType(SoundPage), findsOneWidget);
    for (final name in ['Chapters', 'Speed', 'Sleep', 'Lock', 'Settings']) {
      expect(find.text(name), findsOneWidget, reason: name);
    }
    expect(find.text('Subtitle'), findsNothing);
    // Its subtitles show on the page, which hides what lies under it.
    page.mpv.reads('The wind rose.');
    await tester.pump();
    await tester.pump();
    expect(
      find.descendant(
        of: find.byType(SoundPage),
        matching: find.text('The wind rose.'),
      ),
      findsOneWidget,
    );
    for (final time in ['1:00', '23 min left in this file', '−23:00']) {
      expect(find.text(time), findsOneWidget, reason: time);
    }
    // It plays on under the panel for its speed.
    await tester.tap(find.text('Speed'));
    await page.settle();
    expect(page.mpv.state.playing, isTrue);
    final panel = find.byType(SpeedPanel);
    Slider slider() => tester.widget<Slider>(
      find.descendant(of: panel, matching: find.byType(Slider)),
    );
    expect((slider().min, slider().max), (0.5, 3));
    slider().onChanged!(1.6500001);
    slider().onChangeEnd!(1.6500001);
    await page.settle();
    expect(page.mpv.state.rate, 1.7);
    await tester.tap(find.byTooltip('Reset: 1×'));
    await page.settle();
    expect(page.mpv.state.rate, 1);
    // Its own settings, in its place.
    await tester.tap(find.byTooltip('Speed slider'));
    await page.settle();
    await tester.tap(find.byTooltip('Step: Increase'));
    await tester.tap(find.byTooltip('Fastest: Increase'));
    await tester.pump();
    await tester.tap(find.byTooltip('Back').last);
    await page.settle();
    expect(slider().max, 3.5);
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byTooltip('Increase'));
      await tester.pump();
    }
    await page.settle();
    expect(page.mpv.state.rate, 2);
    // Half as long to listen to at twice the speed.
    expect(find.text('12 min left in this file'), findsOneWidget);
    await tester.tapAt(const Offset(200, 100));
    await page.settle();

    // Held, the bar says twice the speed; what is left stays as it was.
    final finger = await tester.startGesture(const Offset(200, 250));
    await tester.pump(const Duration(seconds: 1));
    expect(page.mpv.state.rate, 4);
    expect(find.text('4×'), findsOneWidget);
    expect(find.byType(TemporaryPlaybackSpeedSelector), findsNothing);
    expect(find.text('12 min left in this file'), findsOneWidget);
    await finger.up();
    await page.settle();
    expect(page.mpv.state.rate, 2);
    expect(find.text('2×'), findsOneWidget);
    // Without a picture there is nothing to fit or to filter.
    await tester.tap(find.text('Settings'));
    await page.settle();
    for (final name in [
      'Speed',
      'Sleep',
      'Lock',
      'Back and forward',
      'Openings and endings',
      'Play the next file automatically',
      'Buttons in the bar',
    ]) {
      // The bar under the sheet names speed too.
      expect(find.text(name), findsWidgets, reason: name);
    }
    for (final name in ['Fit', 'Video filters', 'Subtitle', 'More settings']) {
      expect(find.text(name), findsNothing, reason: name);
    }
    page.router.pop();
    await page.settle();

    // The one list: the files of the title, even before a file has chapters.
    await tester.tap(find.text('Chapters'));
    await page.settle();
    expect(find.byType(BookChapters), findsOneWidget);
    expect(find.text('Episode 2'), findsOneWidget);
    await tester.tap(find.text('Episode 2'));
    await page.until(() => page.mpv.opened.length == 2);
    expect(page.players, hasLength(1));
    page.mpv.has(const Tracks(video: [], audio: [AudioTrack('1', null, null)]));
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    await tester.pump(const Duration(seconds: 10));

    // Nothing to show or hide, for a screen reader either.
    expect(find.bySemanticsLabel('Hide controls'), findsNothing);

    // Playing on into the next chapter leaves the dragged one under the finger.
    final mpv =
        tester.state(find.byType(AnimeStreamPage)) as AnimeMpvBridgeMixin;
    mpv.mpvChapterMarks.value = const [('Harbor', 0), ('Open Sea', 75000)];
    mpv.mpvCurrentChapterMark.value = 0;
    await tester.pump();
    expect(find.text('−0:15'), findsOneWidget);
    final drag = await tester.startGesture(
      tester.getCenter(find.byType(Slider)),
    );
    await drag.moveBy(const Offset(20, 0));
    page.mpv.plays(const Duration(seconds: 76));
    await tester.pump();
    await drag.up();
    await tester.pump();
    expect(page.mpv.seeks.last, lessThan(const Duration(seconds: 75)));

    await tester.tap(find.text('Lock'));
    await page.settle();
    final padlock = find.byKey(const ValueKey('player-lock'));
    expect(padlock, findsNothing);
    expect(find.text('Speed').hitTestable(), findsNothing);
    expect(find.bySemanticsLabel('Speed'), findsNothing);
    await tester.tap(find.text('Harbor'), warnIfMissed: false);
    await page.settle();
    expect(find.text('Open Sea'), findsNothing);
    // That tap brought the way out up.
    await tester.tap(padlock);
    await page.settle();
    expect(find.text('Speed').hitTestable(), findsOneWidget);
    expect(padlock, findsNothing);
    await page.close();
  });

  testWidgets('a long book lists only the rows in sight, with the file '
      'playing among them', (tester) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      episodes: 500,
      episode: 250,
      videos: mp3,
      picture: false,
      settings: Settings()..playerGestureHintSeen = true,
    );
    page.mpv.has(const Tracks(video: [], audio: [AudioTrack('1', null, null)]));
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    await tester.tap(find.text('Chapters'));
    await page.settle();

    expect(find.byType(SettingsOptionRow).evaluate().length, lessThan(40));
    final playing = find.widgetWithText(SettingsOptionRow, 'Episode 250');
    expect(playing.hitTestable(), findsOneWidget);
    final list = tester.getRect(find.byType(CustomScrollView));
    final at = (tester.getTopLeft(playing).dy - list.top) / list.height;
    expect(at, inInclusiveRange(0.2, 0.45));

    bool? marked(String range) => tester
        .widget<Semantics>(
          find
              .ancestor(
                of: find.widgetWithText(ActionChip, range),
                matching: find.byType(Semantics),
              )
              .first,
        )
        .properties
        .selected;
    expect((marked('201–300'), marked('101–200')), (true, false));
    await tester.tap(find.widgetWithText(ActionChip, '301–400'));
    await page.settle();
    expect(find.text('Episode 301').hitTestable(), findsOneWidget);
    await page.close();
  });

  testWidgets("a book's list shows what was heard, and what is left of the "
      'file heard in part', (tester) async {
    useScreen(tester, const Size(393, 852));
    final page = await PlayerPage.open(
      tester,
      episodes: 5,
      episode: 3,
      videos: mp3,
      picture: false,
      settings: Settings()..playerGestureHintSeen = true,
      seed: () {
        isar.chapters.putSync(isar.chapters.getSync(1)!..isRead = true);
        isar.chapters.putSync(
          isar.chapters.getSync(2)!
            ..duration = '1800000'
            ..lastPageRead = '1080000',
        );
        isar.chapters.putSync(isar.chapters.getSync(4)!..duration = '1800000');
      },
    );
    page.mpv.has(const Tracks(video: [], audio: [AudioTrack('1', null, null)]));
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    await tester.tap(find.text('Chapters'));
    await page.settle();

    SettingsOptionRow row(int episode) => tester.widget(
      find.widgetWithText(SettingsOptionRow, 'Episode $episode'),
    );
    expect((row(1).faint, row(1).detail), (true, null));
    expect((row(2).faint, row(2).detail), (false, '12 min left'));
    expect(row(2).hint, '30:00');
    expect((row(3).faint, row(3).selected), (false, true));

    // A moon where the timer stops the book, here in the file after this one.
    page.router.pop();
    await page.settle();
    playerSleep.set(const Sleep.after(Duration(minutes: 45)));
    await tester.tap(find.text('Chapters'));
    await page.settle();
    expect(
      [for (var i = 1; i <= 5; i++) row(i).moon],
      [for (var i = 1; i <= 5; i++) i == 4],
    );

    // The book goes on under its open list.
    page.mpv.plays(const Duration(minutes: 24));
    await page.settle();
    page.mpv.ends();
    await page.until(() => page.mpv.opened.length == 2);
    page.mpv.plays(const Duration(seconds: 5));
    await page.settle();
    expect((row(3).faint, row(3).selected), (true, false));
    expect((row(4).faint, row(4).selected), (false, true));
    await page.close();
  });

  for (final (after, speed, left) in [
    ('1800000', 1.0, '53 min left in the book'),
    ('1800000', 2.0, '27 min left in the book'),
    (null, 2.0, '12 min left in this file'),
  ]) {
    testWidgets('a book in several files says $left', (tester) async {
      useScreen(tester, const Size(393, 852));
      final page = await PlayerPage.open(
        tester,
        episode: 2,
        settings: Settings()
          ..playerGestureHintSeen = true
          ..defaultPlayBackSpeed = speed,
        // The first file's length is not known, which does not matter here.
        seed: () {
          final book = isar.mangas.getSync(1)!..isLocalArchive = true;
          isar.mangas.putSync(book);
          final last = isar.chapters.getSync(3)!..duration = after;
          isar.chapters.putSync(last);
        },
      );
      page.mpv.has(
        const Tracks(video: [], audio: [AudioTrack('1', null, null)]),
      );
      page.mpv.plays(const Duration(minutes: 1));
      await page.settle();
      expect(find.text(left), findsOneWidget);
      await page.close();
    });
  }

  testWidgets('comments are faint while the buttons show', (tester) async {
    final page = await PlayerPage.open(tester);
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    double opacity() => tester
        .widget<AnimatedOpacity>(
          find
              .ancestor(
                of: find.byType(DanmakuLayer),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity;
    expect(opacity(), lessThan(1));

    await tester.pump(const Duration(seconds: 10));
    await page.settle();
    expect(opacity(), 1);
    await page.close();
  });

  testWidgets("Android's small window has no comments", (tester) async {
    final page = await PlayerPage.open(tester);
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();
    Future<void> say(mkv.PipEvent event) async {
      tester.widget<mkv.Video>(find.byType(mkv.Video)).onPipEvent!(event);
      await tester.pump();
    }

    // The iPhone's window holds the picture alone, so nothing changes there.
    await say(const mkv.PipDidStart());
    expect(find.byType(DanmakuLayer), findsOneWidget);
    await say(const mkv.PipDidStop());

    debugPlatformOverride = TargetPlatform.android;
    await say(const mkv.PipDidStart());
    expect(find.byType(DanmakuLayer), findsNothing);
    await say(const mkv.PipDidStop());
    expect(find.byType(DanmakuLayer), findsOneWidget);
    await page.close();
  });

  testWidgets('the small window jumps as far as set', (tester) async {
    final page = await PlayerPage.open(
      tester,
      settings: Settings()..defaultDoubleTapToSkipLength = 5,
    );

    expect(
      tester.widget<mkv.Video>(find.byType(mkv.Video)).pip!.skip,
      const Duration(seconds: 5),
    );
    await page.close();
  });

  testWidgets('on a TV leaving the app starts no picture-in-picture', (
    tester,
  ) async {
    debugIsTvOverride = true;
    addTearDown(() => debugIsTvOverride = null);
    final page = await PlayerPage.open(tester);

    expect(
      tester.widget<mkv.Video>(find.byType(mkv.Video)).pip!.autoEnter,
      isFalse,
    );
    await page.close();
  });

  testWidgets("the TV's buttons stay under a screen reader", (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(accessibleNavigation: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    debugIsTvOverride = true;
    addTearDown(() => debugIsTvOverride = null);
    final page = await PlayerPage.open(tester);
    page.mpv.plays(const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 30));
    await page.settle();

    expect(find.byIcon(Symbols.replay_rounded), findsOneWidget);
    await page.close();
  });

  testWidgets("an episode opens with the subtitle file added to it", (
    tester,
  ) async {
    final page = await PlayerPage.open(tester);
    await tester.runAsync(
      () => SeriesPicks.of(1).keepSubtitle(
        1,
        '1'.codeUnits,
        SubtitleTrack.uri('mine.ass', title: 'mine.ass'),
      ),
    );
    await page.leave();
    unawaited(page.router.push('/animePlayerView', extra: 1));
    await page.until(() => page.players.length == 2);
    page.mpv.plays(const Duration(minutes: 1));
    await page.settle();

    expect(page.mpv.state.track.subtitle.id, endsWith('1.ass'));

    // Picked in the list, where mpv names it, the file stays.
    const listed = SubtitleTrack('2', 'mine.ass', 'auto');
    page.mpv.has(const Tracks(subtitle: [listed]));
    final host =
        tester.state(find.byType(AnimeStreamPage)) as AnimeTrackSelectionMixin;
    await host.pickSubtitleTrack(listed);
    expect(SeriesPicks.of(1).addedSubtitle(1), isNotNull);
    await page.close();
  });
}
