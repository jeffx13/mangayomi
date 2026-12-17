// The lookup card's entries: the model every dictionary fills, Youdao, the
// offline dictionary (ECDICT), which sense a sentence uses, phrasal verbs
// and the fallback when a dictionary can't be reached. The web pages are
// read in web_dictionaries.dart. Pure Dart, so it runs in VM tests.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';

/// One meaning of a word: [meaning] in the reader's language (empty in an
/// English dictionary), [definition] in English (empty when the source has
/// none), [guide] the word that tells meanings apart and [level] its CEFR
/// level.
class DictSense {
  const DictSense(
    this.part,
    this.meaning, {
    this.definition = '',
    this.example,
    this.exampleMeaning,
    this.guide = '',
    this.level = '',
  });

  final String part;
  final String meaning;
  final String definition;
  final String? example;
  final String? exampleMeaning;
  final String guide;
  final String level;
}

/// A stretch of an iOS dictionary's text in one style; [scale] is its size
/// against the body text's.
typedef StyledRun = ({String text, bool bold, bool italic, double scale});

/// One iOS dictionary's entry: the dictionary's name and its text.
typedef AppleSection = ({String name, List<StyledRun> runs});

/// A word's entry. [base] is the word [word] is a form of, and [form] how,
/// in ECDICT's letters: s plural, p past, d past participle, i -ing form,
/// 3 third person, r comparative, t superlative (empty when unknown).
/// [english] holds English glosses when the senses have none; [instead]
/// names the dictionary that couldn't be reached when another answered.
class WordEntry {
  const WordEntry({
    required this.word,
    required this.source,
    this.base,
    this.form = '',
    this.uk,
    this.us,
    this.reading = '',
    this.senses = const [],
    this.english = const [],
    this.audioUk,
    this.audioUs,
    this.blurb,
    this.synonyms = const [],
    this.sections = const [],
    this.instead,
  });

  final String word;
  final String? base;
  final String form;

  /// The British and American IPA, without slashes.
  final String? uk, us;

  /// A Chinese word's pinyin.
  final String reading;
  final List<DictSense> senses;
  final List<String> english;

  /// The dictionary's id (lookup_sources.dart).
  final String source;

  /// Recordings of the word.
  final String? audioUk, audioUs;

  /// A paragraph about the word (Vocabulary.com's).
  final String? blurb;
  final List<String> synonyms;

  /// The iOS dictionaries' entries.
  final List<AppleSection> sections;
  final String? instead;

  /// The IPA in the accent asked for, or else the other.
  String? phonetic({bool us = false}) => us ? this.us ?? uk : uk ?? this.us;

  /// The recording in the accent asked for, or else the other.
  String? audio({bool us = false}) =>
      us ? audioUs ?? audioUk : audioUk ?? audioUs;

  /// Whether the senses are in the reader's language too.
  bool get bilingual => senses.any((s) => s.meaning.isNotEmpty);

  bool get isEmpty => senses.isEmpty && sections.isEmpty && blurb == null;

  WordEntry copyWith({
    String? word,
    String? base,
    String? form,
    String? instead,
  }) => WordEntry(
    word: word ?? this.word,
    source: source,
    base: base ?? this.base,
    form: form ?? this.form,
    uk: uk,
    us: us,
    reading: reading,
    senses: senses,
    english: english,
    audioUk: audioUk,
    audioUs: audioUs,
    blurb: blurb,
    synonyms: synonyms,
    sections: sections,
    instead: instead ?? this.instead,
  );
}

