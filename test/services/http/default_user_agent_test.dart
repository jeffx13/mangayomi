import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/request_headers.dart';
import 'package:mangayomi/utils/constant.dart';

import '../../support/test_db.dart';

void main() {
  group('default extension user agent', () {
    Map<String, String> sent(String userAgent, {bool useDefault = true}) {
      final request = http.Request(
        'GET',
        Uri.parse('https://source.example/popular'),
      );
      applyStoredRequestHeaders(
        request,
        cookieHeaders: const {},
        userAgent: userAgent,
        useDefaultUserAgent: useDefault,
      );
      return request.headers;
    }

    test('is added to a request of a source, without the JSON quotes', () {
      for (final (stored, header) in [
        // Added even when the site has no saved cookie.
        ('Tabiyomi browser', 'Tabiyomi browser'),
        // As an older version stored it.
        (
          '"Mozilla/5.0 (X11; Linux x86_64)"',
          'Mozilla/5.0 (X11; Linux x86_64)',
        ),
      ]) {
        expect(sent(stored)[HttpHeaders.userAgentHeader], header);
      }
    });

    test('is not added when empty, nor to traffic that is no source\'s', () {
      expect(sent('  '), isEmpty);
      expect(sent('"   "'), isEmpty);
      expect(sent('Tabiyomi browser', useDefault: false), isEmpty);
    });

    test('preserves a source-specific user agent', () {
      final request = http.Request(
        'GET',
        Uri.parse('https://source.example/video'),
      )..headers['User-Agent'] = 'Source-specific browser';

      applyStoredRequestHeaders(
        request,
        cookieHeaders: const {},
        userAgent: 'Tabiyomi browser',
        useDefaultUserAgent: true,
      );

      expect(request.headers['User-Agent'], 'Source-specific browser');
      expect(request.headers, hasLength(1));
    });

    test('keeps cookie and matching user agent together', () {
      final request = http.Request(
        'GET',
        Uri.parse('https://source.example/popular'),
      );

      applyStoredRequestHeaders(
        request,
        cookieHeaders: const {HttpHeaders.cookieHeader: 'clearance=token'},
        userAgent: 'Matching browser',
        useDefaultUserAgent: false,
      );

      expect(request.headers[HttpHeaders.cookieHeader], 'clearance=token');
      expect(request.headers[HttpHeaders.userAgentHeader], 'Matching browser');
    });

    // Cloudflare rejects a clearance sent with another user agent: a source
    // that sends its own would be checked after every solve again.
    test('sends a saved clearance with the user agent that earned it', () {
      final request = http.Request(
        'GET',
        Uri.parse('https://source.example/api'),
      )..headers['User-Agent'] = 'Source-specific browser';

      applyStoredRequestHeaders(
        request,
        cookieHeaders: const {
          HttpHeaders.cookieHeader: 'theme=dark; cf_clearance=token',
        },
        userAgent: 'Webview that solved it',
        useDefaultUserAgent: false,
      );

      expect(request.headers['User-Agent'], 'Webview that solved it');
      expect(request.headers, hasLength(2));
    });

    test('does the same for the cookies of other guards', () {
      for (final cookie in ['_vcrcs=1', 'aws-waf-token=1', '__ddg2_=1']) {
        final request = http.Request(
          'GET',
          Uri.parse('https://source.example/api'),
        )..headers['User-Agent'] = 'Source-specific browser';

        applyStoredRequestHeaders(
          request,
          cookieHeaders: {HttpHeaders.cookieHeader: 'theme=dark; $cookie'},
          userAgent: 'Webview that solved it',
          useDefaultUserAgent: false,
        );

        expect(
          request.headers['User-Agent'],
          'Webview that solved it',
          reason: cookie,
        );
      }
    });

    test("puts the site's cookies beside a source's own, which win", () {
      final request =
          http.Request('GET', Uri.parse('https://source.example/api'))
            ..headers['Cookie'] = 'over18=1; theme=light;'
            ..headers['User-Agent'] = 'Source-specific browser';

      applyStoredRequestHeaders(
        request,
        cookieHeaders: const {
          HttpHeaders.cookieHeader: 'theme=dark; cf_clearance=token',
        },
        userAgent: 'Webview that solved it',
        useDefaultUserAgent: false,
      );

      expect(
        request.headers['Cookie'],
        'over18=1; theme=light; cf_clearance=token',
      );
      expect(request.headers['User-Agent'], 'Webview that solved it');
    });

    // A page loaded in the web view must not write over what was typed.
    test('a web view keeps its agent beside its cookies', () async {
      await openTestDb();
      await settingsRepository.update((s) => s.userAgent = 'Typed');
      await MClient.setCookie(
        'https://guarded.example/',
        'Web view',
        null,
        cookie: 'cf_clearance=token',
      );
      await MClient.setCookie(
        'https://other.example/',
        'Web view',
        null,
        cookie: 'session=token',
      );

      expect(settingsRepository.current.userAgent, 'Typed');
      Future<String?> asked(String url) async {
        final request = await MCookieManager(null)
            .interceptRequest(request: http.Request('GET', Uri.parse(url)));
        return request.headers[HttpHeaders.userAgentHeader];
      }

      expect(await asked('https://guarded.example/a'), 'Web view');
      expect(await asked('https://other.example/a'), 'Typed');
      await settingsRepository.update((s) => s.userAgent = defaultUserAgent);
      expect(await asked('https://other.example/a'), 'Web view');
    });

    test('keeps a source-specific user agent beside other cookies', () {
      final request = http.Request(
        'GET',
        Uri.parse('https://source.example/api'),
      )..headers['User-Agent'] = 'Source-specific browser';

      applyStoredRequestHeaders(
        request,
        cookieHeaders: const {HttpHeaders.cookieHeader: 'session=token'},
        userAgent: 'Webview that solved it',
        useDefaultUserAgent: false,
      );

      expect(request.headers['User-Agent'], 'Source-specific browser');
    });
  });
}
