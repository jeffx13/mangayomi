import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/japanese_forms.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/own_dictionaries.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/modules/lookup/yomitan.dart';

late Directory _temp;
var _made = 0;

/// A zip of [files], each as JSON.
String _zip(Map<String, Object> files) {
  final archive = Archive();
  for (final MapEntry(:key, :value) in files.entries) {
    final bytes = utf8.encode(jsonEncode(value));
    archive.addFile(ArchiveFile(key, bytes.length, bytes));
  }
  final path = '${_temp.path}/${_made++}.zip';
  File(path).writeAsBytesSync(ZipEncoder().encode(archive));
  return path;
}

String _japanese() => _zip({
  'index.json': {'title': 'Test JA', 'format': 3},
  'tag_bank_1.json': [
    ['v1', 'partOfSpeech', 0, 'Ichidan verb', 0],
  ],
  'term_bank_1.json': [
    [
      '食べる',
      'たべる',
      'v1',
      'v1',
      0,
      [
        {
          'type': 'structured-content',
          'content': [
            {
              'tag': 'ul',
              'content': [
                {'tag': 'li', 'content': 'to eat'},
                {'tag': 'li', 'content': 'to live on'},
              ],
            },
            {
              'tag': 'div',
              'data': {'content': 'example-sentence'},
              'content': [
                {
                  'tag': 'div',
                  'content': [
                    {
                      'tag': 'ruby',
                      'content': [
                        '肉',
                        {'tag': 'rt', 'content': 'にく'},
                      ],
                    },
                    'を食べる',
                  ],
                },
                {'tag': 'div', 'content': 'I eat meat.'},
              ],
            },
            {'tag': 'img', 'path': 'a.png'},
          ],
        },
      ],
      1,
      '',
    ],
    [
      'コーヒー',
      '',
      '',
      '',
      0,
      ['coffee'],
      2,
      '',
    ],
  ],
  'term_meta_bank_1.json': [
    ['食べる', 'freq', 320],
    [
      'コーヒー',
      'freq',
      {
        'reading': 'こーひー',
        'frequency': {'value': 2100},
      },
    ],
  ],
});

