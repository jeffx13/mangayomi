import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/player/mixins/anime_track_selection_mixin.dart';
import 'package:mangayomi/modules/player/utils/audio_track_fallback.dart';
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/utils/server_choice.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:media_kit/media_kit.dart';

/// What to say of a video that can't be played, and the ways out: the same
/// one again, or the [other] quality or server not tried yet.
/// [said] is a reason in words for the viewer, shown in place of the cause.
typedef PlaybackFailure = ({
  String reason,
  String? said,
  VoidCallback retry,
  String? other,
  VoidCallback? playOther,
});

/// What happens when mpv can't play a video or its sound, and the change to
/// another video of the episode.
mixin AnimePlaybackFailureMixin<T extends riv.ConsumerStatefulWidget>
    on AnimeTrackSelectionMixin<T> {
  final Set<String> _failedAudioTrackKeys = {};
  final Set<String> _failedAudioCodecs = {};
  String? _requestedAudioLanguage;
  bool _audioFallbackInProgress = false;
  bool _audioFallbackErrorQueued = false;
  String? _playbackErrorCause;

  /// One that played is loaded again by itself, once past the same place.
  bool _hasPlayed = false;

  Duration? _reloadedAt;

  bool _reloading = false;

  /// Whether the failed video was being watched: one that was paused stays
  /// paused when it is opened again by itself.
  bool _failedWhileWatched = false;

  /// Whether a failed video is being loaded again by itself.
  bool get isReloading => _reloading;

  /// The video open now moved, to [position].
  @mustCallSuper
  void notePlayed(Duration position) {
    _hasPlayed = true;
    if (_reloadedAt case final at?
        when position > at + const Duration(seconds: 30)) {
      _reloadedAt = null;
    }
  }

  /// For another episode, played by the same page.
  void resetReload() => _reloadedAt = null;

  Future<bool> hasNoConnection() async {
    try {
      final connections = await Connectivity().checkConnectivity();
      return connections.contains(ConnectivityResult.none);
    } catch (_) {
      // Where the system can't say, the video itself has said enough.
      return false;
    }
  }

  final Set<String> _failedVideoUrls = {};

  /// The most lines a video is taken with by itself; 0 for no limit.
  int get heightCap;

  /// A torrent's other videos are other files, not other servers.
  bool get stallIsTorrent;

  bool get _switchesServers =>
      (settingsRepository.currentOrNull?.autoServer ?? false) &&
      !isLocalForTracks &&
      !stallIsTorrent;

  /// The servers given up on since the episode was opened.
  final Set<String> leftServers = {};

  /// Goes on from the video named [current] to the next server, where the
  /// switch for that is on; false where it is off or none is left.
  bool goOnByItself(String? current) {
    if (!_switchesServers) return false;
    if (current != null) leftServers.add(serverOf(current));
    final next = otherServer(
      trackVideos,
      current,
      stalled: leftServers,
      failed: _failedVideoUrls,
    );
    if (next == null) return false;
    // No one picked it: the limit holds, among what is still to be tried.
    final within = videoWithin(
      [
        for (final video in trackVideos)
          if (!leftServers.contains(serverOf(video.quality)) &&
              !_failedVideoUrls.contains(video.url))
            video,
      ],
      next,
      heightCap,
    );
    botToast(context.l10n.player_trying_server(within.quality), second: 4);
    playServer(within, play: trackPlayer.state.playing || _failedWhileWatched);
    return true;
  }

  /// The videos that could not be played since the episode was opened.
  Set<String> get failedVideoUrls => _failedVideoUrls;

  /// The quality of a video gone on to by another way than a pick, whose own
  /// subtitles and audio the episode then has.
  String? serverQuality;

  /// Why the video can't be played, shown until another one is opened.
  final ValueNotifier<PlaybackFailure?> playbackFailure = ValueNotifier(null);

  @override
  Future<void> setAudioTrack(AudioTrack track) {
    resetAudioFallbackState();
    _requestedAudioLanguage = track.language ?? preferredAudioLanguage();
    return super.setAudioTrack(track);
  }

  List<AudioTrack> _audioTracksForFallback() {
    final tracks = trackPlayer.state.tracks.audio.toList();
    for (final sourceTrack
        in firstVideoForTracks.audios ?? const <vid.Track>[]) {
      final file = sourceTrack.file;
      if (file == null || file.isEmpty) continue;
      tracks.add(
        AudioTrack.uri(
          file,
          title: sourceTrack.label,
          language: sourceTrack.label,
        ),
      );
    }
    return tracks;
  }

  void resetAudioFallbackState({bool resetRequestedLanguage = false}) {
    _failedAudioTrackKeys.clear();
    _failedAudioCodecs.clear();
    _audioFallbackErrorQueued = false;
    if (resetRequestedLanguage) _requestedAudioLanguage = null;
  }

  Future<String?> _nativePreferredAudioLanguage() async {
    final platform = trackPlayer.platform;
    if (platform is! NativePlayer) return null;
    final alang = await nativeProperty(platform, 'alang');
    for (final language in alang?.split(',') ?? const <String>[]) {
      final value = language.trim();
      if (value.isNotEmpty && value != 'auto') return value;
    }
    return null;
  }

  bool _isVideoDecoderError(String? codec, AudioTrack activeAudio) {
    final normalized = codec?.trim().toLowerCase();
    if (normalized == null || normalized.isEmpty) return false;
    if (activeAudio.codec?.trim().toLowerCase() == normalized) return false;
    final hasAudioCodec = trackPlayer.state.tracks.audio.any(
      (track) => track.codec?.trim().toLowerCase() == normalized,
    );
    final hasVideoCodec = trackPlayer.state.tracks.video.any(
      (track) => track.codec?.trim().toLowerCase() == normalized,
    );
    return hasVideoCodec && !hasAudioCodec;
  }

  void reportPlaybackError(String error) {
    final message = error.trim();
    if (message.isEmpty) return;
    if (!isAudioDecoderInitializationError(message)) {
      // "Failed to open <url>" only repeats the URL, and a broken subtitle or
      // audio file isn't why the video failed.
      if (!message.startsWith('Failed to open') &&
          !message.startsWith('Can not open external file')) {
        _playbackErrorCause = message;
      }
      return;
    }
    if (_audioFallbackInProgress) {
      _audioFallbackErrorQueued = true;
      return;
    }
    unawaited(_recoverFromAudioDecoderError(message));
  }

  Future<void> _recoverFromAudioDecoderError(String message) async {
    _audioFallbackInProgress = true;
    try {
      final failedTrack = await readAudioTrack();
      final failedCodec = audioDecoderCodecFromError(message);
      if (_isVideoDecoderError(failedCodec, failedTrack)) return;

      _failedAudioTrackKeys.add(audioTrackFallbackKey(failedTrack));
      if (failedCodec != null) {
        _failedAudioCodecs.add(failedCodec.toLowerCase());
      }
      final requestedLanguage =
          failedTrack.language ??
          _requestedAudioLanguage ??
          preferredAudioLanguage() ??
          await _nativePreferredAudioLanguage();
      final candidates = audioTrackFallbackCandidates(
        failedTrack: failedTrack,
        availableTracks: _audioTracksForFallback(),
        requestedLanguage: requestedLanguage,
        failedTrackKeys: _failedAudioTrackKeys,
        failedCodecs: _failedAudioCodecs,
      );
      if (candidates.isEmpty) return;

      final fallback = candidates.first;
      _requestedAudioLanguage = requestedLanguage;
      AppLogger.log(
        'Audio decoder failed for ${audioTrackLabel(failedTrack)}; '
        'trying ${audioTrackLabel(fallback)}.',
        logLevel: LogLevel.warning,
      );
      await trackPlayer.setAudioTrack(fallback);
    } catch (error, stackTrace) {
      AppLogger.log(
        'Audio track fallback failed: $error\n$stackTrace',
        logLevel: LogLevel.error,
      );
    } finally {
      _audioFallbackInProgress = false;
      if (_audioFallbackErrorQueued) {
        _audioFallbackErrorQueued = false;
        unawaited(_recoverFromAudioDecoderError(message));
      }
    }
  }

  /// mpv gave up on the video, with [mpvError] saying why in its own words:
  /// tells the viewer, and offers the next untried video or a retry.
  void reportPlaybackFailure(String mpvError) {
    final failed = selectedVideoPrefs.value;
    final track = failed?.videoTrack;
    if (!mounted || failed == null || track == null || _reloading) return;
    final cause = _playbackErrorCause ?? mpvError;
    final reason = (track.title ?? '').isEmpty
        ? cause
        : '$cause (${track.title})';
    AppLogger.log('Playback failed: $reason', logLevel: LogLevel.error);
    // Running out is not pausing, though mpv stands paused after it.
    _failedWhileWatched =
        trackPlayer.state.playing || trackPlayer.state.completed;
    // A link may have run out under a video that played: once, as Retry does.
    if (_hasPlayed && _reloadedAt == null && !isLocalForTracks) {
      _reloading = true;
      unawaited(_reloadFailed(failed, reason));
      return;
    }
    _showFailure(failed, reason);
  }

  Future<void> _reloadFailed(VideoPrefs failed, String reason) async {
    _reloadedAt = trackPlayer.state.position;
    // Offline, asking the source again would only lose the player.
    if (!await hasNoConnection() && mounted) {
      await _retry(failed, play: _failedWhileWatched);
    }
    // Not opened again: say it after all.
    if (mounted && _reloading) {
      _reloading = false;
      _showFailure(failed, reason);
    }
  }

  void _showFailure(VideoPrefs failed, String reason) {
    final track = failed.videoTrack!;
    _failedVideoUrls.add(track.id);
    if (_switchesServers) {
      unawaited(_switchOrShow(failed, reason));
    } else {
      _show(failed, reason);
    }
  }

  Future<void> _switchOrShow(VideoPrefs failed, String reason) async {
    // Without a network every server fails, and none is at fault.
    final offline = await hasNoConnection();
    if (!mounted || selectedVideoPrefs.value != failed) return;
    if (offline || !goOnByItself(failed.videoTrack!.title)) {
      _show(failed, reason);
    }
  }

  void _show(VideoPrefs failed, String reason) {
    final track = failed.videoTrack!;
    // Another server before another picture of the dead one.
    final next = isLocalForTracks
        ? null
        : otherServer(trackVideos, track.title, failed: _failedVideoUrls) ??
              trackVideos
                  .where((v) => !_failedVideoUrls.contains(v.url))
                  .firstOrNull;
    playbackFailure.value = (
      reason: reason,
      said: null,
      retry: () => _retry(failed),
      other: next?.quality,
      playOther: next == null ? null : () => playServer(next),
    );
  }

  /// The video stopped before its end, which mpv does not call an error.
  void reportEarlyEnd(String reason) {
    _playbackErrorCause = null;
    reportPlaybackFailure(reason);
  }

  /// Called before each open: a failure belongs to the video it was for, and
  /// the video being opened ([opening]) is worth offering again.
  void clearPlaybackFailure({String? opening}) {
    _playbackErrorCause = null;
    if (opening != null) _hasPlayed = _reloading = false;
    _failedVideoUrls.remove(opening);
    playbackFailure.value = null;
  }

  VideoPrefs _prefsOf(vid.Video video) => VideoPrefs(
    videoTrack: VideoTrack(video.url, video.quality, video.quality),
    headers: video.headers,
    isLocal: false,
  );

  /// A remote episode asks its source for the videos again, since a signed
  /// link may have expired, and plays the same quality where it stopped.
  Future<void> _retry(VideoPrefs failed, {bool play = true}) async {
    if (isLocalForTracks) return _playInstead(failed);
    clearPlaybackFailure();
    var videos = const <vid.Video>[];
    Object? error;
    try {
      (videos, _, _, _) = await ref.refresh(
        getVideoListProvider(episode: trackEpisode).future,
      );
    } catch (e) {
      error = e;
    }
    // Another video or episode was picked meanwhile.
    if (!mounted || selectedVideoPrefs.value != failed) return;
    if (videos.isEmpty) {
      _reloading = false;
      return _showFailure(failed, '${error ?? context.l10n.video_list_empty}');
    }
    trackVideos = videos;
    final video = videoOfQuality(videos, failed.videoTrack?.title);
    _playInstead(_prefsOf(video), video: video, play: play);
  }

  /// The same address again: asking the source could lose the player.
  void reopen() {
    final prefs = selectedVideoPrefs.value;
    if (prefs == null) return;
    _playInstead(
      prefs,
      play: playbackFailure.value == null
          ? trackPlayer.state.playing
          : _failedWhileWatched,
    );
  }

  /// Asks for the videos again and goes on where this one stands.
  Future<void> loadAgain() => _retry(selectedVideoPrefs.value!);

  /// A way out, so the series keeps its pick; its next episodes stay on this
  /// server while the player is open.
  void playServer(vid.Video video, {bool play = true}) {
    sourcePicks.heldServer = serverOf(video.quality);
    _playInstead(_prefsOf(video), video: video, play: play);
  }

  /// A subtitle file serves another stream too; a stream's own tracks are
  /// numbered for that stream alone.
  void _handOverTracks(vid.Video video) {
    final subtitle = activeSubtitleTrack;
    if (subtitle != null && subtitle.id != 'no') {
      final own = video.subtitles
          ?.where((t) => t.label == subtitle.title)
          .firstOrNull;
      activeSubtitleTrack = own != null
          ? sourceSubtitle(own)
          : (subtitle.uri || subtitle.data ? subtitle : null);
    }
    // Chosen again among the new one's, by the pick for the series.
    if (activeAudioTrack?.id != 'no') activeAudioTrack = null;
  }

  /// A local file switches its track in place: a stop unloads it, and the
  /// position 0 it leaves is saved.
  void switchVideo(VideoPrefs quality) {
    selectedVideoPrefs.value = quality;
    serverQuality = null;
    sourcePicks.heldServer = null;
    if (quality.isLocal && isLocalForTracks) {
      trackPlayer.setVideoTrack(quality.videoTrack!);
    } else {
      final play = trackPlayer.state.playing || playbackFailure.value != null;
      final video = trackVideos
          .where((v) => v.url == quality.videoTrack?.id)
          .firstOrNull;
      if (video != null) _handOverTracks(video);
      trackPlayer.stop();
      openMediaFromTrackSelection(quality, play: play);
    }
    initSubtitleAndAudio = true;
  }

  /// A way out of a failure, which the series' next episodes don't keep.
  void _playInstead(VideoPrefs prefs, {vid.Video? video, bool play = true}) {
    if (!mounted) return;
    if (video != null) _handOverTracks(video);
    final kept = sourcePicks.quality;
    selectedVideoPrefs.value = prefs;
    serverQuality = video?.quality ?? serverQuality;
    sourcePicks.quality = kept;
    trackPlayer.stop();
    openMediaFromTrackSelection(prefs, play: play);
    initSubtitleAndAudio = true;
  }
}
