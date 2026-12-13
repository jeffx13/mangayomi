// The book reader's Translate: Google's translation, with a word's
// candidates by part of speech and their back-translations, plus English
// Wiktionary's translation tables by meaning. Pure Dart, so the parsing
// runs in VM tests.
import 'dart:convert';
import 'dart:isolate';

import 'package:html/dom.dart';
import 'package:html/parser.dart' show parse;
import 'package:mangayomi/modules/novel/book_reader/wiktionary.dart';

/// One translation of a word: [back] are its meanings in the source
/// language, from Google; [reading] is its pronunciation, from Wiktionary.
typedef Candidate = ({String term, String? reading, List<String> back});

/// Candidates for one part of speech ([gloss] empty, from Google) or for
/// one of its meanings (from Wiktionary).
typedef CandidateGroup = ({String part, String gloss, List<Candidate> terms});

/// Google's result: [text] translated, its reading, the detected source
/// language and, for a word, its base form and candidates.
typedef MachineTranslation = ({
  String text,
  String? reading,
  String source,
  String? base,
  List<CandidateGroup> parts,
});

/// Google's code for a [translateLanguages] code (book_lookup_settings.dart).
String googleLanguage(String code) => switch (code) {
  'zh-Hans' => 'zh-CN',
  'zh-Hant' => 'zh-TW',
  _ => code,
};

/// Parses Google's `translate_a/single` response (`dj=1`).
MachineTranslation parseGoogle(Map<String, dynamic> json) {
  final sentences = (json['sentences'] as List? ?? const []).whereType<Map>();
  final parts = <CandidateGroup>[];
  String? base;
  for (final d in (json['dict'] as List? ?? const []).whereType<Map>()) {
    base ??= d['base_form'] as String?;
    final terms = <Candidate>[
      for (final e in (d['entry'] as List? ?? const []).whereType<Map>())
        if ('${e['word'] ?? ''}'.trim() case final term when term.isNotEmpty)
          (
            term: term,
            reading: null,
            back: [
              ...(e['reverse_translation'] as List? ?? const [])
                  .whereType<String>(),
            ],
          ),
    ];
    if (terms.isNotEmpty) {
      parts.add((part: '${d['pos'] ?? ''}', gloss: '', terms: terms));
    }
  }
  final reading = sentences
      .map((s) => s['translit'])
      .whereType<String>()
      .firstOrNull;
  return (
    text: sentences.map((s) => s['trans']).whereType<String>().join().trim(),
    reading: reading == null || reading.trim().isEmpty ? null : reading.trim(),
    source: '${json['src'] ?? ''}',
    base: base,
    parts: parts,
  );
}

final _google = <String, Future<MachineTranslation>>{};

/// Translates [text] into [target] with Google; for a word, with its
/// dictionary entries ([dictionary]).
Future<MachineTranslation> googleTranslate(
  String text,
  String target, {
  bool dictionary = false,
}) {
  final key = '$target|$dictionary|$text';
  return _google[key] ??=
      () async {
        final body = await lookupGet(
          Uri.https('translate.googleapis.com', '/translate_a/single', {
            'client': 'gtx',
            'sl': 'auto',
            'tl': googleLanguage(target),
            'dj': '1',
            'dt': ['t', 'rm', if (dictionary) 'bd'],
            'q': text,
          }),
        );
        if (body == null) throw const FormatException('Google: no answer');
        return parseGoogle(jsonDecode(body) as Map<String, dynamic>);
      }().whenComplete(() => trimCache(_google)).catchError((Object e) {
        _google.remove(key);
        throw e;
      });
}

// ---------------------------------------------------------------------------
// Wiktionary's translation tables
// ---------------------------------------------------------------------------

/// The selector for [target]'s terms in a translation table: Mandarin in
/// one script for Chinese. Null for English, which the tables translate
/// from.
String? _termSelector(String target) => switch (target) {
  'zh-Hans' => 'span.Hans[lang="cmn"]',
  'zh-Hant' => 'span.Hant[lang="cmn"]',
  _ when baseLanguage(target) == 'en' => null,
  _ => 'span[lang="${baseLanguage(target)}"]',
};

/// The heading of the part-of-speech section a translation table is in.
String _partOf(Element table) {
  for (Element? e = table.parent; e != null; e = e.parent) {
    if (e.localName != 'section') continue;
    final heading = e.children.firstOrNull;
    if (heading == null || !RegExp(r'^h[2-6]$').hasMatch(heading.localName!)) {
      continue;
    }
    // Skip the Translations heading itself; it's not a part of speech.
    if (heading.id.startsWith('Translations')) continue;
    return heading.text.trim();
  }
  return '';
}

/// Parses an English page (REST API HTML) into its translations into
/// [target] by meaning, and the word it is a form of, if any.
({List<CandidateGroup> groups, String? base}) parseWiktionaryPage(
  String html,
  String target,
) {
  final doc = parse(html);
  final base = doc
      .querySelector('.form-of-definition-link a[title]')
      ?.attributes['title']
      ?.split('#')
      .first
      .trim();
  final selector = _termSelector(target);
  final groups = <CandidateGroup>[];
  if (selector != null) {
    for (final table in doc.querySelectorAll('table.translations')) {
      final gloss = (table.attributes['data-gloss'] ?? '').trim();
      if (gloss.isEmpty || gloss == 'Translations to be checked') continue;
      final terms = <Candidate>[];
      for (final span in table.querySelectorAll(selector)) {
        final term = span.text.trim();
        if (term.isEmpty || terms.any((t) => t.term == term)) continue;
        terms.add((
          term: term,
          reading: _readingAfter(span, selector),
          back: const [],
        ));
      }
      if (terms.isNotEmpty) {
        groups.add((part: _partOf(table), gloss: gloss, terms: terms));
      }
    }
  }
  return (groups: groups, base: base == null || base.isEmpty ? null : base);
}

/// The transliteration after [term] in its row, before the next term in
/// the same language.
String? _readingAfter(Element term, String selector) {
  Element? row = term.parent;
  while (row != null && row.localName != 'li' && row.localName != 'dd') {
    row = row.parent;
  }
  if (row == null) return null;
  final spans = row.querySelectorAll('span');
  final terms = row.querySelectorAll(selector).toSet();
  var seen = false;
  for (final s in spans) {
    if (identical(s, term)) {
      seen = true;
    } else if (seen && terms.contains(s)) {
      return null;
    } else if (seen && s.classes.contains('tr')) {
      final text = s.text.trim();
      return text.isEmpty ? null : text;
    }
  }
  return null;
}

final _pages = <String, Future<String?>>{};

/// Translations of the English [word] into [target] by meaning, from its
/// Wiktionary page, or else from the page of the word it is a form of (the
/// one the page names, or [base]).
Future<List<CandidateGroup>> wiktionaryTranslations(
  String word,
  String target, {
  String? base,
}) async {
  Future<({List<CandidateGroup> groups, String? base})?> read(String w) async {
    final html = await wiktionary('html', w, _pages);
    if (html == null) return null;
    return Isolate.run(() => parseWiktionaryPage(html, target));
  }

  final page = await read(word);
  if (page != null && page.groups.isNotEmpty) return page.groups;
  final lemma = page?.base ?? base;
  if (lemma == null || lemma == word) return const [];
  return (await read(lemma))?.groups ?? const [];
}
