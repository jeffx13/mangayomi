import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';

void main() {
  group('SeriesPicks.of', () {
    test('a series keeps its picks for its other episodes', () {
      SeriesPicks.of(7).quality = '720p';
      expect(SeriesPicks.of(7).quality, '720p');
      expect(SeriesPicks.of(8).quality, isNull);
    });

    test('an episode without a series gets picks that are not kept', () {
      SeriesPicks.of(null).quality = '720p';
      expect(SeriesPicks.of(null).quality, isNull);
    });
  });

  group('videoOfQuality', () {
    final videos = [Video('a', '1080p', 'a'), Video('b', '720p', 'b')];

    test('the same quality, else the first video', () {
      expect(videoOfQuality(videos, '720p').url, 'b');
      expect(videoOfQuality(videos, '480p').url, 'a');
      expect(videoOfQuality(videos, null).url, 'a');
    });
  });

  group('sameTrackIndex', () {
    final tracks = <({String? title, String? language})>[
      (title: 'Commentary', language: 'eng'),
      (title: 'Japanese 5.1', language: 'jpn'),
      (title: 'Japanese Stereo', language: 'jpn'),
    ];

    test('the same title wins, whatever its case or padding', () {
      expect(sameTrackIndex(tracks, ' japanese stereo ', 'eng'), 2);
    });

    test('without the title, the first track in the same language', () {
      expect(sameTrackIndex(tracks, 'Japanese 7.1', 'ja'), 1);
      expect(sameTrackIndex(tracks, null, 'jpn'), 1);
    });

    test('no match is -1', () {
      expect(sameTrackIndex(tracks, 'French', 'fra'), -1);
      expect(sameTrackIndex(tracks, null, null), -1);
      expect(sameTrackIndex(const [], 'Japanese', 'jpn'), -1);
    });
  });
}
