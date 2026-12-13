import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/manga_cover_actions.dart';

void main() {
  test('a cover of 5 MB or more is skipped without a message', () {
    expect(Uint8List(5 * 1024 * 1024).coverIfSmall, isNull);
    final small = Uint8List(1024);
    expect(small.coverIfSmall, same(small));
  });
}
