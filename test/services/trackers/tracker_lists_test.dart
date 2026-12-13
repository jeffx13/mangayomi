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
      expect(results.single.trackingUrl, 'https://myanimelist.net/manga/2');
    });
  });

  group('Trakt history', () {
    test('counts each watched episode once', () {
      expect(
        traktWatchedEpisodes([
          {
            'type': 'episode',
            'episode': {
              'ids': {'trakt': 1},
            },
          },
          {
            'type': 'episode',
            'episode': {
              'ids': {'trakt': 1},
            },
          },
          {
            'type': 'episode',
            'episode': {
              'ids': {'trakt': 2},
            },
          },
          {'type': 'movie'},
        ]),
        2,
      );
    });

    List<(int, int)> numbers(List<Map<String, dynamic>> payload) => [
      for (final s in payload)
        for (final e in s['episodes'] as List)
          (s['number'] as int, e['number'] as int),
    ];

    test('only episodes after the watched ones are sent', () {
      final payload = traktSeasonPayload(2, 4, const [(1, 3), (2, 3)], 'now');
      expect(numbers(payload), [(1, 3), (2, 1)]);
    });

    test('a later season starts where the history ends', () {
      final payload = traktSeasonPayload(3, 5, const [(1, 3), (2, 3)], 'now');
      expect(numbers(payload), [(2, 1), (2, 2)]);
    });

    test('a show without season data is one run', () {
      expect(numbers(traktSeasonPayload(1, 3, const [], 'now')), [
        (1, 2),
        (1, 3),
      ]);
    });

    test('nothing new sends nothing', () {
      expect(traktSeasonPayload(3, 3, const [(1, 3)], 'now'), isEmpty);
    });
  });
}
