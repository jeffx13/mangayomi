import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/offline_dictionary.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';

import 'dictionary_fixtures.dart';

/// Answers the lookups' requests with [answer] for the rest of this file.
http.Response Function(http.Request) answer = (_) => http.Response('', 500);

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
          ..dictionaryZh = chosen,
      );
    }

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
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
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('is not answered in Japanese', () async {
      dictionaries = [('スーパー大辞林', 'ふい【布衣】布の着物。')];
      final entry = await lookUp('投靠', youdao: touKao, chosen: 'apple');
      expect(entry?.source, 'guifan');
      expect(entry?.instead, isNull);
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
}
