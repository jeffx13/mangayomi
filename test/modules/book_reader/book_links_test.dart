import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/book_reader/book_links.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:shiori/shiori.dart' show ShioriColors;

void main() {
  test('only web and mail links leave the app', () {
    for (final ok in ['https://a.b/c', 'HTTP://a.b', 'mailto:a@b.c']) {
      expect(opensOutsideApp(Uri.parse(ok)), isTrue, reason: ok);
    }
    for (final no in ['tel:123', 'sms:123', 'shortcuts://run', 'file:///x']) {
      expect(opensOutsideApp(Uri.parse(no)), isFalse, reason: no);
    }
  });

  test('a custom theme link stays readable on any background', () {
    const fg = Color(0xFF808080);
    for (final bg in const [
      Color(0xFF3A78C0),
      Color(0xFF6C8EBF),
      Color(0xFFFFFFFF),
      Color(0xFF000000),
    ]) {
      final link = customLinkColor(bg, fg);
      expect(
        link == fg || ShioriColors.contrast(link, bg) >= 4.5,
        isTrue,
        reason: '$bg',
      );
    }
  });
}
