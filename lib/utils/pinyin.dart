import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/pinyin_table.dart';

final _syllables = pinyinSyllables.split(' ');
final _else = {
  for (final entry in pinyinElse.split('|'))
    entry.codeUnitAt(0): entry.substring(1).split(','),
};

/// The usual syllable of the character [unit]; null for one that is no Han.
String? _said(int unit) {
  final at = unit - 0x4e00;
  if (at < 0 || at >= pinyinOfHan.length) return null;
  final syllable = pinyinOfHan.codeUnitAt(at) - 0x100;
  return syllable == 0 ? null : _syllables[syllable - 1];
}

final _han = RegExp('[\u4e00-\u9fff]');
final _kana = RegExp('[\u3040-\u30ff]');
final _place = RegExp('第([〇零一二三四五六七八九十百千两兩]+)(?=[季部卷期篇章册冊集回])');

/// What [name] stands under in a list from A to Z: 凡人修仙传 under "fan ren
/// xiu xian chuan", its 第二季 before its 第十季.
String nameToSortBy(String name) {
  final lower = name.toLowerCase();
  if (!_han.hasMatch(lower) || _kana.hasMatch(lower)) return lower;
  final counted = lower.replaceAllMapped(
    _place,
    (m) => '第${ChapterRecognition.chineseNumber(m[1]!)}',
  );
  return [
    for (final unit in counted.codeUnits)
      switch (_said(unit)) {
        final syllable? => '$syllable ',
        null => String.fromCharCode(unit),
      },
  ].join();
}

final _letters = RegExp(r'^[a-z][a-z0-9 ]*$');

/// Whether [typed] spells [name], or a part of it, in pinyin: "fanren", "frxx"
/// and "fan ren xiu" all find 凡人修仙传.
bool isSpelledLike(String name, String typed) {
  final wanted = typed.toLowerCase().trim();
  if (!_letters.hasMatch(wanted) || !_han.hasMatch(name)) return false;
  final letters = wanted.replaceAll(' ', '');
  final units = name.toLowerCase().codeUnits;

  bool goesOn(int at, int from) {
    if (from == letters.length) return true;
    if (at == units.length) return false;
    final unit = units[at];
    final usual = _said(unit);
    if (usual == null) {
      final isWord =
          unit >= 0x30 && unit <= 0x39 || unit >= 0x61 && unit <= 0x7a;
      return isWord
          ? letters.codeUnitAt(from) == unit && goesOn(at + 1, from + 1)
          : goesOn(at + 1, from);
    }
    for (final syllable in [usual, ...?_else[unit]]) {
      var length = 0;
      while (length < syllable.length &&
          from + length < letters.length &&
          _same(syllable[length], letters[from + length])) {
        length++;
      }
      for (; length > 0; length--) {
        if (goesOn(at + 1, from + length)) return true;
      }
    }
    return false;
  }

  // One letter would be in nearly every name.
  final starts = letters.length == 1 ? 1 : units.length;
  for (var at = 0; at < starts; at++) {
    if (_said(units[at]) != null && goesOn(at, 0)) return true;
  }
  return false;
}

/// ü is typed as v, or as u.
bool _same(String said, String typed) =>
    said == typed || said == 'v' && typed == 'u';
