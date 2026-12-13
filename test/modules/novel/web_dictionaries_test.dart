// The web dictionaries' parsers, on their own pages trimmed to what the
// parsers read (dev/trim_page.py), as the sites served them in 2026-12.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/book_reader/dictionary.dart';
import 'package:mangayomi/modules/novel/book_reader/web_dictionaries.dart';

String page(String name) =>
    File('test/modules/novel/fixtures/$name.html').readAsStringSync();

/// The first sense of [e], as one line.
String first(WordEntry e) {
  final s = e.senses.first;
  return [
    s.part,
    s.meaning,
    s.definition,
    s.guide,
    s.level,
    s.example ?? '',
    s.exampleMeaning ?? '',
  ].join(' | ');
}

void main() {
  test('Cambridge: guidewords, levels and examples, for the base word', () {
    final e = parseCambridge(page('cambridge-coaches'), 'coaches')!;
    expect(
      (e.word, e.base, e.uk, e.us),
      ('coaches', 'coach', 'kəʊtʃ', 'koʊtʃ'),
    );
    expect(e.senses, hasLength(9));
    expect(
      first(e),
      'n. |  | someone whose job is to teach people to improve at a sport, '
      'skill, or school subject | TEACHER | B1 | a tennis/maths coach | ',
    );
    expect(e.audio(), endsWith('.mp3'));
    expect(e.audio(us: true), contains('us_pron'));
  });

  test('Cambridge: a phrasal verb', () {
    final e = parseCambridge(page('cambridge-took-off'), 'took off')!;
    expect(e.base, 'take off');
    expect(e.senses.map((s) => s.guide).take(3), ['REMOVE', 'NOT WORK', 'FLY']);
    expect(e.senses.every((s) => s.part == 'phr. v.'), isTrue);
  });

  test('Cambridge English–Chinese: Chinese with each sense and example', () {
    final e = parseCambridge(
      page('cambridge-zh-perceive'),
      'perceive',
      chinese: true,
    )!;
    expect(e.source, 'cambridge-zh');
    expect(e.bilingual, isTrue);
    expect(
      first(e),
      'v. | 认为；看待；视为 | to come to an opinion about something, or have '
      'a belief about something | BELIEVE | C1 | How do the French perceive '
      'the British? | 法国人是如何看待英国人的？',
    );
  });

  test("Oxford Learner's: senses, and the next entry of the same word", () {
    final e = parseOxford(page('oxford-coaches'), 'coaches')!;
    expect((e.base, e.uk), ('coach', 'kəʊtʃ'));
    expect(e.senses, hasLength(7));
    expect(
      first(e),
      'n. |  | a person who trains a person or team in sport |  | A2 | '
      'the head/assistant coach | ',
    );
    expect(
      '${oxfordNext(page('oxford-coaches'))}',
      'https://www.oxfordlearnersdictionaries.com/definition/english/coach_2',
    );
    final phrase = parseOxford(page('oxford-took-off'), 'took off')!;
    expect(phrase.base, 'take off');
    expect(
      phrase.senses.first.definition,
      'to leave the ground and begin to fly',
    );
  });

  test('Longman: signposts as guides; an inflection finds no entry', () {
    final e = parseLongman(page('longman-coach'), 'coach')!;
    expect((e.uk, e.us), ('kəʊtʃ', 'koʊtʃ'));
    expect(e.senses.map((s) => s.guide).take(3), [
      'sport',
      'help for exam',
      'bus',
    ]);
    expect(parseLongman(page('longman-coaches'), 'coaches'), isNull);
  });

  test('Longman: an entry that only names its word', () {
    const html =
        '<div class="dictentry"><div class="ldoceEntry"><span class="Head">'
        '<span class="HWD">took</span><span class="POS">verb</span></span>'
        '<span class="Sense"><span class="DEF">the past tense of take</span>'
        '</span></div></div>';
    final e = parseLongman(html, 'took')!;
    expect((e.base, e.form), ('take', 'p'));
  });

  test('Longman: a stress pattern is no American pronunciation', () {
    const html =
        '<div class="dictentry"><div class="ldoceEntry"><span class="Head">'
        '<span class="HWD">ice cream</span><span class="PRON">ˌaɪs ˈkriːm</span>'
        '<span class="AMEVARPRON">\$ ˈ. .</span><span class="POS">noun</span>'
        '</span><span class="Sense"><span class="DEF">a frozen sweet food'
        '</span></span></div></div>';
    final e = parseLongman(html, 'ice cream')!;
    expect((e.uk, e.us), ('ˌaɪs ˈkriːm', null));
  });

  test('Vocabulary.com: its blurb and senses', () {
    final e = parseVocabulary(page('vocabulary-perceive'), 'perceive')!;
    expect(e.blurb, startsWith('When we perceive something, we become aware'));
    expect(e.senses.map((s) => s.definition), [
      'become aware of through the senses',
      'become conscious of',
      'look on as or consider',
    ]);
  });

  test('Bing: its advanced English–Chinese senses; no result is no entry', () {
    final e = parseBing(page('bing-perceive'), 'perceive')!;
    expect(e.uk, 'pə(r)ˈsiːv');
    expect(
      first(e),
      'v. | 注意到；意识到；察觉到 | to notice or become aware of sth |  |  | '
      'I perceived a change in his behaviour. | 我注意到他举止有些改变。',
    );
    expect(parseBing(page('bing-coaches'), 'coaches')!.base, 'coach');
    expect(parseBing(page('bing-cyclers'), 'cyclers'), isNull);
  });

  test("Google's definitions: glosses, examples and synonyms", () {
    // The shape of translate_a/single's dt=md (2026-12, ledger r0336 on).
    final e = parseGoogleDefinitions('coaches', {
      'definitions': [
        {
          'pos': 'noun',
          'base_form': 'coach',
          'entry': [
            {
              'gloss': 'a comfortable <b>bus</b> for longer journeys.',
              'definition_id': 'm_en_gbus0198890.006',
            },
            {'gloss': 'an athletic instructor or trainer.', 'example': ''},
          ],
        },
        {
          'pos': 'verb',
          'entry': [
            {
              'gloss': 'train or instruct (a team or player).',
              'example': 'he coached the team for ten years',
            },
          ],
        },
      ],
      'examples': {
        'example': [
          {
            'text': 'we went to Paris by <b>coach</b>',
            'definition_id': 'm_en_gbus0198890.006',
          },
        ],
      },
      'synsets': [
        {
          'pos': 'noun',
          'entry': [
            {
              'synonym': ['bus', 'minibus', 'bus'],
            },
          ],
        },
      ],
    })!;
    expect((e.source, e.base), ('google', 'coach'));
    expect(
      first(e),
      'n. |  | a comfortable bus for longer journeys. |  |  | '
      'we went to Paris by coach | ',
    );
    expect(e.senses.map((s) => s.part), ['n.', 'n.', 'v.']);
    expect(e.senses[2].example, 'he coached the team for ten years');
    expect(e.synonyms, ['bus', 'minibus']);
    expect(parseGoogleDefinitions('xyzzy', {}), isNull);
  });
}
