// Pure Dart, so the parsing runs in VM tests.
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';

Future<Object?> _post(
  String by,
  Uri uri,
  Map<String, String> headers,
  Object body, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  if (!headers.values.every(goesInHeader)) throw TranslateFailure(by, 'auth');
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

String deeplLanguage(String code) => switch (code) {
  'zh-Hans' => 'ZH-HANS',
  'zh-Hant' => 'ZH-HANT',
  'en' => 'EN-US',
  'pt' => 'PT-BR',
  'no' => 'NB',
  _ => baseLanguage(code).toUpperCase(),
};

/// The free plan's keys end in `:fx`.
Uri deeplEndpoint(String key) => Uri.https(
  key.trim().endsWith(':fx') ? 'api-free.deepl.com' : 'api.deepl.com',
  '/v2/translate',
);

/// [context] is not translated, it only steers.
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

/// [at] is the selection's start and end in [text], whose translation it marks.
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

/// DeepL's and Azure's [items], each a translation with the language it
/// found, as the texts of [count] asked for.
List<String> _listed(
  String by,
  Iterable<(Object?, Object?)> items,
  int count,
  String target,
) {
  final out = [
    for (final (text, language) in items)
      '${language ?? ''}'.isNotEmpty &&
              baseLanguage('$language') == baseLanguage(target)
          ? ''
          : '${text ?? ''}'.trim(),
  ];
  if (out.length != count) {
    throw TranslateFailure(by, 'error', detail: 'lines missing');
  }
  return out;
}

List<String> parseDeeplMany(Object? json, int count, String target) => _listed(
  'deepl',
  [
    for (final t
        in ((json as Map?)?['translations'] as List? ?? const [])
            .whereType<Map>())
      (t['text'], t['detected_source_language']),
  ],
  count,
  target,
);

Future<List<String>> deeplMany(
  List<String> texts,
  String target, {
  required String key,
  String source = '',
}) async => parseDeeplMany(
  await _post(
    'deepl',
    deeplEndpoint(key),
    {'Authorization': 'DeepL-Auth-Key ${key.trim()}'},
    {...deeplRequest('', target, source: source), 'text': texts},
    timeout: const Duration(seconds: 25),
  ),
  texts.length,
  target,
);

List<String> parseAzureMany(Object? json, int count, String target) => _listed(
  'azure',
  [
    for (final item in (json as List? ?? const []).whereType<Map>())
      (
        (item['translations'] as List?)?.whereType<Map>().firstOrNull?['text'],
        (item['detectedLanguage'] as Map?)?['language'],
      ),
  ],
  count,
  target,
);

Future<List<String>> azureMany(
  List<String> texts,
  String target, {
  required String key,
  String region = '',
  String source = '',
}) async => parseAzureMany(
  await _post(
    'azure',
    Uri.https(_azure, '/translate', {
      'api-version': '3.0',
      'to': target,
      if (source.isNotEmpty) 'from': baseLanguage(source),
    }),
    _azureHeaders(key, region),
    [
      for (final text in texts) {'Text': text},
    ],
    timeout: const Duration(seconds: 25),
  ),
  texts.length,
  target,
);
