/// Words a minute, and characters a minute for Chinese, Japanese and Korean:
/// adult silent-reading rates.
const _wordsPerMinute = 230;
const _charsPerMinute = 500;

final _tags = RegExp(r'<[^>]*>');
final _entities = RegExp(r'&[a-zA-Z#0-9]+;');
final _cjk = RegExp(r'[぀-ヿ㐀-䶿一-鿿가-힯]');
final _words = RegExp(r'\S+');

/// Minutes it takes to read a chapter whose text is [html]. Worth working
/// out once per chapter: it walks the whole text.
double readingMinutes(String html) {
  final text = html.replaceAll(_tags, ' ').replaceAll(_entities, ' ');
  final cjk = _cjk.allMatches(text).length;
  return cjk > text.length / 4
      ? cjk / _charsPerMinute
      : _words.allMatches(text).length / _wordsPerMinute;
}

/// The chapter's length as the statistics count it: characters of Chinese,
/// Japanese and Korean, else words.
({int characters, int words}) textAmount(String html) {
  final text = html.replaceAll(_tags, ' ').replaceAll(_entities, ' ');
  final cjk = _cjk.allMatches(text).length;
  return cjk > text.length / 4
      ? (characters: cjk, words: 0)
      : (characters: 0, words: _words.allMatches(text).length);
}

/// Whether [pace], in characters a minute, is one of reading: a page skimmed
/// is faster and a book left open slower.
bool isReadingPace(double pace) => pace >= 300 && pace <= 6000;

/// The reading pace after [characters] took [seconds]: a tenth of the way from
/// the [pace] so far to theirs, or theirs when there is none yet.
double learnPace(double pace, double characters, double seconds) {
  final read = seconds > 0 ? characters / seconds * 60 : 0.0;
  if (!isReadingPace(read)) return pace;
  return isReadingPace(pace) ? pace * 0.9 + read * 0.1 : read;
}

/// Minutes left of [total] with [progress] (0 to 1) read. Rounded up, so
/// the last stretch says "1 min" rather than "0".
int minutesLeft(double total, double progress) {
  final left = total * (1 - progress.clamp(0.0, 1.0));
  return left <= 0 ? 0 : left.ceil();
}
