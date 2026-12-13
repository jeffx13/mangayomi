import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart';
import 'package:mangayomi/eval/http_response_extensions.dart';

void main() {
  final bytes = utf8.encode('第一章');

  test('a body without a charset is read as UTF-8', () {
    final res = Response.bytes(
      bytes,
      200,
      headers: {'content-type': 'text/html'},
    );
    expect(res.toJson()['body'], '第一章');
  });

  test('a declared charset is honored', () {
    final res = Response.bytes(
      latin1.encode('café'),
      200,
      headers: {'content-type': 'text/html; charset=iso-8859-1'},
    );
    expect(res.toJson()['body'], 'café');
  });
}
