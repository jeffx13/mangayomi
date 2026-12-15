import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';

/// Answers the lookups' requests with [answer] for the rest of this file.
http.Response Function(http.Request) answer = (_) => http.Response('', 500);

http.Response json(Object body) => http.Response(
  jsonEncode(body),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

void main() {
  setUpAll(() {
    FlutterSecureStorage.setMockInitialValues({});
    http.runWithClient(
      () => lookupClient,
      () => MockClient((r) async => answer(r)),
    );
  });
  tearDownAll(() => lookupClient.close());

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
}
