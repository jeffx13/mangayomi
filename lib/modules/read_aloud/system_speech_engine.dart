import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mangayomi/modules/read_aloud/speech_engine.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:path_provider/path_provider.dart';

/// flutter_tts. A voice id is JSON of `locale` and, for a chosen one, `name`
/// and `identifier`; a locale alone leaves the voice to the system.
class SystemSpeechEngine implements SpeechEngine {
  /// The platform's callbacks don't name their utterance, so the next one waits
  /// for the last one's end, but no longer than this.
  static const _endWindow = Duration(milliseconds: 300);

  FlutterTts? _tts;
  Future<FlutterTts>? _starting;

  _Utterance? _current; // the latest speak
  _Utterance? _live; // the one the platform was given and has not ended
  String? _voice;
  double? _rate, _pitch;

  Future<FlutterTts> _ready() async {
    if (_tts != null) return _tts!;
    try {
      return _tts = await (_starting ??= _start());
    } finally {
      _starting = null;
    }
  }

  Future<FlutterTts> _start() async {
    final tts = FlutterTts()
      ..setCompletionHandler(() => _ended(true))
      ..setCancelHandler(() => _ended(false))
      ..setErrorHandler((message) {
        final u = _live;
        _live = null;
        u?.end();
        if (u != null && !u.done.isCompleted) {
          u.done.completeError(SpeechEngineError('$message'));
        }
      })
      ..setProgressHandler((text, start, end, _) {
        final u = _live;
        if (u == null || u != _current) return;
        // Android reports a resumed utterance as the rest of its text.
        final shift = u.spoken.length - text.length;
        if (shift < 0 || !u.spoken.endsWith(text)) return;
        u.onWord?.call(u.from + shift + start, u.from + shift + end);
      });
    // A first call to the platform tells whether it has an engine at all.
    await tts.awaitSpeakCompletion(false);
    // Without one Android takes a text and never says that it can't be read.
    final engines = isAndroid ? await tts.getEngines : null;
    if (engines case List(isEmpty: true)) {
      throw SpeechEngineError(
        localizedMessage((l10n) => l10n.tts_fail_no_voice),
      );
    }
    return tts;
  }

  void _ended(bool whole) {
    final u = _live;
    _live = null;
    u?.end();
    if (u != null && !u.done.isCompleted) u.done.complete(whole);
  }

  /// Stops what the platform speaks and waits for it to say so.
  Future<void> _quiet() async {
    final u = _live;
    if (u == null) return;
    await _tts!.stop();
    await u.ended.future.timeout(_endWindow, onTimeout: () {});
    if (_live == u) _live = null;
  }

  Future<void> _apply(
    FlutterTts tts,
    String voice,
    double rate,
    double pitch,
  ) async {
    if (rate != _rate) {
      await tts.setSpeechRate(platformRate(rate));
      _rate = rate;
    }
    if (pitch != _pitch) {
      await tts.setPitch(pitch);
      _pitch = pitch;
    }
    if (voice != _voice) {
      final v = voice.isEmpty ? const {} : jsonDecode(voice) as Map;
      // Setting the language drops the voice, so the voice comes after.
      if (v['locale'] is String) await tts.setLanguage(v['locale'] as String);
      if (v['name'] is String) {
        await tts.setVoice({
          for (final MapEntry(:key, :value) in v.entries)
            if (value is String) '$key': value,
        });
      }
      _voice = voice;
    }
  }

  @override
  Future<bool> speak(
    String text, {
    int from = 0,
    String scope = '',
    required String voice,
    required double rate,
    required double pitch,
    void Function(int start, int end)? onWord,
  }) async {
    _current?.cut();
    final u = _current = _Utterance(text.substring(from), from, onWord);
    try {
      final tts = await _ready();
      await _quiet();
      if (u.done.isCompleted) return false;
      await _apply(tts, voice, rate, pitch);
      if (u.done.isCompleted) return false;
      _live = u;
      var taken = await tts.speak(u.spoken);
      if (taken != 1 && _live == u) {
        // A synthesizer left paused takes speak for resume, with nothing to
        // resume: stopping it clears that.
        await tts.stop();
        if (u.done.isCompleted) return false;
        taken = await tts.speak(u.spoken);
      }
      if (taken != 1 && _live == u) {
        throw SpeechEngineError(
          localizedMessage((l10n) => l10n.tts_fail_refused),
        );
      }
    } on SpeechEngineError {
      if (_live == u) _live = null;
      rethrow;
    } catch (e) {
      if (_live == u) _live = null;
      throw SpeechEngineError('$e');
    }
    return u.done.future;
  }

