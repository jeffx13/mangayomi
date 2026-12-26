import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech.dart';
import 'package:mangayomi/modules/read_aloud/sentences.dart';
import 'package:mangayomi/modules/read_aloud/speech_engine.dart';
import 'package:mangayomi/utils/localized_message.dart';

/// Plays the audio files the engine makes: media_kit's player in the app, a
/// fake in tests.
abstract interface class AzureAudioPlayer {
  /// The playing file's position, a few times a second.
  Stream<Duration> get position;

  /// Keeps the pitch at [rate]. Completes false when cut off; [paused] holds it
  /// until [resume]. Throws [SpeechEngineError].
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

/// Makes one audio file that reads [texts], a paragraph each, in [voice], or
/// each in its own of [voices].
typedef AzureSynthesizer = Future<AzureAudio> Function(
  List<String> texts, {
  required String voice,
  List<String>? voices,
  double pitch,
  AzureCancel? cancel,
});

/// A word of a text: when it is heard in the audio file, and where it is.
typedef _Word = ({Duration at, int from, int to});

/// A text's audio: from [start] to [end], or the file's end, of [path].
class _Clip {
  const _Clip(this.path, this.start, this.end, this.words);
  final String path;
  final Duration start;
  final Duration? end;
  final List<_Word> words;

  /// Whether its audio is in the one before it, with no word of its own.
  bool get silent => start == end;
}

class _Job {
  const _Job(this.text, this.voice, this.pitch, this.base);
  final String text;
  final String voice;
  final double pitch;

  /// Its files' path, without the extension.
  final String base;
}

/// A request in flight, for one or more texts.
class _Fetch {
  _Fetch(this.jobs, {required this.own});
  final List<_Job> jobs;

  /// Made for one text alone, which was to be spoken at once.
  final bool own;
  final cancel = AzureCancel();
  late final Future<void> done;
}

class _Call {
  final _cut = Completer<void>();
  bool get cut => _cut.isCompleted;
  Future<void> get whenCut => _cut.future;
  void doCut() {
    if (!_cut.isCompleted) _cut.complete();
  }
}

/// A file in the player. It plays on at the end of a text, into the next one.
class _Playing {
  _Playing(this.path, this.rate);
  final String path;
  final double rate;
  late final Future<bool> ended;

  /// Where the last text spoken from it ended, for the next to go on from.
  Duration? upTo;
}

/// Azure's voices, their audio made ahead and kept on disk per chapter. A
/// request takes many paragraphs: a free key allows 20 requests a minute.
class AzureSpeechEngine implements SpeechEngine {
  AzureSpeechEngine({
    required this.synthesize,
    required this.player,
    required this.cacheDir,
  });

  final AzureSynthesizer synthesize;
  final AzureAudioPlayer player;
  final Directory cacheDir;

  /// How long a request may grow, in letters (about 14 a second): the first
  /// one short, as it is waited for, and later ones about a minute of speech.
  static const _first = 300, _most = 900;

  /// How many voice changes the service takes in one request.
  static const _changes = 50;

  /// The letters to have ready ahead at the normal pace: 20 seconds' worth.
  static const _ahead = 280;

  _Call? _call;
  _Playing? _playing;
  bool _paused = false;

  /// The requests in flight, by each text's [_Job.base].
  final _fetches = <String, _Fetch>{};

  /// Whether requests come back with word timings, without which a file can't
  /// be told apart into its texts.
  bool _timed = true;

  static String _hash(String s) => sha1.convert(utf8.encode(s)).toString();

  String _dir(String scope) =>
      '${cacheDir.path}/${_hash(scope).substring(0, 16)}';

  _Job _job(SpeechText t, String voice, double pitch) => _Job(
    t.text,
    voice,
    pitch,
    '${_dir(t.scope)}/'
    '${_hash('$voice\n${pitch.toStringAsFixed(2)}\n${t.text}')}',
  );

  @override
  void retain(Set<String> scopes) {
    final keep = {for (final s in scopes) _dir(s).split('/').last};
    unawaited(() async {
      try {
        await for (final e in cacheDir.list(followLinks: false)) {
          final name = e.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
          if (!keep.contains(name)) await e.delete(recursive: true);
        }
      } on FileSystemException {
        // Not there yet, or still played: the next call gets it.
      }
    }());
  }

