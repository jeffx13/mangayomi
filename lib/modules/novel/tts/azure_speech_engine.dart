import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:mangayomi/modules/novel/tts/azure_speech.dart';
import 'package:mangayomi/modules/novel/tts/speech_engine.dart';

/// Plays the audio files the engine makes: media_kit's player in the app, a
/// fake in tests.
abstract interface class AzureAudioPlayer {
  /// The playing file's position, a few times a second.
  Stream<Duration> get position;

  /// Plays [path] from [from], at [rate] with the voice's pitch kept, and
  /// completes true at its end, or false when [stop] or another [play] cut it
  /// off. Starts held when [paused], until [resume]. Throws
  /// [SpeechEngineError] when the file cannot be played.
  Future<bool> play(
    String path, {
    required double rate,
    Duration from = Duration.zero,
    bool paused = false,
  });

  Future<void> pause();

  Future<void> resume();

  Future<void> stop();

  Future<void> dispose();
}

typedef AzureSynthesizer = Future<AzureAudio> Function(
  String text, {
  required String voice,
  double pitch,
  AzureCancel? cancel,
});

class _Clip {
  const _Clip(this.path, this.words);
  final String path;
  final List<AzureWord> words;
}

class _Fetch {
  final cancel = AzureCancel();
  late final Future<_Clip> future;
}

class _Job {
  const _Job(this.text, this.voice, this.pitch, this.base);
  final String text;
  final String voice;
  final double pitch;
  final String base;
}

class _Call {
  final _cut = Completer<void>();
  bool get cut => _cut.isCompleted;
  Future<void> get whenCut => _cut.future;
  void doCut() {
    if (!_cut.isCompleted) _cut.complete();
  }
}

class _Span {
  const _Span(this.at, this.start, this.end);
  final Duration at;
  final int start;
  final int end;
}

/// Reads aloud in Azure's neural voices: audio made ahead, kept on disk per
/// chapter, played through [AzureAudioPlayer] with word timings.
class AzureSpeechEngine implements SpeechEngine {
  AzureSpeechEngine({
    required this.synthesize,
    required this.player,
    required this.cacheDir,
    this.lookahead = 3,
    this.concurrency = 2,
  });

  final AzureSynthesizer synthesize;
  final AzureAudioPlayer player;
  final Directory cacheDir;

  /// How many of the upcoming texts are made ahead.
  final int lookahead;

  /// How many are made at once.
  final int concurrency;

  String _book = '_';
  int _section = 0;
  _Call? _call;
  bool _paused = false;
  bool _playing = false;
  String? _speaking;

  final _fetches = <String, _Fetch>{};
  final _prefetching = <String>{};
  var _queue = Queue<_Job>();

  static String _bookDir(String book) =>
      sha1.convert(utf8.encode(book)).toString().substring(0, 16);

  /// Sets where the audio made from now on is kept: [section] of [book].
  void cacheScope(String book, int section) {
    _book = _bookDir(book);
    _section = section;
  }

  /// Deletes the audio of [book]'s sections other than [sections].
  Future<void> retain(String book, Set<int> sections) async {
    final dir = Directory('${cacheDir.path}/${_bookDir(book)}');
    if (!await dir.exists()) return;
    await for (final e in dir.list(followLinks: false)) {
      final n = int.tryParse(e.uri.pathSegments.lastWhere((s) => s.isNotEmpty));
      if (n != null && sections.contains(n)) continue;
      try {
        await e.delete(recursive: true);
      } catch (_) {}
    }
  }

  String _base(String text, String voice, double pitch) {
    final key = sha1
        .convert(utf8.encode('$voice\n${pitch.toStringAsFixed(2)}\n$text'))
        .toString();
    return '${cacheDir.path}/$_book/$_section/$key';
  }

  Future<_Clip?> _cached(String base) async {
    final meta = File('$base.json');
    final audio = File('$base.mp3');
    try {
      if (!await meta.exists() || !await audio.exists()) return null;
      final j = jsonDecode(await meta.readAsString()) as Map<String, dynamic>;
      if (await audio.length() != j['bytes']) throw const FormatException();
      return _Clip(audio.path, [
        for (final w in j['words'] as List)
          AzureWord.fromJson(w as Map<String, dynamic>),
      ]);
    } catch (_) {
      await _drop(base);
      return null;
    }
  }

  Future<void> _drop(String base) async {
    for (final ext in const ['.mp3', '.json', '.mp3.tmp', '.json.tmp']) {
      try {
        await File('$base$ext').delete();
      } catch (_) {}
    }
  }

  /// The audio file is written first and the meta file, which says how long
  /// the audio is, last: a file the meta does not vouch for is not used.
  Future<_Clip> _make(_Job job, AzureCancel cancel) async {
    final hit = await _cached(job.base);
    if (hit != null) return hit;
    final a = await synthesize(
      job.text,
      voice: job.voice,
      pitch: job.pitch,
      cancel: cancel,
    );
    if (cancel.cancelled) {
      throw const SpeechEngineError('Cancelled.', fallback: false);
    }
    try {
      await File(job.base).parent.create(recursive: true);
      final tmp = File('${job.base}.mp3.tmp');
      await tmp.writeAsBytes(a.bytes, flush: true);
      await tmp.rename('${job.base}.mp3');
      final metaTmp = File('${job.base}.json.tmp');
      await metaTmp.writeAsString(
        jsonEncode({
          'bytes': a.bytes.length,
          'words': [for (final w in a.words ?? const <AzureWord>[]) w.toJson()],
        }),
        flush: true,
      );
      await metaTmp.rename('${job.base}.json');
    } on FileSystemException catch (e) {
      await _drop(job.base);
      throw SpeechEngineError('Could not keep the audio: ${e.message}');
    }
    return _Clip('${job.base}.mp3', a.words ?? const []);
  }

