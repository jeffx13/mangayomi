import 'package:mangayomi/models/video.dart' as vid;
import 'package:mangayomi/modules/anime/utils/audio_track_label.dart';
import 'package:media_kit/media_kit.dart';

/// The mpv property the skip button reads its length from, in seconds.
const introLengthProperty = 'user-data/current-anime/intro-length';

/// The viewer's choices while watching a series, kept while the app runs:
/// its other episodes (Next, Previous, autoplay, or opened again) start
/// with the same quality, subtitles (or none), audio, speed, subtitle
/// delay and speed, and skip length. A relaunch, or another series, starts
/// from the settings.
class SeriesPicks {
  String? quality;
  SubtitleTrack? subtitle;
  AudioTrack? audio;
  double? speed;
  int? subDelayMs;
  double? subSpeed;
  int? introLength;

  static final _bySeries = <int, SeriesPicks>{};

  /// The choices for the series [seriesId]; an episode without a series gets
  /// a set that isn't kept.
  static SeriesPicks of(int? seriesId) => seriesId == null
      ? SeriesPicks()
      : _bySeries.putIfAbsent(seriesId, SeriesPicks.new);
}

/// The video in [videos] with the [quality] picked for another episode, or
/// else the first.
vid.Video videoOfQuality(List<vid.Video> videos, String? quality) =>
    videos.firstWhere((v) => v.quality == quality, orElse: () => videos.first);

/// The index in [tracks] (each given as title and language) of the track
/// matching one picked in another episode, [title] in [language]: the same
/// title, else the same language; -1 for none.
int sameTrackIndex(
  List<({String? title, String? language})> tracks,
  String? title,
  String? language,
) {
  final wanted = title?.trim().toLowerCase() ?? '';
  if (wanted.isNotEmpty) {
    final i = tracks.indexWhere((t) => t.title?.trim().toLowerCase() == wanted);
    if (i >= 0) return i;
  }
  for (final name in [language, title]) {
    final i = tracks.indexWhere(
      (t) =>
          audioTrackLanguagesMatch(t.language, name) ||
          audioTrackLanguagesMatch(t.title, name),
    );
    if (i >= 0) return i;
  }
  return -1;
}
