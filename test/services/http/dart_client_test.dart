import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/http/dart_http_client.dart';

void main() {
  late HttpServer server;
  late List<Socket> held;

  setUp(() async {
    held = [];
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) {
      if (request.uri.path == '/stall') return;
      request.response
        ..write('ok')
        ..close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
    for (final s in held) {
      s.destroy();
    }
  });

  http.Client build({Future<List<String>> Function(String)? resolver}) =>
      createDartHttpClient(
        timeout: const Duration(milliseconds: 300),
        connectTimeout: const Duration(seconds: 2),
        resolver: resolver,
      );

  test('a host that never answers times out instead of hanging', () async {
    final client = build();
    await expectLater(
      client.get(Uri.parse('http://127.0.0.1:${server.port}/stall')),
      throwsA(isA<TimeoutException>()),
    );
    client.close();
  });

  test('the resolver picks the address that is connected to', () async {
    final asked = <String>[];
    final client = build(
      resolver: (host) async {
        asked.add(host);
        return ['127.0.0.1'];
      },
    );
    final res = await client.get(
      Uri.parse('http://doh-only.example:${server.port}/'),
    );
    expect(res.body, 'ok');
    expect(asked, ['doh-only.example']);
    client.close();
  });

  test('a resolver address that refuses falls through to the next', () async {
    final dead = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final deadPort = dead.port;
    await dead.close();
    final client = build(resolver: (_) async => ['127.0.0.1']);
    await expectLater(
      client.get(Uri.parse('http://doh-only.example:$deadPort/')),
      throwsA(isA<Exception>()),
    );
    client.close();
  });
}
