// The book reader's Define: English Wiktionary's definitions, which cover
// every language in English, following an inflected form ("walked") to its
// base word ("walk"). Pure Dart, so the parsing runs in VM tests.
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:html/parser.dart' show parseFragment;
import 'package:http/http.dart' as http;

/// One client for all lookups, so connections are reused.
final lookupClient = http.Client();

/// A lookup the server answered with an error [status].
class LookupStatusException extends HttpException {
  LookupStatusException(this.status, String host) : super('$host: $status');
  final int status;
}

/// Where a page sent [lookupGet] when it was told not to follow.
class LookupRedirect implements Exception {
  const LookupRedirect(this.to);
  final Uri to;
}

/// The body at [uri], or null on 404. Pages over a few megabytes are
/// refused, since parsing them would take seconds. Without
/// [followRedirects], a redirect throws [LookupRedirect].
Future<String?> lookupGet(
  Uri uri, {
  Map<String, String>? headers,
  bool followRedirects = true,
}) async {
  final request = http.Request('GET', uri)
    ..followRedirects = followRedirects
    ..headers.addAll({
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
      ...?headers,
    });
  final response = await lookupClient
      .send(request)
      .then(http.Response.fromStream)
      .timeout(const Duration(seconds: 12));
  if (!followRedirects && response.isRedirect) {
    throw LookupRedirect(uri.resolve(response.headers['location'] ?? ''));
  }
  if (response.statusCode == 404) return null;
  if (response.statusCode != 200) {
    throw LookupStatusException(response.statusCode, uri.host);
  }
  if (response.bodyBytes.length > 4 << 20) {
    throw HttpException('${uri.host}: too large');
  }
  return utf8.decode(response.bodyBytes);
}

/// Trims [cache] to its newest [size] entries.
void trimCache(Map<Object, Object?> cache, [int size = 200]) {
  while (cache.length > size) {
    cache.remove(cache.keys.first);
  }
}

/// One entry for a word: its part of speech and meanings. [lang] is
/// Wiktionary's code for [language].
typedef Sense = ({
  String word,
  String lang,
  String language,
  String part,
  List<String> meanings,
});

/// A word this one is an inflection of: [note] says how ("simple past of
/// walk"), [base] is that word.
typedef WordForm = ({String note, String base, String lang});

typedef Definitions = ({List<Sense> senses, List<WordForm> forms});

/// The language subtag: `en` for `en-US`.
String baseLanguage(String lang) =>
    lang.split(RegExp('[-_]')).first.toLowerCase();

/// The two-letter code for a book's language tag: `en` for `eng` or
/// `en-GB`.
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

/// Parses the definition API's response [json] for [word], with the book's
/// [lang] first. In that first language, a meaning that only names the word
/// this is a form of becomes a [WordForm].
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

/// What to offer when the selection has no entry: each of its Chinese
/// characters, or each word of a phrase.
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

/// What Wikimedia is told: its robot policy asks a script to say what it is
/// rather than pass as a browser, and refuses one that does.
const _wikimediaAgent = 'EbookReader/1.0 (word lookups)';

/// Fetches [path] of Wiktionary's REST API for [word], or for its lowercase
/// form when the word as written has no page; null when neither has one.
/// Answers are cached; failures are retried next time.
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

/// Parses [word]'s definitions off the UI isolate: some words have hundreds
/// of kilobytes of markup.
Future<Definitions?> _parsed(String word, String lang) async {
  final body = await wiktionary('definition', word, _definitions);
  if (body == null) return null;
  return Isolate.run(
    () =>
        parseDefinitions(word, jsonDecode(body) as Map<String, dynamic>, lang),
  );
}

/// [word]'s definitions, followed by those of the words it is a form of
/// (two at most) in the same language.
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
