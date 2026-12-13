import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';

void main() {
  test('marks stay with the word they belong to', () {
    for (final word in ['हिन्दी', 'สวัสดี', 'كِتَابٌ', 'cafe\u0301']) {
      expect(lookupTerm('“$word,”'), word);
    }
    expect(lookupTerm(' (hello!) '), 'hello');
  });

  test(
    'a changed model asks again instead of answering from the cache',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      final asked = <String>[];
      final client = http.runWithClient(
        () => lookupClient,
        () => MockClient((r) async {
          final model = (jsonDecode(r.body) as Map)['model'] as String;
          asked.add(model);
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'content': '{"word": "$model"}'},
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      addTearDown(client.close);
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
}
