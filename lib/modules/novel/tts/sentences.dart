/// Where each sentence of [text] starts, the first at 0: what ⏮ and ⏭ step
/// through. A sentence ends at a full-width 。！？ wherever it is, at a Latin
/// end mark only before a space and a word that can start a sentence, and
/// takes its closing quotes along.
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
