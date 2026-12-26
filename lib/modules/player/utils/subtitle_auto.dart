import 'dart:async';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/player/utils/audio_track_label.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/subtitles/subtitle_options.dart';
import 'package:mangayomi/services/subtitles/subtitle_search.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:media_kit/media_kit.dart';

/// Whether [episode] is to be given a subtitle by itself: the series' last one
/// came from the search, neither Off nor another language was picked since,
/// and it has none in that language.
bool wantsFoundSubtitle(
  SeriesPicks picks,
  int? episode,
  Iterable<String?> present, {
  bool second = false,
}) {
  final kept = picks.searched('subtitles');
  final found = second ? (kept?['second'] as Map?) : kept;
  final language = found?['language'] as String?;
  if (language == null) return false;
  if (picks.addedSubtitle(episode, second: second) != null) return false;
  final base = language.split('-').first;
  bool isIt(String? said) => audioTrackLanguagesMatch(said, base);
  if (second ? picks.second : picks.subtitle case final picked?) {
    if (picked.off || !isIt(picked.language) && !isIt(picked.title)) {
      return false;
    }
  }
  return !present.any(isIt);
}

/// Fetches the episode's subtitles where the series' last ones were found by
/// the search, and hands them to [add] and [addSecond] while [current] holds.
Future<void> followSubtitle({
  required Chapter episode,
  required Player player,
  required List<vid.Video> videos,
  required SeriesPicks picks,
  required SubtitleSearch Function(
    EpisodeQuery episode, {
    Duration? length,
    String? imdb,
  })
  searchOf,
  required bool Function() current,
  required Future<void> Function(SubtitleTrack track, SubtitleFile file) add,
  required Future<void> Function(SubtitleTrack track) addSecond,
}) async {
  if (picks.searched('subtitles') == null) return;
  if (!SubtitleOptions.read().byItself) return;
  SubtitleSearch? search;
  try {
    // The video's own tracks are known once it has a length.
    final length = player.state.duration > Duration.zero
        ? player.state.duration
        : await player.stream.duration
              .firstWhere((d) => d > Duration.zero)
              .timeout(const Duration(minutes: 1));
    if (!current()) return;
    final present = [
      for (final video in videos)
        for (final track in video.subtitles ?? const <vid.Track>[]) track.label,
      for (final track in player.state.tracks.subtitle) ...[
        track.language,
        track.title,
      ],
    ];
    final first = wantsFoundSubtitle(picks, episode.id, present);
    final second = wantsFoundSubtitle(picks, episode.id, present, second: true);
    if (!first && !second) return;
    final query = await episodeQueryOf(episode);
    if (!current()) return;
    search = searchOf(query, length: length);
    for (final second in [if (first) false, if (second) true]) {
      final file = await search.auto(second: second);
      if (!current()) return;
      // Another may have been picked meanwhile.
      if (file == null ||
          !wantsFoundSubtitle(picks, episode.id, present, second: second)) {
        continue;
      }
      final track = SubtitleTrack.uri(
        file.path,
        title: file.title,
        language: file.language,
      );
      await (second ? addSecond(track) : add(track, file));
    }
  } catch (e) {
    // It never played, or the search failed: nothing is put up by itself.
    AppLogger.log('[subtitles] by itself: $e');
  } finally {
    search?.dispose();
  }
}
