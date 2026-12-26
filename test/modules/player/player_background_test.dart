// The player as the app leaves the screen and comes back: a locked phone, the
// lock screen's and headphones' buttons, the app lock and Control Center.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/player/mixins/anime_player_background_mixin.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

import '../../support/test_db.dart';

const _channel = MethodChannel('com.kodjodevf.mangayomi.now_playing');

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The binding answers every request with a 400, the core's download too.

    await openTestDb();
  });

  late _Player player;

  /// What the phone was last asked to show, and the episodes gone to.
  Map<Object?, Object?> shown = const {};
  final opened = <String>[];

  /// A phone playing an episode, with [settings] as the app's.
  Future<ProviderContainer> play(
    WidgetTester tester,
    Settings settings, {
    TargetPlatform on = TargetPlatform.iOS,
    bool previous = false,
    bool next = false,
    bool soundOnly = false,
  }) async {
    isar.writeTxnSync(() => isar.settings.putSync(settings));
    debugPlatformOverride = on;
    final messenger = tester.binding.defaultBinaryMessenger;
    opened.clear();
    messenger.setMockMethodCallHandler(_channel, (call) async {
      if (call.method == 'update') shown = call.arguments as Map;
      return null;
    });
    addTearDown(() {
      debugPlatformOverride = null;
      messenger.setMockMethodCallHandler(_channel, null);
    });
    player = _Player();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // The real one is never locked on Linux.
          appLockedProvider.overrideWith(
            (ref) =>
                ref.watch(appLockEnabledStateProvider) &&
                !ref.watch(appUnlockedStateProvider),
          ),
        ],
        child: _Page(
          player,
          previous: previous,
          next: next,
          opened: opened,
          soundOnly: soundOnly,
        ),
      ),
    );
    return ProviderScope.containerOf(tester.element(find.byType(_Page)));
  }

  Future<void> close(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox());

  Future<void> app(WidgetTester tester, List<AppLifecycleState> states) async {
    for (final state in states) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump(const Duration(seconds: 2));
  }

  /// Locking the phone, and leaving the app, look the same to it.
  Future<void> lockPhone(WidgetTester tester) => app(tester, const [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
  ]);

  Future<void> comeBack(WidgetTester tester) => app(tester, const [
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]);

  Future<void> press(
    WidgetTester tester,
    String command, [
    double? value,
  ]) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      _channel.name,
      const StandardMethodCodec().encodeMethodCall(
        MethodCall('command', {'name': command, 'value': value}),
      ),
      (_) {},
    );
    await tester.pump();
  }

  bool picture() => player.state.track.video != VideoTrack.no();

  testWidgets('a locked phone plays the sound on, unless it was paused', (
    tester,
  ) async {
    for (final phone in [TargetPlatform.iOS, TargetPlatform.android]) {
      await play(tester, Settings(), on: phone);
      await lockPhone(tester);
      expect((player.state.playing, picture()), (true, false));
      await comeBack(tester);
      expect((player.state.playing, picture()), (true, true));

      await player.pause();
      await lockPhone(tester);
      await comeBack(tester);
      expect((player.state.playing, picture()), (false, true));
      await close(tester);
    }
  });

  testWidgets('the picture is back once it can be seen, though another app '
      'beside it has the focus', (tester) async {
    await play(tester, Settings(), on: TargetPlatform.android);
    await lockPhone(tester);
    await app(tester, const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
    ]);
    expect((player.state.playing, picture()), (true, true));
    await app(tester, const [AppLifecycleState.resumed]);
    await close(tester);
  });

  testWidgets('Android shows what plays in a notification, with no name in it '
      'where those are hidden', (tester) async {
    await play(tester, Settings(), on: TargetPlatform.android);
    expect(shown['title'], 'Episode 1');
    expect(shown['labels'], containsPair('skipForward', 'Forward 10 s'));
    await close(tester);

    await play(
      tester,
      Settings(hideNotificationContent: true),
      on: TargetPlatform.android,
    );
    expect(shown['title'], 'Tabiyomi');
    expect(shown.containsKey('artist'), isFalse);
    await close(tester);
  });

  testWidgets('a TV left with the video waits for its viewer', (tester) async {
    debugIsTvOverride = true;
    addTearDown(() => debugIsTvOverride = null);
    await play(tester, Settings(), on: TargetPlatform.android);
    await lockPhone(tester);
    expect(player.state.playing, isFalse);
    await comeBack(tester);
    expect(player.state.playing, isTrue);
    await close(tester);
  });

  testWidgets('a video that waited does not go on over what stopped it', (
    tester,
  ) async {
    await play(tester, Settings(keepAudioInBackground: false));
    await lockPhone(tester);
    expect(player.state.playing, isFalse);
    await comeBack(tester);
    expect(player.state.playing, isTrue);

    // Headphones gone, AirPods out of the ears, and a call iOS says not to
    // go on after.
    for (final command in ['routeLost', 'pause', 'interruptionEnded']) {
      await player.play();
      await lockPhone(tester);
      await press(tester, command);
      await comeBack(tester);
      expect(player.state.playing, isFalse, reason: command);
    }
    await close(tester);
  });

  testWidgets('a second interruption before the first ends still resumes', (
    tester,
  ) async {
    await play(tester, Settings(), on: TargetPlatform.android);
    await press(tester, 'interrupted');
    await press(tester, 'interrupted');
    await press(tester, 'resume');
    expect(player.state.playing, isTrue);
    await close(tester);
  });

  testWidgets('the lock screen says why it stopped, until it plays again', (
    tester,
  ) async {
    await play(tester, Settings(), soundOnly: true);
    final page = tester.state<_PageState>(find.byType(_Page));
    final title = shown['title'];
    await lockPhone(tester);

    await press(tester, 'interrupted');
    expect(shown['title'], 'Another app took the sound');
    await press(tester, 'resume');
    expect(shown['title'], title);

    page.trouble.value = 'No internet';
    await tester.pump();
    expect(shown['title'], 'No internet');
    page.trouble.value = null;
    await tester.pump();
    expect(shown['title'], title);
    await close(tester);
  });

  testWidgets('a call or headphones gone while the next file is fetched stop '
      'it; only the call is gone on after', (tester) async {
    await play(tester, Settings(), soundOnly: true);
    final page = tester.state<_PageState>(find.byType(_Page));
    for (final command in ['routeLost', 'interrupted']) {
      await player.pause();
      page.fetching = true;
      await press(tester, command);
      expect(page.fetching, isFalse, reason: command);
      await press(tester, 'resume');
      expect(player.state.playing, command == 'interrupted', reason: command);
    }
    await close(tester);
  });

  testWidgets('nothing plays behind the app lock', (tester) async {
    final container = await play(
      tester,
      Settings(keepAudioInBackground: false, appLockEnabled: true),
    );
    final lock = container.read(appUnlockedStateProvider.notifier)..unlock();
    await lockPhone(tester);
    lock.lock();
    await comeBack(tester);
    expect(player.state.playing, isFalse);
    lock.unlock();
    await tester.pump();
    expect(player.state.playing, isTrue);
    await close(tester);
  });

  testWidgets('the lock screen skips by the set seconds, and offers the '
      'episodes there are', (tester) async {
    const skip = ['play', 'pause', 'toggle', 'skip', 'seek'];
    await play(tester, Settings(defaultDoubleTapToSkipLength: 30), next: true);
    expect(shown['commands'], unorderedEquals([...skip, 'next']));
    expect(shown['skip'], 30);
    await press(tester, 'previous');
    await press(tester, 'next');
    expect(opened, ['next']);

    // As iOS gives the seconds, and as a remote that gives none.
    await press(tester, 'skipForward', 30);
    await press(tester, 'skipForward');
    expect(player.state.position, const Duration(seconds: 60));
    await press(tester, 'skipBackward');
    expect(player.state.position, const Duration(seconds: 30));
    await close(tester);

    await play(tester, Settings(), previous: true);
    expect(shown['commands'], unorderedEquals([...skip, 'previous']));
    expect(shown['skip'], 10);
    await press(tester, 'previous');
    expect(opened, ['previous']);
    await close(tester);
  });

  testWidgets('in a file with chapters the lock screen names the one playing '
      'and goes by them, then by episode', (tester) async {
    await play(tester, Settings(), next: true);
    final page = tester.state<_PageState>(find.byType(_Page));
    page.marks.value = const [('Harbor', 0), ('', 75000)];
    page.current.value = 0;
    await tester.pump();

    expect(shown['title'], 'Harbor');
    expect(shown['commands'], containsAll(['next', 'previous']));

    // Its timeline is the chapter's, on the lock screen too.
    player.state = player.state.copyWith(
      duration: const Duration(seconds: 200),
      position: const Duration(seconds: 90),
    );
    page.current.value = 1;
    await tester.pump();
    expect((shown['position'], shown['duration']), (15.0, 125.0));
    await press(tester, 'seek', 100);
    expect(player.state.position, const Duration(seconds: 175));
    player.state = player.state.copyWith(position: Duration.zero);
    page.current.value = 0;
    await tester.pump();
    expect((shown['position'], shown['duration']), (0.0, 75.0));

    await press(tester, 'next');
    expect(player.state.position, const Duration(seconds: 75));
    expect(opened, isEmpty);
    page.current.value = 1;
    await tester.pump();
    expect(shown['title'], 'Chapter 2');

    // mpv may name the next chapter a moment before the position is in it.
    player.state = player.state.copyWith(position: const Duration(seconds: 74));
    page.current.value = 0;
    await tester.pump();
    page.current.value = 1;
    await tester.pump();
    expect((shown['title'], shown['duration']), ('Harbor', 75.0));
    player.moves(const Duration(milliseconds: 75200));
    await tester.pump();
    expect((shown['title'], shown['duration']), ('Chapter 2', 125.0));

    // Past the last chapter, the next episode.
    await press(tester, 'next');
    expect(opened, ['next']);
    await press(tester, 'previous');
    expect(player.state.position, Duration.zero);
    await close(tester);
  });

  testWidgets('a jump made while paused off screen is saved', (tester) async {
    await play(tester, Settings());
    final page = tester.state<_PageState>(find.byType(_Page));
    await player.pause();
    await lockPhone(tester);
    final saved = page.saves;
    player.moves(const Duration(minutes: 5));
    await tester.pump();
    expect(page.saves, saved + 1);
    await close(tester);
  });

  testWidgets('words stopped for over a minute go on a little before', (
    tester,
  ) async {
    var now = DateTime(2026);
    playerClock = () => now;
    addTearDown(() => playerClock = DateTime.now);
    await play(tester, Settings(), soundOnly: true);
    player.state = player.state.copyWith(
      position: const Duration(minutes: 10),
      duration: const Duration(hours: 1),
    );
    Future<void> standStill(Duration time) async {
      await press(tester, 'pause');
      now = now.add(time);
      await press(tester, 'play');
    }

    await standStill(const Duration(seconds: 50));
    expect(player.state.position, const Duration(minutes: 10));
    await standStill(const Duration(minutes: 2));
    expect(player.state.position, const Duration(minutes: 9, seconds: 57));
    await close(tester);
  });

  testWidgets('pause and play in Control Center keep the picture', (
    tester,
  ) async {
    await play(tester, Settings());
    await app(tester, const [AppLifecycleState.inactive]);
    await press(tester, 'pause');
    await press(tester, 'play');
    expect((player.state.playing, picture()), (true, true));
    await app(tester, const [AppLifecycleState.resumed]);
    await close(tester);
  });
}

