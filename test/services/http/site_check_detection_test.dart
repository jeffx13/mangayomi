import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/http/source_answers.dart';

void main() {
  test('only an explicit check is one, not any 403 or 503', () {
    const guard =
        '<script src="/.well-known/ddos-guard/js-challenge/index.js">';
    for (final (status, headers, body, check) in [
      (403, {'server': 'cloudflare'}, '', false),
      (503, {'server': 'cloudflare-nginx'}, '', false),
      (403, {'cf-mitigated': 'challenge', 'server': 'cloudflare'}, '', true),
      (503, {'Cf-Mitigated': ' Challenge '}, '', true),
      (403, {'cf-mitigated': 'block'}, '', false),
      (429, {'x-vercel-mitigated': 'challenge'}, '', true),
      (403, {'x-vercel-mitigated': 'deny'}, '', false),
      (202, {'x-amzn-waf-action': 'challenge'}, '', true),
      (405, {'x-amzn-waf-action': 'captcha'}, '', true),
      (403, {'server': 'ddos-guard'}, guard, true),
      (403, {'server': 'ddos-guard'}, 'Forbidden by DDoS-Guard', false),
      (200, {'server': 'ddos-guard'}, guard, false),
      (403, {'server': 'nginx'}, guard, false),
    ]) {
      expect(
        isSiteCheck(http.Response(body, status, headers: headers)),
        check,
        reason: '$status $headers $body',
      );
    }
  });

  group('SiteCheckScope', () {
    http.Response challengeResponse([
      String url = 'https://blocked.example/video',
    ]) => http.Response(
      '<html>challenge</html>',
      403,
      headers: {'cf-mitigated': 'challenge'},
      request: http.Request('GET', Uri.parse(url)),
    );

    test(
      'discards a challenged fallback when the operation succeeds',
      () async {
        final shown = <SourceAnswer>[];
        final scope = SiteCheckScope(onShow: shown.add);

        final result = await scope.run<bool>(() async {
          await Future<void>.delayed(Duration.zero);
          await LoggerInterceptor(true)
              .interceptResponse(response: challengeResponse());
          return true;
        }, hasUsableResult: (result) => result);

        expect(result, isTrue);
        expect(shown, isEmpty);
      },
    );

    test('shows the final challenge when no usable result exists', () async {
      final shown = <SourceAnswer>[];
      final scope = SiteCheckScope(onShow: shown.add);

      final result = await scope.run<bool>(() async {
        await LoggerInterceptor(true).interceptResponse(
          response: challengeResponse('https://first-blocked.example/video'),
        );
        await Future<void>.delayed(Duration.zero);
        await LoggerInterceptor(true)
            .interceptResponse(response: challengeResponse());
        return false;
      }, hasUsableResult: (result) => result);

      expect(result, isFalse);
      expect(shown, hasLength(1));
      expect(Uri.parse(shown.single.url).host, 'blocked.example');
    });

    test('shows the final challenge when the operation throws', () async {
      final shown = <SourceAnswer>[];
      final scope = SiteCheckScope(onShow: shown.add);

      await expectLater(
        scope.run<void>(() async {
          await Future<void>.delayed(Duration.zero);
          await LoggerInterceptor(true)
              .interceptResponse(response: challengeResponse());
          throw StateError('No playable videos');
        }, hasUsableResult: (_) => false),
        throwsStateError,
      );

      expect(shown, hasLength(1));
      expect(Uri.parse(shown.single.url).host, 'blocked.example');
    });

    test('keeps concurrent video lookups isolated', () async {
      final usableShown = <SourceAnswer>[];
      final failedShown = <SourceAnswer>[];
      final usableScope = SiteCheckScope(onShow: usableShown.add);
      final failedScope = SiteCheckScope(onShow: failedShown.add);

      final results = await Future.wait([
        usableScope.run<bool>(() async {
          await Future<void>.delayed(Duration.zero);
          await LoggerInterceptor(true)
              .interceptResponse(response: challengeResponse());
          return true;
        }, hasUsableResult: (result) => result),
        failedScope.run<bool>(() async {
          await LoggerInterceptor(true)
              .interceptResponse(response: challengeResponse());
          await Future<void>.delayed(Duration.zero);
          return false;
        }, hasUsableResult: (result) => result),
      ]);

      expect(results, [true, false]);
      expect(usableShown, isEmpty);
      expect(failedShown, hasLength(1));
    });
  });
}
