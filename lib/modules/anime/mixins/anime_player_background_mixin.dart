import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:media_kit/media_kit.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/more/settings/player/providers/player_state_provider.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// The player away from the screen. iOS's Now Playing shows the episode on
/// the lock screen, in Control Center and on headphones, whose buttons
/// control it; a call, Siri or headphones going away pause it. Leaving the
/// app goes to picture-in-picture, to the sound alone (Keep playing audio in
/// the background), or pauses.
mixin AnimePlayerBackgroundMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  Player get backgroundPlayer;
  Chapter get backgroundEpisode;
  bool get backgroundHasNext;
  bool get backgroundInPip;
  Stopwatch get backgroundWatchStopwatch;
  void playNextEpisode();
  void saveProgressNow();

  /// Paused as the app left the screen, to play on when it is back.
  bool _pausedOnLeave = false;

  /// The video track turned off while away, to turn on again on return.
  VideoTrack? _videoWhileAway;

  bool _resumeAfterInterruption = false;
  final _nowPlayingSubs = <StreamSubscription<Object?>>[];
  Uint8List? _artwork;
  Duration _pushedPosition = Duration.zero;
  DateTime _pushedAt = DateTime(0);
  double _pushedRate = 0;

  bool get _away =>
      WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed;

  void handleAppLifecycle(AppLifecycleState state) {
    AppLogger.log('[player] app ${state.name}');
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      saveProgressNow();
      // Picture-in-picture starts as the app leaves the screen; without it,
      // the sound plays on alone when so set, else the video waits for the
      // viewer to come back.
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

  /// Away with no picture-in-picture, nothing is drawn: the video track is
  /// off until the app is back.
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
    // Where the sound is, not where mpv's read-ahead is.
    await player.seek(player.state.position);
    AppLogger.log('[player] back: video on');
  }

  /// Play from the lock screen, Control Center or headphones; away from the
  /// app without picture-in-picture, as sound alone.
  void _playFromOutside() {
    if (_away && !backgroundInPip) _goSoundOnly();
    _pausedOnLeave = false;
    backgroundPlayer.play();
  }

  void startNowPlaying() {
    if (!NowPlaying.supported) return;
    NowPlaying.claim(this, _onNowPlayingCommand);
    final stream = backgroundPlayer.stream;
    _nowPlayingSubs.addAll([
      stream.playing.listen((_) => _pushNowPlaying()),
      stream.rate.listen((_) => _pushNowPlaying()),
      stream.duration.listen((_) => _pushNowPlaying()),
      stream.position.listen(_onPosition),
    ]);
    _pushNowPlaying();
    unawaited(_loadArtwork());
  }

  void stopNowPlaying() {
    for (final sub in _nowPlayingSubs) {
      sub.cancel();
    }
    _nowPlayingSubs.clear();
    NowPlaying.release(this);
  }

  /// iOS moves the lock screen's clock on by itself, so it is told again
  /// only when playback jumps.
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
      video: true,
    );
  }

  Future<void> _loadArtwork() async {
    final manga = backgroundEpisode.manga.value;
    if (manga == null) return;
    Uint8List? bytes;
    final custom = manga.customCoverImage;
    final url = manga.imageUrl ?? '';
    if (custom != null && custom.isNotEmpty) {
      bytes = Uint8List.fromList(custom);
    } else if (url.isNotEmpty) {
      try {
        bytes = await CustomExtendedNetworkImageProvider(
          url,
          headers: manga.isLocalArchive == true
              ? null
              : ref.read(
                  headersProvider(
                    source: manga.source!,
                    lang: manga.lang!,
                    sourceId: manga.sourceId,
                  ),
                ),
        ).getNetworkImageData();
      } catch (_) {}
    }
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
        // The next episode is another screen, which iOS draws only with the
        // app in front.
        if (!_away && backgroundHasNext) playNextEpisode();
      case NowPlayingCommand.previous:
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
