// The book reader's Define: English Wiktionary's definitions, which cover
// every language in English, with an inflected form ("walked") followed to
// the word it comes from ("walk"). Pure Dart, so the parsing runs in VM tests.
import 'dart:convert';
import 'dart:io';

import 'package:html/parser.dart' show parseFragment;
import 'package:http/http.dart' as http;

/// One entry of a word: its part of speech and what it means. [lang] is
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

/// The language part of a tag: `en` of `en-US`.
String baseLanguage(String lang) =>
    lang.split(RegExp('[-_]')).first.toLowerCase();

/// [json], the definition API's answer for [word], read with the book's
/// [lang] first. In the first language, a meaning that only names the word
/// this one is a form of becomes a [WordForm] instead.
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

/// What to offer when the selection has no entry: each Chinese character
/// of it, or each word of a phrase.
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

final _pages = <String, Future<Map<String, dynamic>?>>{};

/// The definition API's answer for [word], or null when Wiktionary has no
/// page for it, nor for it in lower case.
Future<Map<String, dynamic>?> _page(String word) => _pages[word] ??=
    () async {
      Future<http.Response> get(String w) => http
          .get(
            Uri.https(
              'en.wiktionary.org',
              '/api/rest_v1/page/definition/${Uri.encodeComponent(w)}',
              {'redirect': 'true'},
            ),
            headers: {
              'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
            },
          )
          .timeout(const Duration(seconds: 12));
      var response = await get(word);
      if (response.statusCode == 404 && word != word.toLowerCase()) {
        response = await get(word.toLowerCase());
      }
      if (response.statusCode == 404) return null;
      if (response.statusCode != 200) {
        throw HttpException('Wiktionary: ${response.statusCode}');
      }
      return jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    }().catchError((Object e) {
      _pages.remove(word); // a failure is tried again
      throw e;
    });

/// [word]'s definitions, and after its own, those of the words it is a form
/// of (two at most) in the same language.
Future<Definitions> define(String word, String lang) async {
  final page = await _page(word);
  if (page == null) return (senses: <Sense>[], forms: <WordForm>[]);
  final own = parseDefinitions(word, page, lang);
  final forms = own.forms.take(2).toList();
  final bases = await Future.wait([
    for (final form in forms)
      _page(form.base).then(
        (p) => p == null
            ? <Sense>[]
            : parseDefinitions(
                form.base,
                p,
                form.lang,
              ).senses.where((s) => s.lang == form.lang).toList(),
        onError: (Object _) => <Sense>[],
      ),
  ]);
  // its own meanings in that language, the base words', then the rest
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