  /// The audio kept under [base], or null: none yet, or iOS made room and took
  /// the file, or another was made under its name.
  _Clip? _cached(String base) {
    final meta = File('$base.json');
    try {
      if (!meta.existsSync()) return null;
      final j = jsonDecode(meta.readAsStringSync()) as Map<String, dynamic>;
      final audio = File('${meta.parent.path}/${j['audio']}');
      if (audio.lengthSync() != j['bytes']) return null;
      final end = j['end'] as int?;
      return _Clip(
        audio.path,
        Duration(microseconds: j['start'] as int),
        end == null ? null : Duration(microseconds: end),
        [
          for (final w in (j['words'] as List).cast<List>())
            (
              at: Duration(microseconds: w[0] as int),
              from: w[1] as int,
              to: w[2] as int,
            ),
        ],
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _drop(String base) async {
    for (final ext in const ['.json', '.json.tmp', '.mp3', '.mp3.tmp']) {
      try {
        await File('$base$ext').delete();
      } catch (_) {}
    }
  }

  Future<void> _write(String path, List<int> bytes) async {
    final tmp = File('$path.tmp');
    await tmp.writeAsBytes(bytes, flush: true);
    await tmp.rename(path);
  }

  /// One file for [jobs]. Where each text is in it is written last, so that a
  /// file nothing vouches for is not used.
  Future<void> _make(List<_Job> jobs, AzureCancel cancel) async {
    final voice = jobs.first.voice;
    final a = await synthesize(
      [for (final j in jobs) j.text],
      voice: voice,
      voices: jobs.every((j) => j.voice == voice)
          ? null
          : [for (final j in jobs) j.voice],
      pitch: jobs.first.pitch,
      cancel: cancel,
    );
    if (cancel.cancelled) {
      throw const SpeechEngineError('Cancelled.', fallback: false);
    }
    _timed = a.words != null;
    if (!_timed && jobs.length > 1) {
      throw const SpeechEngineError('Azure Speech sent no word timings.');
    }
    final audio = '${jobs.first.base}.mp3';
    try {
      await File(audio).parent.create(recursive: true);
      await _write(audio, a.bytes);
      for (final (i, clip) in _split(jobs, a.words ?? const []).indexed) {
        await _write(
          '${jobs[i].base}.json',
          utf8.encode(
            jsonEncode({
              'audio': audio.split('/').last,
              'bytes': a.bytes.length,
              'start': clip.start.inMicroseconds,
              'end': clip.end?.inMicroseconds,
              'words': [
                for (final w in clip.words) [w.at.inMicroseconds, w.from, w.to],
              ],
            }),
          ),
        );
      }
    } on FileSystemException catch (e) {
      for (final j in jobs) {
        await _drop(j.base);
      }
      throw SpeechEngineError(
        localizedMessage((l10n) => l10n.tts_fail_keep_audio(e.message)),
      );
    }
  }

  static final _letter = RegExp(r'[\p{L}\p{N}]', unicode: true);

  /// Where each of [jobs] is in the audio whose [words] these are. A text
  /// starts just before its first word, and ends where the next one starts.
  static List<_Clip> _split(List<_Job> jobs, List<AzureWord> words) {
    final all = jobs.map((j) => j.text).join('\n');
    final heard = <({AzureWord word, int from, int to})>[];
    var at = 0;
    for (final w in words) {
      if (!_letter.hasMatch(w.text)) continue;
      final i = all.indexOf(w.text, at);
      if (i < 0 || i - at > 64) continue;
      heard.add((word: w, from: i, to: at = i + w.text.length));
    }
    final clips = <_Clip>[];
    Duration? until;
    var end = all.length;
    for (final job in jobs.reversed) {
      final from = end - job.text.length;
      final first = heard.indexWhere((h) => h.from >= from && h.from < end);
      if (from > 0 && first < 0) {
        final nowhere = until ?? Duration.zero;
        clips.add(_Clip('', nowhere, nowhere, const []));
      } else {
        final own = [
          for (final h in heard)
            if (h.from >= from && h.from < end)
              (at: h.word.start, from: h.from - from, to: h.to - from),
        ];
        var start = Duration.zero;
        if (from > 0) {
          start = own.first.at - const Duration(milliseconds: 80);
          if (first > 0) {
            final before = heard[first - 1].word;
            final quiet = before.start + before.duration;
            if (start < quiet) start = quiet;
          }
        }
        clips.add(_Clip('', start, until, own));
        until = start;
      }
      end = from - 1; // at the line break before it
    }
    return clips.reversed.toList();
  }

  _Fetch _start(List<_Job> jobs, {bool own = false}) {
    final f = _Fetch(jobs, own: own);
    for (final j in jobs) {
      _fetches[j.base] = f;
    }
    f.done = _make(jobs, f.cancel).whenComplete(() => _forget(f))..ignore();
    return f;
  }

  void _forget(_Fetch f) =>
      _fetches.removeWhere((_, running) => identical(running, f));

  void _cancel(_Fetch f) {
    _forget(f);
    f.cancel.cancel();
  }

  @override
  void prepare(
    Iterable<SpeechText> upcoming, {
    required String voice,
    String? quoteVoice,
    required double rate,
    required double pitch,
  }) {
    final voices = {voice, ?quoteVoice};
    for (final f in {..._fetches.values}) {
      if (f.own) continue;
      if (f.jobs.first.pitch != pitch ||
          f.jobs.any((j) => !voices.contains(j.voice))) {
        _cancel(f);
      }
    }
    final wanted = _ahead * math.max(1, rate);
    var ready = 0;
    var group = <_Job>[];
    var size = 0;
    var changes = 0;
    void request() {
      if (group.isEmpty) return;
      _start(group);
      ready += size;
      group = [];
      size = 0;
      changes = 0;
    }

    for (final t in upcoming) {
      if (ready >= wanted) break;
      if (!_letter.hasMatch(t.text)) continue;
      final its = t.quoted ? quoteVoice : voice;
      // Another engine speaks it, and the file cannot go on past it.
      if (its == null) {
        request();
        continue;
      }
      final job = _job(t, its, pitch);
      final letters = speechLength(t.text);
      if (_fetches.containsKey(job.base) || _cached(job.base) != null) {
        request();
        ready += letters;
        continue;
      }
      // Another chapter's go in its own directory, with their own file.
      final fits = size + letters <= (ready == 0 ? _first : _most);
      if (!_timed ||
          !fits ||
          changes >= _changes - 1 ||
          group.isNotEmpty && _apart(group.first, job)) {
        request();
        if (ready >= wanted) break;
      }
      if (group.isNotEmpty && group.last.voice != job.voice) changes++;
      group.add(job);
      size += letters;
    }
    request();
  }

  static bool _apart(_Job a, _Job b) =>
      File(a.base).parent.path != File(b.base).parent.path;

  /// A request outlives its own text being cut off, as Azure bills it either
  /// way; one for another text ends it.
  Future<_Clip?> _clip(_Job job, _Call call) async {
    if (_cached(job.base) case final kept?) return kept;
    // A file goes on into its next text, which would be heard twice.
    if (_playing != null) await _silence();
    if (call.cut) return null;
    final running = _fetches[job.base];
    if (running != null) {
      // Made for several texts, it may fail where this one alone would not.
      try {
        await running.done;
      } on SpeechEngineError {
        if (running.own) rethrow;
      }
      final made = _cached(job.base);
      if (made != null || call.cut) return made;
    }
    for (final f in {..._fetches.values}) {
      if (f.own) _cancel(f);
    }
    await _start([job], own: true).done;
    return _cached(job.base);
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
    _call?.doCut();
    final call = _call = _Call();
    final job = _job((text: text, scope: scope, quoted: false), voice, pitch);
    try {
      // Dots or stars between two scenes: nothing to say.
      if (!_letter.hasMatch(text)) return true;
      final clip = await Future.any<_Clip?>([
        _clip(job, call),
        call.whenCut.then((_) => null),
      ]);
      if (call.cut) return false;
      if (clip == null) {
        throw SpeechEngineError(
          localizedMessage((l10n) => l10n.tts_fail_read_audio),
        );
      }
      if (clip.silent) return true;
      final words = clip.words;
      if (from > 0 && words.isEmpty) {
        // Made without word timings: only the rest of it can start there.
        return await speak(
          text.substring(from),
          scope: scope,
          voice: voice,
          rate: rate,
          pitch: pitch,
          onWord: (start, end) => onWord?.call(from + start, from + end),
        );
      }
      var next = from > 0 ? words.indexWhere((w) => w.to > from) : 0;
      if (next < 0) return true;

      final over = Completer<bool>();
      final sub = player.position.listen((p) {
        var hit = -1;
        while (next < words.length && words[next].at <= p) {
          hit = next++;
        }
        if (hit >= 0) onWord?.call(words[hit].from, words[hit].to);
        if (clip.end case final end? when p >= end && !over.isCompleted) {
          over.complete(true);
        }
      });
      try {
        var file = _playing;
        if (file == null ||
            file.path != clip.path ||
            file.rate != rate ||
            file.upTo != clip.start ||
            from > 0) {
          if (file != null) await _silence();
          if (call.cut) return false;
          final opened = file = _playing = _Playing(clip.path, rate);
          opened.ended = player
              .play(
                clip.path,
                rate: rate,
                from: from > 0 ? words[next].at : clip.start,
                paused: _paused,
              )
              .whenComplete(() {
                if (identical(_playing, opened)) _playing = null;
              });
        }
        file.upTo = null;
        final whole = await Future.any([
          over.future,
          file.ended,
          call.whenCut.then((_) => false),
        ]);
        if (call.cut) return false;
        file.upTo = whole ? clip.end : null;
        return whole;
      } on SpeechEngineError {
        await _drop(job.base);
        await _drop(clip.path.replaceFirst(RegExp(r'\.mp3$'), ''));
        rethrow;
      } finally {
        await sub.cancel();
      }
    } finally {
      if (identical(_call, call)) _call = null;
    }
  }

  Future<void> _silence() async {
    _playing = null;
    await player.stop();
  }

  @override
  Future<bool> pause() async {
    if (_call == null) return false;
    _paused = true;
    // At its end, the player would play the last file again.
    if (_playing != null) await player.pause();
    return true;
  }

  @override
  Future<bool> resume() async {
    _paused = false;
    if (_call == null) return false;
    if (_playing != null) await player.resume();
    return true;
  }

  @override
  Future<void> stop() async {
    _call?.doCut();
    _call = null;
    _paused = false;
    if (_playing != null) await _silence();
  }

  Future<void> dispose() async {
    await stop();
    for (final f in {..._fetches.values}) {
      _cancel(f);
    }
    await player.dispose();
  }
}
