/// The words of a text, made comparable with what a listener writes down.
library;

import 'package:mangayomi/utils/chinese.dart';

/// Stands for a number, in words or in figures.
const numberWord = '#';

/// Accented Latin letters by their plain ones.
const _plain = {
  'a': 'àáâãäåāăą',
  'c': 'çćĉċč',
  'd': 'ďđ',
  'e': 'èéêëēĕėęě',
  'g': 'ĝğġģ',
  'h': 'ĥħ',
  'i': 'ìíîïĩīĭįı',
  'j': 'ĵ',
  'k': 'ķ',
  'l': 'ĺļľŀł',
  'n': 'ñńņňŉ',
  'o': 'òóôõöøōŏő',
  'r': 'ŕŗř',
  's': 'śŝşšș',
  't': 'ţťŧț',
  'u': 'ùúûüũūŭůűų',
  'w': 'ŵ',
  'y': 'ýÿŷ',
  'z': 'źżž',
  'ae': 'æ',
  'oe': 'œ',
  'ss': 'ß',
  'е': 'ё',
};

final _folded = {
  for (final MapEntry(:key, :value) in _plain.entries)
    for (final rune in value.runes) rune: key,
};

const _numberWords = {
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', //
  'nine', 'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',
  'sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty', 'thirty', 'forty',
  'fifty', 'sixty', 'seventy', 'eighty', 'ninety', 'hundred', 'thousand',
  'million', 'billion', 'first', 'second', 'third', 'fourth', 'fifth',
  'sixth', 'seventh', 'eighth', 'ninth', 'tenth', 'eleventh', 'twelfth',
  'thirteenth', 'fourteenth', 'fifteenth', 'sixteenth', 'seventeenth',
  'eighteenth', 'nineteenth', 'twentieth', 'thirtieth', 'fortieth',
  'fiftieth', 'sixtieth', 'seventieth', 'eightieth', 'ninetieth', 'hundredth',
  'thousandth',
};

const _hanNumbers = '零〇一二三四五六七八九十百千万亿两';

final _apostrophes = RegExp("['’ʼ]");
final _marks = RegExp(r'\p{M}', unicode: true);
final _word = RegExp(
  r'([\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}])|'
  r'((?:(?![\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}])'
  r'[\p{L}\p{N}])+)',
  unicode: true,
);
final _figure = RegExp(r'\d');

/// Whether [word] is a character of a script written without spaces.
bool isUnspaced(String word) =>
    word.length == 1 &&
    word.codeUnitAt(0) >= 0x3040 &&
    word.codeUnitAt(0) <= 0x9fff;

/// The words of [text]: lower case, without accents or marks, Chinese and
/// Japanese by the character and in simplified letters, numbers as one.
List<String> wordsOf(String text) {
  final folded = StringBuffer();
  for (var rune in text.toLowerCase().runes) {
    // Full width letters and figures.
    if (rune >= 0xff10 && rune <= 0xff5a) rune -= 0xfee0;
    // Katakana reads as hiragana.
    if (rune >= 0x30a1 && rune <= 0x30f6) rune -= 0x60;
    _folded[rune] == null
        ? folded.writeCharCode(rune)
        : folded.write(_folded[rune]);
  }
  final plain = simplified('$folded'.replaceAll(_apostrophes, ''))
      .replaceAll(_marks, '');
  final out = <String>[];
  var joining = false;
  for (final match in _word.allMatches(plain)) {
    final word = match[0]!;
    final number =
        _figure.hasMatch(word) ||
        _numberWords.contains(word) ||
        (match[1] != null && _hanNumbers.contains(word));
    if (number) {
      if (out.isEmpty || out.last != numberWord) out.add(numberWord);
      joining = false;
    } else if (word == 'and' && out.isNotEmpty && out.last == numberWord) {
      // "a hundred and five" is one number; "five and me" keeps its "and".
      joining = true;
    } else {
      if (joining) out.add('and');
      joining = false;
      out.add(word);
    }
  }
  if (joining) out.add('and');
  return out;
}
