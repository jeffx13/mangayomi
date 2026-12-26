import 'dart:convert';

import 'package:html/parser.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/web_chapter_html.dart';

void main() {
  group('decodeWebChapterHtml', () {
    test('restores what JSON.stringify escaped', () {
      for (final text in [
        '<p>Line one</p>\r\n<p>Two</p>',
        r'<p>Path C:\new</p>',
        '<p>\u000b\u2028 ¯\\_(ツ)_/¯</p>',
        '<p class="a">it\'s "quoted"</p>',
      ]) {
        expect(decodeWebChapterHtml(jsonEncode(text)), text);
      }
    });

    test('falls back to the plain unescape for text JSON rejects', () {
      expect(
        decodeWebChapterHtml('"<p>It\\\'s \\"fine\\"</p>"'),
        '<p>It\'s "fine"</p>',
      );
      expect(decodeWebChapterHtml('<p>plain</p>'), '<p>plain</p>');
    });

    test('keeps words apart at an escaped newline and leaves entities', () {
      expect(
        decodeWebChapterHtml(r"<p>It\'s\nhello &quot;x&quot;</p>"),
        "<p>It's hello &quot;x&quot;</p>",
      );
    });
  });

  group('stripUnsafeMarkup', () {
    test('removes handlers, javascript links and active or styling tags', () {
      final doc = parse(
        '<style>p{display:none}</style><p onclick="x()">a</p>'
        '<img src=x onerror="x()"><a href=" JavaScript:x()">l</a>'
        '<a href="/ok">k</a><form><input></form><object></object>',
      );
      stripUnsafeMarkup(doc);
      final html = doc.body!.innerHtml;
      expect(html, isNot(contains('style')));
      expect(html, isNot(contains('onclick')));
      expect(html, isNot(contains('onerror')));
      expect(html, isNot(contains('javascript')));
      expect(html, isNot(contains('form')));
      expect(html, isNot(contains('object')));
      expect(html, contains('href="/ok"'));
    });
  });

  group('hasReadableContent', () {
    test('needs text or an image', () {
      expect(hasReadableContent(parse('')), isFalse);
      expect(hasReadableContent(parse('<div> <br></div>')), isFalse);
      expect(hasReadableContent(parse('<p>hi</p>')), isTrue);
      expect(hasReadableContent(parse('<img src="a.png">')), isTrue);
    });
  });
}
