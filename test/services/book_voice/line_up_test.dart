import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/book_voice/line_up.dart';
import 'package:mangayomi/services/book_voice/words.dart';

const _pace = 320;

/// An invented book: sentences of words drawn from a few hundred, the common
/// ones far more often, as in any language.
List<BookSentence> _book(Random random, int count) {
  const sounds = ['ba', 'ke', 'mi', 'tor', 'lan', 'su', 'ven', 'do', 'ri'];
  final words = [
    for (var i = 0; i < 900; i++)
      '${sounds[i % 9]}${sounds[i ~/ 9 % 9]}${sounds[i ~/ 81 % 9]}${i ~/ 729}',
  ].map((w) => w.replaceAll(RegExp(r'\d'), 'x')).toList();
  String word() => words[pow(random.nextDouble(), 2.5).toDouble() * 900 ~/ 1];
  return [
    for (var i = 0; i < count; i++)
      (
        text:
            '${[for (var n = 4 + random.nextInt(14); n > 0; n--) word()].join(' ')}.',
        paragraph: i ~/ 4,
      ),
  ];
}

/// [sentences] read aloud and written down with mistakes: of every word,
/// [wrong] are changed, lost or followed by one that nobody said. Also when
/// each sentence began.
(List<HeardWord>, Map<String, int>) _read(
  Random random,
  List<BookSentence> sentences, {
  double wrong = 0.15,
  List<String> intro = const [],
}) {
  final heard = <HeardWord>[];
  final starts = <String, int>{};
  var at = 0;
  void say(String text) {
    heard.add((text: text, from: at, to: at + _pace - 40));
    at += _pace;
  }

  for (final word in intro) {
    say(word);
  }
  for (final sentence in sentences) {
    starts[sentence.text] = at;
    for (final word in sentence.text.replaceAll('.', '').split(' ')) {
      final chance = random.nextDouble();
      if (chance < wrong / 3) {
        say('zz${random.nextInt(50)}q');
      } else if (chance < wrong * 2 / 3) {
        at += _pace;
      } else {
        say(word);
        if (chance < wrong) say('uh');
      }
    }
    at += 500;
  }
  return (heard, starts);
}

int _onTime(List<BookSentence> book, List<HeardWord> heard, Map starts) {
  final lined = lineUp(book, heard);
  return [
    for (final s in lined)
      if (starts[s.text] case final int start?)
        if ((s.start - start).abs() <= 1000) s,
  ].length;
}

void main() {
  test('words compare by sound, not by how they are written', () {
    expect(wordsOf('“Don’t,” said Zoë — twenty-one times!'), [
      'dont',
      'said',
      'zoe',
      '#',
      'times',
    ]);
    expect(
      wordsOf('dont said Zoe 21 times'),
      wordsOf('Don\'t said zoë, 21 times'),
    );
    expect(wordsOf('第一百零五章 學習'), wordsOf('第105章 学习'));
    expect(wordsOf('a hundred and five and me'), ['a', '#', 'and', 'me']);
  });

  test('sentences get their times through wrong, lost and extra words', () {
    for (final wrong in [0.1, 0.2]) {
      final random = Random(7);
      final book = _book(random, 100);
      final (heard, starts) = _read(
        random,
        book,
        wrong: wrong,
        intro: 'this is a recording by nobody at all read for you'.split(' '),
      );
      expect(_onTime(book, heard, starts), greaterThanOrEqualTo(98));
    }
  });

  test('chapters read in another order and a part left out pull nothing', () {
    final random = Random(11);
    final book = _book(random, 160);
    // The third chapter before the second, and twenty sentences never read.
    final read = [
      ...book.sublist(0, 40),
      ...book.sublist(100, 140),
      ...book.sublist(40, 80),
    ];
    final (heard, starts) = _read(random, read);
    final lined = lineUp(book, heard);
    expect(
      _onTime(book, heard, starts),
      greaterThanOrEqualTo(read.length * 98 ~/ 100),
    );
    expect(lined.map((s) => s.text), isNot(contains(book[150].text)));
  });

  test('a file holds only its own part of the book', () {
    final random = Random(5);
    final book = _book(random, 200);
    final (heard, starts) = _read(random, book.sublist(80, 120));
    final lined = lineUp(book, heard);
    expect(_onTime(book, heard, starts), greaterThanOrEqualTo(39));
    expect(lined.length, lessThan(46));
    expect(lineUp(book, const []), isEmpty);
  });

  test('Chinese is lined up character by character, in either script', () {
    final random = Random(3);
    const han = '天地人山水火风云雨雪花鸟鱼虫草木金石车马书画琴棋诗酒茶灯门窗桥路船海江河湖';
    String sentence() => [
      for (var n = 8 + random.nextInt(14); n > 0; n--)
        han[random.nextInt(han.length)],
    ].join();
    final book = [
      for (var i = 0; i < 100; i++) (text: '${sentence()}。', paragraph: i),
    ];
    final heard = <HeardWord>[];
    final starts = <String, int>{};
    var at = 0;
    for (final (:text, paragraph: _) in book) {
      starts[text] = at;
      for (final c in text.substring(0, text.length - 1).split('')) {
        heard.add((
          text: random.nextDouble() < 0.12 ? '的' : c,
          from: at,
          to: at + 200,
        ));
        at += 220;
      }
    }
    expect(_onTime(book, heard, starts), greaterThanOrEqualTo(98));
    expect(wordsOf('風雲'), wordsOf('风云'));
  });
}
