import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/trackers/tracker_cover.dart';

void main() {
  group('a Trakt cover', () {
    test('is fetched directly, with the scheme Trakt leaves off', () {
      final entry = {
        'images': {
          'poster': ['media.trakt.tv/p.jpg'],
        },
      };
      expect(traktCoverUrl(entry, null), 'https://media.trakt.tv/p.jpg');
    });

    test('prefers fanart, and the entry over its nested show', () {
      final entry = {
        'images': {
          'poster': ['media.trakt.tv/p.jpg'],
        },
        'show': {
          'images': {
            'fanart': ['media.trakt.tv/f.jpg'],
          },
        },
      };
      expect(traktCoverUrl(entry, 'show'), 'https://media.trakt.tv/f.jpg');
    });

    test('is empty without images and keeps a scheme it already has', () {
      expect(
        traktCoverUrl({
          'images': {'poster': []},
        }, 'show'),
        '',
      );
      expect(
        traktCoverUrl({
          'images': {
            'poster': ['http://x/p.jpg'],
          },
        }, null),
        'http://x/p.jpg',
      );
    });
  });

  test('a Simkl cover is on simkl.in', () {
    expect(simklPosterUrl('12/ab'), 'https://simkl.in/posters/12/ab_m.webp');
    expect(simklFanartUrl('9'), 'https://simkl.in/fanart/9_medium.jpg');
  });
}
