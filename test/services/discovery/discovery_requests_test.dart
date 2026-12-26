import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/anilist_limit.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/discovery/fetch_watch_order.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

Map<String, dynamic> _hit(int id, String romaji) => {
  'id': id,
  'title': {'romaji': romaji},
};

Map<String, dynamic> _page(List<Map<String, dynamic>> media) => {
  'data': {
    'Page': {'media': media},
  },
};

Future<T> _with<T>(
  Future<http.Response> Function(http.Request) handler,
  Future<T> Function() body,
) => http.runWithClient(body, () => MockClient(handler));

void main() {
  setUp(ServiceAvailability.forget);
  tearDown(ServiceAvailability.forget);

  group('AniList title search', () {
    test('takes the hit whose titles match, not the first', () async {
      final id = await _with(
        (_) async =>
            _json(_page([_hit(1, 'Naruto Shippuden'), _hit(2, 'One Piece')])),
        () => searchMediaId(ItemType.manga, 'One Piece'),
      );
      expect(id, 2);
    });

    test('finds nothing when no hit is close', () async {
      final id = await _with(
        (_) async => _json(_page([_hit(1, 'Bleach')])),
        () => searchMediaId(ItemType.manga, 'One Piece'),
      );
      expect(id, isNull);
    });
  });

  group('no connection', () {
    test(
      'AniList reports itself unavailable without being recorded as down',
      () async {
        await expectLater(
          _with(
            (_) async => throw const SocketException('Failed host lookup'),
            () => searchMediaId(ItemType.manga, 'One Piece'),
          ),
          throwsA(isA<DiscoveryUnavailable>()),
        );
        expect(ServiceAvailability.outage(DiscoveryService.anilist), isNull);
      },
    );

    test('the title lookup falls back to Kitsu', () async {
      final ref = await _with((request) async {
        if (request.url.host.contains('anilist')) {
          throw http.ClientException('Connection refused');
        }
        return _json({
          'data': [
            {
              'id': '42',
              'type': 'manga',
              'attributes': {
                'canonicalTitle': 'One Piece',
                'titles': {'en_jp': 'One Piece'},
              },
            },
          ],
        });
      }, () => searchMediaRef(ItemType.manga, 'One Piece'));
      expect(ref, (DiscoveryService.kitsu, 42));
    });
  });

  test('a watch order cut short by a failed request says so', () async {
    Map<String, dynamic> anime(int id) => {
      'id': id,
      'type': 'ANIME',
      'title': {'romaji': 'Season $id'},
    };
    var fail = true;
    final plan = await _with(
      (request) async {
        final id = jsonDecode(request.body)['variables']['id'] as int;
        if (fail && id == 2) return _json({'errors': []}, 400);
        return _json({
          'data': {
            'Media': {
              ...anime(id),
              'relations': {
                'edges': [
                  if (id == 1) {'relationType': 'SEQUEL', 'node': anime(2)},
                ],
              },
            },
          },
        });
      },
      () async {
        final cut = await fetchWatchOrder('1');
        fail = false;
        return (cut, await fetchWatchOrder('1'));
      },
    );

    expect(plan.$1.items, hasLength(2));
    expect(plan.$1.partial, isTrue);
    expect(plan.$2.partial, isFalse);
  });

  group('a public list', () {
    setUp(clearAnilistLimit);
    tearDown(clearAnilistLimit);

    test('asks for its season without signing in', () async {
      final asked = <String>[];
      final headers = <String>[];
      await _with(
        (request) async {
          asked.add((jsonDecode(request.body) as Map)['query'] as String);
          headers.addAll(request.headers.keys);
          return _json(_page([_hit(1, 'One Piece')]));
        },
        () async {
          final now = DateTime(2026, 8, 3);
          await fetchDiscoverShelf(
            ItemType.anime,
            DiscoverShelf.thisSeason,
            now: now,
          );
          await fetchDiscoverShelf(
            ItemType.manga,
            DiscoverShelf.thisSeason,
            adult: true,
            now: now,
          );
        },
      );

      expect(asked.first, contains('season: SUMMER, seasonYear: 2026'));
      expect(asked.first, contains('isAdult: false'));
      // After the last of June, its day written as 0.
      expect(asked.last, contains('startDate_greater: 20260700'));
      expect(asked.last, isNot(contains('isAdult')));
      expect(headers, isNot(contains('authorization')));
    });

    test('waits out the limit its answers state instead of asking', () async {
      var requests = 0;
      Future<void> ask() => _with((_) async {
        requests++;
        return http.Response(
          jsonEncode(_page([])),
          200,
          headers: {
            'x-ratelimit-remaining': '0',
            'x-ratelimit-reset':
                '${DateTime.now().millisecondsSinceEpoch ~/ 1000 + 90}',
          },
        );
      }, () => fetchDiscoverShelf(ItemType.manga, DiscoverShelf.trending));

      await ask();
      await expectLater(ask(), throwsA(isA<Exception>()));
      expect(requests, 1);
    });

    test('what can wait leaves the rest of the minute to people', () async {
      final asked = <String>[];
      Future<void> ask(ItemType kind, String who) => _with((_) async {
        asked.add(who);
        return http.Response(
          jsonEncode(_page([])),
          200,
          headers: {'x-ratelimit-remaining': '9'},
        );
      }, () => fetchDiscoverShelf(kind, DiscoverShelf.trending));

      await whenAnilistIsFree(() => ask(ItemType.manga, 'store'));
      unawaited(whenAnilistIsFree(() => ask(ItemType.manga, 'store again')));
      await ask(ItemType.manga, 'person');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(asked, ['store', 'person']);
    });

    test('is not asked again early after a refusal for too many', () async {
      var requests = 0;
      await expectLater(
        _with((_) async {
          requests++;
          return http.Response('', 429, headers: {'retry-after': '60'});
        }, () => fetchDiscoverShelf(ItemType.manga, DiscoverShelf.popular)),
        throwsA(isA<Exception>()),
      );
      expect(requests, 1);
    });
  });

  group('Kitsu refusing', () {
    test('keeps the reason and the full cooldown', () async {
      Object? error;
      try {
        await _with(
          (_) async => http.Response('', 503),
          () => searchMediaRef(ItemType.manga, 'One Piece'),
        );
      } catch (e) {
        error = e;
      }
      // AniList also got the 503 here, so the lookup ends on Kitsu's refusal.
      expect(error, isA<DiscoveryUnavailable>());
      final outage = ServiceAvailability.outage(DiscoveryService.kitsu)!;
      expect(outage.reason, 'answered HTTP 503');
      expect(
        outage.retryAfter!.difference(DateTime.now()),
        greaterThan(const Duration(minutes: 5)),
      );
    });
  });
}
