// The lookup card's dictionaries for Chinese words: the Standard Dictionary of
// Contemporary Chinese, a Chinese-English one and Baidu's encyclopedia, which
// Youdao sends in one answer, and MoeDict, Taiwan's Ministry of Education's,
// for the words of older books. Pure Dart, so it runs in VM tests.
import 'dart:async';
import 'dart:convert';

import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';

Map<String, dynamic> _map(Object? o) =>
    o is Map ? Map<String, dynamic>.from(o) : const {};

List<Map<String, dynamic>> _maps(Object? o) => [
  for (final m in o is List ? o : const <Object?>[])
    if (m is Map) Map<String, dynamic>.from(m),
];

/// [o], a text or a list of them, without the marks around the word itself.
String _text(Object? o) => squeeze(
  (o is List ? o.join('；') : '${o ?? ''}').replaceAll(RegExp('<[^>]*>'), ''),
);

/// Pinyin in plain letters: Youdao writes some of them in the phonetic
/// alphabet's.
String _pinyin(Object? o) =>
    _text(o).replaceAll('ɑ', 'a').replaceAll('ɡ', 'g').replaceAll('/', ', ');

/// A part of speech in full: 名词 for 名.
String _part(Object? o) {
  final part = _text(o);
  return part.length == 1 ? '$part词' : part;
}

/// Each dictionary's entry for [word] in Youdao's answer, by its id.
Map<String, WordEntry> parseYoudaoChinese(
  String word,
  Map<String, dynamic> json,
) {
  final simple = _maps(_map(json['simple'])['word']).firstOrNull;
  final sound = _pinyin(simple?['phone']);
  final (senses, english) = _english(json);
  final summary = _maps(_map(json['baike'])['summarys']).firstOrNull;
  final blurb = _text(summary?['summary']);
  return {
    'guifan': ?_standard(word, json, english),
    if (senses.isNotEmpty)
      'hanying': WordEntry(
        word: word,
        source: 'hanying',
        reading: sound,
        senses: senses,
      ),
    if (blurb.isNotEmpty)
      'baike': WordEntry(
        word: word,
        source: 'baike',
        reading: sound,
        blurb: blurb,
      ),
  };
}

/// The Standard Dictionary's entry, with [english] under it.
WordEntry? _standard(
  String word,
  Map<String, dynamic> json,
  List<String> english,
) {
  final readings = _maps(_map(json['newhh'])['dataList']);
  final sounds = {for (final r in readings) _pinyin(r['pinyin'])};
  final senses = <DictSense>[];
  for (final r in readings) {
    void add(Map<String, dynamic> sense, String part) {
      final meaning = _text(sense['def']);
      if (meaning.isEmpty) return;
      final style = _text(sense['style']);
      final examples = [
        for (final e in sense['examples'] as List? ?? const [])
          _text(e).replaceFirst(RegExp(r'。$'), ''),
      ].where((e) => e.isNotEmpty);
      senses.add(
        DictSense(
          // Which of its readings has the sense.
          [if (sounds.length > 1) _pinyin(r['pinyin']), part].join(' ').trim(),
          '',
          definition: style.isEmpty ? meaning : '〈$style〉$meaning',
          example: examples.isEmpty ? null : examples.take(3).join('｜'),
        ),
      );
    }

    for (final s in _maps(r['sense'])) {
      final part = _part(s['cat'] ?? r['cat']);
      add(s, part);
      for (final sub in _maps(s['subsense'])) {
        add(sub, part);
      }
    }
  }
  return senses.isEmpty
      ? null
      : WordEntry(
          word: word,
          source: 'guifan',
          reading: sounds.join(', '),
          senses: senses,
          english: english,
        );
}

