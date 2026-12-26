import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech_settings.dart';
import 'package:mangayomi/modules/read_aloud/speech_engine.dart';
import 'package:mangayomi/modules/read_aloud/system_speech_engine.dart';
import 'package:mangayomi/modules/read_aloud/voices.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Who reads: the voice kept for the language, the system's, or the cloud's.
class SpeechVoices {
  SpeechVoices({SpeechEngine? engine, required this._cloud}) : _given = engine;

  final system = SystemSpeechEngine();
  final SpeechEngine? _given;

  /// The device's own engine, or the one a test puts there.
  SpeechEngine get local => _given ?? system;

  /// The engine of the [isCloudVoice] ones; null while it has no key.
  final Future<SpeechEngine?> Function() _cloud;

  /// Whether the cloud voice failed, so the system's reads on in its place:
  /// until the next text, or until it is asked again.
  bool cloudFailed = false;

  String? _language;
  Map<String, Map<String, String>> _kept = const {};
  Map<String, Map<String, String>> _dialogue = const {};

  /// The system's voices worth choosing; null until it was asked.
  List<Voice>? _installed;

  /// Takes the language of what is read, null for the system's; false when it
  /// had it.
  bool setLanguage(String? language) {
    if (language == _language) return false;
    _language = language;
    return true;
  }

  /// False when unchanged. A language without an installed voice is read in the
  /// cloud's or the best installed one.
  bool setVoices(
    Map<String, Map<String, String>> voices, [
    Map<String, Map<String, String>> dialogue = const {},
  ]) {
    if (mapEquals(_kept.map(_flat), voices.map(_flat)) &&
        mapEquals(_dialogue.map(_flat), dialogue.map(_flat))) {
      return false;
    }
    _kept = voices;
    _dialogue = dialogue;
    cloudFailed = false;
    return true;
  }

  static MapEntry<String, String> _flat(String key, Map<String, String> v) =>
      MapEntry(key, '${v['locale']} ${v['name']} ${v['identifier']}');

  /// The system's voices worth choosing. Asked again after a voice was
  /// downloaded, so that the reading can use it too.
  Future<List<Voice>> installed() async {
    if (!readAloudAvailable) return const [];
    try {
      final voices = await system.voices();
      return _installed = isApple ? [...voices.where(isNaturalVoice)] : voices;
    } catch (e) {
      AppLogger.log('[read aloud] no voices: $e');
      return const [];
    }
  }

  Future<void> load() async {
    if (_installed == null) await installed();
  }

  static String _localeOf(String? language) => speechLocale(
    language ?? PlatformDispatcher.instance.locale.toLanguageTag(),
  );

  /// The system's voice for [language], or for what is read when it is empty,
  /// as its engine names it.
  String systemVoice([String language = '']) {
    final locale = _localeOf(language.isEmpty ? _language : language);
    final kept = _kept[voiceKey(locale)];
    final installed = _installed;
    final voice =
        kept != null &&
            !isCloudVoice(kept) &&
            (installed == null || installed.any((v) => sameVoice(v, kept)))
        ? kept
        : bestVoice(installed ?? const [], locale);
    return jsonEncode({'locale': locale, ...?voice});
  }

  /// The engine and voice for what stands in quotation marks; null while the
  /// language has no voice of its own for it, or that one can't be had.
  Future<(SpeechEngine, String)?> dialogue() async {
    final locale = _localeOf(_language);
    final voice = _dialogue[voiceKey(locale)];
    if (voice == null) return null;
    if (isCloudVoice(voice)) {
      if (cloudFailed) return null;
      final engine = await _cloud();
      return engine == null ? null : (engine, voice['name']!);
    }
    if (_installed case final installed?
        when !installed.any((v) => sameVoice(v, voice))) {
      return null;
    }
    return (local, jsonEncode({'locale': locale, ...voice}));
  }

  /// [voice] as the system's engine names it.
  static String systemId(Voice voice) =>
      jsonEncode({'locale': speechLocale(voice['locale'] ?? ''), ...voice});

  /// The engine for a cloud voice; null while it has no key.
  Future<SpeechEngine?> cloud() => _cloud();

  /// The engine to read with, and its voice: the one kept for the language,
  /// else the cloud's while it has a key.
  Future<(SpeechEngine, String)> chosen() async {
    final key = voiceKey(_localeOf(_language));
    final voice = _kept[key] ?? azureVoiceFor(key);
    if (voice != null && isCloudVoice(voice) && !cloudFailed) {
      if (await _cloud() case final engine?) return (engine, voice['name']!);
    }
    return (local, systemVoice());
  }
}
