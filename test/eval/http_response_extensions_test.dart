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

  // The start of a Bilibili danmaku segment: protobuf, not valid UTF-8.
  const segment = [0x0a, 0x9c, 0x01, 0x08, 0xe5, 0x8f, 0xb0, 0xff, 0x00];

  test('a binary body keeps one character per byte', () {
    final res = Response.bytes(
      segment,
      200,
      headers: {'content-type': 'application/octet-stream'},
    );
    expect((res.toJson()['body'] as String).codeUnits, segment);
  });

  test('UTF-8 served as binary is still read as text', () {
    final res = Response.bytes(
      bytes,
      200,
      headers: {'content-type': 'application/octet-stream'},
    );
    expect(res.toJson()['body'], '第一章');
  });

  test('text that is not quite UTF-8 keeps what it can', () {
    final res = Response.bytes(
      [...bytes, 0xff],
      200,
      headers: {'content-type': 'application/json'},
    );
    expect(res.toJson()['body'], '第一章\uFFFD');
    final page = Response.bytes(
      [0x61, 0xff, 0x62],
      200,
      headers: {'content-type': 'text/html'},
    );
    expect(page.toJson()['body'], 'a\uFFFDb');
  });

  test('a charset Dart does not know, or one that lies, never fails it', () {
    String read(List<int> body, String type) =>
        Response.bytes(
              body,
              200,
              headers: {'content-type': type},
            ).toJson()['body']
            as String;
    expect(read(bytes, 'text/html; charset=utf8'), '第一章');
    expect(read([...bytes, 0xff], 'text/html; charset=UTF-8'), '第一章\uFFFD');
    expect(read(bytes, 'text/html, text/html; charset=utf-8'), '第一章');
    expect(read([0xe9, 0x41], 'text/plain; charset=us-ascii').codeUnits, [
      0xe9,
      0x41,
    ]);
    const sheet =
        'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
    expect(read(segment, sheet).codeUnits, segment);
  });

  test('Chinese charsets, declared or named by the source, are read', () {
    String read(List<int> body, String type, {String? charset}) =>
        Response.bytes(
              body,
              200,
              headers: {'content-type': type},
            ).toJson(charset: charset)['body']
            as String;
    expect(read([0xb5, 0xda], 'text/html; charset=gbk'), '第');
    expect(read([0xb2, 0xc4], 'text/html; charset=Big5'), '第');
    // Named only in the page's own head.
    expect(read([0xb5, 0xda], 'text/html', charset: 'gb2312'), '第');
    expect(read(bytes, 'text/html', charset: 'utf-8'), '第一章');
  });

  test('without a content type, the bytes decide', () {
    expect(Response.bytes(bytes, 200).toJson()['body'], '第一章');
    expect(
      (Response.bytes(segment, 200).toJson()['body'] as String).codeUnits,
      segment,
    );
  });
}
