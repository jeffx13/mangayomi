/// The language a passage is written in, as a base code; null where that can't
/// be told. By the script, and between Latin ones by their commonest words.
String? languageOfText(String text) {
  final sample = text.length > 2000 ? text.substring(0, 2000) : text;
  int count(String pattern) =>
      RegExp(pattern, unicode: true).allMatches(sample).length;
  final letters = count(r'\p{L}');
  if (letters < 4) return null;
  bool mostly(int found) => found * 2 > letters;
  final kana = count(r'[\p{Script=Hiragana}\p{Script=Katakana}]');
  final han = count(r'\p{Script=Han}');
  if (kana > 0 && mostly(kana + han) && kana * 10 > letters) return 'ja';
  if (mostly(han)) return 'zh';
  if (mostly(count(r'\p{Script=Hangul}'))) return 'ko';
  if (mostly(count(r'\p{Script=Thai}'))) return 'th';
  if (mostly(count(r'\p{Script=Cyrillic}'))) return 'ru';
  if (mostly(count(r'\p{Script=Arabic}'))) {
    return count('[پچژگ]') > 0 ? 'fa' : 'ar';
  }
  if (mostly(count(r'\p{Script=Devanagari}'))) return 'hi';
  if (mostly(count(r'\p{Script=Bengali}'))) return 'as';
  if (!mostly(count(r'\p{Script=Latin}'))) return null;
  final words = sample.toLowerCase().split(
    RegExp(r"[^\p{L}']+", unicode: true),
  );
  var (best, hits, second) = ('', 0, 0);
  for (final MapEntry(key: language, value: common) in _common.entries) {
    final found = words.where(common.contains).length;
    if (found > hits) {
      (best, hits, second) = (language, found, hits);
    } else if (found > second) {
      second = found;
    }
  }
  return hits >= 2 && hits > second ? best : null;
}

const _common = {
  'en': {'the', 'and', 'of', 'to', 'is', 'his', 'with', 'her', 'that', 'was'},
  'es': {'el', 'los', 'las', 'una', 'por', 'con', 'su', 'del', 'pero', 'como'},
  'fr': {'le', 'les', 'des', 'est', 'une', 'dans', 'qui', 'pour', 'avec', 'du'},
  'de': {
    'der',
    'die',
    'und',
    'das',
    'ist',
    'ein',
    'eine',
    'mit',
    'nicht',
    'den',
  },
  'it': {'il', 'gli', 'che', 'della', 'un', 'una', 'per', 'sono', 'nel', 'di'},
  'pt': {'o', 'os', 'que', 'uma', 'não', 'com', 'para', 'seu', 'sua', 'em'},
  'id': {'yang', 'dan', 'dengan', 'untuk', 'dari', 'ini', 'itu', 'dia', 'di'},
  'tr': {'bir', 've', 'bu', 'için', 'ile', 'ama', 'olan', 'daha', 'onun'},
};
