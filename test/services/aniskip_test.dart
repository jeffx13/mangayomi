import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/services/aniskip.dart';
import 'package:mangayomi/services/http/m_client.dart';

void main() {
  test('an episode is asked for with the length of its video', () async {
    late Uri asked;
    final spans = await fetchSkipTimes(
      52991,
      3,
      const Duration(minutes: 24, milliseconds: 500),
      client: MockClient((request) async {
        asked = request.url;
        return http.Response(
          jsonEncode({
            'found': true,
            'results': [
              {
                'interval': {'startTime': 65, 'endTime': 155.5},
                'skipType': 'op',
              },
            ],
          }),
          200,
        );
      }),
    );
    expect(asked.path, '/v2/skip-times/52991/3');
    expect(asked.queryParameters['episodeLength'], '1440.5');
    expect(asked.queryParametersAll['types'], contains('mixed-ed'));
    expect(spans.single.part, SkipPart.opening);
  });

  test("an episode AniSkip doesn't know has no times", () async {
    final spans = await fetchSkipTimes(
      1,
      1,
      const Duration(minutes: 24),
      client: MockClient(
        (_) async =>
            http.Response(jsonEncode({'found': false, 'results': []}), 404),
      ),
    );
    expect(spans, isEmpty);
  });

  test('an episode goes by its number in the season the show is', () {
    int? number(String title, String show, String episode) => episodeNumberIn(
      (malId: 1, title: show),
      title,
      Chapter(mangaId: 1, name: episode),
    );
    expect(number('进击的巨人第2季', 'Attack on Titan Season 2', '第03集'), 3);
    expect(number('Attack on Titan', 'Attack on Titan', 'S1 E3'), 3);
    expect(number('Attack on Titan', 'Attack on Titan', 'S2 E3'), isNull);
    expect(
      number('Attack on Titan', 'Attack on Titan Season 2', 'S2 E3'),
      3,
      reason: 'the viewer picked the second season',
    );
    expect(number('Attack on Titan', 'Attack on Titan', 'Episode 12.5'), null);
    expect(number('Attack on Titan', 'Attack on Titan', 'Special'), isNull);
  });

  test('optional AniSkip requests do not show Cloudflare prompts', () {
    final client = aniSkipClient();
    final logger = client.interceptors.whereType<LoggerInterceptor>().single;
    final retryPolicy = client.retryPolicy as ResolveCloudFlareChallenge;

    expect(logger.showCloudFlareError, isFalse);
    expect(retryPolicy.showCloudFlareError, isFalse);
  });
}
