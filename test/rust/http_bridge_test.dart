import 'dart:async';
import 'dart:io';

import 'package:flutter_rust_bridge/flutter_rust_bridge_for_generated.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/http/rhttp/rhttp_client.dart';
import 'package:mangayomi/src/rust/frb_generated.dart';

/// Needs the crate built for this machine (`cargo build --lib` in rust/);
/// skipped without it.
void main() {
  final library = File(switch (Platform.operatingSystem) {
    'macos' => 'rust/target/debug/librust_lib_mangayomi.dylib',
    'linux' => 'rust/target/debug/librust_lib_mangayomi.so',
    _ => 'rust/target/debug/rust_lib_mangayomi.dll',
  });
  final skip = library.existsSync()
      ? null
      : 'Build the Rust crate first: cargo build --lib in rust/';

  setUpAll(() async {
    if (skip != null) return;
    await RustLib.init(
      externalLibrary: ExternalLibrary.open(library.absolute.path),
    );
  });

  test('a redirect is followed only when the request asks', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      final response = request.response;
      if (request.uri.path == '/from') {
        response
          ..statusCode = HttpStatus.found
          ..headers.set(HttpHeaders.locationHeader, '/to');
      } else {
        response.write('there');
      }
      response.close();
    });
    final client = RhttpClient();
    addTearDown(client.close);
    final url = Uri.parse('http://127.0.0.1:${server.port}/from');

    final followed = await client.get(url);
    expect((followed.statusCode, followed.body), (200, 'there'));

    final kept = await http.Response.fromStream(
      await client.send(http.Request('GET', url)..followRedirects = false),
    );
    expect((kept.statusCode, kept.isRedirect), (302, true));
    expect(kept.headers['location'], '/to');
  }, skip: skip);

  group('a request ends', () {
    late HttpServer server;
    late RhttpClient client;
    late Uri url;

    setUp(() async {
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      client = RhttpClient();
      url = Uri.parse('http://127.0.0.1:${server.port}/');
    });
    tearDown(() async {
      client.close();
      await server.close(force: true);
    });

    test('when called off before its answer', () async {
      final asked = Completer<void>();
      server.listen((_) => asked.complete());
      final sent = client.send(
        http.AbortableRequest('GET', url, abortTrigger: asked.future),
      );
      await expectLater(sent, throwsA(isA<http.RequestAbortedException>()));
    });

    test('when called off halfway through it', () async {
      server.listen((request) async {
        request.response.bufferOutput = false;
        request.response.write('half');
        await request.response.flush();
      });
      final stop = Completer<void>();
      final answer = await client.send(
        http.AbortableRequest('GET', url, abortTrigger: stop.future),
      );
      final heard = <String>[];
      await expectLater(
        answer.stream.map((bytes) {
          heard.add(String.fromCharCodes(bytes));
          stop.complete();
          return bytes;
        }).drain<void>(),
        throwsA(isA<http.RequestAbortedException>()),
      );
      expect(heard, ['half']);
    });

    test('when the site breaks off, and says so', () async {
      server.listen((request) async {
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.write('HTTP/1.1 200 OK\r\ncontent-length: 9\r\n\r\nhalf');
        await socket.flush();
        socket.destroy();
      });
      await expectLater(client.get(url), throwsA(isA<RhttpException>()));
    });

    test('with its client', () async {
      server.listen((_) => client.close());
      await expectLater(
        client.get(url),
        throwsA(isA<http.RequestAbortedException>()),
      );
      await expectLater(client.get(url), throwsA(isA<http.ClientException>()));
    });
  }, skip: skip);

  test('no connection is told as one', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final url = Uri.parse('http://127.0.0.1:${server.port}/');
    await server.close(force: true);
    final client = RhttpClient();
    addTearDown(client.close);
    await expectLater(
      client.get(url),
      throwsA(
        isA<RhttpException>().having((e) => '$e', 'text', contains('$url')),
      ),
    );
  }, skip: skip);
}