/// Collapses runs of spaces and trims.
String squeeze(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();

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
  'auxiliary verb' => 'aux.',
  'number' || 'numeral' => 'num.',
  'abbreviation' => 'abbr.',
  'idiom' => 'idiom',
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

final _han = RegExp(r'\p{Script=Han}', unicode: true);

/// Chinese as the learner's Collins writes it: full-width brackets and
/// semicolons.
String _chinese(String s) =>
    squeeze(s)
        .replaceAll(RegExp(r'\s*\(\s*'), '（')
        .replaceAll(RegExp(r'\s*\)\s*'), '）')
        .replaceAll(RegExp(r'\s*;\s*'), '；');

/// A COBUILD definition split into its English and the Chinese after it:
/// "A coach is someone who trains... (体育) 教练".
(String, String) splitCobuild(String tran) {
  final text = squeeze(tran.replaceAll(RegExp('<[^>]+>'), ''));
  final han = _han.firstMatch(text);
  if (han == null) return (text, '');
  var at = han.start;
  final open = text.lastIndexOf(RegExp('[(（]'), at);
  if (open >= 0 && !RegExp('[A-Za-z]').hasMatch(text.substring(open, at))) {
    at = open;
  }
  return (text.substring(0, at).trim(), _chinese(text.substring(at)));
}

/// COBUILD's grammar codes as parts of speech.
String _cobuildPart(String code) {
  final c = code.toUpperCase();
  if (c.contains('PHRASAL')) return 'phr. v.';
  if (c == 'PHRASE') return 'phr.';
  for (final (prefix, part) in const [
    ('NUM', 'num.'),
    ('N', 'n.'),
    ('V', 'v.'),
    ('ADJ', 'adj.'),
    ('ADV', 'adv.'),
    ('PREP', 'prep.'),
    ('CONJ', 'conj.'),
    ('PRON', 'pron.'),
    ('DET', 'det.'),
    ('EXCLAM', 'int.'),
  ]) {
    if (c.startsWith(prefix)) return part;
  }
  return code.toLowerCase();
}

/// The senses of Youdao's COBUILD section, each a sentence that defines
/// the word with its Chinese.
List<DictSense> _cobuild(Map<String, dynamic>? collins) {
  final entry = _map(_list(collins?['collins_entries']).firstOrNull);
  final senses = <DictSense>[];
  for (final e in _list(_map(entry?['entries'])?['entry']).map(_map).nonNulls) {
    for (final t in _list(e['tran_entry']).map(_map).nonNulls) {
      final (en, zh) = splitCobuild('${t['tran'] ?? ''}');
      if (en.isEmpty && zh.isEmpty) continue;
      final sent = _map(_list(_map(t['exam_sents'])?['sent']).firstOrNull);
      final example = squeeze('${sent?['eng_sent'] ?? ''}');
      final meaning = squeeze('${sent?['chn_sent'] ?? ''}');
      senses.add(
        DictSense(
          _cobuildPart('${_map(t['pos_entry'])?['pos'] ?? ''}'),
          zh,
          definition: en,
          example: example.isEmpty ? null : example,
          exampleMeaning: meaning.isEmpty ? null : meaning,
        ),
      );
    }
  }
  return senses;
}

/// Parses Youdao's `jsonapi` answer for [query]; null when it has no entry.
WordEntry? parseYoudao(String query, Map<String, dynamic> json) {
  final ecWords = _map(json['ec'])?['word'];
  final ec = ecWords is List ? _map(ecWords.firstOrNull) : _map(ecWords);
  final collins = _map(json['collins_primary']);
  final cobuild = _map(json['collins']);
  final lines = [
    for (final t in _list(ec?['trs']))
      squeeze(_text(_map(_list(_map(t)?['tr']).firstOrNull)?['l'])),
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
  final lemma = squeeze(
    '${_map(collins?['words'])?['word'] ?? _map(_list(cobuild?['collins_entries']).firstOrNull)?['headword'] ?? _text(_map(ec?['return-phrase'])?['l'])}',
  );
  if (base == null &&
      lemma.isNotEmpty &&
      lemma.toLowerCase() != query.toLowerCase()) {
    base = lemma;
  }

  final senses = <DictSense>[];
  for (final g in _list(collins?['gramcat']).map(_map).nonNulls) {
    final part = shortPart('${g['partofspeech'] ?? ''}');
    for (final s in _list(g['senses']).map(_map).nonNulls) {
      final meaning = squeeze('${s['word'] ?? ''}');
      final definition = squeeze('${s['definition'] ?? ''}');
      if (meaning.isEmpty && definition.isEmpty) continue;
      final example = _map(_list(s['examples']).firstOrNull);
      final sentence = squeeze('${example?['example'] ?? ''}');
      senses.add(
        DictSense(
          part,
          meaning,
          definition: definition,
          example: sentence.isEmpty ? null : sentence,
          exampleMeaning: _map(example?['sense'])?['word'] as String?,
        ),
      );
    }
  }
  // The full COBUILD when the learner's Collins hasn't the word.
  if (senses.isEmpty) senses.addAll(_cobuild(cobuild));
  final covered = {for (final s in senses) _family(s.part)};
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
      if (text.isNotEmpty) senses.add(DictSense(part, text));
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
            (part: '${t['pos'] ?? ''}', gloss: squeeze(gloss)),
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
  String? phone(String key) {
    final p = '${ec?[key] ?? simple?[key] ?? ''}'.trim();
    return p.isEmpty ? null : p;
  }

  final formText = form.toString();
  return WordEntry(
    word: query,
    source: 'youdao',
    base: base,
    form: base == null
        ? ''
        : formText.isEmpty
        ? _guessForm(query, base)
        : formText,
    uk: phone('ukphone'),
    us: phone('usphone'),
    senses: senses,
    english: english,
    audioUk: pronunciation(query).toString(),
    audioUs: pronunciation(query, us: true).toString(),
  );
}

/// The sections the card shows, so an answer is a few kilobytes.
const _youdaoSections =
    '{"count":99,"dicts":[["ec","collins_primary","collins","ee","simple"]]}';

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

/// ECDICT's English-Chinese dictionary as tool/ecdict.py packs it, read in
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
    final record = _record(word.trim().toLowerCase().replaceAll('’', "'"));
    if (record == null) return null;
    final f = record.split('\t');
    if (f.length < 7) return null;
    if (f[3].isEmpty && f[5].isNotEmpty) {
      final base = lookup(f[5]);
      if (base == null) return null;
      return base.copyWith(word: word, base: base.word, form: f[6]);
    }
    return parseOfflineRecord(word, f);
  }

  /// A Chinese [word]'s entry in a file of tool/cedict.py's, where a word in
  /// traditional characters may only name its simplified one.
  WordEntry? lookupChinese(String word) {
    var f = _record(word.trim().toLowerCase())?.split('\t');
    if (f != null && f.length == 2) f = _record(f[1])?.split('\t');
    if (f == null || f.length < 3) return null;
    final sounds = [for (var i = 1; i < f.length; i += 2) f[i]];
    return WordEntry(
      word: word,
      source: 'cedict',
      reading: sounds.join(', '),
      senses: [
        for (final (i, sound) in sounds.indexed)
          for (final meaning in f[i * 2 + 2].split('/'))
            DictSense(sounds.length > 1 ? sound : '', '', definition: meaning),
      ],
    );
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
      if (text.isNotEmpty) senses.add(DictSense(part, text));
    }
  }
  final english = [
    for (final line in f[4].split(r'\n'))
      if (line.trim().isNotEmpty && !line.startsWith('plural of')) line.trim(),
  ];
  return WordEntry(
    word: f[1].isEmpty ? word : f[1],
    source: 'offline',
    base: f[5].isEmpty ? null : f[5],
    form: f[6],
    uk: f[2].isEmpty ? null : f[2],
    senses: senses,
    english: english,
  );
}

