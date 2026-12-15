import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mangayomi/modules/novel/tts/speech_engine.dart';

/// The system's voices, through flutter_tts. A voice id is the JSON of a
/// `locale` and, for a chosen voice, its `name` and `identifier`; with only a
/// locale the system picks its voice for the language.
class SystemSpeechEngine implements SpeechEngine {
  /// How long a stopped utterance has to report its end. The platform's
  /// callbacks do not say which utterance they are about, so the next one
  /// waits for the last one's; one that never comes must not hold it up.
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
        throw const SpeechEngineError('The system did not take the text.');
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
    required double rate,
    required double pitch,
  }) {}

  @override
  void retain(Set<String> scopes) {}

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

  /// How fast Apple's voices speak at each rate, in times their normal pace,
  /// which is at 0.5: measured on macOS 26, where Samantha, Daniel and
  /// Tingting agree. (Eloquence's voices speed up more past 1.5.)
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
