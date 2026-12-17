import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';

import 'dictionary_fixtures.dart';

void main() {
  group('Youdao', () {
    test('an inflected word keeps its own form and names its base', () {
      final e = parseYoudao('coaches', coaches)!;
      expect(e.base, 'coach');
      expect(e.form, 's3');
      expect(e.uk, 'ˈkəʊtʃɪz');
      // Collins covers nouns and verbs, so Youdao's own lines add nothing.
      expect(
        [for (final s in e.senses) '${s.part} ${s.meaning}'],
        ['n. 长途大巴；长途汽车', 'n. （火车的）旅客车厢', 'n. 教练', 'n. 四轮大马车', 'v. 训练；指导'],
      );
      expect(
        e.senses.first.definition,
        'a comfortable bus that travels between cities or takes people on '
        'long journeys',
      );
      expect(e.senses[2].example, startsWith("She's the women's"));
      expect(e.senses[2].exampleMeaning, '她是达勒姆大学女子足球队的教练。');
      expect(e.english, isEmpty);
    });

    test('a rare word gets Youdao senses; a disambiguation is no gloss', () {
      final e = parseYoudao('cyclers', cyclers)!;
      expect(e.base, 'cycler');
      expect(e.form, 's');
      expect([for (final s in e.senses) s.meaning], ['周期计', '骑机车者']);
      expect(e.english, isEmpty);
    });

    test('a phrase: its base phrase, each meaning, English glosses', () {
      final e = parseYoudao('took off', tookOff)!;
      expect(e.base, 'take off');
      expect(e.form, 'p');
      expect(
        [for (final s in e.senses) s.meaning],
        ['（飞机、火箭等）起飞', '脱下，摘掉', '（匆匆）离开，动身', '（事业、产品、价格等）迅速成功，快速增长'],
      );
      // The verb glosses first, since the senses are verbs.
      expect(e.english, [
        'v. leave',
        'v. take away or remove',
        'n. a departure; especially of airplanes',
      ]);
    });

    test('parts of speech Collins leaves out come from Youdao', () {
      final e = parseYoudao('perceived', perceived)!;
      expect(e.base, 'perceive');
      expect(e.form, 'pd');
      expect(
        [for (final s in e.senses) '${s.part} ${s.meaning}'],
        ['v. 注意到，觉察到（尤指不明显之物）', 'v. 认为；将…视为', 'adj. 感知到的，察觉到的', 'adj. 感观的'],
      );
    });

    test('no senses is no entry', () {
      expect(parseYoudao('qzxv', {'ec': ec([])}), isNull);
      expect(parseYoudao('qzxv', {}), isNull);
    });
  });

  group('the sense a sentence uses', () {
    test('the translation shares the sense\'s words', () {
      final coach = parseYoudao('coaches', coaches)!.senses;
      expect(senseInContext(coach, '长途客车轰隆隆地沿着通往客栈的路行驶。'), 0);
      expect(senseInContext(coach, '教练们在场边大声喊叫。'), 2);
      final cycler = parseYoudao('cyclers', cyclers)!.senses;
      expect(senseInContext(cycler, '黎明前，骑行者们飞快地驶过旅馆。'), 1);
      final off = parseYoudao('took off', tookOff)!.senses;
      expect(senseInContext(off, '飞机晚点一个小时起飞。'), 0);
    });

    test('nothing in common, a tie or one sense marks nothing', () {
      final coach = parseYoudao('coaches', coaches)!.senses;
      expect(senseInContext(coach, '他们走了。'), isNull);
      expect(senseInContext(coach, ''), isNull);
      expect(senseInContext(coach.take(1).toList(), '长途客车'), isNull);
    });
  });

  group('offline dictionary', () {
    late Directory dir;
    late OfflineDictionary dict;

    setUp(() {
      dir = Directory.systemTemp.createTempSync('offline_dictionary');
      final file = File('${dir.path}/ecdict.bin')
        ..writeAsBytesSync(
          pack([
            [
              'coach',
              'coach',
              'kәutʃ',
              r'n. 四轮大马车, 教练\nvt. 训练, 指导\n[经] 客车',
              r'n. (sports) someone in charge of training\nn. a bus',
              '',
              '',
            ],
            ['coaches', '', '', '', '', 'coach', 's3'],
            ['take off', 'take off', '', '拿掉; 起飞, 离开', '', '', ''],
            ['took off', '', '', '', '', 'take off', 'p'],
            ['zebra', 'zebra', 'zi:brә', 'n. 斑马', '', '', ''],
          ]),
        );
      dict = OfflineDictionary.open(file.path)!;
    });

    tearDown(() {
      dict.close();
      dir.deleteSync(recursive: true);
    });

    test('finds a word, any case, with its senses and glosses', () {
      final e = dict.lookup('Coach')!;
      expect(e.word, 'coach');
      expect(e.uk, 'kәutʃ');
      expect(
        [for (final s in e.senses) '${s.part} ${s.meaning}'],
        ['n. 四轮大马车，教练', 'vt. 训练，指导', '[经] 客车'],
      );
      expect(e.english, [
        'n. (sports) someone in charge of training',
        'n. a bus',
      ]);
      expect(e.source, 'offline');
    });

    test('a form follows its base word', () {
      final e = dict.lookup('coaches')!;
      expect((e.word, e.base, e.form), ('coaches', 'coach', 's3'));
      expect(e.senses, hasLength(3));
      final off = dict.lookup('took off')!;
      expect((off.base, off.form), ('take off', 'p'));
      expect([for (final s in off.senses) s.meaning], ['拿掉', '起飞，离开']);
    });

    test('a missing word, either end of the list', () {
      expect(dict.lookup('aardvark'), isNull);
      expect(dict.lookup('zzz'), isNull);
      expect(dict.lookup('coac'), isNull);
      expect(dict.lookup('zebra')?.word, 'zebra');
      expect(dict.length, 5);
    });

    test('a Chinese word has its readings, whichever characters it is in', () {
      final file = File('${dir.path}/cedict.bin')
        ..writeAsBytesSync(
          pack([
            ['东西', 'dōngxī', 'east and west', 'dōngxi', 'thing; stuff/person'],
            ['投靠', 'tóukào', 'to rely on help from sb'],
            ['東西', '东西'],
          ]),
        );
      final chinese = OfflineDictionary.open(file.path)!;
      try {
        final e = chinese.lookupChinese('東西')!;
        expect((e.word, e.reading), ('東西', 'dōngxī, dōngxi'));
        expect(
          [for (final s in e.senses) '${s.part}: ${s.definition}'],
          ['dōngxī: east and west', 'dōngxi: thing; stuff', 'dōngxi: person'],
        );
        expect(chinese.lookupChinese('投靠')!.senses.single.part, isEmpty);
        expect(chinese.lookupChinese('东'), isNull);
      } finally {
        chinese.close();
      }
    });

    test('a file that is not one opens as null', () {
      final bad = File('${dir.path}/bad.bin')..writeAsStringSync('nope');
      expect(OfflineDictionary.open(bad.path), isNull);
      expect(OfflineDictionary.open('${dir.path}/missing.bin'), isNull);
      // A download cut short, its header and offsets intact.
      final whole = File('${dir.path}/ecdict.bin').readAsBytesSync();
      final cut = File('${dir.path}/cut.bin')
        ..writeAsBytesSync(whole.sublist(0, whole.length - 3));
      expect(OfflineDictionary.open(cut.path), isNull);
    });
  });

  test("a saved word's place in its sentence", () {
    expect(findWord('Cyclers raced; the cyclers won.', 'cyclers'), (0, 7));
    // A whole word first: not the "cat" in "concatenate".
    expect(findWord('Concatenate the cat.', 'cat'), (16, 19));
    expect(findWord('他们骑自行车去了。', '自行车'), (3, 6));
    expect(findWord('No such word here.', 'quay'), isNull);
    expect(findWord('a.b (x)', '(x)'), (4, 7));
  });

  test('the picked occurrence of a repeated word, and curly apostrophes', () {
    const s = 'He turned on the light, then turned around.';
    expect(findWord(s, 'turned'), (3, 9));
    expect(findWord(s, 'turned', place: 29), (29, 35));
    // A place with no match there is the first.
    expect(findWord(s, 'turned', place: 5), (3, 9));
    expect(phrasesAt(s, 'turned'), ['turned on']);
    expect(phrasesAt(s, 'turned', place: 29), ['turned around']);
    expect(findWord('The king’s men.', "king's"), (4, 10));
    expect(findWord("The king's men.", 'king’s'), (4, 10));
  });

  test('a possessive has a stem; contractions and plain words do not', () {
    for (final (w, stem) in [
      ("king's", 'king'),
      ('king’s', 'king'),
      ("Harry's", 'Harry'),
    ]) {
      expect(possessiveStem(w), stem);
    }
    for (final w in ["it's", "let's", "o'clock", 'king', "don't", "'s"]) {
      expect(possessiveStem(w), isNull);
    }
    expect(baseGuesses("king's"), isEmpty);
  });

  group('Youdao without the learner\'s Collins', () {
    test('its full COBUILD gives the senses, in English and Chinese', () {
      final e = parseYoudao('quay', {
        'ec': {
          'word': {
            'trs': [
              {
                'tr': [
                  {
                    'l': {
                      'i': ['n. 码头'],
                    },
                  },
                ],
              },
            ],
          },
        },
        // As Youdao gave it on 2026-12-13.
        'collins': {
          'collins_entries': [
            {
              'headword': 'quay',
              'entries': {
                'entry': [
                  {
                    'tran_entry': [
                      {
                        'pos_entry': {'pos': 'N-COUNT', 'pos_tips': '可数名词'},
                        'exam_sents': {
                          'sent': [
                            {
                              'chn_sent': '杰克和斯蒂芬正在码头等他们。',
                              'eng_sent': 'Jack and Stephen were waiting for them on the quay.',
                            },
                          ],
                        },
                        'tran':
                            'A <b>quay</b> is a long platform beside the sea or '
                            'a river where boats can be tied up and loaded or '
                            'unloaded. 码头',
                      },
                    ],
                  },
                ],
              },
            },
          ],
        },
      })!;
      expect(e.senses, hasLength(1));
      final s = e.senses.single;
      expect((s.part, s.meaning), ('n.', '码头'));
      expect(s.definition, startsWith('A quay is a long platform'));
      expect(s.example, 'Jack and Stephen were waiting for them on the quay.');
      expect(s.exampleMeaning, '杰克和斯蒂芬正在码头等他们。');
    });

    test('a COBUILD line splits into its English and its Chinese', () {
      expect(
        splitCobuild('If you coach someone, you help them. (尤指体育方面) 训练; 指导'),
        ('If you coach someone, you help them.', '（尤指体育方面）训练；指导'),
      );
      expect(splitCobuild('No Chinese here.'), ('No Chinese here.', ''));
    });
  });

  test('base words guessed, likeliest first', () {
    expect(baseGuesses('coaches').first, 'coach');
    expect(baseGuesses('perceived').first, 'perceive');
    expect(baseGuesses('stopped').first, 'stop');
    expect(baseGuesses('cities').first, 'city');
    // Irregular forms need a dictionary.
    expect(baseGuesses('took'), isEmpty);
  });

  test('a phrase is inflected in its first word or in its last', () {
    String? known(String w) => const {'took': 'take'}[w];
    expect(baseCandidates('took off', known), ['take off']);
    expect(baseCandidates('turned off', known), contains('turn off'));
    expect(baseCandidates('ice creams', known), ['ice cream']);
    expect(baseCandidates('coaches', known), ['coach']);
    expect(baseCandidates('took', known), ['take']);
  });

  test('the phrases a word starts in its sentence, longest first', () {
    expect(phrasesAt('The plane took off at noon.', 'took'), [
      'took off at',
      'took off',
    ]);
    expect(phrasesAt('She looked up the word.', 'looked'), ['looked up']);
    expect(phrasesAt('The cat sat.', 'cat'), isEmpty);
  });

  group('a dictionary out of reach', () {
    WordEntry entry(String source) => WordEntry(
      word: 'quay',
      source: source,
      senses: const [DictSense('n.', '码头')],
    );
    Future<WordEntry?> fails() => Future.error(const SocketException('down'));

    test("the chosen one's answer, even no entry, stands", () async {
      expect(
        (await withFallbacks('bing', () async => entry('bing'), []))!.source,
        'bing',
      );
      var asked = false;
      expect(
        await withFallbacks('bing', () async => null, [
          () {
            asked = true;
            return entry('offline');
          },
        ]),
        isNull,
      );
      expect(asked, isFalse);
    });

    test('the first fallback with an entry answers, marked', () async {
      final e = await withFallbacks('cambridge', fails, [
        () => throw const SocketException('down too'),
        () => null,
        () => entry('offline'),
        () => entry('apple'),
      ]);
      expect((e!.source, e.instead), ('offline', 'cambridge'));
    });

    test("with none, the chosen one's error", () async {
      final error = await withFallbacks('cambridge', fails, [
        () => null,
      ]).then<Object?>((_) => null, onError: (Object e) => e);
      expect(error, isA<SocketException>());
    });
  });

  test('English or not', () {
    expect(isEnglish('en-GB', 'colour'), isTrue);
    expect(isEnglish('', 'took off'), isTrue);
    expect(isEnglish('', '猫'), isFalse);
    expect(isEnglish('fr', 'chat'), isFalse);
    expect(isEnglish('en', '你好'), isFalse);
    expect(isEnglish('zh', 'apple'), isTrue);
  });
}
