import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/book_reader/translations.dart';

/// Google's answer for "coaches" into Chinese, as it came on 2026-12-13
/// (debug fields left out).
const coaches = {
  'sentences': [
    {'trans': '教练', 'orig': 'coaches', 'backend': 3},
    {'translit': 'Jiàoliàn'},
  ],
  'dict': [
    {
      'pos': 'noun',
      'terms': ['教练', '长途汽车', '教练员', '客车', '舆'],
      'entry': [
        {
          'word': '教练',
          'reverse_translation': ['coach', 'instructor'],
          'score': 0.3736727,
        },
        {
          'word': '长途汽车',
          'reverse_translation': ['coach'],
          'score': 0.031646587,
        },
        {
          'word': '客车',
          'reverse_translation': ['bus', 'coach'],
          'score': 0.012786376,
        },
      ],
      'base_form': 'coach',
      'pos_enum': 1,
    },
    {
      'pos': 'verb',
      'terms': ['辅导'],
      'entry': [
        {
          'word': '辅导',
          'reverse_translation': ['coach', 'tutor', 'give advise'],
          'score': 0.03817307,
        },
      ],
      'base_form': 'coach',
      'pos_enum': 2,
    },
  ],
  'src': 'en',
};

String row(String language, String terms) => '<li>$language: $terms</li>';

String cmn(String hant, String hans, String tr) =>
    '<span class="Hant" lang="cmn"><a>$hant</a></span>'
    '<span class="Zsym mention"><span> </span>/ </span>'
    '<span class="Hans" lang="cmn"><a>$hans</a></span>'
    '<span class="tpos"><span> </span><a class="extiw">(zh)</a></span> '
    '<span class="mention-gloss-paren">(</span>'
    '<span lang="cmn-Latn" class="tr Latn">$tr</span>'
    '<span class="mention-gloss-paren">)</span>';

String ja(String term, String tr) =>
    '<span class="Jpan" lang="ja"><a>$term</a></span> '
    '<span class="mention-gloss-paren">(</span><span class="tr">$tr</span>'
    '<span class="mention-gloss-paren">)</span>';

String table(String gloss, List<String> rows) =>
    '<div class="NavFrame"><div class="NavHead">$gloss</div>'
    '<div class="NavContent"><table class="translations" data-gloss="$gloss">'
    '<tbody><tr><td><ul>${rows.join()}</ul></td></tr></tbody></table></div></div>';

/// The REST API's page HTML for "coach", trimmed: sections nest as Parsoid
/// writes them.
final coachPage =
    '<section><h2 id="English">English</h2>'
    '<section><h3 id="Noun">Noun</h3><p>coach (plural coaches)</p>'
    '<section><h4 id="Translations">Translations</h4>'
    '${table('wheeled vehicle drawn by horse power', [row('Chinese', '<dl><dd>Mandarin: ${cmn('馬車', '马车', 'mǎchē')}</dd></dl>'), row('Japanese', ja('馬車', 'ばしゃ, basha'))])}'
    '${table('trainer', [row('Chinese', '<dl><dd>Mandarin: ${cmn('教練', '教练', 'jiàoliàn')}</dd></dl>'), row('French', '<span class="Latn" lang="fr"><a>entraîneur</a></span> <span class="gender"><abbr>m</abbr></span>'), row('Japanese', '${ja('コーチ', 'kōchi')}, ${ja('トレーナー', 'torēnā')}')])}'
    '${table('Translations to be checked', [row('Chinese', '<dl><dd>Mandarin: ${cmn('長途車', '长途车', 'chángtúchē')}</dd></dl>')])}'
    '</section></section>'
    '<section><h3 id="Verb">Verb</h3>'
    '<section><h4 id="Translations_2">Translations</h4>'
    '${table('instruct', [row('Chinese', '<dl><dd>Mandarin: ${cmn('輔導', '辅导', 'fǔdǎo')}</dd></dl>')])}'
    '</section></section></section>';

const coachesPage =
    '<section><h2 id="English">English</h2><section><h3 id="Noun">Noun</h3>'
    '<ol><li><span class="form-of-definition use-with-mention">plural of '
    '<span class="form-of-definition-link"><i class="Latn mention" lang="en">'
    '<a rel="mw:WikiLink" href="./coach#English" title="coach">coach</a></i>'
    '</span></span></li></ol></section></section>';

void main() {
  group('Google', () {
    test('a word comes with its candidates, by part of speech', () {
      final t = parseGoogle(coaches);
      expect(t.text, '教练');
      expect(t.reading, 'Jiàoliàn');
      expect(t.source, 'en');
      expect(t.base, 'coach');
      expect(t.parts.map((p) => p.part), ['noun', 'verb']);
      expect(t.parts.first.terms.map((c) => c.term), ['教练', '长途汽车', '客车']);
      expect(t.parts.first.terms[2].back, ['bus', 'coach']);
    });

    test('a sentence is joined back together, with no dictionary', () {
      final t = parseGoogle({
        'sentences': [
          {'trans': '他们坐上了车。', 'orig': 'They boarded. '},
          {'trans': '车开了。', 'orig': 'It left.'},
        ],
        'src': 'en',
      });
      expect(t.text, '他们坐上了车。车开了。');
      expect(t.reading, isNull);
      expect(t.parts, isEmpty);
    });

    test('Chinese is asked for by script', () {
      expect(googleLanguage('zh-Hans'), 'zh-CN');
      expect(googleLanguage('zh-Hant'), 'zh-TW');
      expect(googleLanguage('ja'), 'ja');
    });
  });

  group('Wiktionary', () {
    test('translations come by meaning, under their part of speech', () {
      final page = parseWiktionaryPage(coachPage, 'zh-Hans');
      expect(page.base, isNull);
      expect(page.groups.map((g) => (g.part, g.gloss)), [
        ('Noun', 'wheeled vehicle drawn by horse power'),
        ('Noun', 'trainer'),
        ('Verb', 'instruct'),
      ]);
      expect(page.groups[1].terms.single.term, '教练');
      expect(page.groups[1].terms.single.reading, 'jiàoliàn');
    });

    test('traditional Chinese reads the same transliteration', () {
      final page = parseWiktionaryPage(coachPage, 'zh-Hant');
      expect(page.groups.first.terms.single, (
        term: '馬車',
        reading: 'mǎchē',
        back: const <String>[],
      ));
    });

    test('each Japanese term keeps its own reading', () {
      final terms = parseWiktionaryPage(coachPage, 'ja').groups[1].terms;
      expect(terms.map((t) => (t.term, t.reading)), [
        ('コーチ', 'kōchi'),
        ('トレーナー', 'torēnā'),
      ]);
    });

    test('a language with no transliteration has none', () {
      final groups = parseWiktionaryPage(coachPage, 'fr').groups;
      expect(groups.single.terms.single.term, 'entraîneur');
      expect(groups.single.terms.single.reading, isNull);
    });

    test('a language the tables lack gives nothing; English is not asked', () {
      expect(parseWiktionaryPage(coachPage, 'ko').groups, isEmpty);
      expect(parseWiktionaryPage(coachPage, 'en').groups, isEmpty);
    });

    test('an inflected form names the word it comes from', () {
      final page = parseWiktionaryPage(coachesPage, 'zh-Hans');
      expect(page.groups, isEmpty);
      expect(page.base, 'coach');
    });
  });
}
