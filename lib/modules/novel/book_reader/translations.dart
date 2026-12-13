// The lookup card's translators: Google (keyless), DeepL, Microsoft's Azure
// Translator and any OpenAI-compatible model, with the reader's own keys.
// Apple's on-device translation goes through the app's channel
// (lookup_sources.dart). Pure Dart, so the parsing runs in VM tests.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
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

/// A translator's answer. [parts] are a word's translations by part of
/// speech; [word] the words of a sentence's translation that translate the
/// selection, and [here] what the selection means in its sentence, when
/// the translator says.
class Translated {
  const Translated({
    required this.text,
    required this.by,
    this.reading,
    this.source = '',
    this.parts = const [],
    this.word,
    this.here,
    this.sentence,
  });

  final String text;
  final String by;
  final String? reading;
  final String source;
  final List<CandidateGroup> parts;
  final String? word;
  final String? here;

  /// The selection's sentence, when the translator translated it along
  /// with the word (a model does, in one request).
  final String? sentence;
}

/// Why a translator gave no translation. [kind] is key (none set), auth
/// (the key was refused), quota, network, timeout, download (Apple's languages
/// aren't on the device), unsupported, same (already in that language) or
/// error; [detail] says more (a status code), [source] is the language
/// detected.
class TranslateFailure implements Exception {
  const TranslateFailure(
    this.by,
    this.kind, {
    this.detail = '',
    this.source = '',
  });

  final String by;
  final String kind;
  final String detail;
  final String source;

  @override
  String toString() =>
      'TranslateFailure($by, $kind${detail.isEmpty ? '' : ', $detail'})';
}

/// The failure an exception from [by]'s request stands for.
TranslateFailure failureOf(String by, Object e) => switch (e) {
  TranslateFailure() => e,
  LookupStatusException(:final status) => failureOfStatus(by, status),
  TimeoutException() => TranslateFailure(by, 'timeout'),
  SocketException() ||
  HttpException() ||
  http.ClientException() => TranslateFailure(by, 'network', detail: '$e'),
  _ => TranslateFailure(by, 'error', detail: '$e'),
};

/// The failure an HTTP [status] from [by] stands for.
TranslateFailure failureOfStatus(String by, int status, [String body = '']) {
  final detail = 'HTTP $status';
  // Azure answers 403 when its free quota is used up, DeepL 456.
  if (status == 429 ||
      status == 456 ||
      status == 402 ||
      (status == 403 && by == 'azure')) {
    return TranslateFailure(by, 'quota', detail: detail);
  }
  if (status == 401 || status == 403) {
    return TranslateFailure(by, 'auth', detail: detail);
  }
  final said = body.trim();
  return TranslateFailure(
    by,
    'error',
    detail: said.isEmpty
        ? detail
        : '$detail ${said.length > 200 ? said.substring(0, 200) : said}',
  );
}

/// The language to translate [text] from: the book's [lang] when the text's
/// script agrees with it, else empty, to detect it. Books often say
/// English when they are not.
String sourceLanguage(String lang, String text) {
  final code = bookLanguage(lang);
  if (code.isEmpty) return '';
  final cjk = RegExp(
    r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}]',
    unicode: true,
  ).hasMatch(text);
  return cjk == const {'zh', 'ja', 'ko'}.contains(code) ? code : '';
}

// ---------------------------------------------------------------------------
// Google
// ---------------------------------------------------------------------------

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

