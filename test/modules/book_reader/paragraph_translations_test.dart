import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/google_translate.dart';
import 'package:mangayomi/modules/book_reader/paragraph_translations.dart';

void main() {
  test(
    'lines go in batches, a few at a time, and none after a failure',
    () async {
      final batches = <String>[];
      var running = 0;
      var most = 0;
      Future<({Map<String, String> done, TranslateFailure? failure})> translate(
        List<String> lines, {
        int fails = -1,
      }) {
        batches.clear();
        return translateLines(
          lines,
          by: 'google',
          lang: 'zh',
          target: 'zh-Hans',
          send: (batch, source) async {
            final n = batches.length;
            batches.add('$source:${batch.join('|')}');
            most = ++running > most ? running : most;
            await Future<void>.delayed(const Duration(milliseconds: 1));
            running--;
            if (n == fails) throw const TranslateFailure('google', 'limit');
            return [for (final line in batch) line == 'OK.' ? line : '译 $line'];
          },
          perRequest: 2,
          characters: 20,
          parallel: 2,
        );
      }

      final all = await translate([
        'One.',
        'Two.',
        'Three.',
        'One.',
        '已经是中文。',
        'A line far longer than a batch may be.',
        'OK.',
      ]);
      expect(batches, [
        ':One.|Two.',
        ':Three.',
        ':A line far longer than a batch may be.',
        ':OK.',
      ]);
      expect(most, 2);
      expect(all.failure, isNull);
      expect(all.done, {
        '已经是中文。': '',
        'One.': '译 One.',
        'Two.': '译 Two.',
        'Three.': '译 Three.',
        'A line far longer than a batch may be.':
            '译 A line far longer than a batch may be.',
        'OK.': '',
      });

      final some = await translate([
        for (var i = 0; i < 10; i++) '$i.',
      ], fails: 0);
      expect(some.failure?.kind, 'limit');
      expect(batches.length, 2);
      expect(some.done.keys, ['2.', '3.']);
    },
  );

  test('Google takes them as one text, and one by one where its lines do not '
      'match', () async {
    final asked = <String>[];
    Future<Translated> google(
      String text,
      String target, {
      String source = '',
    }) async {
      asked.add(text);
      final out = text == 'A.\nB.' ? 'a\nb' : text.toLowerCase();
      // It joins two of these lines into one.
      return Translated(
        text: text == 'C.\nD.' ? 'c d' : out,
        by: 'google',
        source: 'en',
      );
    }

    expect(await googleMany(['A.', 'B.'], 'ja', translate: google), ['a', 'b']);
    expect(asked, ['A.\nB.']);
    asked.clear();
    expect(await googleMany(['C.', 'D.'], 'ja', translate: google), [
      'c.',
      'd.',
    ]);
    expect(asked, ['C.\nD.', 'C.', 'D.']);
  });

  test('a deleted title takes its translations with it', () async {
    final support = Directory.systemTemp.createTempSync('translations-');
    addTearDown(() => support.deleteSync(recursive: true));
    await deleteStrayTranslations(support, (_) => false); // none yet
    File keptOf(int title) =>
        File('${support.path}/translations/$title/a.zh-Hans.json')
          ..createSync(recursive: true);
    final (one, two) = (keptOf(1), keptOf(2));
    await deleteStrayTranslations(support, (id) => id == 1);
    expect(one.existsSync(), isTrue);
    expect(two.parent.existsSync(), isFalse);
  });
}