/// A Chinese word's senses in English, and the English alone.
(List<DictSense>, List<String>) _english(Map<String, dynamic> json) {
  final senses = <DictSense>[];
  final english = <String>[];
  for (final r in _maps(_map(json['wuguanghua'])['dataList'])) {
    for (final t in _maps(r['trs'])) {
      final tr = _map(t['tr']);
      final (en, zh) = (_text(tr['en']), _text(tr['cn']));
      if (en.isEmpty && zh.isEmpty) continue;
      if (en.isNotEmpty) english.add(en);
      final example = _maps(t['sents']).firstOrNull;
      senses.add(
        DictSense(
          _part(t['pos']),
          '',
          definition: en.isEmpty
              ? zh
              : zh.isEmpty
              ? en
              : '（$zh）$en',
          example: example == null ? null : _text(example['cn']),
          exampleMeaning: example == null ? null : _text(example['en']),
        ),
      );
    }
  }
  if (senses.isEmpty) {
    for (final w in _maps(_map(json['ce'])['word'])) {
      for (final t in _maps(w['trs'])) {
        final parts = _map(_map(_maps(t['tr']).firstOrNull)['l'])['i'];
        final en = _text(
          parts is List
              ? parts.map((p) => p is Map ? p['#text'] : p).join()
              : parts,
        );
        if (en.isEmpty) continue;
        english.add(en);
        senses.add(DictSense('', '', definition: en));
      }
    }
  }
  return (senses, english.take(4).toList());
}

const _sections =
    '{"count":99,"dicts":[["newhh","wuguanghua","ce","baike","simple"]]}';

final _youdao = <String, Future<Map<String, WordEntry>>>{};

/// The entries of Youdao's dictionaries for a Chinese [word], by their ids.
/// Answers are cached; failures are retried next time.
Future<Map<String, WordEntry>> youdaoChinese(String word) => _youdao[word] ??=
    () async {
      final body = await lookupGet(
        Uri.https('dict.youdao.com', '/jsonapi', {
          'q': word,
          'dicts': _sections,
        }),
      );
      return body == null
          ? const <String, WordEntry>{}
          : parseYoudaoChinese(word, jsonDecode(body) as Map<String, dynamic>);
    }().whenComplete(() => trimCache(_youdao)).catchError((Object e) {
      _youdao.remove(word);
      throw e;
    });

/// Parses MoeDict's answer for [word], which marks where its words begin and
/// end.
WordEntry? parseMoedict(String word, Map<String, dynamic> json) {
  String text(Object? o) => _text(o).replaceAll(RegExp('[`~]'), '');
  final readings = _maps(json['h']);
  final sounds = {
    for (final r in readings)
      if (text(r['p']) case final p when p.isNotEmpty) p,
  };
  final senses = <DictSense>[];
  for (final r in readings) {
    for (final d in _maps(r['d'])) {
      final meaning = text(d['f']);
      if (meaning.isEmpty) continue;
      final example = [
        ...d['e'] as List? ?? const [],
        ...d['q'] as List? ?? const [],
      ].firstOrNull;
      senses.add(
        DictSense(
          [
            if (sounds.length > 1) text(r['p']),
            _part(text(d['type'])),
          ].join(' ').trim(),
          '',
          definition: meaning,
          example: example == null ? null : text(example),
        ),
      );
    }
  }
  if (senses.isEmpty) return null;
  return WordEntry(
    word: word,
    source: 'moedict',
    reading: sounds.join(', '),
    senses: senses,
    english: [
      for (final e
          in (_map(json['translation'])['English'] as List? ?? const []).take(
            3,
          ))
        text(e),
    ],
  );
}

final _moedict = <String, Future<WordEntry?>>{};

/// [word]'s entry in MoeDict, which is in traditional characters: [script]
/// turns the word into them, and the entry into the [word]'s unless the book
/// is in [traditional] ones.
Future<WordEntry?> moedict(
  String word,
  Future<String> Function(String text, {required bool traditional}) script, {
  bool traditional = false,
}) => _moedict['$traditional|$word'] ??=
    () async {
      final asked = await script(word, traditional: true);
      final body = await lookupGet(
        Uri.https('www.moedict.tw', '/a/$asked.json'),
      );
      if (body == null) return null;
      final simplified =
          !traditional && await script(word, traditional: false) == word;
      return parseMoedict(
        word,
        jsonDecode(simplified ? await script(body, traditional: false) : body)
            as Map<String, dynamic>,
      );
    }().whenComplete(() => trimCache(_moedict)).catchError((Object e) {
      _moedict.remove('$traditional|$word');
      throw e;
    });
