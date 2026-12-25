// Pure Dart, so it runs in VM tests.
import 'dart:async';
import 'dart:convert';

import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';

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

Map<String, dynamic>? _map(Object? o) =>
    o is Map ? Map<String, dynamic>.from(o) : null;

List<Object?> _list(Object? o) => o is List ? o : const [];

/// `l.i` is a string or a list.
String _text(Object? l) {
  final i = _map(l)?['i'];
  if (i is String) return i;
  return _list(i).whereType<String>().join();
}

final _english = RegExp('[A-Za-z]{3}');

final _englishAside = RegExp(r'[（(][^（）()]*[A-Za-z]{3}[^（）()]*[）)]');

/// As the learner's Collins writes it, full-width.
String _chinese(String s) =>
    squeeze(s)
        .replaceAll(RegExp(r'\s*\(\s*'), '（')
        .replaceAll(RegExp(r'\s*\)\s*'), '）')
        .replaceAll(RegExp(r'\s*;\s*'), '；');

/// "A coach is someone who trains... (体育) 教练" into its English and Chinese.
(String, String) splitCobuild(String tran) {
  final text = squeeze(tran.replaceAll(RegExp('<[^>]+>'), ''));
  final han = hanScript.firstMatch(text);
  if (han == null) return (text, '');
  var at = han.start;
  final open = text.lastIndexOf(RegExp('[(（]'), at);
  if (open >= 0 && !RegExp('[A-Za-z]').hasMatch(text.substring(open, at))) {
    at = open;
  }
  return (text.substring(0, at).trim(), _chinese(text.substring(at)));
}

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

/// Null when it has no entry; an empty one carries spelling suggestions.
WordEntry? parseYoudao(String query, Map<String, dynamic> json) {
  final ecWords = _map(json['ec'])?['word'];
  final ec = ecWords is List ? _map(ecWords.firstOrNull) : _map(ecWords);
  final collins = _map(json['collins_primary']);
  final cobuild = _map(json['collins']);
  final lines = [
    for (final t in _list(ec?['trs']))
      squeeze(_text(_map(_list(_map(t)?['tr']).firstOrNull)?['l'])),
  ].where((l) => l.isNotEmpty).toList();

  final asked = query.toLowerCase();
  // The words the lines' notes say the query is a form of, each with how.
  final noted = <String, String>{};
  String? noteOf(String line) {
    String? first;
    for (final m in _formNote.allMatches(line)) {
      final base = m[1]!.trim();
      if (base.toLowerCase() == asked) continue;
      noted[base] = {
        ...?noted[base]?.split(''),
        ..._formLetters(m[2]!).split(''),
      }.join();
      first ??= base;
    }
    return first;
  }

  final notes = [for (final line in lines) noteOf(line)];
  final lemma = squeeze(
    '${_map(collins?['words'])?['word'] ?? _map(_list(cobuild?['collins_entries']).firstOrNull)?['headword'] ?? _text(_map(ec?['return-phrase'])?['l'])}',
  );
  // Collins may answer for another word, the base or one spelled alike ("dye"
  // for "dying"), which the notes tell apart.
  final other = lemma.isNotEmpty && lemma.toLowerCase() != asked;
  final unrelated =
      other &&
      noted.isNotEmpty &&
      !noted.keys.any((b) => b.toLowerCase() == lemma.toLowerCase());
  FormOf? of(String? base) =>
      base == null ? null : (base: base, form: noted[base] ?? '');
  final lemmaBase = !other || unrelated
      ? null
      : noted.keys
                .where((b) => b.toLowerCase() == lemma.toLowerCase())
                .firstOrNull ??
            lemma;

  final senses = <DictSense>[];
  if (!unrelated) {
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
            of: of(lemmaBase),
          ),
        );
      }
    }
    // The full COBUILD when the learner's Collins hasn't the word.
    if (senses.isEmpty) {
      senses.addAll(_cobuild(cobuild).map((s) => s.ofWord(of(lemmaBase))));
    }
  }
  final covered = {for (final s in senses) (s.of?.base, partFamily(s.part))};
  // Youdao's own senses, for the parts of speech Collins leaves out.
  for (final (i, line) in lines.indexed) {
    final m = RegExp(r'^([a-z]+\.)\s*(.*)$').firstMatch(line);
    final part = m?[1] ?? '';
    // With no note anywhere, the lines are the base word's too.
    final base = notes[i] ?? (noted.isEmpty ? lemmaBase : null);
    if (covered.contains((base, partFamily(part)))) continue;
    final rest = (m?[2] ?? line)
        .replaceAll(_formNote, '')
        .replaceAll('<英>', '〈英〉')
        .replaceAll('<美>', '〈美〉');
    for (final meaning in rest.split('；')) {
      // "垂死之人（the dying）" has an English aside; a set phrase ("perceived
      // value 感知价值") is no meaning.
      final text = meaning.replaceAll(_englishAside, '').trim();
      if (text.isNotEmpty && !_english.hasMatch(text)) {
        senses.add(DictSense(part, text, of: of(base)));
      }
    }
  }
  if (senses.isEmpty) {
    final suggestions = [
      for (final t in _list(_map(json['typos'])?['typo']).map(_map).nonNulls)
        if ('${t['word'] ?? ''}'.trim() case final w when w.isNotEmpty) w,
    ];
    return suggestions.isEmpty
        ? null
        : WordEntry(word: query, source: 'youdao', suggestions: suggestions);
  }

  final english = <String>[];
  if (!senses.any((s) => s.definition.isNotEmpty)) {
    final parts = senses.map((s) => partFamily(s.part)).toSet();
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
          (parts.contains(partFamily(a.part)) ? 0 : 1) -
          (parts.contains(partFamily(b.part)) ? 0 : 1),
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

  final base = noted.keys.firstOrNull ?? lemmaBase;
  return WordEntry(
    word: query,
    source: 'youdao',
    base: base,
    form: noted[base] ?? '',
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
    '{"count":99,"dicts":'
    '[["ec","collins_primary","collins","ee","simple","typos"]]}';

final _youdao = <String, Future<WordEntry?>>{};

/// Null when it has none; failures are retried next time.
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

/// British, or American with [us].
Uri pronunciation(String word, {bool us = false}) => Uri.https(
  'dict.youdao.com',
  '/dictvoice',
  {'audio': word, 'type': us ? '2' : '1'},
);