// ---------------------------------------------------------------------------
// Which sense a sentence uses
// ---------------------------------------------------------------------------

/// Characters too common in Chinese to say which sense is meant.
const _common = '的了是在和与地得着们一个这那之其也就都而及或被把';

/// The index of the sense whose Chinese the sentence's [translation]
/// shares most, or null when none stands out. A guess: the translation
/// often uses the sense's own words ("长途客车" for 长途大巴). Only
/// characters near each other count, so a long sentence that happens to
/// hold a sense's characters here and there doesn't pick it.
int? senseInContext(List<DictSense> senses, String translation) {
  if (translation.isEmpty || senses.length < 2) return null;
  final text = translation.runes.toList();
  int score(String meaning) {
    var best = 0;
    final terms = meaning
        .replaceAll(RegExp('[（(]'), '；')
        .replaceAll(RegExp('[）)…]'), '')
        .split(RegExp('[；;，,、/]'));
    for (final term in terms) {
      final t = term.trim();
      if (t.isEmpty) continue;
      // The longest stretch of the term the translation has.
      var run = 0;
      for (var i = 0; i < t.length; i++) {
        for (var j = t.length; j > i + run; j--) {
          if (translation.contains(t.substring(i, j))) {
            run = j - i;
            break;
          }
        }
      }
      // The most of the term's characters in one stretch of the
      // translation not much longer than the term.
      final want = t.runes.where((r) => !_common.runes.contains(r)).toSet();
      final span = t.runes.length + 2;
      var near = 0;
      for (var i = 0; i < text.length; i++) {
        if (!want.contains(text[i])) continue;
        final seen = <int>{};
        for (var j = i; j < text.length && j < i + span; j++) {
          if (want.contains(text[j])) seen.add(text[j]);
        }
        if (seen.length > near) near = seen.length;
      }
      final s = (run >= 2 ? 2 * run : 0) + near;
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
// Words, phrases and where an entry comes from
// ---------------------------------------------------------------------------

/// Whether [lang] and [word] look English. Books often mislabel, so a CJK
/// word is never English and a Latin word in a CJK book is; an untagged
/// book is English when the word is in Latin letters.
bool isEnglish(String lang, String word) {
  final base = bookLanguage(lang);
  final latin = RegExp(r"^[A-Za-zÀ-ɏ][A-Za-zÀ-ɏ '’\-]*$").hasMatch(word.trim());
  if (base.isEmpty || const {'zh', 'ja', 'ko'}.contains(base)) return latin;
  return base == 'en' && !hasCjk(word);
}

final _kana = RegExp(
  r'[\p{Script=Hiragana}\p{Script=Katakana}]',
  unicode: true,
);
final _hangul = RegExp(r'\p{Script=Hangul}', unicode: true);

/// Whether [word] in a book in [lang] is Chinese: it has Chinese characters
/// and the book isn't Japanese or Korean. Books often mislabel, so any other
/// label is taken for a wrong one.
bool isChinese(String lang, String word) =>
    !const {'ja', 'ko'}.contains(bookLanguage(lang)) &&
    _han.hasMatch(word) &&
    !_kana.hasMatch(word) &&
    !_hangul.hasMatch(word);

/// [entry] without the iOS dictionaries written in Japanese, Korean or
/// Chinese, unless that is among [languages]: iOS asks every dictionary turned
/// on in its Settings, so a Japanese one answers for Chinese characters too.
/// Null when none is left.
WordEntry? appleEntryIn(WordEntry? entry, Set<String> languages) {
  if (entry == null) return null;
  final sections = entry.sections.where((s) {
    final text = s.runs.map((r) => r.text).join();
    final written = _kana.hasMatch(text)
        ? 'ja'
        : _hangul.hasMatch(text)
        ? 'ko'
        : _han.hasMatch(text)
        ? 'zh'
        : null;
    return written == null || languages.contains(written);
  }).toList();
  return sections.isEmpty
      ? null
      : WordEntry(word: entry.word, source: entry.source, sections: sections);
}

/// The iOS dictionaries' entries for [word] as AppDelegate.swift sends
/// them: per dictionary its name and its text in styled runs (t text, b
/// bold, i italic, s size against the body's); null when none has it.
WordEntry? appleEntryOf(String word, List<Object?> payload) {
  final sections = <AppleSection>[
    for (final m in payload.whereType<Map>())
      (
        name: '${m['name'] ?? ''}',
        runs: [
          for (final r in (m['runs'] as List? ?? const []).whereType<Map>())
            (
              text: '${r['t'] ?? ''}',
              bold: r['b'] == true,
              italic: r['i'] == true,
              scale: (r['s'] as num?)?.toDouble() ?? 1,
            ),
        ],
      ),
  ].where((s) => s.runs.any((r) => r.text.trim().isNotEmpty)).toList();
  return sections.isEmpty
      ? null
      : WordEntry(word: word, source: 'apple', sections: sections);
}

/// [word]'s entry from the chosen dictionary [fetch]; when that can't be
/// reached, from each of [fallbacks] in turn, marked with [chosen]. A
/// dictionary with no entry is an answer: only errors fall back. Throws the
/// chosen dictionary's error when none of the others answers.
Future<WordEntry?> withFallbacks(
  String chosen,
  Future<WordEntry?> Function() fetch,
  List<FutureOr<WordEntry?> Function()> fallbacks,
) async {
  try {
    return await fetch();
  } catch (e, st) {
    for (final other in fallbacks) {
      try {
        final entry = await other();
        if (entry != null && !entry.isEmpty) {
          return entry.copyWith(instead: chosen);
        }
      } catch (_) {
        // The next one.
      }
    }
    Error.throwWithStackTrace(e, st);
  }
}

/// Guesses at the word an inflected English [word] comes from, likeliest
/// first: coach for "coaches", perceive for "perceived", stop for
/// "stopped". Irregular forms ("took") need a dictionary.
List<String> baseGuesses(String word) {
  final w = word.trim().toLowerCase();
  final out = <String>[];
  void add(String s) {
    if (s.length > 1 && s != w && !s.endsWith("'") && !out.contains(s)) {
      out.add(s);
    }
  }

  String cut(int n) => w.substring(0, w.length - n);
  bool doubled(int n) {
    final stem = cut(n);
    return stem.length > 2 &&
        stem[stem.length - 1] == stem[stem.length - 2] &&
        !'aeiouls'.contains(stem[stem.length - 1]);
  }

  if (w.endsWith('ies') || w.endsWith('ied')) add('${cut(3)}y');
  if (w.endsWith('ing')) {
    if (doubled(3)) add(cut(4));
    add('${cut(3)}e');
    add(cut(3));
  } else if (w.endsWith('ed')) {
    if (doubled(2)) add(cut(3));
    add(cut(1));
    add(cut(2));
  } else if (RegExp(r'(ch|sh|ss|x|z|o)es$').hasMatch(w)) {
    add(cut(2));
  } else if (w.endsWith('s') && !w.endsWith('ss')) {
    add(cut(1));
  }
  return out;
}

/// The words an inflected [word] or phrase may come from, likeliest first:
/// what [known] (a dictionary's base for a word) says of it and of its first
/// word ("took off" for took), then guesses for its first word and for the
/// whole ("ice creams").
List<String> baseCandidates(String word, String? Function(String) known) {
  final w = word.trim();
  final words = w.split(RegExp(r'\s+'));
  final rest = words.skip(1).map((x) => ' $x').join();
  return {
    ?known(w),
    for (final b in [?known(words.first), ...baseGuesses(words.first).take(2)])
      '$b$rest',
    ...baseGuesses(w).take(2),
  }.where((b) => b != w).toList();
}

/// Where [word] is in [sentence]: as a whole word in any case, or else
/// anywhere, which Chinese and Japanese need; null when it isn't there. The
/// curly apostrophe counts as the straight one. With several matches, the
/// one starting at [place] wins, else the first.
(int, int)? findWord(String sentence, String word, {int? place}) {
  if (word.isEmpty) return null;
  final escaped = RegExp.escape(straightApostrophe(word));
  final text = straightApostrophe(sentence);
  final found = [
    ...RegExp(
      '(?<![\\p{L}\\p{N}])$escaped(?![\\p{L}\\p{N}])',
      caseSensitive: false,
      unicode: true,
    ).allMatches(text),
    ...RegExp(escaped, caseSensitive: false).allMatches(text),
  ];
  final m =
      found.where((m) => m.start == place).firstOrNull ?? found.firstOrNull;
  return m == null ? null : (m.start, m.end);
}

/// [text] with the curly apostrophe made straight, as long as it was.
String straightApostrophe(String text) => text.replaceAll('’', "'");

/// The word before the ending of a possessive ("king" for "king's"), or null
/// when [word] is not one. Contractions of is and us are not possessives.
String? possessiveStem(String word) {
  final m = RegExp(
    r"^(\S+)'s$",
    caseSensitive: false,
  ).firstMatch(straightApostrophe(word.trim()));
  final stem = m?[1];
  return stem == null ||
          stem.length < 2 ||
          _contracted.contains(stem.toLowerCase())
      ? null
      : stem;
}

const _contracted = {
  'it',
  'he',
  'she',
  'that',
  'there',
  'here',
  'what',
  'who',
  'where',
  'how',
  'when',
  'why',
  'let',
};

/// Adverbs that make a phrasal verb with the verb before them.
const _particles = {
  'about',
  'across',
  'ahead',
  'along',
  'apart',
  'around',
  'aside',
  'away',
  'back',
  'behind',
  'by',
  'down',
  'forth',
  'forward',
  'in',
  'off',
  'on',
  'out',
  'over',
  'round',
  'through',
  'together',
  'up',
};

/// Prepositions that end three-word phrasal verbs: "put up with".
const _thirdWords = {'with', 'to', 'of', 'on', 'for', 'from', 'at'};

/// The phrasal verbs [word] may start in [sentence], longest first: "came
/// up with" and "came up" for "came" in "She came up with a plan.". Empty
/// when the word is already a phrase or no particle follows it.
List<String> phrasesAt(String sentence, String word, {int? place}) {
  if (word.trim().contains(' ')) return const [];
  final at = findWord(sentence, word.trim(), place: place);
  if (at == null) return const [];
  final next = RegExp(r'^\s+([A-Za-z]+)(?:\s+([A-Za-z]+))?')
      .firstMatch(sentence.substring(at.$2));
  final first = next?[1]?.toLowerCase();
  if (first == null || !_particles.contains(first)) return const [];
  final second = next?[2]?.toLowerCase();
  final head = sentence.substring(at.$1, at.$2);
  return [
    if (second != null && _thirdWords.contains(second)) '$head $first $second',
    '$head $first',
  ];
}
