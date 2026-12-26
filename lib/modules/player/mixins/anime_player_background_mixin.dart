import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:media_kit/media_kit.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/player/lines/player_lines.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:mangayomi/modules/player/utils/player_sleep.dart';
import 'package:mangayomi/modules/player/utils/seek_clamp.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/modules/widgets/sleep_panel.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// Whether the file playing has sound and no picture, as an audiobook's; null
/// until its tracks are known. A cover inside the file is no picture.
bool? isSoundOnly(Tracks tracks) {
  bool real(String id) => id != 'auto' && id != 'no';
  final video = tracks.video.where((t) => real(t.id));
  if (video.isEmpty && !tracks.audio.any((t) => real(t.id))) return null;
  return video.every((t) => t.albumart == true || t.image == true);
}

/// Whether the file at [address] is sound, by its name, which says so before
/// mpv does; null where the name says nothing.
bool? isSoundAddress(String address, {required bool isLocal}) {
  final path = isLocal ? address : Uri.tryParse(address)?.path ?? address;
  if (isAudioFile(path) || path.toLowerCase().endsWith('.wav')) return true;
  return isLocal || isVideoFile(path) ? false : null;
}

/// Whether [episode] is sound alone, as far as it is known before mpv says so:
/// by the name of its file at [address], else as the last file of its title or
/// of its source was. Null where none of them says.
bool? saidToBeSound(
  Chapter episode, {
  required String? address,
  required bool isLocal,
}) => switch (address == null
    ? null
    : isSoundAddress(address, isLocal: isLocal)) {
  true => true,
  // A file of a video's kind may hold sound alone.
  final named =>
    SeriesPicks.of(episode.mangaId).sound ??
        named ??
        SeriesPicks.soundFrom(episode.manga.value?.sourceId),
};

