import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:media_kit/media_kit.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/anime/utils/player_sleep.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// The player in the background. iOS's Now Playing shows the episode on the
/// lock screen, in Control Center and on headphones, whose buttons control
/// it; a call, Siri or unplugged headphones pause it. Leaving the app
/// switches to picture-in-picture, to audio only (Keep playing audio in the
/// background), or pauses. Progress is saved during playback, so little is
/// lost if the app is killed in the background or crashes.
mixin AnimePlayerBackgroundMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  Player get backgroundPlayer;
  Chapter get backgroundEpisode;
  bool get backgroundHasNext;
  bool get backgroundInPip;
  Stopwatch get backgroundWatchStopwatch;
  void playNextEpisode();
  void saveProgressNow({bool history = false});

  /// Paused when the app left the screen, to resume when it returns.
  bool _pausedOnLeave = false;

  /// The video track disabled while in the background, restored on return.
  VideoTrack? _videoWhileAway;

  bool _resumeAfterInterruption = false;
  final _subs = <StreamSubscription<Object?>>[];
  Timer? _saveTimer;
  Uint8List? _artwork;
  Duration _pushedPosition = Duration.zero;
  DateTime _pushedAt = DateTime(0);
  double _pushedRate = 0;

  bool get _away =>
      WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed;

  void handleAppLifecycle(AppLifecycleState state) {
    AppLogger.log('[player] app ${state.name}');
    _pushNowPlaying();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      saveProgressNow(history: true);
      // Picture-in-picture starts when the app leaves the screen; without it,
      // audio keeps playing alone if enabled, otherwise the video waits for the
      // viewer to return.
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted || backgroundInPip || !_away) return;
        final player = backgroundPlayer;
        if (player.state.playing &&
            ref.read(keepAudioInBackgroundStateProvider)) {
          _goSoundOnly();
          return;
        }
        backgroundWatchStopwatch.stop();
        if (player.state.playing) {
          _pausedOnLeave = true;
          player.pause();
        }
      });
    } else if (state == AppLifecycleState.resumed) {
      backgroundWatchStopwatch.start();
      unawaited(_bringVideoBack());
      if (_pausedOnLeave) {
        _pausedOnLeave = false;
        backgroundPlayer.play();
      }
    }
  }

  /// In the background without picture-in-picture nothing is drawn, so the
  /// video track is disabled until the app returns.
  void _goSoundOnly() {
    if (_videoWhileAway != null) return;
    final player = backgroundPlayer;
    _videoWhileAway = player.state.track.video;
    unawaited(player.setVideoTrack(VideoTrack.no()));
    AppLogger.log('[player] away: sound only');
  }

  Future<void> _bringVideoBack() async {
    final video = _videoWhileAway;
    if (video == null) return;
    _videoWhileAway = null;
    final player = backgroundPlayer;
    await player.setVideoTrack(video);
    // Seek to where the audio is, not to mpv's read-ahead position.
    await player.seek(player.state.position);
    AppLogger.log('[player] back: video on');
  }

  /// Play from the lock screen, Control Center or headphones; in the
  /// background without picture-in-picture, as audio only.
  void _playFromOutside() {
    if (_away && !backgroundInPip) _goSoundOnly();
    _pausedOnLeave = false;
    backgroundPlayer.play();
  }

  void startBackground() {
    const step = Duration(seconds: 15);
    _saveTimer = Timer.periodic(step, (_) {
      if (!backgroundPlayer.state.playing) return;
      saveProgressNow();
      if (playerSleep.count(step)) {
        backgroundPlayer.pause();
        botToast(localizedMessage((l10n) => l10n.sleep_timer_paused));
      }
    });
    final stream = backgroundPlayer.stream;
    _subs.add(
      stream.playing.listen((playing) {
        if (!playing) saveProgressNow();
      }),
    );
    NowPlaying.claim(this, _onNowPlayingCommand, video: true);
    if (!NowPlaying.supported) return;
    _subs.addAll([
      stream.playing.listen((_) => _pushNowPlaying()),
      stream.rate.listen((_) => _pushNowPlaying()),
      stream.duration.listen((_) => _pushNowPlaying()),
      stream.position.listen(_onPosition),
    ]);
    _pushNowPlaying();
    unawaited(_loadArtwork());
  }

  void stopBackground() {
    _saveTimer?.cancel();
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    // Through Next, other apps' audio would come on while the next one loads.
    NowPlaying.release(
      this,
      toNextVideo: ReaderChapterNavigation.isNavigatingToChapter,
    );
  }

  /// iOS advances the lock screen's clock by itself, so the position is only
  /// sent again when playback jumps.
  void _onPosition(Duration position) {
    final expected =
        _pushedPosition + DateTime.now().difference(_pushedAt) * _pushedRate;
    if ((position - expected).inMilliseconds.abs() > 1500) _pushNowPlaying();
  }

  void _pushNowPlaying() {
    if (!mounted) return;
    final state = backgroundPlayer.state;
    final rate = state.playing ? state.rate : 0.0;
    _pushedPosition = state.position;
    _pushedAt = DateTime.now();
    _pushedRate = rate;
    final episode = backgroundEpisode;
    NowPlaying.update(
      this,
      title: episode.name ?? '',
      artist: episode.manga.value?.name,
      duration: state.duration > Duration.zero ? state.duration : null,
      position: state.position,
      rate: rate,
      artworkKey: 'title-${episode.mangaId}',
      artwork: _artwork,
      commands: {
        'play',
        'pause',
        'toggle',
        'skip',
        'seek',
        if (backgroundHasNext) 'next',
      },
      skip: Duration(
        seconds: ref.read(defaultDoubleTapToSkipLengthStateProvider),
      ),
    );
  }

  Future<void> _loadArtwork() async {
    final manga = backgroundEpisode.manga.value;
    if (manga == null) return;
    final bytes = await NowPlaying.coverOf(
      manga,
      headers: manga.isLocalArchive == true
          ? null
          : ref.read(
              headersProvider(
                source: manga.source!,
                lang: manga.lang!,
                sourceId: manga.sourceId,
              ),
            ),
    );
    if (!mounted || bytes == null) return;
    _artwork = bytes;
    _pushNowPlaying();
  }

  void _onNowPlayingCommand(NowPlayingCommand command, double? value) {
    if (!mounted) return;
    final player = backgroundPlayer;
    final position = player.state.position;
    Duration seconds(double s) => Duration(milliseconds: (s * 1000).round());
    switch (command) {
      case NowPlayingCommand.play:
        _playFromOutside();
      case NowPlayingCommand.pause:
        player.pause();
      case NowPlayingCommand.toggle:
        player.state.playing ? player.pause() : _playFromOutside();
      case NowPlayingCommand.skipForward:
        player.seek(position + seconds(value ?? 10));
      case NowPlayingCommand.skipBackward:
        final back = position - seconds(value ?? 10);
        player.seek(back.isNegative ? Duration.zero : back);
      case NowPlayingCommand.seek:
        if (value != null) player.seek(seconds(value));
      case NowPlayingCommand.next:
        if (!backgroundHasNext) return;
        if (_away && !backgroundInPip) _goSoundOnly();
        _pausedOnLeave = false;
        playNextEpisode();
      // Replaced by the next episode's player, which closes this one.
      case NowPlayingCommand.previous || NowPlayingCommand.replaced:
        break;
      case NowPlayingCommand.interrupted:
        _resumeAfterInterruption = player.state.playing;
        if (player.state.playing) player.pause();
      case NowPlayingCommand.resume:
        if (_resumeAfterInterruption) _playFromOutside();
        _resumeAfterInterruption = false;
      case NowPlayingCommand.interruptionEnded:
        _resumeAfterInterruption = false;
      case NowPlayingCommand.routeLost:
        _resumeAfterInterruption = false;
        if (player.state.playing) player.pause();
    }
  }
}
