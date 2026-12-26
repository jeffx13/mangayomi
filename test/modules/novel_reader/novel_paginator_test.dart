import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel_reader/utils/novel_paginator.dart';

NovelPaginationResult paginate(
  String body, {
  double width = 400,
  double height = 500,
  double fontSize = 16,
}) => NovelPaginator.paginate(
  htmlContent: '<div id="readerViewContent">$body</div>',
  pageWidth: width,
  pageHeight: height,
  fontSize: fontSize,
  lineHeight: 1.5,
  layOut: _height,
);

/// About what the page would need: a line for each block and item.
double _height(String html) =>
    24.0 * RegExp('<(p|h.|li|tr|img)').allMatches(html).length;

int count(NovelPaginationResult r, String needle) =>
    needle.allMatches(r.pages.join()).length;

String paragraphs(int n, String Function(int i) text) =>
    [for (var i = 0; i < n; i++) '<p data-tts-index="$i">${text(i)}</p>']
        .join();

void main() {
  test('nothing to show is one empty page', () {
    final r = NovelPaginator.paginate(
      htmlContent: '',
      pageWidth: 400,
      pageHeight: 600,
      fontSize: 16,
      lineHeight: 1.5,
      layOut: _height,
    );
    expect((r.pageCount, r.spreadCount), (1, 1));
    expect((r.leftPageForSpread(0), r.rightPageForSpread(0)), ('', null));
  });

  // Each text, and what its first and its last page hold.
  for (final (name, body, first, last) in [
    (
      'paragraphs',
      paragraphs(
        30,
        (i) =>
            'Paragraph $i: a sample paragraph long enough to take several '
            'lines on a phone or a tablet, so that pages fill up.',
      ),
      'Paragraph 0',
      'Paragraph 29',
    ),
    (
      'Korean',
      paragraphs(
        20,
        (i) =>
            '제${i + 1}장: 깊은 어둠 속에서 푸른 안개가 천천히 피어올랐다. '
            '소년은 검자루를 단단히 쥐고 숨을 죽인 채 전방의 기척을 주시했다.',
      ),
      '제1장',
      '제20장',
    ),
    (
      'bare text between breaks, as a web novel has it',
      '<h2>1화</h2><hr>'
          '${List.generate(12, (i) => '$i번째 문장은 세상의 입구에서 시작되었다.<br><br>').join()}'
          '가슴이 답답했다.',
      '1화',
      '가슴이 답답했다.',
    ),
  ]) {
    test('several pages and spreads of $name', () {
      final r = paginate(body, height: 300, fontSize: 18);
      expect(r.pageCount, greaterThan(1));
      expect(r.spreadCount, greaterThan(1));
      expect(r.leftPageForSpread(0), contains(first));
      expect(r.pages.last, contains(last));
    });
  }

  test('pages, spreads, paragraphs and progress find one another', () {
    final r = paginate(
      paragraphs(30, (i) => 'Paragraph $i of the text.'),
      height: 300,
    );
    expect(r.pageForIndex(0), isNotEmpty);
    expect(r.pageForIndex(-1), isEmpty);
    expect(r.pageForIndex(r.pageCount + 10), isEmpty);
    expect(r.pageLabelForIndex(0), '1 / ${r.pageCount}');
    expect(r.pageLabelForSpread(0), startsWith('1-2 /'));
    expect(r.spreadLabelForSpread(0), startsWith('1-2'));
    expect(r.blockToPageMap[29], r.pageCount - 1);
    expect((r.pageForProgress(0), r.pageForProgress(1)), (0, r.pageCount - 1));
    expect(
      (r.spreadForProgress(0), r.spreadForProgress(1)),
      (0, r.spreadCount - 1),
    );
    // The last page shows the end, so the chapter can be marked read.
    expect((r.progressForPage(0), r.progressForPage(r.pageCount - 1)), (0, 1));
    expect(r.progressForSpread(r.spreadCount - 1), 1);
  });

  test('paragraphs inside nested boxes are found one by one', () {
    final r = paginate(
      '<div><div>${paragraphs(3, (i) => '$i번째 문단입니다.')}</div></div>',
      width: 300,
      height: 200,
    );
    expect(r.blockToPageMap.keys, containsAll([0, 1, 2]));
  });

  test('a very long paragraph is split over pages', () {
    final text = List.generate(
      40,
      (i) => 'Sentence number $i describes an intense scene in the novel.',
    ).join(' ');
    final r = paginate(
      '<p data-tts-index="0">$text</p>',
      width: 300,
      height: 400,
    );
    expect(r.pageCount, greaterThan(1));
    // It belongs to the page it starts on, and is at the top of the next.
    expect(r.blockToPageMap[0], 0);
    expect(r.pages[1], contains('data-tts-part'));
    expect(r.blockAtPage(1), 0);
  });

  test('a long list is cut between items, keeping its numbering', () {
    final items = [for (var i = 1; i <= 40; i++) '<li>Item $i</li>'].join();
    final r = paginate('<ol>$items</ol>');
    expect(r.pageCount, greaterThan(2));
    expect(count(r, '<li>'), 40);
    expect(r.pages[1], contains(RegExp(r'<ol start="\d+">')));
  });

  test('a long table is cut between rows', () {
    final rows = [
      for (var i = 0; i < 20; i++) '<tr><td>Row $i</td><td>Cell</td></tr>',
    ].join();
    final r = paginate('<table>$rows</table>');
    expect(r.pageCount, greaterThan(1));
    expect(count(r, '<tr>'), 20);
  });

  test('a section keeps its paragraphs and their markup', () {
    final body = [
      for (var i = 0; i < 30; i++)
        '<p>Paragraph $i with <strong>bold</strong> words in it.</p>',
    ].join();
    final r = paginate('<section>$body</section>');
    expect(r.pageCount, greaterThan(1));
    expect(count(r, '<p>'), 30);
    expect(count(r, '<strong>'), 30);
  });

  test('markup in a paragraph with a line break keeps its spaces', () {
    final r = paginate('<p>He said <i>no</i> again\nand left.<br>Next.</p>');
    expect(
      r.pages.single,
      contains('<p>He said <i>no</i> again\nand left.</p><p>Next.</p>'),
    );
  });

  test('pictures in a figure, link or span stay', () {
    final r = paginate(
      '<figure><img src="a.jpg"/></figure>'
      '<p>Text</p>'
      '<a href="x"><img src="b.jpg"/></a>'
      '<span><img src="c.jpg"/></span>',
    );
    expect(count(r, '<img'), 3);
  });
}
