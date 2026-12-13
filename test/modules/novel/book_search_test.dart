import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/book_reader/book_contents_panel.dart';

Map<String, dynamic> _section(String label, int hits) => {
  'query': 'q',
  'label': label,
  'items': [
    for (var i = 0; i < hits; i++)
      {
        'cfi': '$label-$i',
        'excerpt': {'pre': 'a', 'match': 'q', 'post': 'b'},
      },
  ],
};

void main() {
  test('streamed sections add their labels and numbered hits in order', () {
    var s = BookSearch(query: 'q');
    s = s.add(_section('One', 2));
    s = s.add(_section('Two', 1));
    expect(s.count, 3);
    expect(s.entries.length, 5);
    expect(s.entries[0], 'One');
    expect((s.entries[4] as (BookSearchHit, int)).$2, 2);
    expect(s.add({'query': 'other', 'items': []}), same(s));
  });
}
