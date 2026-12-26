import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/widgets/chapter_range_chips.dart';

List<Chapter> _named(Iterable<String> names) => [
  for (final name in names) Chapter(mangaId: 1, name: name),
];

List<String> _labels(List<Chapter> chapters, {bool ascending = true}) => [
  for (final range in chapterRanges(
    'Series',
    chapters,
    ascending: ascending,
    size: 2,
  ))
    range.label,
];

void main() {
  test('a list no longer than a part has no chips', () {
    expect(_labels(_named(['Chapter 1', 'Chapter 2'])), isEmpty);
  });

  test('parts are named by the numbers at their ends, as listed', () {
    final chapters = _named([for (var n = 8; n <= 12; n++) 'Chapter $n']);
    expect(_labels(chapters), ['8–9', '10–11', '12']);
    expect(_labels(chapters.reversed.toList(), ascending: false), [
      '12–11',
      '10–9',
      '8',
    ]);
    expect(
      chapterRanges(
        'Series',
        chapters,
        ascending: true,
        size: 2,
      ).map((r) => r.start),
      [0, 2, 4],
    );
  });

  test('places name the parts where numbers do not run one way', () {
    for (final names in [
      // Numbers that start over, none at all, and seasons of their own.
      ['Chapter 1', 'Chapter 2', 'Chapter 1', 'Chapter 2', 'Chapter 3'],
      ['Chapter 1', 'Prologue', 'Chapter 2', 'Chapter 3', 'Chapter 4'],
      ['S1 Ep 1', 'S1 Ep 2', 'S2 Ep 3', 'S2 Ep 4', 'S2 Ep 5'],
    ]) {
      expect(_labels(_named(names)), ['1–2', '3–4', '5'], reason: '$names');
      expect(_labels(_named(names), ascending: false), ['5–4', '3–2', '1']);
    }
  });
}
