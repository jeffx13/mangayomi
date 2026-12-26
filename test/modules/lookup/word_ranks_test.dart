import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/lookup/word_ranks.dart';

void main() {
  WordRanks read(String language) =>
      WordRanks(File('assets/words/$language.txt.gz').readAsBytesSync());

  test('a form counts as its word, a rare word and a name as none', () {
    final ranks = read('en');
    expect(ranks.rankOf('the'), 1);
    expect(ranks.rankOf('Scoffed'), ranks.rankOf('scoff'));
    expect(ranks.rankOf('harbor'), inInclusiveRange(3000, 7000));
    expect(ranks.rankOf('quay'), greaterThan(15000));
    expect(ranks.rankOf('Hogwarts'), isNull);
  });

  test('Chinese words have theirs', () {
    final ranks = read('zh');
    expect(ranks.rankOf('我们'), lessThan(200));
    expect(ranks.rankOf('徘徊'), greaterThan(5000));
    expect(ranks.rankOf('韩立'), isNull);
  });
}
