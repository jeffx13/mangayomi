import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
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
  setUp(ServiceAvailability.clearForTest);
  tearDown(ServiceAvailability.clearForTest);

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
        expect(
          ServiceAvailability.isAvailable(DiscoveryService.anilist),
          isTrue,
        );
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
