// Google's translation for the lookup card: a passage, or a word with its
// candidates by part of speech and their back-translations. Pure Dart, so
// the parsing runs in VM tests.
import 'dart:convert';

import 'package:mangayomi/modules/novel/book_reader/wiktionary.dart';

/// One translation of a word: [back] are its meanings in the source
/// language.
typedef Candidate = ({String term, List<String> back});

/// A word's translations for one part of speech.
typedef CandidateGroup = ({String part, List<Candidate> terms});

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
            back: [
              ...(e['reverse_translation'] as List? ?? const [])
                  .whereType<String>(),
            ],
          ),
    ];
    if (terms.isNotEmpty) {
      parts.add((part: '${d['pos'] ?? ''}', terms: terms));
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
