import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/trackers/anilist.dart';
import 'package:mangayomi/services/trackers/base_tracker.dart';
import 'package:mangayomi/services/trackers/kitsu.dart';
import 'package:mangayomi/services/trackers/myanimelist.dart';
import 'package:mangayomi/services/trackers/simkl.dart';
import 'package:mangayomi/services/trackers/tracker_response.dart';
import 'package:mangayomi/services/trackers/trakt_tv.dart';

/// Answers every request the trackers make.
void _answer(Object Function(http.Request) body) {
  MClient.rhttpPool.clear();
  MClient.rhttpPool[(
    'dart',
    false,
    MClient.defaultRequestTimeout,
    MClient.defaultConnectTimeout,
    true,
    null,
  )] = MockClient((request) async {
    final answer = body(request);
    return answer is http.Response
        ? answer
        : http.Response(jsonEncode(answer), 200);
  });
}

/// Stands in for the screen's ref: an account signed into the tracker.
class _Account {
  TrackPreference read(dynamic provider) => TrackPreference(
    username: '7',
    oAuth: jsonEncode(
      OAuth(
        accessToken: 't',
        expiresIn: DateTime(2100).millisecondsSinceEpoch,
      ).toJson(),
    ),
  );
}

final _account = _Account();

T _read<T>(ProviderListenable<T> notifier) {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  container.listen(notifier, (_, _) {});
  return container.read(notifier);
}

MyAnimeList _mal(ItemType itemType) => _read(
  myAnimeListProvider(
    syncId: 1,
    itemType: itemType,
    widgetRef: _account,
  ).notifier,
);

Anilist _anilist(ItemType itemType) => _read(
  anilistProvider(syncId: 2, itemType: itemType, widgetRef: _account).notifier,
);

Kitsu _kitsu(ItemType itemType) => _read(
  kitsuProvider(syncId: 3, itemType: itemType, widgetRef: _account).notifier,
);

TraktTv _trakt() => _read(
  traktTvProvider(
    syncId: 5,
    itemType: ItemType.anime,
    widgetRef: _account,
  ).notifier,
);

Simkl _simkl() => _read(
  simklProvider(
    syncId: 4,
    itemType: ItemType.anime,
    widgetRef: _account,
  ).notifier,
);

