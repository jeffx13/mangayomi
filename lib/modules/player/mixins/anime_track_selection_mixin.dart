import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/player/utils/video_prefs.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:media_kit/media_kit.dart';

/// Which subtitle and audio track the episode plays with: what the series'
/// picks and the languages ask for, what mpv chose, and what the viewer picks.
mixin AnimeTrackSelectionMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  Player get trackPlayer;
  Chapter get trackEpisode;
  List<vid.Video> get trackVideos;

  /// Fresh links, asked for again, are the episode's videos from then on.
  set trackVideos(List<vid.Video> videos);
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

  /// Those of the title whose files play, where that is another source's.
  SeriesPicks get sourcePicks;

  bool initSubtitleAndAudio = true;
  SubtitleTrack? activeSubtitleTrack;
  AudioTrack? activeAudioTrack;

  void initializeDefaultSubtitleAndAudioTracks() {
    if (!initSubtitleAndAudio) return;
    initSubtitleAndAudio = false;
    final pickedSub = seriesPicks.subtitle;
    final sourceSubs = firstVideoForTracks.subtitles ?? const <vid.Track>[];
    final added = seriesPicks.addedSubtitle(trackEpisode.id);
    if (activeSubtitleTrack != null) {
      try {
        unawaited(setSubtitleTrack(activeSubtitleTrack!));
      } catch (_) {}
    } else if (added != null && pickedSub?.off != true) {
      unawaited(setSubtitleTrack(added));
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
        unawaited(setSubtitleTrack(sourceSubtitle(defaultTrack)));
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
        final at = startingSourceAudio(
          sourceAudios,
          pickedAudio,
          preferredAudioLanguagesCsv,
        )!;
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
      return sourceSubtitle(preferredExt ?? extSubs.first);
    }
    return activeSubtitleTrack ?? playerSubtitle;
  }

  SubtitleTrack sourceSubtitle(vid.Track track) {
    final file = track.file ?? '';
    final label = track.label;
    return file.startsWith('http') || file.startsWith('file')
        ? SubtitleTrack.uri(file, title: label, language: label)
        : SubtitleTrack.data(file, title: label, language: label);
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
  ) =>
      candidate != null &&
      effective != null &&
      _sameTrack(
        (candidate.id, candidate.title),
        (effective.id, effective.title),
      );

  static bool _sameTrack((String, String?) a, (String, String?) b) {
    const none = {'auto', 'no'};
    if (none.contains(a.$1) || none.contains(b.$1)) return false;
    return a.$1 == b.$1 || (a.$2?.isNotEmpty == true && a.$2 == b.$2);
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
          setState(() => activeSubtitleTrack = active);
        }
      }
    } catch (_) {}
  }

  Future<void> setSubtitleTrack(SubtitleTrack track) async {
    activeSubtitleTrack = track;
    await trackPlayer.setSubtitleTrack(track);
  }

  /// Picks a subtitle track by hand; the series' other episodes start with
  /// it, and a file added to this one is forgotten for another.
  Future<void> pickSubtitleTrack(SubtitleTrack track) {
    _subtitlePicks++;
    if (track.id != 'no' && !_isAdded(track)) {
      seriesPicks.forgetSubtitle(trackEpisode.id);
    }
    seriesPicks.subtitle = TrackPick.subtitle(track);
    return setSubtitleTrack(track);
  }

  int _subtitlePicks = 0;

  /// Whether [track] is the file added to this episode, as mpv lists it.
  bool _isAdded(SubtitleTrack track) {
    final added = seriesPicks.addedSubtitle(trackEpisode.id);
    if (added == null) return false;
    // mpv lists what was added without a name or language under these.
    bool named(SubtitleTrack t) =>
        t.title == (added.title ?? 'external') &&
        t.language == (added.language ?? 'auto');
    return track.id == added.id ||
        !track.uri &&
            named(track) &&
            trackPlayer.state.tracks.subtitle.where(named).length == 1;
  }

  /// A file of the viewer's own, kept for this episode.
  Future<void> addSubtitleTrack(SubtitleTrack track) async {
    final episode = trackEpisode.id;
    await pickSubtitleTrack(track);
    if (episode != null) unawaited(_keepSubtitle(episode, track));
  }

  Future<void> _keepSubtitle(int episode, SubtitleTrack track) async {
    final pick = _subtitlePicks;
    final picks = seriesPicks;
    try {
      final bytes = await subtitleBytes(track.id);
      // Another was picked meanwhile.
      if (pick == _subtitlePicks) {
        await picks.keepSubtitle(episode, bytes, track);
      }
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'added subtitle');
    }
  }

  @protected
  Future<List<int>> subtitleBytes(String source) async {
    if (!source.startsWith('http')) return File(source).readAsBytes();
    final client = MClient.httpClient(settings: MClient.downloadSettings);
    final response = await client.get(Uri.parse(source));
    if (response.statusCode != 200) {
      throw HttpException('${response.statusCode}', uri: Uri.parse(source));
    }
    return response.bodyBytes;
  }

  Future<SubtitleTrack> _activeSubtitleTrackFn() async {
    final selectedSub = trackPlayer.state.track.subtitle;
    if (selectedSub.id != 'auto' && selectedSub.id != 'no') {
      return selectedSub;
    }

    final platform = trackPlayer.platform;
    if (platform is! NativePlayer) return selectedSub;
    final sid = await nativeProperty(platform, 'sid');
    final explicitlySelected = _subtitleTrackForNativeId(sid);
    if (explicitlySelected != null) return explicitlySelected;
    final activeId = await nativeProperty(platform, 'current-tracks/sub/id');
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
      final preferredExt = preferredSourceAudio(extAudios, _preferredAudio);
      final at = preferredExt ?? extAudios.first;
      return AudioTrack.uri(at.file ?? '', title: at.label, language: at.label);
    }
    return activeAudioTrack ?? playerAudio;
  }

  Iterable<String> get _preferredAudio =>
      audioLanguagesOf(preferredAudioLanguagesCsv);

  AudioTrack? _findPreferredAudioTrack(List<AudioTrack> tracks) {
    if (tracks.isEmpty) return null;
    for (final pref in _preferredAudio) {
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

  bool isAudioTrackSelected(AudioTrack? candidate, AudioTrack? effective) =>
      candidate != null &&
      effective != null &&
      _sameTrack(
        (candidate.id, candidate.title),
        (effective.id, effective.title),
      );

  Future<void> syncActiveAudioTrackFromMpv() async {
    if (!mounted) return;
    try {
      final active = await readAudioTrack();
      if (!mounted) return;
      if (active.id != 'auto') {
        if (activeAudioTrack?.id != active.id ||
            activeAudioTrack?.title != active.title ||
            activeAudioTrack?.language != active.language) {
          setState(() => activeAudioTrack = active);
        }
      }
    } catch (_) {}
  }

  Future<void> setAudioTrack(AudioTrack track) async {
    activeAudioTrack = track;
    await trackPlayer.setAudioTrack(track);
  }

  /// Picks an audio track by hand; the series' other episodes start with it.
  Future<void> pickAudioTrack(AudioTrack track) {
    seriesPicks.audio = track.id == 'no' ? null : TrackPick.audio(track);
    return setAudioTrack(track);
  }

  String? preferredAudioLanguage() {
    for (final language in preferredAudioLanguagesCsv.split(',')) {
      final value = language.trim();
      if (value.isNotEmpty) return value;
    }
    return null;
  }

  Future<AudioTrack> readAudioTrack() async {
    final selectedAudio = trackPlayer.state.track.audio;
    if (selectedAudio.id != 'auto' && selectedAudio.id != 'no') {
      return selectedAudio;
    }

    final platform = trackPlayer.platform;
    if (platform is! NativePlayer) return selectedAudio;
    final aid = await nativeProperty(platform, 'aid');
    final explicitlySelected = _audioTrackForNativeId(aid);
    if (explicitlySelected != null) return explicitlySelected;
    final activeId = await nativeProperty(platform, 'current-tracks/audio/id');
    return _audioTrackForNativeId(activeId) ?? selectedAudio;
  }

  Future<String?> nativeProperty(NativePlayer platform, String property) async {
    try {
      final value = (await platform.getProperty(property)).trim();
      return value.isEmpty ? null : value;
    } catch (_) {
      return null;
    }
  }

  AudioTrack? _audioTrackForNativeId(String? id) {
    if (id == null || id == 'auto' || id == 'no' || id == '-1') return null;
    for (final track in trackPlayer.state.tracks.audio) {
      if (track.id == id) return track;
    }
    return AudioTrack(id, null, null);
  }
}
