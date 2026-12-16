import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';

void main() {
  test('a newly chosen time sort starts with the newest', () {
    for (final time in [1, 2, 5, 6]) {
      expect(reverseWhenChoosing(0, false, time), isTrue);
      expect(reverseWhenChoosing(3, true, time), isTrue);
    }
  });

  test('the sort already chosen keeps its direction for the toggle', () {
    expect(reverseWhenChoosing(6, true, 6), isTrue);
    expect(reverseWhenChoosing(6, false, 6), isFalse);
  });

  test('name and count sorts keep the direction', () {
    for (final other in [0, 3, 4]) {
      expect(reverseWhenChoosing(6, false, other), isFalse);
      expect(reverseWhenChoosing(6, true, other), isTrue);
    }
  });
}