void main() {
  tearDown(MClient.rhttpPool.clear);

  test('looking a title up never adds it to the list', () async {
    final sent = <String>[];
    _answer((request) {
      sent.add('${request.method} ${request.url.path}');
      return request.url.host.contains('simkl')
          ? [
              {'result': false},
            ]
          : {'num_chapters': 9};
    });
    Track track() => Track(mediaId: 4, status: TrackStatus.reading);

    expect(await _mal(ItemType.manga).findLibItem(track(), true), isNull);
    expect(await _simkl().findLibItem(track(), false), isNull);
    expect(sent, ['GET /v2/manga/4', 'POST /sync/watched/']);
  });

  test('a Trakt show is finished only once it is over', () async {
    var status = 'returning series';
    Map<String, Object> play(int season, int number) => {
      'type': 'episode',
      'watched_at': '2026-01-02T00:00:00.000Z',
      'episode': {'season': season, 'number': number},
    };
    _answer((request) {
      if (request.url.path == '/shows/9') {
        return {'status': status, 'aired_episodes': 3};
      }
      // All three aired episodes and a special.
      return [play(1, 1), play(1, 2), play(1, 3), play(0, 4)];
    });
    Track show() => Track(
      mediaId: 9,
      totalChapter: 3,
      trackingUrl: 'https://trakt.tv/shows/x',
      status: TrackStatus.completed,
      finishedReadingDate: 1,
    );

    final airing = (await _trakt().findLibItem(show(), false))!;
    expect(airing.status, TrackStatus.watching);
    expect(airing.lastChapterRead, 3);
    expect(airing.totalChapter, 0);
    expect(airing.finishedReadingDate, 0);

    status = 'ended';
    final ended = (await _trakt().findLibItem(show(), false))!;
    expect(ended.status, TrackStatus.completed);
    expect(ended.totalChapter, 3);
    expect(
      ended.finishedReadingDate,
      DateTime.utc(2026, 1, 2).millisecondsSinceEpoch,
    );
  });

  test('a novel is searched among novels, a manga without them', () async {
    var aniListQuery = '';
    _answer((request) {
      final url = request.url.toString();
      if (url.contains('myanimelist')) {
        return {
          'data': [
            for (final (id, type) in [(1, 'manga'), (2, 'light_novel')])
              {
                'node': {'id': id, 'title': type, 'media_type': type},
              },
          ],
        };
      }
      if (url.contains('algolia-keys')) {
        return {
          'media': {'key': 'k'},
        };
      }
      if (url.contains('algolia.net')) {
        return {
          'hits': [
            for (final (id, type) in [(1, 'manga'), (2, 'novel')])
              {'id': id, 'canonicalTitle': type, 'subtype': type},
          ],
        };
      }
      aniListQuery = jsonDecode(request.body)['query'] as String;
      return {
        'data': {
          'Page': {'media': []},
        },
      };
    });

    Future<List<int?>> ids(Future<List<dynamic>> found) async => [
      for (final result in await found) result.mediaId as int?,
    ];

    expect(await ids(_mal(ItemType.novel).search('x', true)), [2]);
    expect(await ids(_mal(ItemType.manga).search('x', true)), [1]);
    expect(await ids(_kitsu(ItemType.novel).search('x', true)), [2]);
    expect(await ids(_kitsu(ItemType.manga).search('x', true)), [1]);
    await _anilist(ItemType.novel).search('x', true);
    expect(aniListQuery, contains(' format_in: [NOVEL]'));
    await _anilist(ItemType.manga).search('x', true);
    expect(aniListQuery, contains(' format_not_in: [NOVEL]'));
  });

  test("a refused search says why in the tracker's words", () async {
    String? sent;
    _answer((request) {
      sent = request.url.queryParameters['q'];
      return http.Response(
        '{"message":"invalid q","error":"bad_request"}',
        400,
      );
    });

    await expectLater(
      _mal(ItemType.manga).search('long ' * 30, true),
      throwsA(predicate((e) => '$e' == 'MyAnimeList: invalid q (HTTP 400)')),
    );
    expect(sent, hasLength(64));
    await expectLater(
      _kitsu(ItemType.manga).search('x', true),
      throwsA(predicate((e) => '$e' == 'Kitsu: invalid q (HTTP 400)')),
    );
  });

  test("a tracker's refusal is not read as its list", () async {
    Future<Object?> failure(Future<Object?> Function() call) async {
      try {
        await call();
        return null;
      } catch (e) {
        return e;
      }
    }

    _answer((request) {
      if (request.method == 'POST') return http.Response('{}', 422);
      return request.url.path.endsWith('library-entries')
          ? {'data': []}
          : http.Response('{"errors":[{"title":"Down"}]}', 503);
    });
    final kitsu = _kitsu(ItemType.manga);
    final added = await failure(
      () => kitsu.update(Track(mediaId: 4, status: TrackStatus.reading), true),
    );
    expect((added as TrackerHttpException).isRefusal, isTrue);
    expect(
      '${await failure(() => kitsu.fetchGeneralData(rankingType: "x"))}',
      'Kitsu: Down (HTTP 503)',
    );
  });

  test('a list longer than one AniList page is read to its end', () async {
    _answer((request) {
      final page = jsonDecode(request.body)['variables']['page'] as int;
      return {
        'data': {
          'Page': {
            'pageInfo': {'hasNextPage': page < 3},
            'mediaList': [
              {
                'id': page,
                'status': 'PLANNING',
                'media': {
                  'id': page,
                  'title': {'userPreferred': 'T$page'},
                  'coverImage': {'large': ''},
                },
              },
            ],
          },
        },
      };
    });

    final planned = await _anilist(ItemType.manga).fetchPlanningData();

    expect([for (final entry in planned) entry.mediaId], [1, 2, 3]);
  });

  test(
    'a rating and a date go along only when they were changed here',
    () async {
      var sent = <String>[];
      _answer((request) {
        if (request.method == 'GET') return [];
        sent.add('${request.url.path} ${request.body}');
        return {
          'data': {
            'id': '9',
            'SaveMediaListEntry': {'id': 9},
          },
          'status': 'reading',
          'num_chapters_read': 3,
          'num_episodes_watched': 3,
          'score': 7,
        };
      });
      Track entry({int read = 2, int score = 7}) => Track(
        mediaId: 4,
        libraryId: 9,
        status: TrackStatus.watching,
        lastChapterRead: read,
        score: score,
        startedReadingDate: 0,
        finishedReadingDate: 0,
        trackingUrl: 'https://trakt.tv/shows/x',
      );
      final fields = RegExp(
        'score|rating|startedAt|start_date',
        caseSensitive: false,
      );

      for (final tracker in <BaseTracker>[
        _mal(ItemType.anime),
        _anilist(ItemType.anime),
        _kitsu(ItemType.anime),
        _simkl(),
        _trakt(),
      ]) {
        sent = [];
        await tracker.update(entry(read: 3), false, before: entry());
        expect(sent, everyElement(isNot(contains(fields))), reason: '$tracker');
        expect(sent, hasLength(1));

        sent = [];
        await tracker.update(
          entry(score: 8),
          false,
          before: entry(),
          rated: true,
        );
        expect(sent.join(), contains(fields), reason: '$tracker');
      }
    },
  );

  test('a movie Trakt has watched is not played again', () async {
    final sent = <String>[];
    var plays = <Object>[];
    _answer((request) {
      if (request.method == 'GET') return plays;
      sent.add(request.url.path);
      return {};
    });
    Track movie(int score) => Track(
      mediaId: 4,
      status: TrackStatus.completed,
      score: score,
      trackingUrl: 'https://trakt.tv/movies/x',
    );

    await _trakt().update(movie(0), false);
    plays = [{}];
    // The rating it is compared with is not Trakt's, which never tells it.
    await _trakt().update(movie(8), false, before: movie(8), rated: true);
    await _trakt().update(movie(0), false, before: movie(0), rated: true);

    expect(sent, ['/sync/history', '/sync/ratings', '/sync/ratings/remove']);
  });

  test('a MyAnimeList date of only a year is left alone', () async {
    _answer(
      (_) => {
        'num_chapters': 9,
        'my_list_status': {
          'status': 'reading',
          'num_chapters_read': 3,
          'score': 0,
          'start_date': '2015',
        },
      },
    );

    final track = await _mal(ItemType.manga)
        .findLibItem(Track(mediaId: 4, status: TrackStatus.reading), true);

    expect(track!.lastChapterRead, 3);
    expect(track.startedReadingDate, isNull);
  });

  test('an anime being rewatched on MyAnimeList stays completed', () async {
    var form = <String, String>{};
    _answer((request) {
      form = request.bodyFields;
      return {
        'status': 'completed',
        'is_rewatching': true,
        'num_episodes_watched': 2,
        'score': 0,
      };
    });

    await _mal(ItemType.anime).update(
      Track(mediaId: 4, lastChapterRead: 2, status: TrackStatus.reWatching),
      false,
    );

    expect(form['status'], 'completed');
    expect(form['is_rewatching'], 'true');
  });

  test('each tracker is asked its own way to take a title off', () async {
    final sent = <String>[];
    var status = 200;
    var deleted = true;
    _answer((request) {
      final body = request.body.isEmpty
          ? ''
          : ' ${jsonEncode(jsonDecode(request.body))}';
      sent.add('${request.method} ${request.url.path}$body');
      return http.Response(
        '{"data":{"DeleteMediaListEntry":{"deleted":$deleted}}}',
        status,
      );
    });
    Track track() => Track(
      mediaId: 4,
      libraryId: 9,
      trackingUrl: 'https://trakt.tv/shows/x',
      status: TrackStatus.watching,
    );

    await _mal(ItemType.anime).remove(track(), false);
    await _kitsu(ItemType.anime).remove(track(), false);
    await _anilist(ItemType.anime).remove(track(), false);
    await _simkl().remove(track(), false);
    await _trakt().remove(track(), false);

    expect(sent[0], 'DELETE /v2/anime/4/my_list_status');
    expect(sent[1], 'DELETE /api/edge/library-entries/9');
    expect(sent[2], contains('DeleteMediaListEntry'));
    expect(sent[2], contains('"variables":{"id":9}'));
    expect(
      sent[3],
      'POST /sync/history/remove {"shows":[{"ids":{"simkl":4}}]}',
    );
    expect(sent.skip(4), [
      for (final list in ['history', 'watchlist', 'ratings'])
        'POST /sync/$list/remove {"shows":[{"ids":{"trakt":4}}]}',
    ]);

    deleted = false;
    await expectLater(
      _anilist(ItemType.anime).remove(track(), false),
      throwsException,
    );

    // Not there to begin with is fine.
    status = 404;
    await _mal(ItemType.manga).remove(track(), true);
    await _kitsu(ItemType.manga).remove(track(), true);
    status = 500;
    await expectLater(
      _mal(ItemType.manga).remove(track(), true),
      throwsA(isA<TrackerHttpException>()),
    );
  });

  test(
    'progress set back on the card is taken out on Trakt and Simkl',
    () async {
      final sent = <String, Object?>{};
      _answer((request) {
        if (request.method == 'GET') {
          // The first season was left at its second episode.
          return [
            for (final (season, number) in [(1, 1), (1, 2), (2, 1), (2, 2)])
              {
                'type': 'episode',
                'episode': {'season': season, 'number': number},
              },
          ];
        }
        sent[request.url.path] = jsonDecode(request.body);
        return {};
      });
      Track show(int read) => Track(
        mediaId: 9,
        libraryId: 1,
        lastChapterRead: read,
        trackingUrl: 'https://trakt.tv/shows/x',
        status: TrackStatus.watching,
      );

      await _trakt().update(show(1), false, before: show(4));

      expect(sent, {
        '/sync/history/remove': {
          'shows': [
            {
              'ids': {'trakt': 9},
              'seasons': [
                {
                  'number': 1,
                  'episodes': [
                    {'number': 2},
                  ],
                },
                {
                  'number': 2,
                  'episodes': [
                    {'number': 1},
                    {'number': 2},
                  ],
                },
              ],
            },
          ],
        },
      });

      sent.clear();
      await _simkl().update(show(1), false, before: show(3));

      expect(sent['/sync/history/remove'], {
        'shows': [
          {
            'ids': {'simkl': 9},
            'episodes': [
              {'number': 2},
              {'number': 3},
            ],
          },
        ],
      });
    },
  );

  test('a season list Trakt does not give sends no episode', () async {
    final sent = <String>[];
    _answer((request) {
      if (request.method != 'GET') sent.add(request.url.path);
      return request.url.path.endsWith('/seasons')
          ? http.Response('{}', 503)
          : [];
    });

    await expectLater(
      _trakt().update(
        Track(
          mediaId: 9,
          lastChapterRead: 14,
          trackingUrl: 'https://trakt.tv/shows/x',
          status: TrackStatus.watching,
        ),
        false,
      ),
      throwsA(isA<TrackerHttpException>()),
    );
    expect(sent, isEmpty);
  });
}
