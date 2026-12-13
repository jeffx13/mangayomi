import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/aniskip.dart';
import 'package:mangayomi/services/http/m_client.dart';

void main() {
  test('skip results read whole-second and fractional lengths', () {
    final response = AniSkipResponse.fromJson({
      'found': true,
      'results': [
        {
          'interval': {'startTime': 10, 'endTime': 95.5},
          'skipType': 'op',
          'skipId': 'a',
          'episodeLength': 1420,
        },
        {
          'interval': {'startTime': '1300.25', 'endTime': 1420},
          'skipType': 'ed',
          'skipId': 'b',
          'episodeLength': 1420.5,
        },
      ],
    });
    final results = response.results!;
    expect(results[0].interval!.endTime, 95.5);
    expect(results[0].episodeLength, 1420.0);
    expect(results[1].interval!.startTime, 1300.25);
    expect(results[1].episodeLength, 1420.5);
  });

  test('optional AniSkip requests do not show Cloudflare prompts', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(aniSkipProvider);
    final client = container.read(aniSkipProvider.notifier).http;
    final logger = client.interceptors.whereType<LoggerInterceptor>().single;
    final retryPolicy = client.retryPolicy as ResolveCloudFlareChallenge;

    expect(logger.showCloudFlareError, isFalse);
    expect(retryPolicy.showCloudFlareError, isFalse);
  });

  test('a whole-number episode length still parses', () {
    for (final length in [0, 1440, 1420.5]) {
      final res = AniSkipResponse.fromJson({
        'found': true,
        'results': [
          {
            'interval': {'startTime': 5, 'endTime': 90.5},
            'skipType': 'op',
            'skipId': 'a',
            'episodeLength': length,
          },
        ],
      });
      expect(res.results!.single.episodeLength, length.toDouble());
    }
  });
}
