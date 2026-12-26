import 'dart:convert';
import 'dart:io';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/javascript/http.dart';
import 'package:mangayomi/eval/js_runtime.dart';
import 'package:mangayomi/models/settings.dart';

import '../support/test_db.dart';

void main() {
  late HttpServer server;
  late String url;
  // What the server last received, as "METHOD body".
  late String received;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    url = 'http://${server.address.address}:${server.port}/';
    server.listen((request) async {
      final body = await utf8.decoder.bind(request).join();
      received = '${request.method} $body'.trim();
      await request.response.close();
    });
  });

  /// Runs `new Client().<call>` as a source would.
  Future<void> call(String call) async {
    final runtime = newJsRuntime();
    JsHttpClient(runtime).init();
    final evaluated = await runtime.evaluateAsync('''
      (async () => {
        const client = new Client({"useDartHttpClient": true});
        const res = await client.$call;
        return res.statusCode.toString();
      })()
    ''');
    final result = await runtime.handlePromise(evaluated);
    expect(result.isError, isFalse, reason: result.stringResult);
    expect(result.stringResult, '200');
  }

  for (final (method, name) in [
    ('POST', 'post'),
    ('PUT', 'put'),
    ('DELETE', 'delete'),
    ('PATCH', 'patch'),
  ]) {
    test('$name sends a $method with its body', () async {
      await call('$name("$url", {"Content-Type": "text/plain"}, "hello")');
      expect(received, '$method hello');
    });

    test('$name sends a $method with a JSON body', () async {
      await call(
        '$name("$url", {"Content-Type": "application/json"}, '
        '{"action": "favorite"})',
      );
      expect(received, '$method {"action":"favorite"}');
    });

    test('$name sends a pre-stringified JSON body once', () async {
      await call(
        '$name("$url", {"Content-Type": "application/json"}, '
        '\'{"action":"favorite"}\')',
      );
      expect(received, '$method {"action":"favorite"}');
    });
  }

  test(
    'the cookies the app adds show only to a source on their own site',
    () async {
      final db = await openTestDb();
      db.writeTxnSync(
        () => db.settings.putSync(
          db.settings.getSync(227)!
            ..cookiesList = [
              MCookie()
                ..host = server.address.address
                ..cookie = 'session=secret',
            ],
        ),
      );
      Future<String> shown(String site) async {
        final runtime = newJsRuntime();
        JsHttpClient(runtime, site: site).init();
        final result = await runtime.handlePromise(
          await runtime.evaluateAsync("""
          (async () => {
            const client = new Client({"useDartHttpClient": true});
            const res = await client.get("$url", {"Cookie": "age=1"});
            return res.request.headers.Cookie || res.request.headers.cookie;
          })()
        """),
        );
        return result.stringResult;
      }

      expect(await shown('https://elsewhere.example'), 'age=1');
      expect(await shown(url), 'age=1; session=secret');
    },
  );
}
