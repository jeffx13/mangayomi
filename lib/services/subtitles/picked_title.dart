import 'package:mangayomi/services/episode_query.dart';
import 'package:mangayomi/services/series_memory.dart';

/// The title the subtitle search last went by for the series of [playing],
/// and the episode as that title counts it; null where it knows none.
({String imdb, String title, bool film, EpisodeQuery episode})? pickedTitleOf(
  EpisodeQuery playing,
) {
  final series = playing.seriesId;
  final memory = series == null ? null : SeriesMemory.read(series, 'subtitles');
  return switch (memory) {
    {
      'season': final int season,
      'imdb': final String imdb,
      'title': final String title,
    }
        when season == playing.season =>
      (
        imdb: imdb,
        title: title,
        film: memory['film'] == true,
        episode: switch (memory['asked']) {
          {'season': final int season, 'by': final int by} => playing.shifted(
            by,
            season: season,
          ),
          _ => playing,
        },
      ),
    _ => null,
  };
}