class _Page extends ConsumerStatefulWidget {
  const _Page(
    this.player, {
    required this.previous,
    required this.next,
    required this.opened,
    required this.soundOnly,
  });

  final _Player player;
  final bool previous, next, soundOnly;
  final List<String> opened;

  @override
  ConsumerState<_Page> createState() => _PageState();
}

class _PageState extends ConsumerState<_Page>
    with WidgetsBindingObserver, AnimePlayerBackgroundMixin {
  @override
  Player get backgroundPlayer => widget.player;
  @override
  final backgroundEpisode = Chapter(mangaId: 1, name: 'Episode 1');
  @override
  bool get backgroundHasPrevious => widget.previous;
  @override
  bool get backgroundHasNext => widget.next;
  @override
  bool get backgroundInPip => false;
  @override
  RemotePlayback? get backgroundRemote => null;
  @override
  bool get backgroundSoundOnly => widget.soundOnly;
  @override
  final backgroundWatchStopwatch = Stopwatch();
  @override
  void playNextEpisode() => widget.opened.add('next');
  @override
  void playPreviousEpisode() => widget.opened.add('previous');

  final trouble = ValueNotifier<String?>(null);
  @override
  String? get backgroundTrouble => trouble.value;
  @override
  Listenable get backgroundTroubles => trouble;

  /// Whether the next file is on its way.
  bool fetching = false;
  @override
  bool stopFetching() {
    final was = fetching;
    fetching = false;
    return was;
  }

  final marks = ValueNotifier<List<ChapterMark>>(const []);
  final current = ValueNotifier<int?>(null);
  @override
  late final ChapterSteps fileChapters = ChapterSteps(
    marks: marks,
    current: current,
    soundOnly: () => true,
    player: widget.player,
  );
  int saves = 0;
  @override
  void saveProgressNow({bool history = false}) => saves++;
  @override
  void backgroundReplaced() {}

  @override
  void sleepAgain() {}
  @override
  void backgroundBackInSight() {}

  @override
  void initState() {
    super.initState();
    startBackground();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      handleAppLifecycle(state);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    stopBackground();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

class _Player extends Fake implements Player {
  @override
  PlayerState state = const PlayerState(playing: true);

  final _playing = StreamController<bool>.broadcast(sync: true);
  final _position = StreamController<Duration>.broadcast(sync: true);

  @override
  late final PlayerStream stream = _Stream(_playing.stream, _position.stream);

  /// Playback got to [position].
  void moves(Duration position) {
    state = state.copyWith(position: position);
    _position.add(position);
  }

  @override
  Future<void> play() async {
    state = state.copyWith(playing: true);
    _playing.add(true);
  }

  @override
  Future<void> pause() async {
    state = state.copyWith(playing: false);
    _playing.add(false);
  }

  @override
  Future<void> seek(Duration duration) async =>
      state = state.copyWith(position: duration);

  @override
  Future<void> setVideoTrack(VideoTrack track) async =>
      state = state.copyWith(track: state.track.copyWith(video: track));
}

class _Stream extends Fake implements PlayerStream {
  _Stream(this.playing, this.position);

  @override
  final Stream<bool> playing;
  @override
  final Stream<double> rate = const Stream.empty();
  @override
  final Stream<AudioParams> audioParams = const Stream.empty();
  @override
  final Stream<Duration> position;
  @override
  final Stream<Duration> duration = const Stream.empty();
}
