import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/novel_reader/novel_pages.dart';
import 'package:mangayomi/modules/novel_reader/novel_place.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_html_content.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_paged_view.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_text_look.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';

/// Nothing here saves a place.
class _Controller implements NovelReaderController {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

const NovelTextLook _look = (
  fontSize: 16,
  lineHeight: 1.6,
  padding: 16,
  fontFamily: null,
  removeExtraSpacing: false,
  textAlign: TextAlign.left,
  textColor: Colors.black,
  backgroundColor: Colors.white,
);

void main() {
  var word = 0;
  // Each word once, so that a lost or a doubled one shows.
  String words(int count) =>
      [for (var i = 0; i < count; i++) 'word${word++}'].join(' ');
  String many(int count, String Function() make) =>
      [for (var i = 0; i < count; i++) make()].join();

  testWidgets('whatever a chapter holds, no page runs past the screen, none is '
      'half empty, and no word is lost', (tester) async {
    const size = Size(560, 760);
    useScreen(tester, size);
    final random = Random(4);
    String text() => words(4 + random.nextInt(40));
    final kinds = [
      () => '<h1>${words(6)}</h1>',
      () => '<h2>${words(4)}</h2>',
      () => '<hr>',
      () => '<p>${words(320)}</p>',
      () => '<p>${words(60)} <i>${words(90)}</i> <b>${words(80)}</b></p>',
      () => '<ul>${many(6, () => '<li>${text()}</li>')}</ul>',
      () =>
          '<ol>${many(3, () => '<li>${words(5)}<ul><li>${text()}</li></ul></li>')}</ol>',
      () => '<blockquote>${many(4, () => '<p>${text()}</p>')}</blockquote>',
      () =>
          '<table>${many(4, () => '<tr><td>${words(3)}</td><td>${words(9)}</td></tr>')}</table>',
      () => '<pre>${words(8)}\n${words(6)}</pre>',
      () => '<p><img src="x.jpg"></p>',
    ];
    final html = many(
      3,
      () => kinds.map((k) => k() + many(3, () => '<p>${text()}</p>')).join(),
    );
    final place = NovelPlace(
      _Controller(),
      Chapter(mangaId: 1, name: 'One'),
      openAt: 0,
    );
    final pages = NovelPages(place);
    addTearDown(pages.dispose);
    addTearDown(place.dispose);
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: NovelPagedView(
            pages: pages,
            html: '<div id="readerViewContent">$html</div>',
            look: _look,
            endPage: null,
            marked: false,
            marks: (paragraph: -1, wordStart: -1, wordEnd: -1),
            epubBook: null,
            imageHeaders: null,
          ),
        ),
      ),
    );
    final cut = pages.pagination!;
    final heights = <double>[];
    for (var i = 0; i < cut.pageCount; i++) {
      pages.controller.jumpToPage(i);
      await tester.pump();
      heights.add(tester.getSize(find.byType(NovelHtmlContent)).height);
    }
    for (final (i, height) in heights.indexed) {
      expect(height, lessThanOrEqualTo(size.height), reason: 'page ${i + 1}');
      // A picture can't be divided, so the page before it may end early.
      if (i + 1 < cut.pageCount && !cut.pages[i + 1].contains('><p><img')) {
        expect(height, greaterThan(size.height / 2), reason: 'page ${i + 1}');
      }
    }
    String all(String html) =>
        RegExp(r'word\d+')
            .allMatches(html_parser.parse(html).body!.text)
            .map((m) => m[0])
            .join(' ');
    expect(all(cut.pages.join()), all(html));
  });

  testWidgets('a table shows what is in it', (tester) async {
    await tester.pumpWidget(
      testApp(
        const Scaffold(
          body: NovelHtmlContent(
            htmlData:
                '<table><tr><th>Name</th><td>Ann</td></tr>'
                '<tr><td>Level 3</td></tr></table>',
            look: _look,
            marked: false,
            epubBook: null,
          ),
        ),
      ),
    );
    for (final text in ['Name', 'Ann', 'Level 3']) {
      expect(find.text(text), findsOneWidget);
    }
  });
}
