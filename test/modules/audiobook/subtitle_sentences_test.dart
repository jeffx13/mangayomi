import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/audiobook/book_text_view.dart';
import 'package:mangayomi/modules/audiobook/subtitle_sentences.dart';
import 'package:mangayomi/services/subtitles/subtitle_lines.dart';

void main() {
  test('lines are joined to sentences, timed by where they stand', () {
    final sentences = sentencesOf(
      parseSubtitleLines('''
1
00:00:01,000 --> 00:00:03,000
The harbor was still

2
00:00:03,100 --> 00:00:05,000
dark. Nobody looked up.

3
00:00:20,000 --> 00:00:22,000
Much later
'''),
    );
    expect(sentences.map((s) => s.text), [
      'The harbor was still dark.',
      'Nobody looked up.',
      'Much later',
    ]);
    final [first, second, third] = sentences;
    expect(first.start, 1000);
    expect(first.end, inInclusiveRange(3100, 4000));
    expect(second.start, inInclusiveRange(first.end, 4000));
    expect(second.end, 5000);
    // A long pause ends what was being said.
    expect(third.paragraph, isNot(second.paragraph));
  });

  test('a text without marks is cut at its lines', () {
    final sentences = sentencesOf([
      for (var i = 0; i < 40; i++)
        (
          start: Duration(seconds: i * 3),
          end: Duration(seconds: i * 3 + 3),
          text: 'words that never come to an end $i',
          second: null,
        ),
    ]);
    expect(sentences.length, greaterThan(3));
    expect(sentences.every((s) => s.text.length <= 300), isTrue);
  });

  test('reads LRC, whose lines last until the next', () {
    final lines = parseSubtitleLines('''
[ti:A book]
[offset:500]
[00:02.50]第一句。
[00:05.00][00:09.00]Again.
[00:07.00]
''');
    expect(
      [
        for (final l in lines)
          (l.start.inMilliseconds, l.end.inMilliseconds, l.text),
      ],
      [(2000, 4500, '第一句。'), (4500, 6500, 'Again.'), (8500, 13500, 'Again.')],
    );
    // Chinese is joined without a space.
    expect(
      sentencesOf(parseSubtitleLines('[00:01.00]他数了\n[00:02.00]数灯。'))
          .single
          .text,
      '他数了数灯。',
    );
  });

  test('a word is found under a letter', () async {
    Future<String?> none(String text, int at) async => null;
    expect(await wordOfText("the lamp's light", 6, segment: none), (
      "lamp's",
      4,
    ));
    expect(await wordOfText('a, b', 1, segment: none), isNull);
    expect(await wordOfText('数灯光', 1, segment: (_, _) async => '灯光'), (
      '灯光',
      1,
    ));
  });
}
