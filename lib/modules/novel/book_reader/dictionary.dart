// The lookup card's dictionary. An English word translated into Chinese
// comes from Youdao: Collins learner's senses (each a one-line English
// definition with its Chinese), the Chinese senses by part of speech, the
// word it is a form of and its UK pronunciation. When Youdao can't be
// reached, the offline dictionary (ECDICT, downloaded in Settings) answers;
// other languages and targets use Google. Pure Dart, so it runs in VM tests.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/modules/novel/book_reader/translations.dart';
import 'package:mangayomi/modules/novel/book_reader/wiktionary.dart';

/// One meaning of a word: [meaning] in the target language, [definition]
/// a one-line English definition (empty when the source has none).
typedef DictSense = ({
  String part,
  String meaning,
  String definition,
  String? example,
  String? exampleMeaning,
});

/// A word's entry. [base] is the word [word] is a form of, and [form] how,
/// in ECDICT's letters: s plural, p past, d past participle, i -ing form,
/// 3 third person, r comparative, t superlative (empty when unknown).
/// [english] holds English glosses when the senses have none.
typedef WordEntry = ({
  String word,
  String? base,
  String form,
  String? phonetic,
  List<DictSense> senses,
  List<String> english,
  String source,
});

DictSense _sense(
  String part,
  String meaning, {
  String definition = '',
  String? example,
  String? exampleMeaning,
}) => (
  part: part,
  meaning: meaning,
  definition: definition,
  example: example,
  exampleMeaning: exampleMeaning,
);

