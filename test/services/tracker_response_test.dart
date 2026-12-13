import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:mangayomi/services/external_browser.dart';
import 'package:mangayomi/services/trackers/tracker_response.dart';

void main() {
  group('a tracker update', () {
    test('passes on any 2xx', () {
      for (final status in [200, 201, 204]) {
        ensureTrackerUpdateAccepted('Trakt', Response('', status));
      }
    });

    test('throws the status in the form the sync queue reads', () {
      for (final status in [401, 404, 429, 503]) {
        expect(
          () => ensureTrackerUpdateAccepted('Simkl', Response('{}', status)),
          throwsA(
            predicate((e) => '$e'.contains('Simkl update: HTTP $status')),
          ),
        );
      }
    });
  });

  test('only a 4xx the tracker will never accept is a refusal', () {
    bool refusal(int status) => TrackerHttpException('x', status).isRefusal;
    for (final status in [400, 403, 404, 422]) {
      expect(refusal(status), isTrue, reason: '$status');
    }
    for (final status in [401, 408, 429, 500, 503]) {
      expect(refusal(status), isFalse, reason: '$status');
    }
  });

  group('an OAuth sign-in', () {
    test('returns the callback it was given', () async {
      final uri = await ExternalBrowser.oAuthCallback(
        () async => 'mangayomi://?code=abc',
      );
      expect(uri?.queryParameters['code'], 'abc');
    });

    test('dismissed by the user returns null', () async {
      final uri = await ExternalBrowser.oAuthCallback(
        () => throw PlatformException(code: 'CANCELED'),
      );
      expect(uri, isNull);
    });

    test('other platform errors still throw', () {
      expect(
        ExternalBrowser.oAuthCallback(
          () => throw PlatformException(code: 'FAILED'),
        ),
        throwsA(isA<PlatformException>()),
      );
    });
  });
}
