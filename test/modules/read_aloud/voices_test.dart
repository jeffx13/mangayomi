import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/read_aloud/voices.dart';

Voice voice(String name, String locale, String quality) => {
  'name': name,
  'locale': locale,
  'quality': quality,
  'identifier': 'com.apple.voice.$quality.$locale.$name',
};

void main() {
  final voices = [
    voice('Albert', 'en-US', 'default'),
    voice('Daniel', 'en-GB', 'premium'),
    voice('Evan', 'en-US', 'enhanced'),
    voice('Ava', 'en-US', 'premium'),
    voice('Sinji', 'zh-HK', 'premium'),
    voice('Tingting', 'zh-CN', 'enhanced'),
    voice('Lili', 'zh-CN', 'default'),
    voice('Meijia', 'zh-TW', 'premium'),
    voice('Thomas', 'fr-FR', 'default'),
  ];

  test('a language as speech engines name it', () {
    expect(speechLocale('en'), 'en');
    expect(speechLocale('en_US'), 'en-US');
    expect(speechLocale('zh'), 'zh-CN');
    expect(speechLocale('zh-Hans'), 'zh-CN');
    expect(speechLocale('zh-Hant'), 'zh-TW');
    expect(speechLocale('zh-Hant-HK'), 'zh-HK');
  });

  test('the best installed voice: its region, then its quality', () {
    expect(bestVoice(voices, 'en-US')?['name'], 'Ava');
    expect(bestVoice(voices, 'en')?['name'], 'Ava');
    expect(bestVoice(voices, 'en-GB')?['name'], 'Daniel');
    expect(bestVoice(voices, 'zh-CN')?['name'], 'Tingting');
    expect(bestVoice(voices, 'zh-TW')?['name'], 'Meijia');
    // Hong Kong's voices speak Cantonese.
    expect(bestVoice(voices, 'zh-HK')?['name'], 'Sinji');
    // A compact voice is left to the system, which picks its own.
    expect(bestVoice(voices, 'fr-FR'), isNull);
  });

  test('regions of a language share a voice, except Cantonese', () {
    expect(voiceKey('en-US'), voiceKey('en_GB'));
    expect(voiceKey('zh-Hans'), voiceKey('zh-TW'));
    expect(voiceKey('zh-HK'), isNot(voiceKey('zh-CN')));
  });

  test('a voice is the same by its identifier, or its name and locale', () {
    final ava = voice('Ava', 'en-US', 'premium');
    expect(sameVoice(ava, voice('Ava', 'en-US', 'enhanced')), isFalse);
    expect(sameVoice({'name': 'Ava', 'locale': 'en-US'}, ava), isTrue);
    expect(sameVoice({'name': 'Ava', 'locale': 'en-GB'}, ava), isFalse);
  });
}
