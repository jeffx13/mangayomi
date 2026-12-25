import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel_reader/utils/novel_progress.dart';

void main() {
  test('a chapter is read only at its real end', () {
    expect(readToEnd(900, 1000), isFalse);
    expect(readToEnd(999.5, 1000), isTrue);
    expect(readToEnd(1, 1), isTrue);
  });

  test('"1" from marking read reopens at the start, other places stay', () {
    expect(savedFraction('1'), 0);
    expect(savedFraction('0.92'), 0.92);
    expect(savedFraction('1.0'), 1);
    expect(savedFraction(''), 0);
    expect(savedFraction(null), 0);
  });

  test('a chapter still at the top stores no place, so no 0% shows', () {
    expect(savedPosition(0, 1000), '1');
    expect(savedPosition(3, 1000), '1');
    expect(savedPosition(10, 1000), '0.01');
    expect(savedPosition(500, 1000), '0.5');
    expect(savedFraction(savedPosition(2, 1000)), 0);
  });

  group('paragraph positions weigh a paragraph by its length', () {
    final text = ['short', 'x' * 400, 'short', 'short'];

    test('a long paragraph pushes the following ones down', () {
      expect(paragraphStartFraction(text, 0), 0);
      expect(paragraphStartFraction(text, 2), greaterThan(0.6));
      expect(paragraphStartFraction(text, 1), lessThan(0.15));
    });

    test('the paragraph at a fraction is the one that starts before it', () {
      expect(paragraphAtFraction(text, 0), 0);
      expect(paragraphAtFraction(text, 0.3), 1);
      expect(paragraphAtFraction(text, 0.99), 3);
      expect(paragraphAtFraction(text, 1), 3);
      expect(paragraphAtFraction([], 0.5), 0);
    });
  });
}
