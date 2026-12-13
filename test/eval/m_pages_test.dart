import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_pages.dart';

void main() {
  test('a page without hasNextPage is the last one', () {
    expect(MPages.fromJson({'list': []}).hasNextPage, isFalse);
    expect(
      MPages.fromJson({'list': [], 'hasNextPage': true}).hasNextPage,
      isTrue,
    );
  });
}
