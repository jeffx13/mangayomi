import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/book_reader/book_glosses.dart';
import 'package:mangayomi/modules/lookup/offline_reader.dart';

void main() {
  const ranks = {'the': 1, 'look': 120, 'harbor': 6000, 'scoff': 16000};
  final records = {
    'harbor': ['harbor', 'harbor', '', r'n. 港口, 避难所\nvt. 庇护', '', '', ''],
    'scoff': ['scoff', 'scoff', '', r'n. 笑柄\nvi. [与at连用] 嘲笑（某人）', '', '', ''],
    'brannock': ['brannock', 'Brannock', '', r'n. 布兰诺克(人名)', '', '', ''],
    'quay': ['quay', 'quay', '', r'n. 码头', '', '', ''],
  };
  String? gloss(
    String word, {
    String kind = '',
    bool first = false,
    int level = 5000,
  }) => glossFor(
    word,
    kind: kind,
    first: first,
    level: level,
    rankOf: (w) => ranks[w.toLowerCase()],
    entry: (w) {
      final record = records[w.toLowerCase()];
      return record == null ? null : parseOfflineRecord(w, record);
    },
  );

  test('only words past the level get the sense that fits their place', () {
    expect(gloss('look'), isNull);
    expect(gloss('harbor'), '港口');
    expect(gloss('harbor', kind: 'v'), '庇护');
    expect(gloss('harbor', level: 7000), isNull);
    expect(gloss('scoff', kind: 'v'), '嘲笑');
    expect(gloss("harbor's"), '港口');
  });

  test('an unknown word is hard unless it looks like a name', () {
    expect(gloss('quay'), '码头');
    expect(gloss('Quay', first: true), '码头');
    expect(gloss('Quay'), isNull);
    expect(gloss('Brannock', first: true), isNull);
  });
}
