import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga_reader/utils/reading_kind.dart';

void main() {
  test('genres that sources give long strips', () {
    for (final genres in [
      ['Long Strip', 'Full Color', 'Web Comic', 'Romance'],
      ['Action', 'Manhwa'],
      ['Adventure', 'Manhua', 'Cultivation'],
      ['Comedy', 'Full Color Webtoon'],
      ['long-strip'],
      ['판타지', '웹툰'],
      ['恋爱', '条漫'],
      ['戀愛', '韓漫'],
      ['恋愛', '縦読み'],
      ['Манхва', 'Фэнтези'],
      ['เว็บตูน'],
    ]) {
      expect(namesALongStrip(genres), isTrue, reason: '$genres');
    }
  });

  test('and those of comics in pages', () {
    for (final genres in [
      ['Action', 'Shounen', 'Manga'],
      ['Comedy', 'Slice of Life', 'Full Color'],
      ['漫画', '少年'],
      ['만화', '드라마'],
      ['Манга', 'Ёнкома'],
      <String>[],
      null,
    ]) {
      expect(namesALongStrip(genres), isFalse, reason: '$genres');
    }
  });

  test('two tall pages make a long strip, one or a page told twice not', () {
    final pages = TallPages();
    expect(pages.add(0, 1000, 1450), isFalse);
    expect(pages.add(1, 800, 12000), isFalse); // a credits page
    expect(pages.add(1, 800, 12000), isFalse);
    expect(pages.add(2, 2000, 1450), isFalse);
    expect(pages.add(3, 800, 1800), isFalse); // 2.25 times its width
    expect(pages.add(4, 800, 5000), isTrue);
  });
}
