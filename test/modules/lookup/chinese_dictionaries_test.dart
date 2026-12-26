import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/modules/lookup/chinese_dictionaries.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';

import 'dictionary_fixtures.dart';

void main() {
  test("the Standard Dictionary's entry has the English under it", () {
    final entry = parseYoudaoChinese('投靠', touKao)['guifan']!;
    expect(entry.reading, 'tóukào');
    final sense = entry.senses.single;
    expect((sense.part, sense.definition), ('动词', '投奔依靠'));
    expect(sense.example, '投靠亲戚');
    expect(entry.english, [
      'go and seek refuge with sb.',
      'give oneself up to; surrender to',
    ]);
  });

  test('a character says which of its readings has each sense', () {
    final entry = parseYoudaoChinese('重', zhong)['guifan']!;
    expect(entry.reading, 'chóng, zhòng');
    expect(entry.senses.map((s) => (s.part, s.definition)), [
      ('chóng 动词', '重叠；重复'),
      ('chóng 动词', '层'),
      ('zhòng 形容词', '〈文〉重要'),
    ]);
  });

  test('a word in English, from the long dictionary or the short list', () {
    final long = parseYoudaoChinese('投靠', touKao)['hanying']!;
    expect(long.reading, 'tóu kào');
    expect(long.senses.first.definition, '（前去依靠别人）go and seek refuge with sb.');
    expect(long.senses.first.example, '投靠父亲的一个朋友');
    final short = parseYoudaoChinese('T恤', tShirt);
    expect(short.keys, ['hanying', 'baike']);
    expect(short['hanying']!.senses.single.definition, 'T-shirt');
    expect(short['baike']!.blurb, startsWith('T恤衫'));
  });

  test(
    "MoeDict is asked in traditional characters and answers in the word's",
    () {
      final asked = <String>[];
      Future<String> script(String text, {required bool traditional}) async =>
          traditional
          ? text.replaceAll('东厂', '東廠')
          : text.replaceAll('東廠', '东厂').replaceAll('專', '专');
      return http.runWithClient(
        () async {
          expect(lookupClient, isA<MockClient>());
          final entry = (await moedict('东厂', script))!;
          expect(asked, ['/a/東廠.json']);
          expect(entry.reading, 'dōng chǎng');
          expect(entry.senses.single.part, '名词');
          expect(entry.senses.single.definition, startsWith('明朝時，专由宦官'));
          expect(entry.senses.single.example, '《明史》：「东厂之設。」');
          expect(entry.english, ['Eastern Depot']);
          // A traditional word keeps its characters.
          final kept = (await moedict('東廠', script))!;
          expect(kept.senses.single.example, contains('東廠'));
        },
        () => MockClient((r) async {
          asked.add(Uri.decodeFull(r.url.path));
          return http.Response(
            jsonEncode(dongChang),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
    },
  );

  test('a word in Chinese characters is Chinese but in a Japanese book', () {
    for (final lang in ['zh', 'zh-TW', '', 'en', 'chi']) {
      expect(isChinese(lang, '布衣'), isTrue, reason: lang);
    }
    expect(isChinese('zh', 'T恤'), isTrue);
    for (final (lang, word) in [
      ('ja', '布衣'),
      ('jpn', '布衣'),
      ('zh', 'お寺'),
      ('ko', '布衣'),
      ('zh', 'monk'),
    ]) {
      expect(isChinese(lang, word), isFalse, reason: '$lang $word');
    }
  });

  test(
    "iOS's dictionaries in other languages than the reader's are left out",
    () {
      final entry = appleEntryOf('布衣', [
        for (final (name, text) in [
          ('スーパー大辞林', 'ふい【布衣】布の着物。庶民。'),
          ('New Oxford American', 'commoner'),
          ('现代汉语规范词典', '布衣 bùyī 古时指平民。'),
          ('민중서림', '포의. 벼슬이 없는 선비.'),
        ])
          {
            'name': name,
            'runs': [
              {'t': text},
            ],
          },
      ]);
      List<String> names(Set<String> languages) => [
        ...?appleEntryIn(entry, languages)?.sections.map((s) => s.name),
      ];
      expect(names({'zh'}), ['New Oxford American', '现代汉语规范词典']);
      expect(names({'ja', 'en'}), ['スーパー大辞林', 'New Oxford American']);
      final japanese = appleEntryOf('布衣', [
        {
          'name': 'スーパー大辞林',
          'runs': [
            {'t': 'ふい【布衣】'},
          ],
        },
      ]);
      expect(appleEntryIn(japanese, {'zh'}), isNull);
    },
  );
}
