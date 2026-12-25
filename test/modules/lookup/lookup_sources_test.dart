import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_dictionary_view.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/modules/lookup/lookup_translate.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/offline_dictionary.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/utils/platform_utils.dart';

import '../../support/shots.dart';
import 'dictionary_fixtures.dart';

/// Answers the lookups' requests with [answer] for the rest of this file.
FutureOr<http.Response> Function(http.Request) answer = (_) =>
    http.Response('', 500);

http.Response json(Object body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  final dir = Directory.systemTemp.createTempSync('lookup_sources');
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
    FlutterSecureStorage.setMockInitialValues({});
    http.runWithClient(
      () => lookupClient,
      () => MockClient((r) async => answer(r)),
    );
  });
  tearDownAll(() {
    lookupClient.close();
    dir.deleteSync(recursive: true);
  });

  test('marks stay with the word they belong to', () {
    for (final word in ['हिन्दी', 'สวัสดี', 'كِتَابٌ', 'cafe\u0301']) {
      expect(lookupTerm('“$word,”'), word);
    }
    expect(lookupTerm(' (hello!) '), 'hello');
  });

  test(
    'a changed model asks again instead of answering from the cache',
    () async {
      final asked = <String>[];
      answer = (r) {
        final model = (jsonDecode(r.body) as Map)['model'] as String;
        asked.add(model);
        return json({
          'choices': [
            {
              'message': {'content': '{"word": "$model"}'},
            },
          ],
        });
      };
      Future<String> translate(String model) async {
        final o = BookReaderOptions()
          ..aiUrl = 'http://localhost/v1'
          ..aiModel = model;
        final t = await translateWith(
          'ai',
          'cat',
          lang: 'en',
          target: 'zh-Hans',
          o: o,
          sentence: 'A cat.',
          word: true,
        );
        return t.word ?? '';
      }

      expect(await translate('gpt-4'), 'gpt-4');
      expect(await translate('gpt-4'), 'gpt-4');
      expect(await translate('gpt-4o-mini'), 'gpt-4o-mini');
      expect(asked, ['gpt-4', 'gpt-4o-mini']);
    },
  );

  test('text already in the language asked for is said to be', () async {
    final asked = <String>[];
    answer = (r) {
      final q = r.url.queryParameters['q']!;
      asked.add(q);
      return json({
        'sentences': [
          {'trans': 'translated'},
        ],
        'src': q.startsWith('Il ') ? 'fr' : 'en',
      });
    };
    Future<String> translate(String text, {bool word = false}) => translateWith(
      'google',
      text,
      lang: 'en',
      target: 'en',
      o: BookReaderOptions(),
      word: word,
    ).then((t) => t.text, onError: (e) => (e as TranslateFailure).kind);

    // A word is the book's, without asking; a passage is asked about, once.
    expect(await translate('dawn', word: true), 'same');
    const passage = 'The coaches left London at dawn.';
    expect(
      [await translate(passage), await translate(passage)],
      ['same', 'same'],
    );
    // A quotation in an English book.
    expect(await translate('Il faut cultiver notre jardin.'), 'translated');
    expect(asked, [passage, 'Il faut cultiver notre jardin.']);
  });

  test(
    'a downloaded dictionary names the base of a word that had no entry',
    () async {
      String page(String word) =>
          '<div class="dictentry"><div class="ldoceEntry"><span class="Head">'
          '<span class="HWD">$word</span><span class="POS">noun</span></span>'
          '<span class="Sense"><span class="DEF">a male sibling</span></span>'
          '</div></div>';
      answer = (r) => r.url.path == '/dictionary/brother'
          ? http.Response(page('brother'), 200)
          : http.Response('', 404);
      final o = BookReaderOptions()
        ..dictionaryOrder = {
          'en': ['longman'],
        };
      expect(await lookUpEntry('brethren', 'en', o), isNull);
      final files = OfflineDictionaryFiles.english;
      await files.delete();
      File('${dir.path}/${files.path}')
        ..createSync(recursive: true)
        ..writeAsBytesSync(
          pack([
            ['brethren', '', '', '', '', 'brother', 's'],
            ['brother', 'brother', '', 'n. 兄弟', '', '', ''],
          ]),
        );
      final entry = await lookUpEntry('brethren', 'en', o);
      expect((entry?.base, entry?.form), ('brother', 's'));
      expect(entry?.senses.single.definition, 'a male sibling');
      await files.delete();
    },
  );

  group('the dictionaries of a word', () {
    /// Which dictionaries were asked, in order, by id.
    final asked = <String>[];

    /// Those that have the word, those out of reach, those that refuse; the
    /// rest haven't it.
    void serve({
      Set<String> has = const {},
      Set<String> down = const {},
      Set<String> refuse = const {},
      List<String> suggests = const [],
      String headword = '',
    }) {
      asked.clear();
      answer = (r) {
        final host = r.url.host;
        final id = host.contains('youdao')
            ? 'youdao'
            : host.contains('ldoce')
            ? 'longman'
            : host.contains('google')
            ? 'google'
            : 'vocabulary';
        final word = r.url.queryParameters['q'] ?? r.url.pathSegments.last;
        if (!asked.contains(id)) asked.add(id);
        if (down.contains(id)) return http.Response('', 500);
        if (refuse.contains(id)) return http.Response('', 403);
        final known =
            has.contains(id) && (headword.isEmpty || word == headword);
        if (id == 'youdao') {
          return json(
            known
                ? {
                    'ec': ec(['n. 长途大巴']),
                  }
                : {
                    'typos': {
                      'typo': [
                        for (final w in suggests) {'word': w},
                      ],
                    },
                  },
          );
        }
        if (!known) return http.Response('', 404);
        return switch (id) {
          'longman' => http.Response(
            '<div class="dictentry"><div class="ldoceEntry">'
            '<span class="Head"><span class="HWD">$word</span>'
            '<span class="POS">noun</span></span><span class="Sense">'
            '<span class="DEF">a long bus</span></span></div></div>',
            200,
          ),
          'google' => json({
            'definitions': [
              {
                'pos': 'noun',
                'entry': [
                  {'gloss': 'a comfortable bus'},
                ],
              },
            ],
          }),
          _ => http.Response(
            '<div id="hdr-word-area">$word</div><ol class="word-definitions">'
            '<li class="sense"><div class="definition">a bus</div></li></ol>',
            200,
          ),
        };
      };
    }

    /// English words looked up in [order], the others off.
    BookReaderOptions only(List<String> order) => BookReaderOptions()
      ..dictionaryOrder = {'en': order}
      ..dictionariesOff = [
        for (final id in dictionaryGroups['en']!)
          if (!order.contains(id)) 'en:$id',
      ];

    const all = ['longman', 'youdao', 'google', 'vocabulary'];

    Future<WordLookup> look(String word, [List<String> order = all]) async {
      final lookup = WordLookup(word, 'en', only(order));
      await lookup.best;
      return lookup;
    }

    test('the first that has it answers, and no other is asked', () async {
      serve(has: {'longman', 'youdao'});
      final lookup = await look('wain');
      expect(
        (lookup.found?.id, lookup.found?.entry?.instead),
        ('longman', null),
      );
      expect(asked, ['longman']);
    });

    test('without it there, the others are asked at once', () async {
      serve(has: {'google', 'vocabulary'});
      final served = answer;
      final lastAsked = Completer<void>();
      // The next in order says nothing until the last has been asked.
      answer = (r) async {
        final response = await served(r);
        if (asked.contains('vocabulary') && !lastAsked.isCompleted) {
          lastAsked.complete();
        }
        if (r.url.host.contains('youdao')) await lastAsked.future;
        return response;
      };
      final lookup = await look('dray');
      expect(
        (lookup.found?.id, lookup.found?.entry?.instead),
        ('google', 'longman'),
      );
      expect(lookup.answers['youdao']?.error, isNull);
    });

    testWidgets('one picked without it says so', (tester) async {
      serve(suggests: ['sulky']);
      final lookup = WordLookup('sulkey', 'en', only(all));
      await tester.runAsync(() => lookup.ask('youdao'));
      await tester.pumpWidget(
        shotApp(
          Scaffold(
            body: LookupDictionaryView(
              term: 'sulkey',
              parts: const [],
              lookup: lookup,
              shown: 'youdao',
              match: null,
              phrase: Future.value(),
              translation: () => throw UnimplementedError(),
              dictionaryName: (id) => id,
              translatorName: '',
              expanded: false,
              withSentence: false,
              scroll: (child) => child,
              onMore: () {},
              onLookUp: (_, {fromBook = false}) {},
              onRetry: () {},
              onDictionaries: () {},
            ),
          ),
        ),
      );
      expect(find.textContaining('“sulkey”'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(find.text('sulky'), findsOneWidget);
    });

    test('one that cannot say is told from one without the word', () async {
      serve(has: {'google'}, down: {'longman'}, refuse: {'youdao'});
      final lookup = await look('landau');
      expect(lookup.found?.id, 'google');
      expect(lookup.answers['longman']?.error, isNotNull);
      expect(lookup.answers['youdao']?.error, isNotNull);
      expect(lookup.answers['vocabulary']?.error, isNull);
    });

    test('with none, each says so, and one suggests spellings', () async {
      serve(suggests: ['chaise', 'chase']);
      final lookup = await look('chayse');
      expect((lookup.found?.id, lookup.found?.entry), ('longman', null));
      expect(lookup.found?.error, isNull);
      expect(asked, all);
      expect(lookup.suggestions, ['chaise', 'chase']);
      expect(await lookUpEntry('chayse', 'en', only(all)), isNull);
    });

    test('follow the order, and skip those switched off', () async {
      serve(has: {'longman', 'google', 'vocabulary'});
      final lookup = await look('brougham', ['google', 'longman']);
      expect(lookup.ids, ['google', 'longman']);
      expect(lookup.found?.id, 'google');
      await lookup.askRest();
      expect(asked, ['google', 'longman']);
    });

    test('an inflected word is its base word in the same one', () async {
      serve(has: {'longman', 'youdao'}, headword: 'tumbrel');
      final lookup = await look('tumbrels');
      expect(
        (lookup.found?.id, lookup.found?.entry?.base),
        ('longman', 'tumbrel'),
      );
      expect(asked, ['longman']);
    });

    test('with all of them off, nothing is asked', () async {
      serve(has: {'longman'});
      final lookup = await look('phaeton', const []);
      expect(lookup.ids, isEmpty);
      expect(lookup.found, isNull);
      expect(asked, isEmpty);
    });
  });

  test(
    'a possessive with no entry of its own shows its word, as such',
    () async {
      final asked = <String>[];
      answer = (r) {
        final q = r.url.queryParameters['q']!;
        asked.add(q);
        return json(
          const {"it's", "o'clock", 'king'}.contains(q)
              ? {
                  'ec': ec(['n. 国王']),
                }
              : {},
        );
      };
      final o = BookReaderOptions();
      final king = await lookUpEntry('king’s', 'en', o);
      expect(asked, ["king's", 'king']);
      expect((king?.word, king?.base, king?.form), ('king’s', 'king', 'o'));
      // Entries of their own are shown as they are.
      asked.clear();
      for (final w in ["it's", "o'clock"]) {
        final e = await lookUpEntry(w, 'en', o);
        expect((e?.word, e?.base), (w, null));
      }
      expect(asked, ["it's", "o'clock"]);
    },
  );

  group('a Chinese word on an iPhone', () {
    const channel = MethodChannel('com.kodjodevf.mangayomi.lookup');
    late List<(String, String)> dictionaries;
    final asked = <String>[];

    /// Youdao answers with [youdao], and nothing else is reached.
    Future<WordEntry?> lookUp(
      String word, {
      Map<String, dynamic>? youdao,
      String chosen = 'guifan',
    }) {
      asked.clear();
      answer = (r) {
        asked.add(r.url.host);
        return switch (r.url.host) {
          'dict.youdao.com' when youdao != null => json(youdao),
          'www.moedict.tw' || 'en.wiktionary.org' => http.Response('', 404),
          _ => http.Response('', 500),
        };
      };
      return lookUpEntry(
        word,
        'zh',
        BookReaderOptions()
          ..translateTo = 'zh-Hans'
          ..dictionaryOrder = {
            'zh': [chosen],
          },
      );
    }

    setUp(() {
      debugPlatformOverride = TargetPlatform.iOS;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            channel,
            (call) async => call.method == 'definitions'
                ? [
                    for (final (name, text) in dictionaries)
                      {
                        'name': name,
                        'runs': [
                          {'t': text},
                        ],
                      },
                  ]
                : null,
          );
    });
    tearDown(() => debugPlatformOverride = null);

    test('is not answered in Japanese', () async {
      dictionaries = [('スーパー大辞林', 'ふい【布衣】布の着物。')];
      final entry = await lookUp('投靠', youdao: touKao, chosen: 'apple');
      expect((entry?.source, entry?.instead), ('guifan', 'apple'));
      expect(await lookUp('布衣', youdao: {}, chosen: 'apple'), isNull);
    });

    test('comes from the iPhone when the dictionary is out of reach', () async {
      dictionaries = [
        ('スーパー大辞林', 'じゅうぶん【充分】'),
        ('现代汉语规范词典', '充分 chōngfèn 足够。'),
      ];
      final entry = await lookUp('充分');
      expect((entry?.source, entry?.instead), ('apple', 'guifan'));
      expect(entry?.sections.single.name, '现代汉语规范词典');
      dictionaries = [];
      await expectLater(lookUp('充足'), throwsException);
      // One answer holds Youdao's three.
      expect(asked.where((h) => h == 'dict.youdao.com'), hasLength(1));
    });

    test('comes from the offline dictionary first, once downloaded', () async {
      final files = OfflineDictionaryFiles.chinese;
      dictionaries = [('现代汉语规范词典', '充沛 chōngpèi 充足而旺盛。')];
      // Chosen, it asks to be downloaded rather than have others answer.
      await expectLater(
        lookUp('充沛', chosen: 'cedict'),
        throwsA(isA<OfflineMissing>()),
      );
      await files.delete();
      File('${dir.path}/${files.path}')
        ..createSync(recursive: true)
        ..writeAsBytesSync(
          pack([
            ['充沛', 'chōngpèi', 'abundant; plentiful'],
          ]),
        );
      final entry = await lookUp('充沛');
      expect((entry?.source, entry?.instead), ('cedict', 'guifan'));
      expect((await lookUp('充沛', chosen: 'cedict'))?.reading, 'chōngpèi');
      await files.delete();
    });
  });

  test('what a word means in its sentence is asked of the iPhone only where '
      'it may stand in', () async {
    debugPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugPlatformOverride = null);
    final asked = <String>[];
    answer = (r) {
      asked.add(r.url.host);
      return http.Response('', 401);
    };
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('com.kodjodevf.mangayomi.lookup'),
          (call) async {
            if (call.method == 'askAvailability') return 'available';
            if (call.method != 'explain') return null;
            asked.add('iPhone');
            return 'a carriage';
          },
        );
    const own = 'my.server', keyless = 'oai.endpoints.kepler.ai.cloud.ovh.net';
    for (final (i, (service, standIn, who)) in [
      ('', false, ['iPhone']),
      (deviceService, false, ['iPhone']),
      ('custom', true, [own, 'iPhone']),
      ('custom', false, [own]),
      ('ovh', true, ['iPhone']),
      ('ovh', false, [keyless]),
    ].indexed) {
      asked.clear();
      final o = BookReaderOptions()
        ..askService = service
        ..askDeviceStandIn = standIn;
      if (service == 'custom') {
        o
          ..aiUrl = 'https://$own/v1'
          ..aiModel = 'one';
      }
      expect(await canExplain(o), isTrue);
      final here = meaningHere('coach$i', 'A coach$i.', 'en', 'zh', o);
      // With nobody to stand in, the service's refusal is the answer.
      await expectLater(
        here,
        who.contains('iPhone')
            ? completion('a carriage')
            : throwsA(
                isA<TranslateFailure>().having((f) => f.kind, 'kind', 'auth'),
              ),
      );
      expect(asked, who, reason: '$service $standIn');
    }
  });
}
