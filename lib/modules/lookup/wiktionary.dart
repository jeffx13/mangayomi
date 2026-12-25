// English Wiktionary covers every language in English. Pure Dart, so the
// parsing runs in VM tests.
import 'dart:convert';
import 'dart:isolate';

import 'package:html/parser.dart' show parseFragment;
import 'package:mangayomi/modules/lookup/lookup_http.dart';

void trimCache(Map<Object, Object?> cache, [int size = 200]) {
  while (cache.length > size) {
    cache.remove(cache.keys.first);
  }
}

/// [lang] is Wiktionary's code for [language].
typedef Sense = ({
  String word,
  String lang,
  String language,
  String part,
  List<String> meanings,
});

/// [note] says how ("simple past of walk"), [base] is that word.
typedef WordForm = ({String note, String base, String lang});

typedef Definitions = ({List<Sense> senses, List<WordForm> forms});

/// The language subtag: `en` for `en-US`.
String baseLanguage(String lang) =>
    lang.split(RegExp('[-_]')).first.toLowerCase();

bool isTraditionalChinese(String tag) =>
    RegExp('hant|tw|hk|mo', caseSensitive: false).hasMatch(tag);

/// `en` for `eng` or `en-GB`.
String bookLanguage(String lang) {
  final base = baseLanguage(lang.trim());
  return switch (base) {
    'eng' => 'en',
    'zho' || 'chi' => 'zh',
    'jpn' => 'ja',
    'kor' => 'ko',
    'fra' || 'fre' => 'fr',
    'deu' || 'ger' => 'de',
    'spa' => 'es',
    'ita' => 'it',
    'rus' => 'ru',
    'por' => 'pt',
    'und' => '',
    _ => base,
  };
}

/// In [lang], which comes first, a meaning that only names the base word
/// becomes a [WordForm].
Definitions parseDefinitions(
  String word,
  Map<String, dynamic> json,
  String lang,
) {
  final want = baseLanguage(lang);
  final listed = [
    for (final MapEntry(:key, :value) in json.entries)
      if (value is List) key,
  ];
  final keys = [
    ...listed.where((k) => k == want),
    ...listed.where((k) => k != want),
  ];
  final senses = <Sense>[];
  final forms = <WordForm>[];
  for (final key in keys) {
    for (final entry in (json[key] as List).whereType<Map>()) {
      final meanings = <String>[];
      for (final d
          in (entry['definitions'] as List? ?? const []).whereType<Map>()) {
        final html = parseFragment('${d['definition'] ?? ''}');
        final text = (html.text ?? '').replaceAll(RegExp(r'\s+'), ' ').trim();
        if (text.isEmpty) continue;
        final base = html
            .querySelector('.form-of-definition-link a[title]')
            ?.attributes['title']
            ?.split('#')
            .first
            .trim();
        if (key == keys.first && base != null && base.isNotEmpty) {
          if (base != word && !forms.any((f) => f.base == base)) {
            forms.add((note: text, base: base, lang: key));
          }
          if (base != word) continue;
        }
        meanings.add(text);
      }
      if (meanings.isEmpty) continue;
      senses.add((
        word: word,
        lang: key,
        language: '${entry['language'] ?? key}',
        part: '${entry['partOfSpeech'] ?? ''}',
        meanings: meanings,
      ));
    }
  }
  return (senses: senses, forms: forms);
}

/// For a selection without an entry: its Chinese characters or its words.
List<String> partsToLookUp(String text) {
  final han = RegExp(r'\p{Script=Han}', unicode: true);
  final parts = han.hasMatch(text)
      ? han.allMatches(text).map((m) => m[0]!)
      : text
            .split(RegExp(r'[^\p{L}\p{M}\p{N}\x27-]+', unicode: true))
            .where((w) => w.length > 1);
  final out = parts.toSet().toList();
  return out.length == 1 && out.single == text
      ? const []
      : out.take(10).toList();
}

/// Wikimedia's robot policy refuses a script that passes as a browser.
const _wikimediaAgent = 'EbookReader/1.0 (word lookups)';

/// Tries the lowercase form when the word as written has no page; null when
/// neither has one. Failures are not cached.
Future<String?> wiktionary(
  String path,
  String word,
  Map<String, Future<String?>> cache,
) {
  final known = cache[word];
  if (known != null) return known;
  Future<String?> get(String w) => lookupGet(
    Uri.https(
      'en.wiktionary.org',
      '/api/rest_v1/page/$path/${Uri.encodeComponent(w)}',
      {'redirect': 'true'},
    ),
    headers: {'User-Agent': _wikimediaAgent},
  );
  final page = () async {
    final page = await get(word);
    if (page != null || word == word.toLowerCase()) return page;
    return get(word.toLowerCase());
  }();
  cache[word] = page;
  // Some pages run to hundreds of kilobytes.
  trimCache(cache, 30);
  page.catchError((Object _) {
    cache.remove(word);
    return null;
  });
  return page;
}

final _definitions = <String, Future<String?>>{};

/// Off the UI isolate: some words have hundreds of kilobytes of markup.
Future<Definitions?> _parsed(String word, String lang) async {
  final body = await wiktionary('definition', word, _definitions);
  if (body == null) return null;
  return Isolate.run(
    () =>
        parseDefinitions(word, jsonDecode(body) as Map<String, dynamic>, lang),
  );
}

/// With the words it is a form of (two at most) in the same language.
Future<Definitions> define(String word, String lang) async {
  final own = await _parsed(word, lang);
  if (own == null) return (senses: <Sense>[], forms: <WordForm>[]);
  final forms = own.forms.take(2).toList();
  final bases = await Future.wait([
    for (final form in forms)
      _parsed(form.base, form.lang).then(
        (p) => [...?p?.senses.where((s) => s.lang == form.lang)],
        onError: (Object _) => <Sense>[],
      ),
  ]);
  // Its own meanings in that language, then the base words', then the rest.
  final key = forms.isEmpty ? null : forms.first.lang;
  return (
    senses: [
      ...own.senses.where((s) => s.lang == key),
      for (final b in bases) ...b,
      ...own.senses.where((s) => s.lang != key),
    ],
    forms: forms,
  );
}
