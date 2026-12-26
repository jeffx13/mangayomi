import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/rhttp/rhttp_settings.dart';

void main() {
  late List<ClientSettings> created;
  late http.Client Function(ClientSettings) original;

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
    expect(settings.connectTimeout, MClient.defaultConnectTimeout);
  });

  test('a source timeout is the one used, in whole seconds', () {
    MClient.httpClient(reqcopyWith: {'timeout': 7.0, 'connectTimeout': 3});
    final settings = created.single;
    expect(settings.timeout, const Duration(seconds: 7));
    expect(settings.connectTimeout, const Duration(seconds: 3));
  });

  test('certificates are verified unless a source opts out', () {
    MClient.httpClient();
    MClient.httpClient(reqcopyWith: {'verifyCertificates': false});
    expect(created.map((s) => s.verifyCertificates), [true, false]);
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
    const settings = ClientSettings();
    expect(
      MClient.httpClient(settings: settings),
      same(MClient.httpClient(settings: settings)),
    );
  });

  test('the download client has a connect deadline and no total one', () {
    MClient.httpClient(settings: MClient.downloadSettings);
    final seen = created.single;

    expect(seen.connectTimeout, MClient.defaultConnectTimeout);
    expect(seen.timeout, isNull);
    expect(seen.verifyCertificates, isTrue);
  });

  test('every setting reaches the native client', () {
    final native = const ClientSettings(
      timeout: Duration(seconds: 5),
      connectTimeout: Duration(seconds: 2),
      noProxy: true,
      verifyCertificates: false,
    ).native(maxRedirects: 3);
    expect(
      (native.timeout, native.connectTimeout, native.maxRedirects),
      (const Duration(seconds: 5), const Duration(seconds: 2), 3),
    );
    expect((native.noProxy, native.verifyCertificates), (true, false));
  });
}
