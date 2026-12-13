import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/m_client.dart';

void main() {
  setUp(() async {
    cfPort = 0;
    await webviewServer();
  });
  tearDown(stopwebviewServer);

  Future<int> post(String path, Map<String, String> headers) async {
    final client = HttpClient();
    final request = await client.postUrl(
      Uri.parse('http://127.0.0.1:$cfPort$path'),
    );
    headers.forEach(request.headers.set);
    request.write(jsonEncode({'x': 1}));
    final response = await request.close();
    await response.drain<void>();
    client.close();
    return response.statusCode;
  }

  test('both webview endpoints refuse a request without the token', () async {
    for (final path in ['/resolve_cf', '/evaluateJavascriptViaWebview']) {
      expect(await post(path, {'content-type': 'text/plain'}), 403);
      expect(await post(path, {'x-mangayomi-webview-token': 'guess'}), 403);
    }
  });

  test('a request with the token reaches the handler', () async {
    expect(await post('/resolve_cf', webviewServerHeaders), 400);
  });
}
