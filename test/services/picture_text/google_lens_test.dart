import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/services/picture_text/google_lens.dart';
import 'package:mangayomi/services/picture_text/picture_lines.dart';

void main() {
  // What Google Lens said of a film's picture with two subtitles.
  final answer = File('test/services/picture_text/google_answer.bin')
      .readAsBytesSync();
  const size = Size(1280, 720);

  test('subtitles in two languages are two texts with their places', () {
    final [above, below] = joinLines(linesOfGoogle(answer, size));
    expect(above.text, '最后一节车厢已经开动了。');
    expect(below.text, 'The last carriage was already moving.');
    expect(below.letters, hasLength(below.text.length));
    final start = below.text.indexOf('carriage');
    final word = below.boxesOf(start, start + 8).single;
    expect(below.letterAt(word.centerLeft), start);
    expect(below.letterAt(word.centerRight - const Offset(1, 0)), start + 7);
  });

  test('what Google refuses is a failure, not an empty page', () {
    expect(
      readByGoogle(
        Uint8List(3),
        size,
        language: 'ja',
        client: MockClient((_) async => http.Response('', 403)),
      ),
      throwsA(isA<HttpException>()),
    );
  });
}
