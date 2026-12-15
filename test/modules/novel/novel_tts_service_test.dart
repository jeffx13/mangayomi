import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/utils/platform_utils.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final tts = NovelTtsService.instance;

  group('paragraphs', () {
    test('a <br> and text beside blocks each make a paragraph', () {
      expect(
        tts.extractParagraphs(
          '<div id="readerViewContent">Line one.<br>Line two.<br><br>Line three.</div>',
        ),
        ['Line one.', 'Line two.', 'Line three.'],
      );
      expect(
        tts.extractParagraphs(
          '<div id="readerViewContent">Intro<p>para</p> tail</div>',
        ),
        ['Intro', 'para', 'tail'],
      );
    });

    test('highlighting numbers the same paragraphs', () {
      const html = '<div id="readerViewContent">One<br>Two<p>Three</p></div>';
      final (marked, count) = tts.highlightHtml(html, 1);
      expect(count, tts.extractParagraphs(html).length);
      expect(
        RegExp(
          r'data-tts-index="1"[^>]*data-tts-active|data-tts-active[^>]*data-tts-index="1"',
        ).hasMatch(marked),
        isTrue,
      );
      expect(marked, contains('Two'));
    });
  });

  group('highlight', () {
    test('wrapped paragraphs are read once, innermost first', () {
      expect(
        tts.extractParagraphs('<div><div><p>One</p><p>Two</p></div></div>'),
        ['One', 'Two'],
      );
    });

    test('the word is wrapped across inline markup', () {
      final (marked, _) = tts.highlightHtml(
        '<p>Say <b>hello</b> there</p>',
        0,
        wordStart: 4,
        wordEnd: 9,
      );
      expect(marked, contains('<span data-tts-word="true">hello</span>'));
    });
  });

  group('voice choice', () {
    test('a language as speech engines name it', () {
      expect(speechLocale('en'), 'en');
      expect(speechLocale('en_us'), 'en-US');
      expect(speechLocale('zh'), 'zh-CN');
      expect(speechLocale('zh-Hant'), 'zh-TW');
      expect(speechLocale('zh-Hans-CN'), 'zh-CN');
      expect(speechLocale('es-419'), 'es-419');
    });

    test('the best installed voice: its region, then its quality', () {
      expect(bestVoice(_voices, 'en-US')?['name'], 'Ava');
      expect(bestVoice(_voices, 'en-GB')?['name'], 'Daniel');
      expect(bestVoice(_voices, 'en')?['name'], 'Ava');
      expect(bestVoice(_voices, 'zh-CN')?['name'], 'Tingting');
      expect(bestVoice(_voices, 'zh-TW')?['name'], 'Meijia');
      expect(bestVoice(_voices, 'zh-HK')?['name'], 'Sinji');
      // A compact voice is left to the system, which picks its own.
      expect(bestVoice(_voices, 'fr-FR'), isNull);
    });
  });

  group('voice', () {
    final calls = <String>[];

    Future<void> platform(String method, [Object? arguments]) =>
        binding.defaultBinaryMessenger.handlePlatformMessage(
          'flutter_tts',
          const StandardMethodCodec().encodeMethodCall(
            MethodCall(method, arguments),
          ),
          (_) {},
        );

    setUp(() {
      // Read aloud is off on Linux, which has no engine; the channel is mocked.
      debugPlatformOverride = TargetPlatform.windows;
      calls.clear();
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        (call) async {
          calls.add(call.method);
          return 1;
        },
      );
    });

    tearDown(() async {
      await tts.stop();
      await platform('speak.onCancel'); // what the platform sends back
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        null,
      );
      debugPlatformOverride = null;
    });

    test('an engine error is reported and stops the voice', () async {
      await tts.speak('<p>One</p>');
      final errors = <String>[];
      final sub = tts.errorStream.listen(errors.add);
      await platform('speak.onError', 'no engine');
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(errors, ['no engine']);
      expect(tts.state, TtsState.stopped);
    });

    test('stop does not move the reader to the first paragraph', () async {
      await tts.speak('<p>One</p><p>Two</p>', startIndex: 1);
      final indexes = <int>[];
      final sub = tts.paragraphIndexStream.listen(indexes.add);
      await tts.stop();
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(indexes, isEmpty);
    });

    test('speaks with the best voice for its language', () async {
      Object? voice;
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        (call) async {
          calls.add(call.method);
          if (call.method == 'getVoices') return _voices;
          if (call.method == 'setVoice') voice = call.arguments;
          return 1;
        },
      );
      await tts.setLanguage('zh');
      await tts.speak('<p>一</p>');
      expect(calls, containsAllInOrder(['setLanguage', 'setVoice', 'speak']));
      expect((voice as Map)['name'], 'Tingting');
      await tts.setLanguage(null);
    });

    test('a short paragraph skipped to still ends on its own', () async {
      await tts.speak('<p>One</p><p>* * *</p><p>Three</p>');
      await tts.skipNext();
      expect(tts.currentIndex, 1);
      await platform('speak.onCancel'); // the skipped utterance's
      await platform('speak.onComplete'); // the short one's
      expect(tts.currentIndex, 2);
      expect(tts.state, TtsState.playing);
    });
  });
}

Map<String, String> _voice(String name, String locale, String quality) => {
  'name': name,
  'locale': locale,
  'quality': quality,
  'identifier': 'com.apple.voice.$quality.$locale.$name',
};

final _voices = [
  _voice('Albert', 'en-US', 'default'),
  _voice('Daniel', 'en-GB', 'premium'),
  _voice('Evan', 'en-US', 'enhanced'),
  _voice('Ava', 'en-US', 'premium'),
  _voice('Sinji', 'zh-HK', 'premium'),
  _voice('Tingting', 'zh-CN', 'enhanced'),
  _voice('Lili', 'zh-CN', 'default'),
  _voice('Meijia', 'zh-TW', 'premium'),
  _voice('Thomas', 'fr-FR', 'default'),
];
