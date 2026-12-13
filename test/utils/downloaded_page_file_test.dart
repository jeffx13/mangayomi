import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';

void main() {
  test('an empty body or a text page is not a page image', () {
    expect(isNotPageImage(Uint8List(0)), isTrue);
    expect(
      isNotPageImage(
        Uint8List.fromList(utf8.encode('<html>Just a moment...</html>')),
      ),
      isTrue,
    );
  });

  test('images, known or not, are kept', () {
    final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10]);
    final bmp = Uint8List.fromList([0x42, 0x4D, 0x36, 0, 0x0C, 0, 0, 0]);
    expect(isNotPageImage(jpeg), isFalse);
    expect(isNotPageImage(bmp), isFalse);
  });
}
