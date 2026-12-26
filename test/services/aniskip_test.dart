import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/skip_times.dart';
import 'package:mangayomi/services/aniskip.dart';
import 'package:mangayomi/services/http/cloudflare_challenge.dart';
import 'package:mangayomi/services/http/source_answers.dart';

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

  test('times kept from a download skip with no connection', () async {
    final directory = Directory.systemTemp.createTempSync('skip_times');
    addTearDown(() => directory.deleteSync(recursive: true));
    var asked = 0;
    final client = MockClient((request) async {
      if (asked++ > 0) throw const SocketException('offline');
      expect(request.url.queryParameters['episodeLength'], '0.0');
      return http.Response(
        jsonEncode({
          'found': true,
          'results': [
            {
              'skipType': 'op',
              'interval': {'startTime': 5, 'endTime': 95},
              'episodeLength': 1420.5,
            },
          ],
        }),
        200,
      );
    });
    Future<List<SkipSpan>> ask(Duration length) =>
        fetchSkipTimes(52991, 1, length, client: client, keptIn: directory);

    await ask(Duration.zero);
    final spans = await ask(const Duration(seconds: 1418));
    expect(spans.single.end, const Duration(seconds: 95));
    expect(asked, 1);
    // Another cut has other times, which are asked for.
    await expectLater(
      ask(const Duration(seconds: 1300)),
      throwsA(isA<SocketException>()),
    );
  });

  test('a kept file cut short is asked for again', () async {
    final directory = Directory.systemTemp.createTempSync('skip_times');
    addTearDown(() => directory.deleteSync(recursive: true));
    File('${directory.path}/1-1.json').writeAsStringSync('{"length": 14');
    var asked = 0;
    await fetchSkipTimes(
      1,
      1,
      const Duration(minutes: 24),
      keptIn: directory,
      client: MockClient((_) async {
        asked++;
        return http.Response(jsonEncode({'found': false, 'results': []}), 404);
      }),
    );
    expect(asked, 1);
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
    expect(number('Attack on Titan', 'Attack on Titan', 'OVA 1'), isNull);
    expect(number('进击的巨人', 'Attack on Titan', '番外1'), isNull);
  });

  test('optional AniSkip requests do not show Cloudflare prompts', () {
    final client = aniSkipClient();
    final logger = client.interceptors.whereType<LoggerInterceptor>().single;
    final retryPolicy = client.retryPolicy as ResolveCloudFlareChallenge;

    expect(logger.showCloudFlareError, isFalse);
    expect(retryPolicy.showCloudFlareError, isFalse);
  });
}
