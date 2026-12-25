import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/local_books/import_rules.dart';

void main() {
  group('seriesOf', () {
    test('volumes of one series are named by it', () {
      expect(seriesOf(['Title v01.epub', 'Title v02.epub']), 'Title');
      expect(
        seriesOf(['One Piece - Vol. 1.epub', 'One Piece - Vol. 12.epub']),
        'One Piece',
      );
      expect(seriesOf(['Title 1.epub', 'Title 2.epub']), 'Title');
      expect(
        seriesOf(['[Group] Title Volume 03 (Digital).epub', 'Title v04.epub']),
        'Title',
      );
      expect(seriesOf(['魔法使い 第1巻.epub', '魔法使い 第2巻.epub']), '魔法使い');
    });

    test('different books are not a series', () {
      expect(seriesOf(['Dune.epub', 'Emma.epub']), isNull);
      expect(seriesOf(['A 1.epub', 'B 2.epub']), isNull);
    });

    test('one file, or names that are only numbers, are not a series', () {
      expect(seriesOf(['Title v01.epub']), isNull);
      expect(seriesOf(['1.epub', '2.epub']), isNull);
    });

    test('case does not tell series apart', () {
      expect(seriesOf(['title v1.epub', 'TITLE v2.epub']), 'title');
    });
  });

  test('fileSafeName replaces what a file system refuses', () {
    expect(fileSafeName('Re:Zero / Vol?'), 'Re_Zero _ Vol_');
    expect(fileSafeName('  '), '_');
  });
}
