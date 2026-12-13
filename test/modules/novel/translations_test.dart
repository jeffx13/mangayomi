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
}
