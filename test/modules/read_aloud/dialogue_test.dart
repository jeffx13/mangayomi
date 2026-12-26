import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/read_aloud/dialogue.dart';

void main() {
  List<String> quoted(String text) => [
    for (final r in dialogueRuns(text))
      if (r.quoted) text.substring(r.start, r.end),
  ];

  test('every kind of quotation marks is dialogue, the marks with it', () {
    expect(quoted('He said, “Go.” She went.'), ['“Go.”']);
    expect(quoted('他说：“走吧。”她走了。'), ['“走吧。”']);
    expect(quoted('「行く」と言った。『本』だ。'), ['「行く」', '『本』']);
    expect(quoted('Il dit « non » et ‹ oui ›.'), ['« non »', '‹ oui ›.']);
    expect(quoted('Er rief »Halt« und ging.'), ['»Halt«']);
    expect(quoted('Say "no" now'), ['"no"']);
  });

  test('speech that goes on in the next paragraph is closed there', () {
    expect(quoted('“Listen to me. I was there.'), [
      '“Listen to me. I was there.',
    ]);
  });

  test('a measure, or marks that are not quotes, start no dialogue', () {
    expect(quoted('A 5" pipe.'), isEmpty);
    expect(quoted('Er sagte „nein“ und ging.'), isEmpty);
    expect(quoted('It was late.'), isEmpty);
  });

  test('marks alone are no piece of their own', () {
    final runs = dialogueRuns('——“好。”');
    expect(runs, [(start: 0, end: 6, quoted: true)]);
  });
}