void main() {
  setUpAll(() => _temp = Directory.systemTemp.createTempSync('yomitan'));
  tearDownAll(() => _temp.deleteSync(recursive: true));

  test('a word is found as written, as read and by its base form', () async {
    final folder = Directory('${_temp.path}/own');
    final dictionaries = OwnDictionaries(folder: () async => folder);
    final added = await dictionaries.add(
      _japanese(),
      tab: 'en',
      job: DictionaryImport(),
    );
    expect(added!.group, 'ja');
    expect((added.terms, added.ranks), (true, true));

    for (final word in ['食べる', 'たべる', '食べさせられなかった', '食べています']) {
      final entry = await dictionaries.lookup(added.id, word, 'ja');
      expect(entry?.reading, 'たべる', reason: word);
      expect(entry!.senses.single.definition, 'to eat; to live on');
      expect(entry.senses.single.part, 'Ichidan verb');
      expect(entry.senses.single.example, '肉を食べる');
      expect(entry.senses.single.exampleMeaning, 'I eat meat.');
    }
    final reader = (await dictionaries.reader(added.id))!;
    expect(reader.rankOf('食べる'), 320);
    // Katakana and hiragana are one.
    expect(reader.rankOf('こーひー'), 2100);
    expect(reader.lookup('こーひー').single.term, 'コーヒー');
    expect(await dictionaries.lookup(added.id, '飲む', 'ja'), isNull);

    // Another start of the app finds it, and removing takes its files.
    final again = OwnDictionaries(folder: () async => folder);
    await again.load();
    expect(again.all.single.title, 'Test JA');
    for (final d in [dictionaries, again]) {
      d.hide(added.id);
      expect(d.all, isEmpty);
      await d.remove(added.id);
    }
    expect(folder.listSync(), isEmpty);
  });

  test('Japanese is asked for Chinese characters no Chinese one has', () async {
    final folder = Directory('${_temp.path}/asked');
    final before = ownDictionaries;
    addTearDown(() => ownDictionaries = before);
    ownDictionaries = OwnDictionaries(folder: () async => folder);
    final chinese = await ownDictionaries.add(
      _zip({
        'index.json': {'title': 'Test ZH', 'format': 3},
        'term_bank_1.json': [
          [
            '学校',
            '',
            '',
            '',
            0,
            ['a school'],
            1,
            '',
          ],
        ],
      }),
      tab: 'zh',
      job: DictionaryImport(),
    );
    final japanese = await ownDictionaries.add(
      _zip({
        'index.json': {'title': 'Test JA', 'format': 3},
        'term_bank_1.json': [
          for (final (word, reading) in [('勉強', 'べんきょう'), ('学校', 'がっこう')])
            [
              word,
              reading,
              '',
              '',
              0,
              ['in Japanese'],
              1,
              '',
            ],
        ],
      }),
      tab: 'ja',
      job: DictionaryImport(),
    );
    final o = BookReaderOptions()
      ..dictionariesOff = [for (final id in chineseDictionaries) 'zh:$id'];
    Future<(String?, String?)> look(String word, String lang) async {
      final found = await WordLookup(word, lang, o).best;
      return (found?.id, found?.entry?.reading);
    }

    expect(await look('勉強', ''), (japanese!.id, 'べんきょう'));
    expect(await look('学校', ''), (chinese!.id, ''));
    // A Chinese book's words are Chinese.
    expect((await look('勉強', 'zh')).$2, isNull);
    for (final d in [chinese, japanese]) {
      ownDictionaries.hide(d.id);
      await ownDictionaries.remove(d.id);
    }
  });

  test('a foreign or broken file says what is wrong', () {
    YomitanFault fault(String zip) {
      try {
        packYomitan(zip, '${_temp.path}/out.bin');
      } on YomitanRefused catch (e) {
        return e.fault;
      }
      fail('taken');
    }

    final text = '${_temp.path}/text.zip';
    File(text).writeAsStringSync('not a zip');
    expect(fault(text), YomitanFault.notZip);
    expect(fault(_zip({'a.json': 1})), YomitanFault.noIndex);
    expect(
      fault(
        _zip({
          'index.json': {'title': 'T', 'format': 9},
        }),
      ),
      YomitanFault.format,
    );
    expect(
      fault(
        _zip({
          'index.json': {'title': 'T', 'format': 3},
        }),
      ),
      YomitanFault.empty,
    );
    expect(
      fault(
        _zip({
          'index.json': {'title': 'T', 'format': 3},
          'term_bank_1.json': {'not': 'a list'},
        }),
      ),
      YomitanFault.broken,
    );
  });

  test('what an import left unfinished goes at the next start', () async {
    final folder = Directory('${_temp.path}/unfinished')..createSync();
    for (final name in ['import.part', 'import.part.data']) {
      File('${folder.path}/$name').writeAsStringSync('half');
    }
    await OwnDictionaries(folder: () async => folder).load();
    expect(folder.listSync(), isEmpty);
  });

  test('a cancelled import leaves nothing', () async {
    final folder = Directory('${_temp.path}/cancelled');
    final dictionaries = OwnDictionaries(folder: () async => folder);
    final job = DictionaryImport()..cancel();
    expect(await dictionaries.add(_japanese(), tab: 'en', job: job), isNull);
    expect(dictionaries.all, isEmpty);
    expect(folder.listSync(), isEmpty);
  });

  test('verbs and adjectives lead back to their words', () {
    for (final (word, base, kind) in const [
      ('書いた', '書く', 'v5'),
      ('読んでいる', '読む', 'v5'),
      ('行って', '行く', 'v5'),
      ('高くなかった', '高い', 'adj-i'),
      ('勉強しました', '勉強', 'vs'),
      ('来なかった', '来る', 'vk'),
      ('食べちゃった', '食べる', 'v1'),
    ]) {
      expect(
        japaneseForms(word),
        contains((base: base, kind: kind)),
        reason: word,
      );
    }
    expect(isOfKind('v5r vt', 'v5'), isTrue);
    expect(isOfKind('v1', 'v5'), isFalse);
  });
}
