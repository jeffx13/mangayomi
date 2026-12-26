import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/pinyin.dart';

void main() {
  test('Chinese names stand among the others by how they are said', () {
    final names = [
      '重生之都市修仙',
      '第一序列',
      'Frieren',
      '凡人修仙传 第十季',
      'Bleach',
      '凡人修仙传 第二季',
      '長歌行',
      'Zom 100',
      '進撃の巨人',
      '女神异闻录',
    ]..sort((a, b) => compareNatural(nameToSortBy(a), nameToSortBy(b)));
    expect(names, [
      'Bleach',
      '長歌行',
      '重生之都市修仙',
      '第一序列',
      '凡人修仙传 第二季',
      '凡人修仙传 第十季',
      'Frieren',
      '女神异闻录',
      'Zom 100',
      // With kana it is Japanese, said otherwise.
      '進撃の巨人',
    ]);
  });

  test('only a season is counted', () {
    expect(nameToSortBy('第一序列 第二季'), 'di yi xu lie  di 2ji ');
  });

  test('pinyin finds a Chinese name', () {
    const name = '凡人修仙传';
    for (final typed in [
      'fanren',
      'fan ren xiu',
      'FRXXZ',
      'xiuxian',
      'fanrenx',
      'f',
      'xxchuan',
    ]) {
      expect(isSpelledLike(name, typed), isTrue, reason: typed);
    }
    for (final typed in ['fanxian', 'x', 'ren fan', 'frieren', '凡人', '']) {
      expect(isSpelledLike(name, typed), isFalse, reason: typed);
    }
    expect(isSpelledLike('绿野仙踪', 'luye'), isTrue);
    expect(isSpelledLike('绿野仙踪', 'lvye'), isTrue);
    expect(isSpelledLike('第一序列 S2', 'xulies2'), isTrue);
    expect(isSpelledLike('Frieren', 'frieren'), isFalse);
  });
}
