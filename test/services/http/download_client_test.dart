import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/rhttp/src/model/settings.dart';

void main() {
  test('the download client has a connect deadline and no total one', () {
    final original = MClient.createRhttpClient;
    ClientSettings? seen;
    MClient.createRhttpClient = (settings) {
      seen = settings;
      return http.Client();
    };
    MClient.rhttpPool.clear();
    addTearDown(() {
      MClient.createRhttpClient = original;
      MClient.rhttpPool.clear();
    });

    MClient.httpClient(settings: MClient.downloadSettings);

    expect(
      seen!.timeoutSettings?.connectTimeout,
      MClient.defaultConnectTimeout,
    );
    expect(seen!.timeout, isNull);
    expect(seen!.timeoutSettings?.timeout, isNull);
    expect(seen!.tlsSettings?.verifyCertificates ?? true, isTrue);
  });
}
