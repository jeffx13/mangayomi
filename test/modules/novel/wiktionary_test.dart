import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/book_reader/wiktionary.dart';

/// A form-of definition as the definition API writes it.
String formOf(String what, String base, {String lang = 'en'}) =>
    '<span class="form-of-definition use-with-mention">$what '
    '<span class="form-of-definition-link"><i class="Latn mention" '
    'lang="$lang"><a rel="mw:WikiLink" href="/wiki/$base#English" '
    'title="$base">$base</a></i></span></span>';

Map<String, dynamic> entry(String language, String part, List<String> defs) => {
  'partOfSpeech': part,
  'language': language,
  'definitions': [
    for (final d in defs) {'definition': d},
  ],
};

void main() {
  test('an inflected form names its base word instead of a meaning', () {
    final d = parseDefinitions('walked', {
      'en': [
        entry('English', 'Verb', [
          formOf('simple past and past participle of', 'walk'),
        ]),
      ],
    }, 'en-US');
    expect(d.senses, isEmpty);
    expect(d.forms.single.base, 'walk');
    expect(d.forms.single.note, 'simple past and past participle of walk');
  });

  test("a word's own meanings stay, and each base word is listed once", () {
    final d = parseDefinitions('better', {
      'other': [
        entry('Middle English', 'Adjective', [
          formOf('alternative form of', 'bettre', lang: 'enm'),
        ]),
      ],
      'en': [
        entry('English', 'Adjective', [
          formOf('comparative degree of', 'good'),
          'Greater in <a href="/wiki/amount">amount</a> or quantity',
        ]),
        entry('English', 'Adverb', [formOf('comparative form of', 'well')]),
        entry('English', 'Noun', [formOf('comparative degree of', 'good')]),
      ],
    }, 'en');
    // The book's language first, though the API listed another before it.
    expect(
      [for (final s in d.senses) '${s.language} ${s.part}'],
      ['English Adjective', 'Middle English Adjective'],
    );
    expect(d.senses.first.meanings, ['Greater in amount or quantity']);
    // Another language's forms stay as meanings: only the first is followed.
    expect(d.senses.last.meanings, ['alternative form of bettre']);
    expect([for (final f in d.forms) f.base], ['good', 'well']);
  });

  test('what to look up when a selection has no entry', () {
    expect(partsToLookUp('银行家'), ['银', '行', '家']);
    expect(partsToLookUp("the hare's den"), ['the', "hare's", 'den']);
    expect(partsToLookUp('xyzzy'), isEmpty);
  });
}
