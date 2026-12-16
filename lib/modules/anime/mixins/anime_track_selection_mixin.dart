import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/anime/utils/audio_track_fallback.dart';
import 'package:mangayomi/modules/anime/utils/audio_track_label.dart';
import 'package:mangayomi/modules/anime/utils/player_labels.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';
import 'package:mangayomi/modules/anime/utils/track_list_builder.dart';
import 'package:mangayomi/modules/anime/utils/video_prefs.dart';
import 'package:mangayomi/modules/anime/widgets/tv_player_pills.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:media_kit/media_kit.dart';

/// What to say of a video that can't be played, and the ways out: the same
/// one again, or the [other] quality or server not tried yet.
typedef PlaybackFailure = ({
  String reason,
  VoidCallback retry,
  String? other,
  VoidCallback? playOther,
});

/// Manages audio and subtitle track resolution, language preference matching,
/// libmpv active track synchronization, audio decoder fallback recovery,
/// and TV track option builders.
mixin AnimeTrackSelectionMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  Player get trackPlayer;
  Chapter get trackEpisode;
  List<vid.Video> get trackVideos;
  vid.Video get firstVideoForTracks;
  bool get isLocalForTracks;
  String get defaultSubtitleLanguage;

  /// Off, an episode starts without subtitles until one is picked.
  bool get subtitlesOnByDefault;
  String get preferredAudioLanguagesCsv;
  ValueNotifier<VideoPrefs?> get selectedVideoPrefs;
  Future<void> openMediaFromTrackSelection(VideoPrefs prefs, {bool play});

  /// The viewer's choices for the series, which its episodes start with.
  SeriesPicks get seriesPicks;

  bool initSubtitleAndAudio = true;
  SubtitleTrack? activeSubtitleTrack;
  AudioTrack? activeAudioTrack;
  final Set<String> _failedAudioTrackKeys = {};
  final Set<String> _failedAudioCodecs = {};
  String? _requestedAudioLanguage;
  bool _audioFallbackInProgress = false;
  bool _audioFallbackErrorQueued = false;
  String? _playbackErrorCause;
  final Set<String> _failedVideoUrls = {};

  /// Why the video can't be played, shown until another one is opened.
  final ValueNotifier<PlaybackFailure?> playbackFailure = ValueNotifier(null);

  void initializeDefaultSubtitleAndAudioTracks() {
    if (!initSubtitleAndAudio) return;
    initSubtitleAndAudio = false;
    final pickedSub = seriesPicks.subtitle;
    final sourceSubs = firstVideoForTracks.subtitles ?? const <vid.Track>[];
    if (activeSubtitleTrack != null) {
      try {
        unawaited(setSubtitleTrack(activeSubtitleTrack!));
      } catch (_) {}
    } else if (pickedSub?.off == true ||
        (pickedSub == null && !subtitlesOnByDefault)) {
      unawaited(setSubtitleTrack(SubtitleTrack.no()));
    } else if (sourceSubs.isNotEmpty) {
      try {
        final picked = pickedSub == null
            ? -1
            : sameTrackIndex(
                [
                  for (final t in sourceSubs)
                    (title: t.label, language: t.label),
                ],
                pickedSub.title,
                pickedSub.language,
              );
        final defaultTrack = picked >= 0
            ? sourceSubs[picked]
            : findPreferredSourceSubtitleTrack(sourceSubs) ??
                  (_anySubtitleLanguage ? sourceSubs.first : null);
        // None in the requested language: use an embedded one, or none.
        if (defaultTrack == null) {
          unawaited(_chooseEmbeddedSubtitle(otherwise: SubtitleTrack.no()));
          return _initializeDefaultAudioTrack();
        }
        final file = defaultTrack.file ?? "";
        final label = defaultTrack.label;
        final track = (file.startsWith("http") || file.startsWith("file"))
            ? SubtitleTrack.uri(file, title: label, language: label)
            : SubtitleTrack.data(file, title: label, language: label);
        unawaited(setSubtitleTrack(track));
      } catch (_) {}
    } else {
      unawaited(_chooseEmbeddedSubtitle());
    }
    _initializeDefaultAudioTrack();
  }

  /// The stream's own tracks, which the player knows only once the file has
  /// opened, well after it reports the position to start at.
  Future<Tracks> _embeddedTracks() async {
    bool known(Tracks t) => t.video.length > 2 || t.audio.length > 2;
    final tracks = trackPlayer.state.tracks;
    return known(tracks)
        ? tracks
        : trackPlayer.stream.tracks.firstWhere(known, orElse: Tracks.new);
  }

  /// The subtitles picked for the series or in the requested language among
  /// the stream's own, else [otherwise], else those the player chooses.
  Future<void> _chooseEmbeddedSubtitle({SubtitleTrack? otherwise}) async {
    final tracks = [
      for (final t in (await _embeddedTracks()).subtitle)
        if (t.id != 'auto' && t.id != 'no') t,
    ];
    if (!mounted) return;
    final pick = seriesPicks.subtitle;
    final picked = pick == null
        ? -1
        : sameTrackIndex(
            [for (final t in tracks) (title: t.title, language: t.language)],
            pick.title,
            pick.language,
          );
    final track = picked >= 0
        ? tracks[picked]
        : _embeddedInLanguage(tracks) ?? otherwise;
    await (track == null
        ? syncActiveSubtitleTrackFromMpv()
        : setSubtitleTrack(track));
  }

  /// The audio picked for the series among the stream's own, else the one
  /// the player chooses by the preferred languages.
  Future<void> _chooseEmbeddedAudio() async {
    final pick = seriesPicks.audio;
    final tracks = [
      for (final t in (await _embeddedTracks()).audio)
        if (t.id != 'auto' && t.id != 'no') t,
    ];
    if (!mounted) return;
    final picked = pick == null
        ? -1
        : sameTrackIndex(
            [for (final t in tracks) (title: t.title, language: t.language)],
            pick.title,
            pick.language,
          );
    await (picked >= 0
        ? setAudioTrack(tracks[picked])
        : syncActiveAudioTrackFromMpv());
  }

  /// Whether no subtitle language is set, so any will do.
  bool get _anySubtitleLanguage {
    final pref = defaultSubtitleLanguage.trim().toLowerCase();
    return pref.isEmpty || pref == 'auto';
  }

  /// The one of [tracks] in the requested language.
  SubtitleTrack? _embeddedInLanguage(List<SubtitleTrack> tracks) {
    if (_anySubtitleLanguage) return null;
    final pref = defaultSubtitleLanguage.trim().toLowerCase();
    for (final t in tracks) {
      if (audioTrackLanguagesMatch(t.language, pref) ||
          audioTrackLanguagesMatch(t.title, pref)) {
        return t;
      }
    }
    return null;
  }

  void _initializeDefaultAudioTrack() {
    final pickedAudio = seriesPicks.audio;
    final sourceAudios = firstVideoForTracks.audios ?? const <vid.Track>[];
    if (activeAudioTrack != null) {
      try {
        unawaited(setAudioTrack(activeAudioTrack!));
      } catch (_) {}
    } else if (sourceAudios.isNotEmpty) {
      try {
        final picked = pickedAudio == null
            ? -1
            : sameTrackIndex(
                [
                  for (final t in sourceAudios)
                    (title: t.label, language: t.label),
                ],
                pickedAudio.title,
                pickedAudio.language,
              );
        final at = picked >= 0
            ? sourceAudios[picked]
            : findPreferredSourceAudioTrack(sourceAudios) ?? sourceAudios.first;
        final track = AudioTrack.uri(
          at.file ?? "",
          title: at.label,
          language: at.label,
        );
        activeAudioTrack = track;
        unawaited(setAudioTrack(track));
      } catch (_) {}
    } else {
      unawaited(_chooseEmbeddedAudio());
    }
  }

  SubtitleTrack? get effectiveSubtitleTrack {
    if (activeSubtitleTrack != null && activeSubtitleTrack!.id == 'no') {
      return activeSubtitleTrack;
    }
    final playerSubtitle = trackPlayer.state.track.subtitle;
    if (playerSubtitle.id == 'no') {
      return playerSubtitle;
    }
    if (activeSubtitleTrack != null && activeSubtitleTrack!.id != 'auto') {
      return activeSubtitleTrack;
    }
    if (playerSubtitle.id != 'auto') {
      return playerSubtitle;
    }
    final tracks = trackPlayer.state.tracks.subtitle
        .where((t) => t.id != 'auto' && t.id != 'no')
        .toList();
    if (tracks.isNotEmpty) return _embeddedInLanguage(tracks) ?? tracks.first;
    final extSubs = firstVideoForTracks.subtitles;
    if (extSubs != null && extSubs.isNotEmpty) {
      final preferredExt = findPreferredSourceSubtitleTrack(extSubs);
      final st = preferredExt ?? extSubs.first;
      final file = st.file ?? '';
      return (file.startsWith('http') || file.startsWith('file'))
          ? SubtitleTrack.uri(file, title: st.label, language: st.label)
          : SubtitleTrack.data(file, title: st.label, language: st.label);
    }
    return activeSubtitleTrack ?? playerSubtitle;
  }

  vid.Track? findPreferredSourceSubtitleTrack(List<vid.Track> tracks) {
    if (tracks.isEmpty) return null;
    final pref = defaultSubtitleLanguage.trim().toLowerCase();
    if (pref.isNotEmpty && pref != 'auto') {
      for (final track in tracks) {
        if (audioTrackLanguagesMatch(track.label, pref)) {
          return track;
        }
      }
    }
    return null;
  }

  bool isSubtitleTrackSelected(
    SubtitleTrack? candidate,
    SubtitleTrack? effective,
  ) {
    if (candidate == null || effective == null) return false;
    if (candidate.id == 'auto' || candidate.id == 'no') return false;
    if (effective.id == 'auto' || effective.id == 'no') return false;
    if (candidate.id == effective.id) return true;
    if (candidate.title != null &&
        candidate.title!.isNotEmpty &&
        candidate.title == effective.title) {
      return true;
    }
    return false;
  }

  Future<void> syncActiveSubtitleTrackFromMpv() async {
    if (!mounted) return;
    try {
      final active = await _activeSubtitleTrackFn();
      if (!mounted) return;
      if (active.id != 'auto') {
        if (activeSubtitleTrack?.id != active.id ||
            activeSubtitleTrack?.title != active.title ||
            activeSubtitleTrack?.language != active.language) {
          if (mounted) {
            setState(() {
              activeSubtitleTrack = active;
            });
          }
        }
      }
    } catch (_) {}
  }

  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    activeSubtitleTrack = track;
    await trackPlayer.setSubtitleTrack(track);
  }

  /// Picks a subtitle track by hand; the series' other episodes start with
  /// it.
  Future<void> pickSubtitleTrack(SubtitleTrack track) {
    seriesPicks.subtitle = TrackPick.subtitle(track);
    return setSubtitleTrack(track);
  }

  Future<SubtitleTrack> _activeSubtitleTrackFn() async {
    final selectedSub = trackPlayer.state.track.subtitle;
    if (selectedSub.id != 'auto' && selectedSub.id != 'no') {
      return selectedSub;
    }

    final platform = trackPlayer.platform;
    if (platform is! NativePlayer) return selectedSub;
    final sid = await _nativeAudioProperty(platform, 'sid');
    final explicitlySelected = _subtitleTrackForNativeId(sid);
    if (explicitlySelected != null) return explicitlySelected;
    final activeId = await _nativeAudioProperty(
      platform,
      'current-tracks/sub/id',
    );
    return _subtitleTrackForNativeId(activeId) ?? selectedSub;
  }

  SubtitleTrack? _subtitleTrackForNativeId(String? id) {
    if (id == null || id == 'auto' || id == '-1') return null;
    if (id == 'no') return SubtitleTrack.no();
    for (final track in trackPlayer.state.tracks.subtitle) {
      if (track.id == id) return track;
    }
    return SubtitleTrack(id, null, null);
  }

  AudioTrack? get effectiveAudioTrack {
    if (activeAudioTrack != null && activeAudioTrack!.id == 'no') {
      return activeAudioTrack;
    }
    final playerAudio = trackPlayer.state.track.audio;
    if (playerAudio.id == 'no') {
      return playerAudio;
    }
    if (activeAudioTrack != null && activeAudioTrack!.id != 'auto') {
      return activeAudioTrack;
    }
    if (playerAudio.id != 'auto') {
      return playerAudio;
    }
    final tracks = trackPlayer.state.tracks.audio
        .where((t) => t.id != 'auto' && t.id != 'no')
        .toList();
    if (tracks.isNotEmpty) {
      final preferred = _findPreferredAudioTrack(tracks);
      if (preferred != null) return preferred;
    }
    final extAudios = firstVideoForTracks.audios;
    if (extAudios != null && extAudios.isNotEmpty) {
      final preferredExt = findPreferredSourceAudioTrack(extAudios);
      final at = preferredExt ?? extAudios.first;
      return AudioTrack.uri(at.file ?? '', title: at.label, language: at.label);
    }
    return activeAudioTrack ?? playerAudio;
  }

  AudioTrack? _findPreferredAudioTrack(List<AudioTrack> tracks) {
    if (tracks.isEmpty) return null;
    final preferredList = preferredAudioLanguagesCsv
        .split(',')
        .map((l) => l.trim().toLowerCase())
        .where((l) => l.isNotEmpty && l != 'auto')
        .toList();
    for (final pref in preferredList) {
      for (final track in tracks) {
        if (track.id == 'no' || track.id == 'auto') continue;
        if (audioTrackLanguagesMatch(track.language, pref) ||
            audioTrackLanguagesMatch(track.title, pref)) {
          return track;
        }
      }
    }
    return tracks.firstWhere(
      (t) => t.id != 'no' && t.id != 'auto',
      orElse: () => tracks.first,
    );
  }

  vid.Track? findPreferredSourceAudioTrack(List<vid.Track> tracks) {
    if (tracks.isEmpty) return null;
    final preferredList = preferredAudioLanguagesCsv
        .split(',')
        .map((l) => l.trim().toLowerCase())
        .where((l) => l.isNotEmpty && l != 'auto')
        .toList();
    for (final pref in preferredList) {
      for (final track in tracks) {
        if (audioTrackLanguagesMatch(track.label, pref)) {
          return track;
        }
      }
    }
    return null;
  }

  bool isAudioTrackSelected(AudioTrack? candidate, AudioTrack? effective) {
    if (candidate == null || effective == null) return false;
    if (candidate.id == 'auto' || candidate.id == 'no') return false;
    if (effective.id == 'auto' || effective.id == 'no') return false;
    if (candidate.id == effective.id) return true;
    if (candidate.title != null &&
        candidate.title!.isNotEmpty &&
        candidate.title == effective.title) {
      return true;
    }
    return false;
  }

  Future<void> syncActiveAudioTrackFromMpv() async {
    if (!mounted) return;
    try {
      final active = await _activeAudioTrackFn();
      if (!mounted) return;
      if (active.id != 'auto') {
        if (activeAudioTrack?.id != active.id ||
            activeAudioTrack?.title != active.title ||
            activeAudioTrack?.language != active.language) {
          if (mounted) {
            setState(() {
              activeAudioTrack = active;
            });
          }
        }
      }
    } catch (_) {}
  }

  Future<void> setAudioTrack(AudioTrack track) async {
    resetAudioFallbackState();
    _requestedAudioLanguage = track.language ?? _preferredAudioLanguage();
    activeAudioTrack = track;
    await trackPlayer.setAudioTrack(track);
  }

  /// Picks an audio track by hand; the series' other episodes start with it.
  Future<void> pickAudioTrack(AudioTrack track) {
    seriesPicks.audio = track.id == 'no' ? null : TrackPick.audio(track);
    return setAudioTrack(track);
  }

  String? _preferredAudioLanguage() {
    for (final language in preferredAudioLanguagesCsv.split(',')) {
      final value = language.trim();
      if (value.isNotEmpty) return value;
    }
    return null;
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

  Future<AudioTrack> _activeAudioTrackFn() async {
    final selectedAudio = trackPlayer.state.track.audio;
    if (selectedAudio.id != 'auto' && selectedAudio.id != 'no') {
      return selectedAudio;
    }

    final platform = trackPlayer.platform;
    if (platform is! NativePlayer) return selectedAudio;
    final aid = await _nativeAudioProperty(platform, 'aid');
    final explicitlySelected = _audioTrackForNativeId(aid);
    if (explicitlySelected != null) return explicitlySelected;
    final activeId = await _nativeAudioProperty(
      platform,
      'current-tracks/audio/id',
    );
    return _audioTrackForNativeId(activeId) ?? selectedAudio;
  }

  Future<String?> _nativeAudioProperty(
    NativePlayer platform,
    String property,
  ) async {
    try {
      final value = (await platform.getProperty(property)).trim();
      return value.isEmpty ? null : value;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _nativePreferredAudioLanguage() async {
    final platform = trackPlayer.platform;
    if (platform is! NativePlayer) return null;
    final alang = await _nativeAudioProperty(platform, 'alang');
    for (final language in alang?.split(',') ?? const <String>[]) {
      final value = language.trim();
      if (value.isNotEmpty && value != 'auto') return value;
    }
    return null;
  }

  AudioTrack? _audioTrackForNativeId(String? id) {
    if (id == null || id == 'auto' || id == 'no' || id == '-1') return null;
    for (final track in trackPlayer.state.tracks.audio) {
      if (track.id == id) return track;
    }
    return AudioTrack(id, null, null);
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
      final failedTrack = await _activeAudioTrackFn();
      final failedCodec = audioDecoderCodecFromError(message);
      if (_isVideoDecoderError(failedCodec, failedTrack)) return;

      _failedAudioTrackKeys.add(audioTrackFallbackKey(failedTrack));
      if (failedCodec != null) {
        _failedAudioCodecs.add(failedCodec.toLowerCase());
      }
      final requestedLanguage =
          failedTrack.language ??
          _requestedAudioLanguage ??
          _preferredAudioLanguage() ??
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
    if (!mounted || failed == null || track == null) return;
    final cause = _playbackErrorCause ?? mpvError;
    final reason = (track.title ?? '').isEmpty
        ? cause
        : '$cause (${track.title})';
    AppLogger.log('Playback failed: $reason', logLevel: LogLevel.error);
    _failedVideoUrls.add(track.id);
    final next = isLocalForTracks
        ? null
        : trackVideos
              .where((v) => !_failedVideoUrls.contains(v.url))
              .firstOrNull;
    playbackFailure.value = (
      reason: reason,
      retry: () => _retry(failed),
      other: next?.quality,
      playOther: next == null ? null : () => _playInstead(_prefsOf(next)),
    );
  }

  /// Called before each open: a failure belongs to the video it was for, and
  /// the video being opened ([opening]) is worth offering again.
  void clearPlaybackFailure({String? opening}) {
    _playbackErrorCause = null;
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
  Future<void> _retry(VideoPrefs failed) async {
    if (isLocalForTracks) return _playInstead(failed);
    clearPlaybackFailure();
    try {
      final (videos, _, _, _) = await ref.refresh(
        getVideoListProvider(episode: trackEpisode).future,
      );
      if (videos.isEmpty) return;
      _playInstead(_prefsOf(videoOfQuality(videos, failed.videoTrack?.title)));
    } catch (_) {
      // The page shows a source's error, or that it has no video, itself.
    }
  }

  /// Goes on in the quality picked from a list, paused if it was paused. A
  /// local file switches its track in place: a stop unloads it, and the
  /// position 0 it leaves is saved.
  void switchVideo(VideoPrefs quality) {
    selectedVideoPrefs.value = quality;
    if (quality.isLocal && isLocalForTracks) {
      trackPlayer.setVideoTrack(quality.videoTrack!);
    } else {
      final play = trackPlayer.state.playing || playbackFailure.value != null;
      trackPlayer.stop();
      openMediaFromTrackSelection(quality, play: play);
    }
    initSubtitleAndAudio = true;
  }

  /// Plays another video; when [picked] from the TV's quality list it is
  /// kept for the series' next episodes, but a way out of a failure isn't.
  void _playInstead(VideoPrefs prefs, {bool picked = false}) {
    if (!mounted) return;
    final kept = seriesPicks.quality;
    selectedVideoPrefs.value = prefs;
    if (!picked) seriesPicks.quality = kept;
    trackPlayer.stop();
    openMediaFromTrackSelection(prefs);
    initSubtitleAndAudio = true;
  }

  List<({String label, bool selected, VoidCallback onTap})> tvQualityOptions() {
    final videoQuality = buildVideoQualityOptions(
      player: trackPlayer,
      videos: trackVideos,
      isLocal: isLocalForTracks,
    );
    return videoQuality.map((quality) {
      final selected =
          selectedVideoPrefs.value!.videoTrack!.title ==
              quality.videoTrack!.title ||
          isLocalForTracks;
      return (
        label: isLocalForTracks
            ? firstVideoForTracks.quality
            : quality.videoTrack!.title!,
        selected: selected,
        onTap: () {
          if (selectedVideoPrefs.value?.videoTrack?.id ==
              quality.videoTrack?.id) {
            return;
          }
          switchVideo(quality);
        },
      );
    }).toList();
  }

  List<({String label, bool selected, VoidCallback onTap})>
  tvSubtitleOptions() {
    final uniqueSubtitle = buildUniqueSubtitleOptions(
      player: trackPlayer,
      videos: trackVideos,
      isLocal: isLocalForTracks,
    );
    final effective = effectiveSubtitleTrack;
    return uniqueSubtitle.map((sub) {
      final isNone = sub.subtitle?.id == 'no';
      final title = isNone
          ? context.l10n.off
          : (sub.title ?? subtitleTrackLabel(sub.subtitle));
      final selected = isNone
          ? (effective == null || effective.id == 'no')
          : isSubtitleTrackSelected(sub.subtitle, effective);
      return (
        label: title,
        selected: selected,
        onTap: () {
          try {
            unawaited(pickSubtitleTrack(sub.subtitle!));
          } catch (_) {}
        },
      );
    }).toList();
  }

  List<({String label, bool selected, VoidCallback onTap})> tvAudioOptions() {
    final uniqueAudio = buildUniqueAudioOptions(
      player: trackPlayer,
      videos: trackVideos,
      isLocal: isLocalForTracks,
    );
    final effective = effectiveAudioTrack;
    return uniqueAudio.map((aud) {
      final isNone = aud.audio?.id == "no";
      final title = isNone
          ? context.l10n.off
          : (aud.title ?? audioTrackLabel(aud.audio));
      final selected = isNone
          ? (effective == null || effective.id == "no")
          : isAudioTrackSelected(aud.audio, effective);
      return (
        label: title,
        selected: selected,
        onTap: () {
          try {
            unawaited(pickAudioTrack(aud.audio!));
          } catch (_) {}
        },
      );
    }).toList();
  }

  List<TvTrackOption> buildTvQualityOptions() {
    if (isLocalForTracks || trackVideos.isEmpty) return const <TvTrackOption>[];
    final currentTitle = selectedVideoPrefs.value?.videoTrack?.title;
    return [
      for (final video in trackVideos)
        TvTrackOption(
          label: shortQualityLabel(video.quality),
          selected: currentTitle == video.quality,
          onSelect: () {
            if (selectedVideoPrefs.value?.videoTrack?.title == video.quality) {
              return;
            }
            _playInstead(_prefsOf(video), picked: true);
          },
        ),
    ];
  }
}
