import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/http/response_url.dart';
import 'package:mangayomi/services/http/rhttp/src/model/response.dart';

void main() {
  test('sendFollowing reports the URL after a redirect', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      if (request.uri.path == '/start') {
        request.response
          ..statusCode = HttpStatus.found
          ..headers.set(HttpHeaders.locationHeader, '/final');
      } else {
        request.response.write('media');
      }
      request.response.close();
    });
    final client = http.Client();
    addTearDown(client.close);
    final base = 'http://127.0.0.1:${server.port}';

    final (response, url) = await sendFollowing(
      client,
      http.Request('GET', Uri.parse('$base/start')),
    );

    expect(url.path, '/final');
    expect(response.body, 'media');
    expect(response.request!.url.path, '/start');
  });

  test('repeated headers are joined instead of the last one winning', () {
    final headers = joinHeaders([
      ('set-cookie', 'a=1; Path=/'),
      ('content-type', 'text/html'),
      ('set-cookie', 'b=2; Path=/'),
      ('vary', 'accept'),
      ('vary', 'origin'),
    ]);
    expect(headers['set-cookie'], 'a=1; Path=/,b=2; Path=/');
    expect(headers['vary'], 'accept, origin');
    expect(headers['content-type'], 'text/html');
  });
}