  @override
  Future<bool> pause() async {
    final u = _live;
    if (u == null || u != _current || u.paused) return false;
    u.paused = true;
    final ok = await _tts!.pause() == 1;
    if (!ok) u.paused = false;
    return ok && _live == u;
  }

  @override
  Future<bool> resume() async {
    final u = _live;
    if (u == null || u != _current || !u.paused) return false;
    u.paused = false;
    // Given the paused text again, the platform carries it on.
    return await _tts!.speak(u.spoken) == 1 && _live == u;
  }

  @override
  Future<void> stop() async {
    _current?.cut();
    _current = null;
    await _quiet();
  }

  @override
  void prepare(
    Iterable<SpeechText> upcoming, {
    required String voice,
    String? quoteVoice,
    required double rate,
    required double pitch,
  }) {}

  @override
  void retain(Set<String> scopes) {}

  /// [text] as a WAV file; null while the voice speaks, and where flutter_tts
  /// writes none or none that can be found.
  Future<Uint8List?> toFile(String text, {required String voice}) async {
    if (!(isIOS || isMacOS) || _live != null) return null;
    final tts = await _ready();
    await _apply(tts, voice, 1, 1);
    // macOS takes a name alone and writes among the documents.
    final folder = isMacOS
        ? await getApplicationDocumentsDirectory()
        : await getTemporaryDirectory();
    final name = 'word-${DateTime.now().microsecondsSinceEpoch}.wav';
    final file = File('${folder.path}/$name');
    await tts.awaitSynthCompletion(true);
    try {
      await tts
          .synthesizeToFile(text, isMacOS ? name : file.path, !isMacOS)
          .timeout(const Duration(seconds: 8));
      return await file.readAsBytes();
    } finally {
      await tts.awaitSynthCompletion(false);
      if (file.existsSync()) await file.delete();
    }
  }

  Future<List<dynamic>> languages() async =>
      await (await _ready()).getLanguages;

  /// The installed voices: name, locale and, on Apple's systems, quality and
  /// identifier.
  Future<List<Map<String, String>>> voices() async {
    final all = await (await _ready()).getVoices;
    return [
      if (all is List)
        for (final v in all)
          if (v is Map) {for (final e in v.entries) '${e.key}': '${e.value}'},
    ];
  }

  /// Apple's pace at each rate, 1 at 0.5, measured on macOS 26 (Samantha,
  /// Daniel, Tingting; Eloquence speeds up more past 1.5).
  static const _appleRates = [
    (speed: 0.5, rate: 0.0),
    (speed: 0.59, rate: 0.1),
    (speed: 0.72, rate: 0.2),
    (speed: 0.77, rate: 0.28),
    (speed: 0.83, rate: 0.35),
    (speed: 0.91, rate: 0.42),
    (speed: 1.0, rate: 0.5),
    (speed: 1.08, rate: 0.52),
    (speed: 1.29, rate: 0.55),
    (speed: 1.59, rate: 0.6),
    (speed: 1.83, rate: 0.65),
    (speed: 2.11, rate: 0.7),
    (speed: 2.49, rate: 0.75),
    (speed: 2.8, rate: 0.8),
    (speed: 3.52, rate: 0.9),
    (speed: 4.03, rate: 1.0),
  ];

  /// The rate flutter_tts takes for [speed] times a voice's normal pace: half
  /// of it, except that Windows adds a half back and Apple's scale is its own.
  static double platformRate(double speed) {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS || TargetPlatform.macOS:
        var below = _appleRates.first;
        for (final above in _appleRates) {
          if (above.speed >= speed) {
            final span = above.speed - below.speed;
            return span <= 0
                ? above.rate
                : below.rate +
                      (above.rate - below.rate) * (speed - below.speed) / span;
          }
          below = above;
        }
        return below.rate;
      case TargetPlatform.windows:
        return speed - 0.5;
      default:
        return speed / 2;
    }
  }
}

class _Utterance {
  _Utterance(this.spoken, this.from, this.onWord);

  /// The part of the text the platform was given, which starts at [from].
  final String spoken;
  final int from;
  final void Function(int start, int end)? onWord;

  /// Completes with what [SpeechEngine.speak] answers.
  final done = Completer<bool>();

  /// Completes when the platform has reported its end.
  final ended = Completer<void>();
  bool paused = false;

  void cut() {
    if (!done.isCompleted) done.complete(false);
  }

  void end() {
    if (!ended.isCompleted) ended.complete();
  }
}
