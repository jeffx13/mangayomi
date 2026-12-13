import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/services/trackers/anilist.dart';
import 'package:mangayomi/services/trackers/kitsu.dart';

void main() {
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
}
