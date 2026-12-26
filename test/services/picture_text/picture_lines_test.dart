import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/picture_text/picture_lines.dart';

/// A line at a place in parts of a picture of [size], its letters side by
/// side.
PictureLine _line(
  Size size,
  double left,
  double top,
  double width,
  double height,
  String text,
) {
  final box = Rect.fromLTWH(
    left * size.width,
    top * size.height,
    width * size.width,
    height * size.height,
  );
  final vertical = box.height > box.width * 1.3;
  return PictureLine(text, box, [
    for (var i = 0; i < text.length; i++)
      vertical
          ? Rect.fromLTWH(
              box.left,
              box.top + box.height * i / text.length,
              box.width,
              box.height / text.length,
            )
          : Rect.fromLTWH(
              box.left + box.width * i / text.length,
              box.top,
              box.width / text.length,
              box.height,
            ),
  ], vertical: vertical);
}

void main() {
  // What Apple's reader saw on a drawn page of 800 by 1150.
  const page = Size(800, 1150);
  final seen = [
    _line(page, .883, .096, .030, .106, 'お前はもう'),
    _line(page, .823, .093, .061, .133, '自由だろう？'),
    _line(page, .787, .094, .051, .129, '好きに生きて'),
    _line(page, .740, .096, .030, .096, 'いいんだ…'),
    _line(page, .198, .102, .036, .073, '逃げろ'),
    _line(page, .147, .104, .033, .121, 'アキラ！！'),
    _line(page, .853, .487, .030, .065, '我知道'),
    _line(page, .807, .487, .035, .087, '你別擔心'),
    _line(page, .677, .431, .036, .087, '那個孩子'),
    _line(page, .635, .433, .036, .088, '昨天晚上'),
    _line(page, .593, .435, .030, .085, '沒有回家'),
    _line(page, .150, .406, .210, .019, 'WHERE DID YOU'),
    _line(page, .141, .429, .228, .019, 'PUT THE KEYS TO'),
    _line(page, .144, .454, .225, .017, 'THE OLD HARBOR'),
    _line(page, .159, .475, .195, .026, 'HOUSE, MINA?'),
    _line(page, .194, .705, .213, .027, '三年后，雪又一次'),
    _line(page, .165, .729, .254, .025, '落在了港口的灯塔上。'),
  ];

  test('the lines of each bubble become one text in reading order', () {
    expect(joinLines(seen).map((bubble) => bubble.text), [
      'お前はもう自由だろう？好きに生きていいんだ…',
      '逃げろアキラ！！',
      'WHERE DID YOU PUT THE KEYS TO THE OLD HARBOR HOUSE, MINA?',
      '那個孩子昨天晚上沒有回家',
      '我知道你別擔心',
      '三年后，雪又一次落在了港口的灯塔上。',
    ]);
  });

  test('a point finds its bubble and letter, a word its place', () {
    final bubbles = joinLines(seen);
    // On 晚 of 昨天晚上.
    const at = Offset(.652 * 800, .485 * 1150);
    final bubble = bubbleAt(bubbles, at)!;
    final letter = bubble.letterAt(at);
    expect(bubble.text.substring(letter, letter + 2), '晚上');
    expect(bubble.boxesOf(4, 8), hasLength(1));
    expect(bubble.boxesOf(2, 6), hasLength(2));
    // Between the panels there is nothing.
    expect(bubbleAt(bubbles, const Offset(400, 700)), isNull);
  });

  test('small kana beside a column are left out', () {
    final lines = joinLines([
      _line(page, .838, .096, .027, .129, '自由だろう？'),
      _line(page, .866, .100, .012, .050, 'じゆう'),
      _line(page, .787, .094, .030, .129, '好きに生きて'),
    ]);
    expect(lines.single.text, '自由だろう？好きに生きて');
  });

  test(
    'a line read in two pieces is one, two bubbles side by side are not',
    () {
      final lines = joinLines([
        _line(page, .100, .100, .100, .020, 'WE HAVE'),
        _line(page, .208, .100, .090, .020, 'TO GO'),
        _line(page, .600, .100, .100, .020, 'NOT YET'),
      ]);
      expect(lines.map((bubble) => bubble.text), ['WE HAVE TO GO', 'NOT YET']);
    },
  );
}
