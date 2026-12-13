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

/// What [f] throws, if anything.
Object? thrown(Object? Function() f) {
  try {
    f();
  } catch (e) {
    return e;
  }
  return null;
}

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

  group('DeepL', () {
    test('a free key goes to the free API, with the sentence as context', () {
      expect(
        '${deeplEndpoint('k:fx ')}',
        'https://api-free.deepl.com/v2/translate',
      );
      expect('${deeplEndpoint('k')}', 'https://api.deepl.com/v2/translate');
      expect(
        deeplRequest(
          'took off',
          'zh-Hans',
          source: 'en-GB',
          context: 'The plane took off.',
        ),
        {
          'text': ['took off'],
          'target_lang': 'ZH-HANS',
          'source_lang': 'EN',
          'context': 'The plane took off.',
        },
      );
    });

    test('its answer, and an empty one', () {
      final t = parseDeepl({
        'translations': [
          {'detected_source_language': 'EN', 'text': '起飞'},
        ],
      });
      expect((t.text, t.by, t.source), ('起飞', 'deepl', 'en'));
      expect(
        thrown(() => parseDeepl({'translations': []})),
        isA<TranslateFailure>(),
      );
    });
  });

  group('Microsoft', () {
    test("the alignment finds the selection's words in the sentence", () {
      final t = parseAzure(
        [
          {
            'detectedLanguage': {'language': 'en', 'score': 1.0},
            'translations': [
              {
                'text': '飞机中午起飞了。',
                'to': 'zh-Hans',
                'alignment': {'proj': '0:2-0:1 4:8-2:2 10:13-4:5 15:16-6:6'},
              },
            ],
          },
        ],
        'The plane took off at noon.',
        at: (10, 18),
      );
      expect((t.text, t.word, t.source), ('飞机中午起飞了。', '起飞了', 'en'));
    });

    test("the dictionary's translations, by part of speech", () {
      final parts = parseAzureLookup([
        {
          'normalizedSource': 'coach',
          'translations': [
            {
              'displayTarget': '教练',
              'posTag': 'NOUN',
              'backTranslations': [
                {'displayText': 'coach'},
                {'displayText': 'trainer'},
              ],
            },
            {'displayTarget': '辅导', 'posTag': 'VERB'},
            {'displayTarget': '客车', 'posTag': 'NOUN'},
          ],
        },
      ]);
      expect(parts.map((p) => p.part), ['noun', 'verb']);
      expect(parts.first.terms.map((c) => c.term), ['教练', '客车']);
      expect(parts.first.terms.first.back, ['coach', 'trainer']);
    });
  });

  group('AI model', () {
    test('any OpenAI-compatible address', () {
      expect(
        '${aiEndpoint('https://api.openai.com/v1/')}',
        'https://api.openai.com/v1/chat/completions',
      );
      expect(
        '${aiEndpoint('http://localhost:11434/v1/chat/completions')}',
        'http://localhost:11434/v1/chat/completions',
      );
      final body = aiRequest(
        'gpt-x ',
        'took off',
        'zh-Hans',
        sentence: 'It took off.',
      );
      expect(body['model'], 'gpt-x');
      expect('${body['messages']}', contains('Simplified Chinese'));
      expect('${body['messages']}', contains('"It took off."'));
    });

    test('one reply gives the word, its meanings, the sentence and its sense', () {
      final t = parseAi({
        'choices': [
          {
            'message': {
              'content':
                  '```json\n{"word": "起飞", "meanings": [{"pos": "verb", '
                  '"terms": ["起飞", "脱下", ""]}, {"pos": "noun", "terms": []}], '
                  '"sentence": "它起飞了。", "here": "飞机离开地面"}\n```',
            },
          },
        ],
      }, word: true);
      expect((t.word, t.sentence, t.here), ('起飞', '它起飞了。', '飞机离开地面'));
      expect(t.parts.map((p) => p.part), ['verb']);
      expect(t.parts.single.terms.map((c) => c.term), ['起飞', '脱下']);
      expect(
        thrown(
          () => parseAi({
            'choices': [
              {
                'message': {'content': 'Sorry, I cannot help.'},
              },
            ],
          }, word: false),
        ),
        isA<TranslateFailure>(),
      );
    });
  });

  test('a refusal says why: no key, a used-up quota, or the error', () {
    String kind(String by, int status) => failureOfStatus(by, status).kind;
    expect(kind('deepl', 456), 'quota');
    expect(kind('azure', 403), 'quota');
    expect(kind('deepl', 403), 'auth');
    expect(kind('ai', 401), 'auth');
    expect(kind('google', 429), 'quota');
    expect(failureOfStatus('ai', 500, 'oops').detail, 'HTTP 500 oops');
  });

  test("the book's language only when the text's script agrees", () {
    expect(sourceLanguage('en-US', 'hello'), 'en');
    expect(sourceLanguage('eng', 'word'), 'en');
    expect(sourceLanguage('zh', '你好'), 'zh');
    // A book that says English but quotes Chinese: detect it.
    expect(sourceLanguage('en', '你好'), '');
    expect(sourceLanguage('zh-CN', 'hello'), '');
    expect(sourceLanguage('und', 'x'), '');
  });

  group("the word's translation in its sentence's", () {
    final parts = <CandidateGroup>[
      (
        part: 'noun',
        terms: [
          (term: '教练', back: const <String>[]),
          (term: '客车', back: const <String>[]),
        ],
      ),
      (part: 'verb', terms: [(term: '辅导', back: const <String>[])]),
    ];

    test("the translator's own word first, else the longest candidate", () {
      expect(findTranslation('他们坐客车去。', parts, words: ['坐客车']), (2, 5));
      expect(findTranslation('他们坐客车去。', parts, words: [null, '没有']), (3, 5));
      expect(findTranslation('他们走路去。', parts), isNull);
    });

    test("the candidate the sentence uses goes first, with its group", () {
      final ordered = sentenceFirst(parts, '他辅导学生。');
      expect(ordered.map((p) => p.part), ['verb', 'noun']);
      expect(sentenceFirst(parts, '他们坐客车去。').first.terms.map((c) => c.term), [
        '客车',
        '教练',
      ]);
      expect(sentenceFirst(parts, ''), same(parts));
    });
  });
}
