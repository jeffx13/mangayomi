import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/trackers/kitsu.dart';
import 'package:mangayomi/services/trackers/myanimelist.dart';
import 'package:mangayomi/services/trackers/trakt_tv.dart';

void main() {
  group('Kitsu library entries', () {
    final body = {
      'data': [
        {
          'id': '9001',
          'relationships': {
            'manga': {
              'data': {'type': 'manga', 'id': '20'},
            },
          },
        },
        {
          'id': '9002',
          'relationships': {
            'manga': {
              'data': {'type': 'manga', 'id': '10'},
            },
          },
        },
      ],
      'included': [
        {
          'id': '10',
          'attributes': {'canonicalTitle': 'Ten'},
        },
        {
          'id': '20',
          'attributes': {'canonicalTitle': 'Twenty'},
        },
      ],
    };

    test('the media id is the related media, not the entry', () {
      final entry = (body['data'] as List).first as Map<String, dynamic>;
      expect(kitsuMediaId(entry, 'manga'), 20);
    });

    test('included media are found by id, whatever their order', () {
      final byId = kitsuIncludedById(body);
      expect(byId[20]!['canonicalTitle'], 'Twenty');
      expect(byId[10]!['canonicalTitle'], 'Ten');
    });

    test('a response with no included media has none', () {
      expect(kitsuIncludedById({'data': []}), isEmpty);
    });
  });

  group('MyAnimeList search', () {
    test('asks for a page of results with their details', () {
      final q = malSearchUri('https://x/v2', ' Berserk ', true).queryParameters;
      expect(q['q'], 'Berserk');
      expect(q['limit'], '20');
      expect(q['fields'], contains('num_chapters'));
    });

    test('maps the listed nodes without a request each', () {
      final results = malSearchResults(
        {
          'data': [
            {
              'node': {
                'id': 2,
                'title': 'Berserk',
                'num_chapters': 364,
                'media_type': 'one_shot',
                'status': 'currently_publishing',
                'main_picture': {'medium': 'https://x/2.jpg'},
              },
            },
          ],
        },
        true,
        3,
      );
      expect(results.single.mediaId, 2);
      expect(results.single.totalChapter, 364);
      expect(results.single.publishingType, 'one shot');
      expect(results.single.coverUrl, 'https://x/2.jpg');
      expect(results.single.trackingUrl, 'https://myanimelist.net/manga/2');
    });
  });

  group('Trakt history', () {
    test('each watched episode counts once, specials not', () {
      Map<String, Object> play(int season, int number) => {
        'type': 'episode',
        'episode': {'season': season, 'number': number},
      };
      expect(
        traktWatchedEpisodes([
          play(2, 1),
          play(1, 1),
          play(1, 1),
          play(0, 3),
          {'type': 'movie'},
        ]),
        [(1, 1), (2, 1)],
      );
    });

    const all = [(1, 1), (1, 2), (1, 3), (2, 1), (2, 2), (2, 3)];

    test('only episodes after as many as are watched are sent', () {
      expect(traktUnwatched(4, [(1, 1), (1, 2)], all), [(1, 3), (2, 1)]);
      expect(traktUnwatched(5, all.take(3).toList(), all), [(2, 1), (2, 2)]);
      expect(traktUnwatched(3, all.take(3).toList(), all), isEmpty);
      // One left out on the site stays out, and one ahead is not told again.
      expect(traktUnwatched(4, [(1, 1), (2, 1)], all), [(1, 3)]);
    });

    test('a show without season data is one run', () {
      expect(traktUnwatched(3, [(1, 1)], const []), [(1, 2), (1, 3)]);
    });

    test('episodes go by their season, dated only to be added', () {
      expect(traktSeasonPayload([(1, 3), (2, 1)], 'now'), [
        {
          'number': 1,
          'episodes': [
            {'watched_at': 'now', 'number': 3},
          ],
        },
        {
          'number': 2,
          'episodes': [
            {'watched_at': 'now', 'number': 1},
          ],
        },
      ]);
      expect(traktSeasonPayload([(1, 3)]).single['episodes'], [
        {'number': 3},
      ]);
    });
  });
}
