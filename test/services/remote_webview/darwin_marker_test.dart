import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/remote_webview/darwin_request_interceptor.dart';

void main() {
  test('a session id round-trips through a scheme-safe marker', () {
    for (final id in ['Abc', 'my_session 1/x', 'ünï']) {
      final scheme = DarwinRequestInterceptor.markerScheme(id);
      expect(RegExp(r'^[a-z][a-z0-9.+-]*$').hasMatch(scheme), isTrue);
      final encoded = scheme.substring('mangayomi-intercept-'.length);
      expect(DarwinRequestInterceptor.sessionIdFromMarker(encoded), id);
    }
    expect(DarwinRequestInterceptor.sessionIdFromMarker('zz'), isNull);
  });
}
