import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/rhttp/rhttp.dart' as rhttp;

void main() {
  late List<rhttp.ClientSettings> created;
  late http.Client Function(rhttp.ClientSettings) original;

  setUp(() {
    created = [];
    original = MClient.createRhttpClient;
    MClient.createRhttpClient = (settings) {
      created.add(settings);
      return MockClient((_) async => http.Response('', 200));
    };
    MClient.rhttpPool.clear();
  });

  tearDown(() {
    MClient.createRhttpClient = original;
    MClient.rhttpPool.clear();
  });

  test('equal options share one native client', () {
    final first = MClient.httpClient(reqcopyWith: {'timeout': 20});
    final second = MClient.httpClient(reqcopyWith: {'timeout': 20});
    expect(second, same(first));
    expect(created, hasLength(1));
  });

  test('different options get their own client', () {
    MClient.httpClient(reqcopyWith: {'timeout': 20});
    MClient.httpClient(reqcopyWith: {'timeout': 30});
    MClient.httpClient(reqcopyWith: {'noProxy': true});
    expect(created, hasLength(3));
  });

  test('a request without options still has a deadline', () {
    MClient.httpClient();
    final settings = created.single;
    expect(settings.timeout, MClient.defaultRequestTimeout);
    expect(
      settings.timeoutSettings?.connectTimeout,
      MClient.defaultConnectTimeout,
    );
  });

  test('a source timeout is the one used, in whole seconds', () {
    MClient.httpClient(reqcopyWith: {'timeout': 7.0, 'connectTimeout': 3});
    final settings = created.single;
    expect(settings.timeout, const Duration(seconds: 7));
    expect(
      settings.timeoutSettings?.connectTimeout,
      const Duration(seconds: 3),
    );
  });

  test('certificates are verified unless a source opts out', () {
    MClient.httpClient();
    MClient.httpClient(reqcopyWith: {'verifyCertificates': false});
    expect(created.map((s) => s.tlsSettings?.verifyCertificates), [
      true,
      false,
    ]);
  });

  test('the Dart client is shared by options and skips the native one', () {
    final first = MClient.httpClient(
      reqcopyWith: {'useDartHttpClient': true, 'timeout': 20},
    );
    final second = MClient.httpClient(
      reqcopyWith: {'useDartHttpClient': true, 'timeout': 20},
    );
    final other = MClient.httpClient(reqcopyWith: {'useDartHttpClient': true});
    expect(second, same(first));
    expect(other, isNot(same(first)));
    expect(created, isEmpty);
  });

  test('shared settings keep one client', () {
    const settings = rhttp.ClientSettings(throwOnStatusCode: false);
    expect(
      MClient.httpClient(settings: settings),
      same(MClient.httpClient(settings: settings)),
    );
  });
}
