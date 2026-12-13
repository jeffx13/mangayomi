import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/utils/novel_paginator.dart';

NovelPaginationResult paginate(String body) => NovelPaginator.paginate(
  htmlContent: '<div id="readerViewContent">$body</div>',
  pageWidth: 400,
  pageHeight: 500,
  fontSize: 16,
  lineHeight: 1.5,
);

int count(NovelPaginationResult r, String needle) =>
    needle.allMatches(r.pages.join()).length;

void main() {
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
    final paragraphs = [
      for (var i = 0; i < 30; i++)
        '<p>Paragraph $i with <strong>bold</strong> words in it.</p>',
    ].join();
    final r = paginate('<section>$paragraphs</section>');
    expect(r.pageCount, greaterThan(1));
    expect(count(r, '<p>'), 30);
    expect(count(r, '<strong>'), 30);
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
