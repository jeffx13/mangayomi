import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/services/trackers/anilist_values.dart';
import 'package:mangayomi/services/trackers/kitsu.dart';
import 'package:mangayomi/services/trackers/simkl.dart';
import 'package:mangayomi/services/trackers/tracker_cover.dart';

/// What each service's values are here, and ours to it.
void main() {
  test('an AniList date round-trips; none is 0, never 1970', () {
    int read(Map<String, dynamic> entry) =>
        parseAnilistDate(entry, 'startedAt');
    final ms = read({
      'startedAt': {'year': 2024, 'month': 3, 'day': 9},
    });
    expect(anilistFuzzyDate(ms), {'year': 2024, 'month': 3, 'day': 9});
    expect(read({}), 0);
    expect(
      read({
        'startedAt': {'year': null, 'month': null, 'day': null},
      }),
      0,
    );
    for (final none in [null, 0, DateTime(1970).millisecondsSinceEpoch]) {
      expect(anilistFuzzyDate(none), {
        'year': null,
        'month': null,
        'day': null,
      }, reason: '$none');
    }
  });

  test('AniList and Kitsu averages are out of ten, and none is null', () {
    expect(anilistAverageOutOfTen(82), 8.2);
    expect(anilistAverageOutOfTen(null), isNull);
    expect(kitsuRatingOutOfTen('79.5'), 7.95);
    expect(kitsuRatingOutOfTen(60), 6.0);
    expect(kitsuRatingOutOfTen(null), isNull);
  });

  test('a score badge shows one decimal and nothing for no score', () {
    expect(TrackSearch(score: 8.25).scoreLabel, '8.3');
    expect(TrackSearch(score: 0).scoreLabel, isNull);
    expect(TrackSearch().scoreLabel, isNull);
  });

  test('a Trakt cover is its fanart before its poster, the entry before its '
      'show, with the scheme Trakt leaves off', () {
    Map<String, dynamic> images(String kind, List<String> urls) => {
      'images': {kind: urls},
    };
    for (final (entry, nested, url) in [
      (
        images('poster', ['media.trakt.tv/p.jpg']),
        null,
        'media.trakt.tv/p.jpg',
      ),
      (
        {
          ...images('poster', ['media.trakt.tv/p.jpg']),
          'show': images('fanart', ['media.trakt.tv/f.jpg']),
        },
        'show',
        'media.trakt.tv/f.jpg',
      ),
    ]) {
      expect(traktCoverUrl(entry, nested), 'https://$url');
    }
    expect(traktCoverUrl(images('poster', []), 'show'), '');
    expect(
      traktCoverUrl(images('poster', ['http://x/p.jpg']), null),
      'http://x/p.jpg',
    );
  });

  test('a Simkl cover is on simkl.in', () {
    expect(simklPosterUrl('12/ab'), 'https://simkl.in/posters/12/ab_m.webp');
    expect(simklFanartUrl('9'), 'https://simkl.in/fanart/9_medium.jpg');
  });

  test('an anime is one to Simkl, not a TV show; a manga is a movie', () {
    expect((simklMediaType(false), simklSearchType(false)), ('anime', 'anime'));
    expect((simklMediaType(true), simklSearchType(true)), ('movies', 'tv'));
  });

  test('Simkl gets episodes 1 through the progress, none without any', () {
    expect(simklEpisodes(null), isEmpty);
    expect(simklEpisodes(0), isEmpty);
    expect(simklEpisodes(2), {
      'episodes': [
        {'number': 1},
        {'number': 2},
      ],
    });
  });
}
