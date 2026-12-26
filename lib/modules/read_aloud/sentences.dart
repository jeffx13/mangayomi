/// Sentences end at 。！？ anywhere, and at a Latin end mark only before a space
/// and a word that can start one; closing quotes go along.
List<int> sentenceStarts(String text) {
  final starts = [0];
  var i = 0;
  while (i < text.length) {
    final c = text[i];
    if (!_marks.contains(c) && !_wideMarks.contains(c)) {
      i++;
      continue;
    }
    var end = i + 1;
    var wide = _wideMarks.contains(c);
    while (end < text.length &&
        (_marks.contains(text[end]) || _wideMarks.contains(text[end]))) {
      wide |= _wideMarks.contains(text[end]);
      end++;
    }
    var after = end;
    while (after < text.length && _closers.contains(text[after])) {
      after++;
    }
    var next = after;
    while (next < text.length && isSpeechSpace(text.codeUnitAt(next))) {
      next++;
    }
    if (next >= text.length) break;
    if (wide || (next > after && _endsHere(text, i, end, next))) {
      starts.add(next);
    }
    i = after;
  }
  return starts;
}

/// How long [text] takes to say between [from] and [to], in Latin letters that
/// take as long: a Chinese, Japanese or Korean character counts as three.
int speechLength(String text, [int from = 0, int? to]) {
  var length = 0;
  for (var i = from; i < (to ?? text.length); i++) {
    length += _lengthOf(text.codeUnitAt(i));
  }
  return length;
}

int _lengthOf(int c) =>
    c >= 0x3040 && c <= 0x9fff || c >= 0xac00 && c <= 0xd7af ? 3 : 1;

/// Lands on a sentence near there, else a word, never where it set out; null
/// past the end, and the start when back beyond it.
(int, int)? speechJump(List<String> paragraphs, int index, int offset, int by) {
  var at = index;
  var into = speechLength(paragraphs[at], 0, offset) + by;
  while (into < 0) {
    if (at == 0) return (0, 0);
    into += speechLength(paragraphs[--at]);
  }
  var length = speechLength(paragraphs[at]);
  while (into >= length) {
    into -= length;
    if (++at == paragraphs.length) return null;
    length = speechLength(paragraphs[at]);
  }
  final text = paragraphs[at];
  var target = 0;
  for (var said = 0; said < into; target++) {
    said += _lengthOf(text.codeUnitAt(target));
  }
  if (target == text.length) target--;

  bool moves(int i, int o) => by > 0
      ? i > index || i == index && o > offset
      : i < index || i == index && o < offset;
  // How far from the place asked for a sentence may start and still win.
  var near = by.abs() * 2 ~/ 5;
  (int, int)? sentence;
  for (final start in sentenceStarts(text)) {
    final away = (speechLength(text, 0, start) - into).abs();
    if (away <= near && moves(at, start)) {
      sentence = (at, start);
      near = away;
    }
  }
  if (at + 1 < paragraphs.length && length - into <= near && moves(at + 1, 0)) {
    sentence = (at + 1, 0);
  }
  if (sentence != null) return sentence;
  final word = _startOfWord(text, target);
  return (at, moves(at, word) ? word : target);
}

/// Where the word at [i] starts, or after the space there; a character of an
/// unspaced script is one.
int _startOfWord(String text, int i) {
  bool letter(int c) => c < 0x2e80 && !isSpeechSpace(c);
  while (i > 0 &&
      letter(text.codeUnitAt(i)) &&
      letter(text.codeUnitAt(i - 1))) {
    i--;
  }
  while (i < text.length - 1 && isSpeechSpace(text.codeUnitAt(i))) {
    i++;
  }
  // Half of a surrogate pair is no place to start.
  return i > 0 && text.codeUnitAt(i) & 0xfc00 == 0xdc00 ? i - 1 : i;
}

/// The sentence of [starts] that holds [offset].
int sentenceAt(List<int> starts, int offset) {
  var at = 0;
  while (at + 1 < starts.length && starts[at + 1] <= offset) {
    at++;
  }
  return at;
}

/// The start of the word that [offset] is inside of, or [offset]: a page can
/// begin in the middle of a word hyphenated across two.
int wordStartAt(String text, int offset) {
  var start = offset;
  while (start > 0 &&
      start < text.length &&
      _hyphenated.hasMatch(text[start]) &&
      _hyphenated.hasMatch(text[start - 1])) {
    start--;
  }
  return start;
}

/// White space as JavaScript's \s has it, which the reader page collapses.
bool isSpeechSpace(int c) =>
    c == 0x20 ||
    (c >= 0x09 && c <= 0x0d) ||
    c == 0xa0 ||
    c == 0x1680 ||
    (c >= 0x2000 && c <= 0x200a) ||
    c == 0x2028 ||
    c == 0x2029 ||
    c == 0x202f ||
    c == 0x205f ||
    c == 0x3000 ||
    c == 0xfeff;

const _marks = {'.', '!', '?', '…', '؟', '۔', '।'};
const _wideMarks = {'。', '！', '？', '｡'};
const _closers = {
  '"', "'", '”', '’', '»', '›', ')', ']', '）', '」', '』', '】', '》', '〉', //
};
const _openers = {
  '"', "'", '“', '‘', '«', '‹', '(', '[', '（', '「', '『', '【', '《', '¿', '¡', //
};
const _abbreviations = {
  'mr', 'mrs', 'ms', 'dr', 'prof', 'st', 'jr', 'sr', 'vs', 'mt', 'capt', //
  'col', 'gen', 'lt', 'sgt', 'rev', 'hon', 'fig', 'vol', 'no', 'pp', 'cf',
};
final _letters = RegExp(r'\p{L}+$', unicode: true);

/// The letters of the scripts a browser hyphenates.
final _hyphenated = RegExp(
  r"[\p{Script=Latin}\p{Script=Greek}\p{Script=Cyrillic}\p{M}'’]",
  unicode: true,
);

/// Whether the end marks at [mark, end) close a sentence, with the next word
/// at [next].
bool _endsHere(String text, int mark, int end, int next) {
  while (next < text.length && _openers.contains(text[next])) {
    next++;
  }
  if (next >= text.length) return true;
  final first = text[next];
  // “Really?” he said.
  if (first != first.toUpperCase()) return false;
  if (end - mark > 1 || text[mark] != '.') return true;
  final from = mark - 12 < 0 ? 0 : mark - 12;
  final word = _letters.firstMatch(text.substring(from, mark))?[0] ?? '';
  final lower = word.toLowerCase();
  // No. 5, but “No. I won't.”
  if (lower == 'no') return !RegExp(r'\d').hasMatch(first);
  // An initial: J. R. R. Tolkien.
  return !_abbreviations.contains(lower) &&
      !(word.length == 1 && word != lower);
}
