import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/services/http/doh/doh_providers.dart';
import 'package:mangayomi/services/http/doh/doh_resolver.dart';

void main() {
  late HttpServer server;
  late DoHProvider provider;
  late List<HttpRequest> seen;
  late int status;
  late List<String> systemLookups;
  final original = DoHResolver.systemLookup;

  setUp(() async {
    seen = [];
    status = 200;
    systemLookups = [];
    DoHResolver.systemLookup = (host) async {
      systemLookups.add(host);
      return ['192.0.2.1'];
    };
    DoHResolver.reset();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    provider = DoHProviders.custom('http://127.0.0.1:${server.port}/dns-query');
    server.listen((request) async {
      seen.add(request);
      if (status != 200) {
        request.response.statusCode = status;
        return request.response.close();
      }
      final query = base64Url.decode(
        base64Url.normalize(request.uri.queryParameters['dns']!),
      );
      // Question section of the query, answered with 10.1.2.3.
      final question = query.sublist(12);
      final answer = [0xc0, 12, 0, 1, 0, 1, 0, 0, 1, 0, 0, 4, 10, 1, 2, 3];
      request.response.add(
        Uint8List.fromList([
          ...[0, 0, 0x81, 0x80, 0, 1, 0, 1, 0, 0, 0, 0],
          ...question,
          ...answer,
        ]),
      );
      return request.response.close();
    });
  });

  tearDown(() async {
    DoHResolver.systemLookup = original;
    await server.close(force: true);
    DoHResolver.reset();
  });

  test(
    'many lookups of one host in a burst make one query and all succeed',
    () async {
      final results = await Future.wait([
        for (var i = 0; i < 25; i++)
          DoHResolver.resolve('cdn.example.com', provider: provider),
      ]);
      expect(results, everyElement(['10.1.2.3']));
      expect(seen, hasLength(1));
      expect(await DoHResolver.resolve('cdn.example.com', provider: provider), [
        '10.1.2.3',
      ]);
      expect(seen, hasLength(1));
    },
  );

  test('a provider that errs is not asked again for a repeated miss', () async {
    status = 400;
    final host = 'gone.example.invalid';
    expect(await DoHResolver.resolve(host, provider: provider), ['192.0.2.1']);
    final asked = seen.length;
    expect(asked, greaterThan(0));
    await DoHResolver.resolve(host, provider: provider);
    expect(seen, hasLength(asked));
    expect(systemLookups, [host]);
  });

  test('IP literals and local names never reach the provider', () async {
    for (final host in ['127.0.0.1', 'nas', 'printer.local']) {
      await DoHResolver.resolve(host, provider: provider);
    }
    expect(seen, isEmpty);
    expect(systemLookups, hasLength(3));
  });

  test('an HTTP/2-only provider is asked through the native client', () async {
    final original = DoHResolver.createHttp2Client;
    final urls = <Uri>[];
    DoHResolver.createHttp2Client = (_) => MockClient((request) async {
      urls.add(request.url);
      final query = base64Url.decode(
        base64Url.normalize(request.url.queryParameters['dns']!),
      );
      final answer = [0xc0, 12, 0, 1, 0, 1, 0, 0, 1, 0, 0, 4, 10, 9, 8, 7];
      return http.Response.bytes([
        ...[0, 0, 0x81, 0x80, 0, 1, 0, 1, 0, 0, 0, 0],
        ...query.sublist(12),
        ...answer,
      ], 200);
    });
    addTearDown(() => DoHResolver.createHttp2Client = original);
    expect(
      await DoHResolver.resolve(
        'cdn.example.com',
        provider: DoHProviders.quad9,
      ),
      ['10.9.8.7'],
    );
    expect(urls.single.host, 'dns.quad9.net');
    expect(systemLookups, isEmpty);
  });
}