/// Translates [text] from [source] (`auto` to detect it) into [target]
/// with Google; for a word, with its dictionary entries ([dictionary]).
Future<MachineTranslation> googleTranslate(
  String text,
  String target, {
  bool dictionary = false,
  String source = 'auto',
}) {
  final key = '$source|$target|$dictionary|$text';
  return _google[key] ??=
      () async {
        final body = await lookupGet(
          Uri.https('translate.googleapis.com', '/translate_a/single', {
            'client': 'gtx',
            'sl': source,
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

/// [text] from [source] (empty to detect it) into [target] with Google,
/// with a word's candidates when [word].
Future<Translated> google(
  String text,
  String target, {
  String source = '',
  bool word = false,
}) async {
  // Google takes the text in the address: keep it well under its limit,
  // which Chinese reaches at a few hundred characters.
  var cut = text.length > 1500 ? text.substring(0, 1500) : text;
  while (Uri.encodeQueryComponent(cut).length > 6000) {
    cut = cut.substring(0, cut.length * 3 ~/ 4);
  }
  final MachineTranslation g;
  try {
    g = await googleTranslate(
      cut,
      target,
      dictionary: word,
      source: source.isEmpty ? 'auto' : googleLanguage(source),
    );
  } catch (e) {
    throw failureOf('google', e);
  }
  if (baseLanguage(g.source) == baseLanguage(target)) {
    throw TranslateFailure('google', 'same', source: g.source);
  }
  return Translated(
    text: g.text,
    by: 'google',
    reading: g.reading,
    source: g.source,
    parts: g.parts,
  );
}

// ---------------------------------------------------------------------------
// Keyed translators
// ---------------------------------------------------------------------------

/// Posts [body] as JSON to [uri]; the decoded answer, or a failure.
Future<Object?> _post(
  String by,
  Uri uri,
  Map<String, String> headers,
  Object body, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final http.Response response;
  try {
    response = await lookupClient
        .post(
          uri,
          headers: {'Content-Type': 'application/json', ...headers},
          body: jsonEncode(body),
        )
        .timeout(timeout);
  } catch (e) {
    throw failureOf(by, e);
  }
  final text = utf8.decode(response.bodyBytes, allowMalformed: true);
  if (response.statusCode != 200) {
    throw failureOfStatus(by, response.statusCode, text);
  }
  try {
    return jsonDecode(text);
  } on FormatException {
    throw TranslateFailure(by, 'error', detail: 'not JSON');
  }
}

/// DeepL's code for a target language.
String deeplLanguage(String code) => switch (code) {
  'zh-Hans' => 'ZH-HANS',
  'zh-Hant' => 'ZH-HANT',
  'en' => 'EN-US',
  'pt' => 'PT-BR',
  _ => baseLanguage(code).toUpperCase(),
};

/// DeepL's address for [key]: its free plan's keys end in `:fx`.
Uri deeplEndpoint(String key) => Uri.https(
  key.trim().endsWith(':fx') ? 'api-free.deepl.com' : 'api.deepl.com',
  '/v2/translate',
);

/// DeepL's request: [context], text that is not translated, steers it.
Map<String, Object?> deeplRequest(
  String text,
  String target, {
  String source = '',
  String context = '',
}) => {
  'text': [text],
  'target_lang': deeplLanguage(target),
  if (source.isNotEmpty) 'source_lang': baseLanguage(source).toUpperCase(),
  if (context.isNotEmpty) 'context': context,
};

Translated parseDeepl(Object? json) {
  final t = ((json as Map?)?['translations'] as List?)
      ?.whereType<Map>()
      .firstOrNull;
  final text = '${t?['text'] ?? ''}'.trim();
  if (text.isEmpty) {
    throw const TranslateFailure('deepl', 'error', detail: 'empty');
  }
  return Translated(
    text: text,
    by: 'deepl',
    source: '${t?['detected_source_language'] ?? ''}'.toLowerCase(),
  );
}

Future<Translated> deepl(
  String text,
  String target, {
  required String key,
  String source = '',
  String context = '',
}) async {
  if (key.trim().isEmpty) throw const TranslateFailure('deepl', 'key');
  return parseDeepl(
    await _post('deepl', deeplEndpoint(key), {
      'Authorization': 'DeepL-Auth-Key ${key.trim()}',
    }, deeplRequest(text, target, source: source, context: context)),
  );
}

const _azure = 'api.cognitive.microsofttranslator.com';

Map<String, String> _azureHeaders(String key, String region) => {
  'Ocp-Apim-Subscription-Key': key.trim(),
  if (region.trim().isNotEmpty) 'Ocp-Apim-Subscription-Region': region.trim(),
};

/// Azure's translation of a sentence, with which words of the translation
/// translate the selection at [at] (its start and end in [text]).
Translated parseAzure(Object? json, String text, {(int, int)? at}) {
  final first = (json as List?)?.whereType<Map>().firstOrNull;
  final t = (first?['translations'] as List?)?.whereType<Map>().firstOrNull;
  final out = '${t?['text'] ?? ''}'.trim();
  if (out.isEmpty) {
    throw const TranslateFailure('azure', 'error', detail: 'empty');
  }
  String? word;
  final proj = '${(t?['alignment'] as Map?)?['proj'] ?? ''}';
  if (at != null && proj.isNotEmpty) {
    // "0:3-0:1 5:11-3:6": source span, target span, both inclusive.
    var from = -1, to = -1;
    for (final m in RegExp(r'(\d+):(\d+)-(\d+):(\d+)').allMatches(proj)) {
      final s = int.parse(m[1]!), e = int.parse(m[2]!) + 1;
      if (s >= at.$2 || e <= at.$1) continue;
      final ts = int.parse(m[3]!), te = int.parse(m[4]!) + 1;
      from = from < 0 || ts < from ? ts : from;
      to = te > to ? te : to;
    }
    if (from >= 0 && to <= out.length && from < to) {
      word = out.substring(from, to);
    }
  }
  return Translated(
    text: out,
    by: 'azure',
    source: '${(first?['detectedLanguage'] as Map?)?['language'] ?? ''}',
    word: word,
  );
}

/// Azure's dictionary entries for a word, by part of speech.
List<CandidateGroup> parseAzureLookup(Object? json) {
  final first = (json as List?)?.whereType<Map>().firstOrNull;
  final groups = <String, List<Candidate>>{};
  for (final t
      in (first?['translations'] as List? ?? const []).whereType<Map>()) {
    final term = '${t['displayTarget'] ?? ''}'.trim();
    if (term.isEmpty) continue;
    final part = switch ('${t['posTag'] ?? ''}') {
      'NOUN' => 'noun',
      'VERB' => 'verb',
      'ADJ' => 'adjective',
      'ADV' => 'adverb',
      'PREP' => 'preposition',
      'CONJ' => 'conjunction',
      'PRON' => 'pronoun',
      'DET' => 'determiner',
      _ => '',
    };
    (groups[part] ??= []).add((
      term: term,
      back: [
        for (final b
            in (t['backTranslations'] as List? ?? const []).whereType<Map>())
          '${b['displayText'] ?? ''}',
      ].where((b) => b.isNotEmpty).toList(),
    ));
  }
  return [
    for (final MapEntry(:key, :value) in groups.entries)
      (part: key, terms: value),
  ];
}

Future<Translated> azure(
  String text,
  String target, {
  required String key,
  String region = '',
  String source = '',
  (int, int)? at,
  bool word = false,
}) async {
  if (key.trim().isEmpty) throw const TranslateFailure('azure', 'key');
  final headers = _azureHeaders(key, region);
  final translation = _post(
    'azure',
    Uri.https(_azure, '/translate', {
      'api-version': '3.0',
      'to': target,
      if (source.isNotEmpty) 'from': baseLanguage(source),
      if (at != null) 'includeAlignment': 'true',
    }),
    headers,
    [
      {'Text': text},
    ],
  );
  // The dictionary has a few language pairs; without one, the translation.
  final entries = word && source.isNotEmpty
      ? _post(
          'azure',
          Uri.https(_azure, '/dictionary/lookup', {
            'api-version': '3.0',
            'from': baseLanguage(source),
            'to': target,
          }),
          headers,
          [
            {'Text': text},
          ],
        ).then(parseAzureLookup, onError: (Object _) => <CandidateGroup>[])
      : Future.value(<CandidateGroup>[]);
  final t = parseAzure(await translation, text, at: at);
  return Translated(
    text: t.text,
    by: 'azure',
    source: t.source,
    word: t.word,
    parts: await entries,
  );
}

/// The English name of a target language, for a model's instructions.
String _languageForModel(String code) => switch (code) {
  'zh-Hans' => 'Simplified Chinese',
  'zh-Hant' => 'Traditional Chinese',
  'en' => 'English',
  'ja' => 'Japanese',
  'ko' => 'Korean',
  'fr' => 'French',
  'de' => 'German',
  'es' => 'Spanish',
  _ => code,
};

/// The chat completions address under an OpenAI-compatible [base] URL.
Uri aiEndpoint(String base) {
  final b = base.trim().replaceAll(RegExp(r'/+$'), '');
  return Uri.parse(b.endsWith('/chat/completions') ? b : '$b/chat/completions');
}

/// A model's request for [text] into [target]: a word or phrase with the
/// [sentence] it is in, or a passage.
Map<String, Object?> aiRequest(
  String model,
  String text,
  String target, {
  String sentence = '',
}) {
  final language = _languageForModel(target);
  final word = sentence.isNotEmpty;
  return {
    'model': model.trim(),
    'temperature': 0.2,
    'messages': [
      {
        'role': 'system',
        'content':
            'You help someone reading a book. Reply with one JSON object '
            'and nothing else.',
      },
      {
        'role': 'user',
        'content': word
            ? 'Into $language. Sentence: ${jsonEncode(sentence)}\n'
                  'Word or phrase from it: ${jsonEncode(text)}\n'
                  'Reply as {"word": its translation as used in this '
                  'sentence, "meanings": [{"pos": "noun", "terms": [its '
                  'usual translations for that part of speech, commonest '
                  'first, at most 4]}], "sentence": the whole sentence '
                  'translated, "here": what it means in this sentence, in a '
                  'few words of $language}'
            : 'Translate into $language: ${jsonEncode(text)}\n'
                  'Reply as {"text": the translation}',
      },
    ],
  };
}

/// The model's answer: the JSON object in its message, which some models
/// wrap in a code fence.
Translated parseAi(Object? json, {required bool word}) {
  final message =
      (((json as Map?)?['choices'] as List?)
              ?.whereType<Map>()
              .firstOrNull?['message']
          as Map?)?['content'];
  final content = '${message ?? ''}';
  final start = content.indexOf('{'), end = content.lastIndexOf('}');
  if (start < 0 || end <= start) {
    throw const TranslateFailure('ai', 'error', detail: 'no JSON in the reply');
  }
  final Map<String, dynamic> o;
  try {
    o = jsonDecode(content.substring(start, end + 1)) as Map<String, dynamic>;
  } catch (_) {
    throw const TranslateFailure('ai', 'error', detail: 'no JSON in the reply');
  }
  String? text(Object? v) {
    final s = '${v ?? ''}'.trim();
    return s.isEmpty ? null : s;
  }

  if (!word) {
    final t = text(o['text']);
    if (t == null) throw const TranslateFailure('ai', 'error', detail: 'empty');
    return Translated(text: t, by: 'ai');
  }
  final parts = <CandidateGroup>[
    for (final m in (o['meanings'] as List? ?? const []).whereType<Map>())
      if ([for (final t in (m['terms'] as List? ?? const [])) ?text(t)]
          case final terms when terms.isNotEmpty)
        (
          part: '${m['pos'] ?? ''}',
          terms: [for (final t in terms) (term: t, back: const <String>[])],
        ),
  ];
  final w = text(o['word']);
  final sentence = text(o['sentence']);
  if (w == null && sentence == null) {
    throw const TranslateFailure('ai', 'error', detail: 'empty');
  }
  return Translated(
    text: w ?? '',
    by: 'ai',
    parts: parts,
    word: w,
    here: text(o['here']),
    sentence: sentence,
  );
}

Future<Translated> ai(
  String text,
  String target, {
  required String url,
  required String model,
  required String key,
  String sentence = '',
}) async {
  if (url.trim().isEmpty || model.trim().isEmpty) {
    throw const TranslateFailure('ai', 'key');
  }
  return parseAi(
    await _post(
      'ai',
      aiEndpoint(url),
      {if (key.trim().isNotEmpty) 'Authorization': 'Bearer ${key.trim()}'},
      aiRequest(model, text, target, sentence: sentence),
      timeout: const Duration(seconds: 30),
    ),
    word: sentence.isNotEmpty,
  );
}

// ---------------------------------------------------------------------------
// The selection's words in its sentence's translation
// ---------------------------------------------------------------------------

/// Where the selection's translation is in its sentence's [translation]:
/// the longest of [words] (a translator's own pick first) or of [parts]'
/// candidates found there; null when none is.
(int, int)? findTranslation(
  String translation,
  List<CandidateGroup> parts, {
  List<String?> words = const [],
}) {
  for (final w in words) {
    final t = w?.trim() ?? '';
    if (t.isEmpty) continue;
    final at = translation.indexOf(t);
    if (at >= 0) return (at, at + t.length);
  }
  (int, int)? best;
  for (final p in parts) {
    for (final c in p.terms) {
      final t = c.term.trim();
      if (t.isEmpty) continue;
      final at = translation.indexOf(t);
      if (at >= 0 && (best == null || t.length > best.$2 - best.$1)) {
        best = (at, at + t.length);
      }
    }
  }
  return best;
}

/// [parts] with the candidate the sentence's [translation] uses first in its
/// group, and that group first.
List<CandidateGroup> sentenceFirst(
  List<CandidateGroup> parts,
  String translation,
) {
  if (translation.isEmpty) return parts;
  int? gi, ti;
  var longest = 0;
  for (final (g, p) in parts.indexed) {
    for (final (t, c) in p.terms.indexed) {
      if (c.term.length > longest && translation.contains(c.term)) {
        (gi, ti, longest) = (g, t, c.term.length);
      }
    }
  }
  if (gi == null || ti == null) return parts;
  final group = parts[gi];
  return [
    (
      part: group.part,
      terms: [
        group.terms[ti],
        for (final (i, c) in group.terms.indexed)
          if (i != ti) c,
      ],
    ),
    for (final (g, p) in parts.indexed)
      if (g != gi) p,
  ];
}