  _Fetch _start(_Job job) {
    final f = _Fetch();
    f.future = _make(job, f.cancel).whenComplete(() {
      if (identical(_fetches[job.base], f)) _fetches.remove(job.base);
    });
    f.future.ignore();
    _fetches[job.base] = f;
    return f;
  }

  @override
  void prepare(
    List<String> upcoming, {
    required String voice,
    required double rate,
    required double pitch,
  }) {
    final jobs = <_Job>[
      for (final t
          in upcoming.where((t) => t.trim().isNotEmpty).take(lookahead))
        _Job(t, voice, pitch, _base(t, voice, pitch)),
    ];
    final wanted = {for (final j in jobs) j.base, ?_speaking};
    for (final base in _prefetching.toList()) {
      if (wanted.contains(base)) continue;
      _fetches[base]?.cancel.cancel();
      _fetches.remove(base);
      _prefetching.remove(base);
    }
    _queue = Queue.of(jobs.where((j) => !_fetches.containsKey(j.base)));
    _pump();
  }

  void _pump() {
    while (_prefetching.length < concurrency && _queue.isNotEmpty) {
      final job = _queue.removeFirst();
      if (_fetches.containsKey(job.base)) continue;
      final f = _start(job);
      _prefetching.add(job.base);
      f.future
          .then(
            (_) {
              _prefetching.remove(job.base);
            },
            onError: (Object _) {
              // A key or quota that fails once fails for the rest.
              _prefetching.remove(job.base);
              _queue.clear();
            },
          )
          .whenComplete(_pump);
    }
  }

  /// The words of [text] that [words] name, as offsets in it, in order.
  static List<_Span> _spans(String text, List<AzureWord> words) {
    final out = <_Span>[];
    var at = 0;
    for (final w in words) {
      if (!RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(w.text)) continue;
      final i = text.indexOf(w.text, at);
      if (i < 0 || i - at > 64) continue;
      out.add(_Span(w.start, i, i + w.text.length));
      at = i + w.text.length;
    }
    return out;
  }

  @override
  Future<bool> speak(
    String text, {
    int from = 0,
    required String voice,
    required double rate,
    required double pitch,
    void Function(int start, int end)? onWord,
  }) async {
    final call = _Call();
    _call?.doCut();
    _call = call;
    _speaking = null;
    if (_playing) await player.stop();
    if (call.cut) return false;
    if (text.trim().isEmpty) return true;

    final job = _Job(text, voice, pitch, _base(text, voice, pitch));
    _speaking = job.base;
    final running = _fetches[job.base];
    if (running == null) _queue.removeWhere((j) => j.base == job.base);
    final fetch = running ?? _start(job);
    final _Clip? clip;
    try {
      clip = await Future.any<_Clip?>([
        fetch.future,
        call.whenCut.then((_) => null),
      ]);
    } finally {
      // A fetch only this call wanted is not worth finishing.
      if (call.cut && !_prefetching.contains(job.base)) fetch.cancel.cancel();
    }
    if (clip == null || call.cut) return false;

    final spans = _spans(text, clip.words);
    if (from > 0 && spans.isEmpty) {
      // Made without word timings: only the rest of it can start there.
      return speak(
        text.substring(from),
        voice: voice,
        rate: rate,
        pitch: pitch,
        onWord: (start, end) => onWord?.call(from + start, from + end),
      );
    }
    var next = 0;
    while (next < spans.length && spans[next].end <= from) {
      next++;
    }
    if (next == spans.length && from > 0) {
      _over(call);
      return true;
    }
    final start = from > 0 ? spans[next].at : Duration.zero;
    final sub = player.position.listen((p) {
      var hit = -1;
      while (next < spans.length && spans[next].at <= p) {
        hit = next++;
      }
      if (hit >= 0) onWord?.call(spans[hit].start, spans[hit].end);
    });
    _playing = true;
    try {
      final ended = await player.play(
        clip.path,
        rate: rate,
        from: start,
        paused: _paused,
      );
      return ended && !call.cut;
    } on SpeechEngineError {
      await _drop(job.base);
      rethrow;
    } finally {
      await sub.cancel();
      if (identical(_call, call) || _call == null) _playing = false;
      _over(call);
    }
  }

  void _over(_Call call) {
    if (!identical(_call, call)) return;
    _call = null;
    _speaking = null;
  }

  @override
  Future<bool> pause() async {
    if (_call == null) return false;
    _paused = true;
    await player.pause();
    return true;
  }

  @override
  Future<bool> resume() async {
    _paused = false;
    if (_call == null) return false;
    await player.resume();
    return true;
  }

  @override
  Future<void> stop() async {
    _call?.doCut();
    _call = null;
    _speaking = null;
    _paused = false;
    _queue.clear();
    if (_playing) await player.stop();
  }

  Future<void> dispose() async {
    await stop();
    for (final f in _fetches.values) {
      f.cancel.cancel();
    }
    _fetches.clear();
    _prefetching.clear();
    await player.dispose();
  }
}