/// The player with the app left or the phone locked: the lock screen's
/// buttons, picture-in-picture, sound alone or a pause.
mixin AnimePlayerBackgroundMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  Player get backgroundPlayer;
  Chapter get backgroundEpisode;
  bool get backgroundHasNext;
  bool get backgroundHasPrevious;
  bool get backgroundInPip;
  bool get backgroundSoundOnly;

  /// What plays instead of [backgroundPlayer], as on a TV, or null. The lock
  /// screen's buttons and the sleep timer are then for that.
  RemotePlayback? get backgroundRemote;
  Stopwatch get backgroundWatchStopwatch;
  ChapterSteps get fileChapters;
  void playNextEpisode();
  void playPreviousEpisode();

  /// Gives up on the next file on its way; false where none is.
  bool stopFetching();
  void saveProgressNow({bool history = false});
  void sleepAgain();

  /// Another player or a voice took the lock screen over.
  void backgroundReplaced();

  /// The app is in front again, with no lock screen over it.
  void backgroundBackInSight();

  /// Why nothing plays, in words, and what tells when that changes.
  String? get backgroundTrouble => null;
  Listenable? get backgroundTroubles => null;

  /// Paused when the app left the screen, to resume when it returns.
  bool _pausedOnLeave = false;

  /// The video track disabled while in the background, restored on return.
  VideoTrack? _videoWhileAway;

  bool _resumeAfterInterruption = false;
  final _subs = <StreamSubscription<Object?>>[];
  Timer? _saveTimer;

  /// Since when playback stands still, and where.
  (DateTime, Duration)? _stood;
  Uint8List? _artwork;

  /// In the title's place on the lock screen, such as why the next file did
  /// not come.
  String? _notice;
  Duration _pushedPosition = Duration.zero;
  DateTime _pushedAt = DateTime(0);
  double _pushedRate = 0;

  DateTime? _pushedStop;

  /// Where the chapter on the lock screen starts, which it counts from.
  Duration _pushedStart = Duration.zero;

  /// Behind another app or a locked screen. Under Control Center or the app
  /// switcher the app is only inactive, with the video still on screen.
  bool get _away => !WidgetsBinding.instance.framesEnabled;

  void handleAppLifecycle(AppLifecycleState state) {
    AppLogger.log('[player] app ${state.name}');
    _pushNowPlaying();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      saveProgressNow(history: true);
      // The TV plays on; there is nothing here to pause.
      if (backgroundRemote != null) return;
      // Without picture-in-picture or background audio the video waits.
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted || backgroundInPip || !_away) return;
        final player = backgroundPlayer;
        if (player.state.playing &&
            (backgroundSoundOnly ||
                NowPlaying.supported &&
                    ref.read(keepAudioInBackgroundStateProvider))) {
          _goSoundOnly();
          return;
        }
        backgroundWatchStopwatch.stop();
        if (player.state.playing) {
          _pausedOnLeave = true;
          player.pause();
        }
      });
      return;
    }
    if (!_away) unawaited(_bringVideoBack());
    if (state == AppLifecycleState.resumed) _onBackInSight();
  }

  /// Goes on with what leaving the app stopped, once the viewer can see it:
  /// not behind the app lock.
  void _onBackInSight() {
    if (_away || ref.read(appLockedProvider)) return;
    if (!backgroundSoundOnly || backgroundPlayer.state.playing) {
      backgroundWatchStopwatch.start();
    }
    if (_pausedOnLeave) {
      _pausedOnLeave = false;
      backgroundPlayer.play();
    }
    backgroundBackInSight();
  }

  /// In the background without picture-in-picture nothing is drawn, so the
  /// video track is disabled until the app returns.
  void _goSoundOnly() {
    if (_videoWhileAway != null || backgroundSoundOnly) return;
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

  /// Whether the notice is for [backgroundTrouble], and goes with it.
  bool _saidTrouble = false;

  /// Only what stops it out of sight is told: on screen it says so itself.
  void _onTrouble() {
    final why = backgroundTrouble;
    if (why != null && _away) {
      sayOnLockScreen(why);
      _saidTrouble = true;
    } else if (why == null && _saidTrouble) {
      sayOnLockScreen(null);
    }
  }

  void sayOnLockScreen(String? notice) {
    _saidTrouble = false;
    _notice = notice;
    _pushNowPlaying();
  }

  void _onPlayingAgain() {
    // Whatever interrupted it is over.
    _resumeAfterInterruption = false;
    final stood = _stood;
    _stood = null;
    if (_notice != null) sayOnLockScreen(null);
    if (backgroundRemote != null) return;
    sleepAgain();
    if (stood == null || !backgroundSoundOnly) return;
    final (since, at) = stood;
    final player = backgroundPlayer;
    if (playerClock().difference(since) > const Duration(minutes: 1) &&
        (player.state.position - at).abs() < const Duration(seconds: 1)) {
      unawaited(player.seekClamped(const Duration(seconds: -3)));
    }
  }

  void startBackground() {
    _saveTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      final remote = backgroundRemote;
      if (!(remote?.playing ?? backgroundPlayer.state.playing)) return;
      // A TV says nothing as it goes on, so it is seen here.
      if (remote != null) sleepAgain();
      saveProgressNow();
    });
    final stream = backgroundPlayer.stream;
    _subs.add(
      stream.playing.listen((playing) {
        // A book is listened to while it plays, in sight or not.
        if (backgroundSoundOnly && backgroundRemote == null) {
          final watch = backgroundWatchStopwatch;
          playing ? watch.start() : watch.stop();
        }
        if (playing) return _onPlayingAgain();
        saveProgressNow();
        _stood = (playerClock(), backgroundPlayer.state.position);
      }),
    );
    ref.listenManual(appLockedProvider, (_, locked) {
      if (!locked) _onBackInSight();
    });
    NowPlaying.claim(this, _onNowPlayingCommand, video: true);
    if (!NowPlaying.supported) return;
    backgroundTroubles?.addListener(_onTrouble);
    // The episode's title from the web may be read after the video starts.
    if (backgroundEpisode.mangaId case final id?) {
      ref.listenManual(episodeMatchProvider(id), (_, _) => _pushNowPlaying());
    }
    _subs.addAll([
      stream.playing.listen((_) => _pushNowPlaying()),
      stream.rate.listen((_) => _pushNowPlaying()),
      stream.duration.listen((_) => _pushNowPlaying()),
      // By then mpv has set iOS's audio session up as for a film.
      stream.audioParams.listen((_) => _pushNowPlaying()),
      stream.position.listen(_onPosition),
    ]);
    fileChapters.changes.addListener(_pushNowPlaying);
    playerSleep.addListener(_onSleep);
    _pushNowPlaying();
    unawaited(_loadArtwork());
  }

  /// Through Next, [toNextVideo], other apps' audio would come on while the
  /// next one loads.
  void stopBackground({bool toNextVideo = false}) {
    _saveTimer?.cancel();
    fileChapters.changes.removeListener(_pushNowPlaying);
    backgroundTroubles?.removeListener(_onTrouble);
    playerSleep.removeListener(_onSleep);
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    NowPlaying.release(this, toNextVideo: toNextVideo);
  }

  /// What plays elsewhere moved, or stopped being what plays.
  void remoteMoved() {
    final remote = backgroundRemote;
    if (remote == null || (remote.playing ? remote.rate : 0.0) != _pushedRate) {
      _pushNowPlaying();
    } else {
      _onPosition(remote.position);
    }
  }

  /// The lock screen's clock runs by itself, so only a jump or another chapter
  /// is sent. mpv may name a chapter before its position is in it.
  void _onPosition(Duration position) {
    final expected =
        _pushedPosition + DateTime.now().difference(_pushedAt) * _pushedRate;
    final chapterStart = fileChapters.spanAt(position, Duration.zero)?.$1;
    final jumped = (position - expected).inMilliseconds.abs() > 1500;
    // Nothing else saves a place moved to while paused out of sight.
    if (jumped &&
        _away &&
        !(backgroundRemote?.playing ?? backgroundPlayer.state.playing)) {
      saveProgressNow();
    }
    if (jumped || (chapterStart ?? Duration.zero) != _pushedStart) {
      _pushNowPlaying();
    }
  }

  /// Whether it is [backgroundSoundOnly] is known, or changed.
  void soundOnlyKnown() => _pushNowPlaying();

  /// The lock screen says when the timer stops it, not how long that is.
  void _onSleep() {
    if (_pushedRate > 0 && playerSleep.stopsAt != _pushedStop) {
      _pushNowPlaying();
    }
  }

  void _pushNowPlaying() {
    if (!mounted) return;
    final state = backgroundPlayer.state;
    final remote = backgroundRemote;
    final rate = remote != null
        ? (remote.playing ? remote.rate : 0.0)
        : (state.playing ? state.rate : 0.0);
    final position = remote?.position ?? state.position;
    final duration = remote?.duration ?? state.duration;
    _pushedPosition = position;
    _pushedAt = DateTime.now();
    _pushedRate = rate;
    // Paused, the time it stops at moves on.
    final stop = _pushedStop = rate > 0 ? playerSleep.stopsAt : null;
    final episode = backgroundEpisode;
    // In a file with chapters the lock screen is the chapter's.
    final marks = fileChapters.chapters;
    final at = marks.isEmpty ? null : chapterAt(marks, position);
    final (start, end) = at == null
        ? (Duration.zero, duration)
        : chapterSpan(marks, at, duration);
    _pushedStart = start;
    final chapter = at == null
        ? ''
        : localizedMessage((l10n) => chapterName(l10n, marks, at));
    NowPlaying.update(
      this,
      title: chapter.isEmpty ? _nowPlayingTitle(episode) : chapter,
      notice: _notice,
      artist: withStop(episode.manga.value?.name, stop),
      duration: end > start ? end - start : null,
      position: position - start,
      rate: rate,
      artworkKey: 'title-${episode.mangaId}',
      artwork: _artwork,
      sound: backgroundSoundOnly,
      commands: {
        'play',
        'pause',
        'toggle',
        'skip',
        'seek',
        if (backgroundHasNext || fileChapters.has(next: true)) 'next',
        if (backgroundHasPrevious || fileChapters.apply) 'previous',
      },
      skip: Duration(
        seconds: ref.read(defaultDoubleTapToSkipLengthStateProvider),
      ),
    );
  }

  String _nowPlayingTitle(Chapter episode) {
    final manga = episode.manga.value;
    final id = manga?.id;
    if (id == null) return episode.name ?? '';
    return localizedMessage(
      (l10n) => chapterDisplayName(
        episode,
        manga!,
        l10n,
        byNumber: ref.read(chapterNumberDisplayProvider).contains(id),
        web: ref.read(episodeMatchProvider(id))?.byChapter[episode.id],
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

  /// Nothing starts the video again by itself.
  void _stayPaused() {
    _resumeAfterInterruption = _pausedOnLeave = false;
    PlayerLines.of(backgroundPlayer)?.stayPaused();
  }

  void _onNowPlayingCommand(NowPlayingCommand command, double? value) {
    if (!mounted) return;
    if (command == NowPlayingCommand.replaced) return backgroundReplaced();
    final player = backgroundPlayer;
    Duration seconds(double s) => Duration(milliseconds: (s * 1000).round());
    Duration skip() => seconds(
      value ?? ref.read(defaultDoubleTapToSkipLengthStateProvider).toDouble(),
    );
    if (backgroundRemote case final remote?) {
      // Calls and headphones are nothing to a TV.
      switch (command) {
        case NowPlayingCommand.play:
          remote.play();
        case NowPlayingCommand.pause:
          remote.pause();
        case NowPlayingCommand.toggle:
          remote.toggle();
        case NowPlayingCommand.skipForward:
          remote.skip(skip());
        case NowPlayingCommand.skipBackward:
          remote.skip(-skip());
        case NowPlayingCommand.seek:
          if (value != null) {
            remote.seek(_pushedStart + seconds(value));
          }
        case NowPlayingCommand.next:
          if (fileChapters.go(next: true)) return;
          if (backgroundHasNext) playNextEpisode();
        case NowPlayingCommand.previous:
          if (fileChapters.go(next: false)) return;
          if (backgroundHasPrevious) playPreviousEpisode();
        default:
      }
      return;
    }
    switch (command) {
      case NowPlayingCommand.play:
        _playFromOutside();
      // Also what AirPods taken out of the ears send: not to go on by itself
      // on return.
      case NowPlayingCommand.pause:
        _stayPaused();
        stopFetching();
        player.pause();
      case NowPlayingCommand.toggle:
        player.state.playing ? player.pause() : _playFromOutside();
      case NowPlayingCommand.skipForward:
        player.seekClamped(skip());
      case NowPlayingCommand.skipBackward:
        player.seekClamped(-skip());
      case NowPlayingCommand.seek:
        if (value != null) {
          player.seek(_pushedStart + seconds(value));
        }
      case NowPlayingCommand.next || NowPlayingCommand.previous:
        final next = command == NowPlayingCommand.next;
        if (fileChapters.go(next: next)) return;
        if (!(next ? backgroundHasNext : backgroundHasPrevious)) return;
        if (_away && !backgroundInPip) _goSoundOnly();
        _pausedOnLeave = false;
        next ? playNextEpisode() : playPreviousEpisode();
      case NowPlayingCommand.replaced:
        break;
      case NowPlayingCommand.interrupted:
        // A second one may come before the first ends, and finds it paused.
        if (stopFetching() || player.state.playing) {
          _resumeAfterInterruption = true;
          sayOnLockScreen(localizedMessage((l10n) => l10n.lock_sound_taken));
        }
        if (player.state.playing) player.pause();
      case NowPlayingCommand.resume:
        if (_resumeAfterInterruption) _playFromOutside();
        _resumeAfterInterruption = false;
      // Neither goes on by itself, on return either: iOS said not to, or the
      // sound would come out of the speaker.
      case NowPlayingCommand.interruptionEnded:
        _stayPaused();
      case NowPlayingCommand.routeLost:
        _stayPaused();
        stopFetching();
        if (player.state.playing) player.pause();
    }
  }
}