/// Collapses runs of spaces and trims.
String _squeeze(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

/// The part of speech as dictionaries abbreviate it.
String shortPart(String part) => switch (part.toLowerCase().trim()) {
  'noun' => 'n.',
  'verb' => 'v.',
  'adjective' => 'adj.',
  'adverb' => 'adv.',
  'preposition' => 'prep.',
  'conjunction' => 'conj.',
  'pronoun' => 'pron.',
  'determiner' => 'det.',
  'exclamation' || 'interjection' => 'int.',
  'phrasal verb' => 'phr. v.',
  'modal verb' => 'modal v.',
  'number' || 'numeral' => 'num.',
  'abbreviation' => 'abbr.',
  final other => other,
};

/// The family of a part of speech: `vt.` and `vi.` are verbs.
String _family(String part) => switch (part) {
  'vt.' || 'vi.' || 'phr. v.' || 'modal v.' || 'aux.' => 'v.',
  'a.' || 's.' => 'adj.',
  final p => p,
};

// ---------------------------------------------------------------------------
// Youdao
// ---------------------------------------------------------------------------

/// A Chinese note naming the base word: "（coach 的复数形式）".
final _formNote = RegExp(r"[（(]\s*([A-Za-z][A-Za-z '\-]*?)\s*的\s*([^）)]*)[）)]");

/// ECDICT's letters for what a Chinese form note says.
String _formLetters(String kind) {
  if (kind.contains('复数')) return 's';
  if (kind.contains('过去式和过去分词')) return 'pd';
  if (kind.contains('过去式')) return 'p';
  if (kind.contains('过去分词')) return 'd';
  if (kind.contains('现在分词')) return 'i';
  if (kind.contains('第三人称') || kind.contains('单三')) return '3';
  if (kind.contains('比较级')) return 'r';
  if (kind.contains('最高级')) return 't';
  return '';
}

/// A guess at how [word] relates to [base] when no note says.
String _guessForm(String word, String base) {
  final w = word.toLowerCase(), b = base.toLowerCase();
  if (w == '${b}s' || w == '${b}es' || w.endsWith('ies')) return 's';
  if (w.endsWith('ing')) return 'i';
  if (w.endsWith('ed')) return 'pd';
  return '';
}

Map<String, dynamic>? _map(Object? o) =>
    o is Map ? Map<String, dynamic>.from(o) : null;

List<Object?> _list(Object? o) => o is List ? o : const [];

/// The first string in Youdao's `l.i`, which is a string or a list.
String _text(Object? l) {
  final i = _map(l)?['i'];
  if (i is String) return i;
  return _list(i).whereType<String>().join();
}

/// Parses Youdao's `jsonapi` answer for [query]; null when it has no entry.
WordEntry? parseYoudao(String query, Map<String, dynamic> json) {
  final ecWords = _map(json['ec'])?['word'];
  final ec = ecWords is List ? _map(ecWords.firstOrNull) : _map(ecWords);
  final collins = _map(json['collins_primary']);
  final lines = [
    for (final t in _list(ec?['trs']))
      _squeeze(_text(_map(_list(_map(t)?['tr']).firstOrNull)?['l'])),
  ].where((l) => l.isNotEmpty).toList();

  String? base;
  final form = StringBuffer();
  for (final line in lines) {
    for (final m in _formNote.allMatches(line)) {
      base ??= m[1]!.trim();
      for (final letter in _formLetters(m[2]!).split('')) {
        if (!form.toString().contains(letter)) form.write(letter);
      }
    }
  }
  final lemma = _squeeze(
    '${_map(collins?['words'])?['word'] ?? _text(_map(ec?['return-phrase'])?['l'])}',
  );
  if (base == null &&
      lemma.isNotEmpty &&
      lemma.toLowerCase() != query.toLowerCase()) {
    base = lemma;
  }

  final senses = <DictSense>[];
  final covered = <String>{};
  for (final g in _list(collins?['gramcat']).map(_map).nonNulls) {
    final part = shortPart('${g['partofspeech'] ?? ''}');
    for (final s in _list(g['senses']).map(_map).nonNulls) {
      final meaning = _squeeze('${s['word'] ?? ''}');
      final definition = _squeeze('${s['definition'] ?? ''}');
      if (meaning.isEmpty && definition.isEmpty) continue;
      final example = _map(_list(s['examples']).firstOrNull);
      final sentence = _squeeze('${example?['example'] ?? ''}');
      senses.add(
        _sense(
          part,
          meaning,
          definition: definition,
          example: sentence.isEmpty ? null : sentence,
          exampleMeaning: _map(example?['sense'])?['word'] as String?,
        ),
      );
      covered.add(_family(part));
    }
  }
  // Youdao's own senses, for the parts of speech Collins leaves out.
  for (final line in lines) {
    final m = RegExp(r'^([a-z]+\.)\s*(.*)$').firstMatch(line);
    final part = m?[1] ?? '';
    if (covered.contains(_family(part))) continue;
    final rest = (m?[2] ?? line)
        .replaceAll(_formNote, '')
        .replaceAll('<英>', '〈英〉')
        .replaceAll('<美>', '〈美〉')
        .trim();
    // A line of set phrases ("perceived value 感知价值") is not a meaning.
    if (rest.isEmpty || RegExp('[A-Za-z]{3}').hasMatch(rest)) continue;
    for (final meaning in rest.split('；')) {
      final text = meaning.trim();
      if (text.isNotEmpty) senses.add(_sense(part, text));
    }
  }
  if (senses.isEmpty) return null;

  final english = <String>[];
  if (!senses.any((s) => s.definition.isNotEmpty)) {
    final parts = senses.map((s) => _family(s.part)).toSet();
    final ee = [
      for (final t in _list(
        _map(_map(json['ee'])?['word'])?['trs'],
      ).map(_map).nonNulls)
        for (final tr in _list(t['tr']).map(_map).nonNulls)
          if (_text(tr['l']) case final gloss when gloss.isNotEmpty)
            (part: '${t['pos'] ?? ''}', gloss: _squeeze(gloss)),
    ];
    // Glosses for the senses' parts of speech first.
    ee.sort(
      (a, b) =>
          (parts.contains(_family(a.part)) ? 0 : 1) -
          (parts.contains(_family(b.part)) ? 0 : 1),
    );
    for (final e in ee.take(3)) {
      // "Cycler may refer to :" is a disambiguation page, not a gloss.
      if (e.gloss.endsWith(':')) continue;
      english.add('${e.part} ${e.gloss}'.trim());
    }
  }

  final simple = _map(_list(_map(json['simple'])?['word']).firstOrNull);
  final phone = '${ec?['ukphone'] ?? simple?['ukphone'] ?? ''}'.trim();
  final formText = form.toString();
  return (
    word: query,
    base: base,
    form: base == null
        ? ''
        : formText.isEmpty
        ? _guessForm(query, base)
        : formText,
    phonetic: phone.isEmpty ? null : phone,
    senses: senses,
    english: english,
    source: 'youdao',
  );
}

/// The sections the card shows, so an answer is a few kilobytes.
const _youdaoSections =
    '{"count":99,"dicts":[["ec","collins_primary","ee","simple"]]}';

final _youdao = <String, Future<WordEntry?>>{};

/// [word]'s entry from Youdao, or null when it has none. Answers are
/// cached; failures are retried next time.
Future<WordEntry?> youdao(String word) {
  final key = word.trim();
  return _youdao[key] ??=
      () async {
        final body = await lookupGet(
          Uri.https('dict.youdao.com', '/jsonapi', {
            'q': key,
            'dicts': _youdaoSections,
          }),
        );
        if (body == null) return null;
        return parseYoudao(key, jsonDecode(body) as Map<String, dynamic>);
      }().whenComplete(() => trimCache(_youdao)).catchError((Object e) {
        _youdao.remove(key);
        throw e;
      });
}

/// Youdao's recording of [word]: British, or American with [us].
Uri pronunciation(String word, {bool us = false}) => Uri.https(
  'dict.youdao.com',
  '/dictvoice',
  {'audio': word, 'type': us ? '2' : '1'},
);

// ---------------------------------------------------------------------------
// The offline dictionary
// ---------------------------------------------------------------------------

/// ECDICT's English-Chinese dictionary as dev/ecdict.py packs it, read in
/// place with a binary search: a lookup reads a few hundred bytes.
class OfflineDictionary {
  OfflineDictionary._(this._file, this._offsets, this._data);

  final RandomAccessFile _file;
  final Uint32List _offsets;
  final int _data;

  /// Opens the dictionary at [path]; null when it is missing or not one.
  static OfflineDictionary? open(String path) {
    RandomAccessFile? file;
    try {
      file = File(path).openSync();
      final head = file.readSync(8);
      if (head.length < 8 || ascii.decode(head.sublist(0, 4)) != 'ECD1') {
        file.closeSync();
        return null;
      }
      final count = ByteData.sublistView(head).getUint32(4, Endian.little);
      final data = 8 + (count + 1) * 4;
      final raw = file.readSync((count + 1) * 4);
      if (raw.length < data - 8) throw const FormatException('short');
      final view = ByteData.sublistView(raw);
      final offsets = Uint32List(count + 1);
      for (var i = 0; i <= count; i++) {
        offsets[i] = view.getUint32(i * 4, Endian.little);
      }
      // A download cut short is not a dictionary.
      if (file.lengthSync() != data + offsets[count]) {
        throw const FormatException('length');
      }
      return OfflineDictionary._(file, offsets, data);
    } catch (_) {
      file?.closeSync();
      return null;
    }
  }

  int get length => _offsets.length - 1;

  List<int> _read(int i, [int? limit]) {
    final start = _offsets[i];
    final end = _offsets[i + 1];
    final n = limit == null || end - start < limit ? end - start : limit;
    _file.setPositionSync(_data + start);
    return _file.readSync(n);
  }

  /// The record for [key], the lowercase word.
  String? _record(String key) {
    final want = utf8.encode(key);
    var lo = 0, hi = length - 1;
    while (lo <= hi) {
      final mid = (lo + hi) >> 1;
      final head = _read(mid, want.length + 1);
      final c = _compare(head, want);
      if (c == 0) return utf8.decode(_read(mid));
      if (c < 0) {
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return null;
  }

  /// Compares a record's key (up to its tab) with [want].
  static int _compare(List<int> head, List<int> want) {
    for (var i = 0; i < want.length; i++) {
      if (i >= head.length || head[i] == 9) return -1;
      if (head[i] != want[i]) return head[i] - want[i];
    }
    return want.length < head.length && head[want.length] != 9 ? 1 : 0;
  }

  /// [word]'s entry, following a form to its base word once.
  WordEntry? lookup(String word) {
    final record = _record(word.trim().toLowerCase());
    if (record == null) return null;
    final f = record.split('\t');
    if (f.length < 7) return null;
    if (f[3].isEmpty && f[5].isNotEmpty) {
      final base = lookup(f[5]);
      if (base == null) return null;
      return (
        word: word,
        base: base.word,
        form: f[6],
        phonetic: base.phonetic,
        senses: base.senses,
        english: base.english,
        source: base.source,
      );
    }
    return parseOfflineRecord(word, f);
  }

  void close() => _file.closeSync();
}

/// The fields of an offline record ([f]: key, word, phonetic, translation,
/// definition, base, forms) as an entry for [word].
WordEntry parseOfflineRecord(String word, List<String> f) {
  final senses = <DictSense>[];
  for (final line in f[3].split(r'\n')) {
    final m = RegExp(r'^([a-z]+\.|\[[^\]]+\])\s*(.*)$').firstMatch(line.trim());
    final part = m?[1] ?? '';
    final rest = (m?[2] ?? line).trim();
    for (final meaning in rest.split(RegExp(r'\s*;\s*'))) {
      final text = meaning.replaceAll(RegExp(r'\s*,\s*'), '，').trim();
      if (text.isNotEmpty) senses.add(_sense(part, text));
    }
  }
  final english = [
    for (final line in f[4].split(r'\n'))
      if (line.trim().isNotEmpty && !line.startsWith('plural of')) line.trim(),
  ];
  return (
    word: f[1].isEmpty ? word : f[1],
    base: f[5].isEmpty ? null : f[5],
    form: f[6],
    phonetic: f[2].isEmpty ? null : f[2],
    senses: senses,
    english: english,
    source: 'offline',
  );
}

// ---------------------------------------------------------------------------
// Which sense a sentence uses
// ---------------------------------------------------------------------------

/// Characters too common in Chinese to say which sense is meant.
const _common = '的了是在和与地得着们一个这那之其也就都而及或被把';

/// The index of the sense whose Chinese the sentence's [translation]
/// shares most, or null when none stands out. A guess: the translation
/// often uses the sense's own words ("长途客车" for 长途大巴).
int? senseInContext(List<DictSense> senses, String translation) {
  if (translation.isEmpty || senses.length < 2) return null;
  final chars = translation.runes.toSet();
  int score(String meaning) {
    var best = 0;
    final terms = meaning
        .replaceAll(RegExp('[（(]'), '；')
        .replaceAll(RegExp('[）)…]'), '')
        .split(RegExp('[；;，,、/]'));
    for (final term in terms) {
      final t = term.trim();
      if (t.isEmpty) continue;
      // The longest stretch of the term the translation has, then the
      // term's other characters it has.
      var run = 0;
      for (var i = 0; i < t.length; i++) {
        for (var j = t.length; j > i + run; j--) {
          if (translation.contains(t.substring(i, j))) {
            run = j - i;
            break;
          }
        }
      }
      final shared = t.runes
          .where((r) => chars.contains(r) && !_common.runes.contains(r))
          .toSet()
          .length;
      final s = (run >= 2 ? 2 * run : 0) + shared;
      if (s > best) best = s;
    }
    return best;
  }

  var best = -1, top = 0, second = 0;
  for (final (i, s) in senses.indexed) {
    final v = score(s.meaning);
    if (v > top) {
      second = top;
      top = v;
      best = i;
    } else if (v > second) {
      second = v;
    }
  }
  return top >= 2 && top > second ? best : null;
}

// ---------------------------------------------------------------------------
// Where an entry comes from
// ---------------------------------------------------------------------------

/// Whether [lang] and [word] look English: the book says so, or it doesn't
/// say and the word is in Latin letters.
bool isEnglish(String lang, String word) => lang.isEmpty
    ? RegExp(r"^[A-Za-z][A-Za-z '\-]*$").hasMatch(word.trim())
    : baseLanguage(lang) == 'en';

/// Google's candidates as an entry: one sense per part of speech.
WordEntry? googleEntry(String word, MachineTranslation g) {
  final senses = [
    for (final p in g.parts)
      _sense(shortPart(p.part), p.terms.take(6).map((t) => t.term).join('；')),
  ];
  if (senses.isEmpty) return null;
  return (
    word: word,
    base: g.base == null || g.base == word ? null : g.base,
    form: '',
    phonetic: null,
    senses: senses,
    english: const [],
    source: 'google',
  );
}

/// [word]'s entry for a book in [lang] read in [target]. An English word
/// into Chinese asks Youdao, then [offline] when Youdao has no entry or
/// can't be reached; everything else asks Google, with Wiktionary's
/// English for a word in another language.
Future<WordEntry?> lookUpWord(
  String word,
  String lang,
  String target, {
  OfflineDictionary? offline,
}) async {
  if (isEnglish(lang, word) && baseLanguage(target) == 'zh') {
    // Deleted or replaced in Settings while Youdao was asked: no entry.
    WordEntry? local() {
      try {
        return offline?.lookup(word);
      } on FileSystemException {
        return null;
      }
    }

    try {
      final entry = await youdao(word).timeout(const Duration(seconds: 6));
      if (entry != null) return entry;
    } catch (_) {
      if (local() case final entry?) return entry;
      rethrow;
    }
    return local() ??
        googleEntry(
          word,
          await googleTranslate(word, target, dictionary: true),
        );
  }
  final g = await googleTranslate(word, target, dictionary: true);
  final entry = googleEntry(word, g);
  if (entry == null || isEnglish(lang, word)) return entry;
  final meanings = await define(word, lang).then(
    (d) => [
      for (final s in d.senses.take(3))
        '${shortPart(s.part)} ${s.meanings.first}'.trim(),
    ],
    onError: (Object _) => const <String>[],
  );
  return (
    word: entry.word,
    base: entry.base,
    form: entry.form,
    phonetic: entry.phonetic,
    senses: entry.senses,
    english: meanings,
    source: entry.source,
  );
}

/// Where [word] is in [sentence]: as a whole word in any case, or else
/// anywhere, which Chinese and Japanese need; null when it isn't there.
(int, int)? findWord(String sentence, String word) {
  if (word.isEmpty) return null;
  final escaped = RegExp.escape(word);
  final m =
      RegExp(
        '(?<![\\p{L}\\p{N}])$escaped(?![\\p{L}\\p{N}])',
        caseSensitive: false,
        unicode: true,
      ).firstMatch(sentence) ??
      RegExp(escaped, caseSensitive: false).firstMatch(sentence);
  return m == null ? null : (m.start, m.end);
}
