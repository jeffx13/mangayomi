import 'package:mangayomi/modules/novel_reader/utils/epub_image_path.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const names = [
    'OEBPS/images/11.jpg',
    'OEBPS/images/1.jpg',
    'OEBPS/images/图 (2).JPG',
  ];

  test('matches the whole path, not the end of the file name', () {
    expect(matchEpubImage(names, '../images/1.jpg'), 'OEBPS/images/1.jpg');
    expect(matchEpubImage(names, '1.jpg'), 'OEBPS/images/1.jpg');
    expect(matchEpubImage(names, '2.jpg'), isNull);
  });

  test('decodes the src and ignores a query or fragment', () {
    expect(
      matchEpubImage(names, '../images/%E5%9B%BE%20%282%29.jpg?x=1#y'),
      'OEBPS/images/图 (2).JPG',
    );
  });
}
