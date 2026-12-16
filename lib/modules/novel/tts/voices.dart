/// A voice as the system lists it: name, locale and, on Apple's systems,
/// quality and identifier.
typedef Voice = Map<String, String>;

/// [tag] (en-US, zh-Hans, zh_TW) as speech engines name languages: language
/// and region, a Chinese script standing for its usual region.
String speechLocale(String tag) {
  final parts = tag.replaceAll('_', '-').split('-');
  final language = parts.first.toLowerCase();
  var region = parts
      .skip(1)
      .where((p) => p.length == 2 || (p.length == 3 && int.tryParse(p) != null))
      .firstOrNull
      ?.toUpperCase();
  if (language == 'zh') {
    region ??= parts.any((p) => p.toLowerCase() == 'hant') ? 'TW' : 'CN';
  }
  return region == null ? language : '$language-$region';
}

/// The key a voice is kept under for [language]: the language, which its
/// regions share, except Hong Kong's Chinese, which is Cantonese.
String voiceKey(String language) {
  final locale = speechLocale(language).toLowerCase();
  return locale == 'zh-hk' ? 'yue' : locale.split('-').first;
}

/// Whether [voice] is one of Azure's, whose name is its ShortName.
bool isCloudVoice(Voice voice) => voice['engine'] == 'azure';

/// Whether Apple calls [voice] enhanced or premium, which its owner
/// downloaded. The others come with the device: compact, robotic and joke
/// voices by the dozen.
bool isNaturalVoice(Voice voice) =>
    voice['quality'] == 'premium' || voice['quality'] == 'enhanced';

bool sameVoice(Voice a, Voice b) {
  final x = a['identifier'], y = b['identifier'];
  return x != null && y != null
      ? x == y
      : a['name'] == b['name'] && a['locale'] == b['locale'];
}

/// The best of [voices] for [language], a [speechLocale]: an enhanced or
/// premium voice, one of the language's own region first, or null to leave
/// it to the system, which speaks a language with its compact voice. Hong
/// Kong's voices speak Cantonese, so only zh-HK gets one.
Voice? bestVoice(List<Voice> voices, String language) {
  final want = language.toLowerCase();
  final base = want.split('-').first;
  String locale(Voice v) => speechLocale(v['locale'] ?? '').toLowerCase();
  int quality(Voice v) => v['quality'] == 'premium' ? 0 : 1;
  int rank(Voice v) => (locale(v) == want ? 0 : 2) + quality(v);
  return ([
        for (final v in voices)
          if (isNaturalVoice(v) &&
              locale(v).split('-').first == base &&
              (base != 'zh' || (locale(v) == 'zh-hk') == (want == 'zh-hk')))
            v,
      ]..sort((a, b) {
        final r = rank(a).compareTo(rank(b));
        return r != 0 ? r : '${a['name']}'.compareTo('${b['name']}');
      }))
      .firstOrNull;
}
