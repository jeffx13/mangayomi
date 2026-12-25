import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech_settings.dart';
import 'package:mangayomi/modules/read_aloud/sentences.dart';
import 'package:mangayomi/modules/read_aloud/speech_audio.dart';
import 'package:mangayomi/modules/read_aloud/speech_cursor.dart';
import 'package:mangayomi/modules/read_aloud/speech_engine.dart';
import 'package:mangayomi/modules/read_aloud/speech_html.dart';
import 'package:mangayomi/modules/read_aloud/speech_lock_screen.dart';
import 'package:mangayomi/modules/read_aloud/speech_pace.dart';
import 'package:mangayomi/modules/read_aloud/speech_part.dart';
import 'package:mangayomi/modules/read_aloud/speech_rules.dart';
import 'package:mangayomi/modules/read_aloud/speech_voices.dart';
import 'package:mangayomi/modules/read_aloud/voices.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';

export 'package:mangayomi/modules/read_aloud/speech_part.dart';

/// Reads aloud by paragraph. A command acts at once: what it replaces, still on
/// the platform, finds [_run] changed and gives up.
class NovelTtsService extends ChangeNotifier {
  NovelTtsService({
    SpeechEngine? engine,
    Future<SpeechEngine?> Function() cloud = azureSpeechEngine,
    this._now = DateTime.now,
  }) : _voices = SpeechVoices(engine: engine, cloud: cloud);

  /// The app's voice; a test puts its own here.
  static NovelTtsService instance = NovelTtsService();

  bool get isSupported => readAloudAvailable;

  /// The clock the voice's reading is timed by.
  final DateTime Function() _now;

  final SpeechVoices _voices;
  late final _audio = SpeechAudio(_quietAudio);
  late final lockScreen = SpeechLockScreen(this, _audio);
  late final _pace = SpeechPace(_now);

  late SpeechEngine _engine = _voices.local;
  String _voice = '';

  final _stateController = StreamController<TtsState>.broadcast();
  final _paragraphIndexController = StreamController<int>.broadcast();
  final _wordProgressController = StreamController<TtsWordProgress>.broadcast();
  final _errorController = StreamController<String>.broadcast();
  final _fallbackController = StreamController<String>.broadcast();
  final _chapterDoneController = StreamController<bool>.broadcast();

  Stream<TtsState> get stateStream => _stateController.stream;

  /// The paragraph reading has come to, when it starts at its beginning;
  /// from a place inside one, [wordProgressStream] says where.
  Stream<int> get paragraphIndexStream => _paragraphIndexController.stream;
  Stream<TtsWordProgress> get wordProgressStream =>
      _wordProgressController.stream;

  /// The engine's message when it fails to speak.
  Stream<String> get errorStream => _errorController.stream;

  /// The cloud voice's message when the system's takes over from it.
  Stream<String> get fallbackStream => _fallbackController.stream;

  /// Emits when a text is read to its end with no [onEnd] to go on with:
  /// true when ⏭ went past its last sentence, which asks for the next one.
  Stream<bool> get chapterDoneStream => _chapterDoneController.stream;

  /// The part after this one, [skipped] when ⏭ asks; null stops, an error
  /// pauses. Reading counts as going on meanwhile; a command drops the answer.
  Future<SpeechPart?> Function(bool skipped)? onEnd;

  /// Set when a reader opens the next chapter to read aloud: it continues
  /// from this paragraph, and closing the reader leaves the voice alone.
  int? readOnFrom;

  TtsState _state = TtsState.stopped;
  TtsState get state => _state;

  SpeechPart? _part;

  /// What is being read, or null when stopped.
  SpeechPart? get part => _part;

  SpeechPart? _ahead;

  /// The part to be read after this one, as soon as it is known, for a cloud
  /// voice to have its start ready; null when there is none.
  set ahead(SpeechPart? next) {
    _ahead = next;
    _keepAudio();
    if (_state == TtsState.playing && !_loading) _prepare();
  }

  void _keepAudio() => _engine.retain({?_part?.scope, ?_ahead?.scope});

  final _at = SpeechCursor();
  List<String> get paragraphs => _at.paragraphs;
  int get currentIndex => _at.index;

  /// The word last said, or the place the voice starts from; its offsets are
  /// -1 at the beginning of a paragraph.
  TtsWordProgress get spoken => _at.spoken;

  int get position => _at.position;

  int _run = 0;
  // How long it has read since it started or moved: up to the last pause, and
  // from when it goes on.
  Duration _read = Duration.zero;
  DateTime? _readingFrom;
  bool _loading = false; // waiting for onEnd
  bool _heldByEngine = false; // paused in the middle of an utterance
  Timer? _restartTimer;

  double _speed = 1.0;
  double _pitch = 1.0;
  Duration _skipAmount = const Duration(seconds: 10);

  DateTime? _uttered; // the utterance, unless a pause or new settings cut in
  List<SpeechRule> _rules = const [];

  void _setState(TtsState s) {
    _state = s;
    _waiting = false;
    if (s == TtsState.stopped) _part = null;
    VolumeKeys.sounds(this, on: s == TtsState.playing);
    _read = _readFor;
    _readingFrom = s == TtsState.playing ? _now() : null;
    _stateController.add(s);
    notifyListeners();
    lockScreen.show();
  }

  /// What the voice says a second, as `speechLength` counts, going by what was
  /// heard of it.
  double get pace => _pace.perSecond(_speed);

  /// [speed] times the voice's normal pace.
  void setSpeed(double speed) {
    if (speed == _speed) return;
    _speed = speed;
    _changed();
  }

  void setPitch(double pitch) {
    if (pitch == _pitch) return;
    _pitch = pitch;
    _changed();
  }

  /// What the lock screen's skip buttons say they move by.
  Duration get skipAmount => _skipAmount;
  void setSkipAmount(Duration amount) {
    if (amount == _skipAmount) return;
    _skipAmount = amount;
    if (_state != TtsState.stopped) lockScreen.show();
  }

  /// The language of what is read; null for the system's.
  void setLanguage(String? language) {
    if (_voices.setLanguage(language)) _changed();
  }

  /// The voice kept for each language, as [SpeechVoices.setVoices] takes them.
  void setVoices(Map<String, Map<String, String>> voices) {
    if (_voices.setVoices(voices)) _changed();
  }

  /// Has the cloud voice read on, its key having been set up anew.
  void retryCloud() {
    _voices.cloudFailed = false;
    _changed();
  }

  void setRules(List<SpeechRule> rules) {
    if (listEquals(_rules, rules)) return;
    _rules = rules;
    _changed();
  }

  /// Speaks on from the current word with the new settings, once a dragged
  /// slider rests. A paused voice takes them when it resumes.
  void _changed() {
    if (_state == TtsState.stopped) return;
    _heldByEngine = _heldByEngine && _state == TtsState.playing;
    _uttered = null;
    _pace.cut();
    _restartTimer?.cancel();
    if (_state != TtsState.playing) return;
    _restartTimer = Timer(const Duration(milliseconds: 250), () {
      if (_state == TtsState.playing && !_loading) {
        unawaited(_moveTo(_at.index, _at.position));
      }
    });
  }

  Future<List<dynamic>> getLanguages() async =>
      isSupported ? await _voices.system.languages() : const [];

  Future<List<Voice>> getVoices() => _voices.installed();

  void _prepare() => _engine.prepare(
    () sync* {
      for (final (part, from) in [
        if (_part case final part?) (part, _at.index + 1),
        if (_ahead case final next?) (next, 0),
      ]) {
        for (final p in part.paragraphs.skip(from)) {
          yield (text: applySpeechRules(p, _rules).text, scope: part.scope);
        }
      }
    }(),
    voice: _voice,
    rate: _speed,
    pitch: _pitch,
  );

  /// Reads [htmlContent], or the [paragraphs] already taken from it.
  Future<void> speak(
    String htmlContent, {
    int startIndex = 0,
    int startOffset = 0,
    List<String>? paragraphs,
  }) => start(
    SpeechPart(
      paragraphs ?? extractParagraphs(htmlContent),
      index: startIndex,
      offset: startOffset,
    ),
  );

  /// Reads [part] from where it says, in place of what was being read.
  /// Completes once the voice has been asked to.
  Future<void> start(SpeechPart part) async {
    if (!isSupported || part.paragraphs.isEmpty) return;
    final run = ++_run;
    _loading = false;
    _load(part);
    _setState(TtsState.playing);
    _emitPosition();
    await getVoices();
    await _engine.stop();
    if (run == _run && _state == TtsState.playing) unawaited(_play(run));
  }

  void _load(SpeechPart part) {
    _part = part;
    _ahead = null;
    _voices.cloudFailed = false;
    _at.paragraphs = part.paragraphs;
    _place(part.index.clamp(0, part.paragraphs.length - 1), part.offset);
  }

  Duration get _readFor => switch (_readingFrom) {
    final from? => _read + _now().difference(from),
    null => _read,
  };

  void _place(int index, int offset) {
    _restartTimer?.cancel();
    _at.move(index, offset);
    _heldByEngine = false;
    _pace.cut();
    _read = Duration.zero;
    if (_readingFrom != null) _readingFrom = _now();
  }

  void _emitPosition() {
    if (_at.markPlace()) {
      final said = _at.spoken;
      if (said.startOffset < 0) {
        _paragraphIndexController.add(said.paragraphIndex);
      } else {
        _wordProgressController.add(said);
      }
    }
    notifyListeners();
  }

  Future<void> _play(int run) async {
    // iOS keeps an app alive in the background while it is heard, not while
    // the next paragraph or chapter is on its way.
    final grace = SpeechGrace()..hold();
    try {
      await _audio.claim();
      if (run != _run) return;
      while (run == _run && _state == TtsState.playing) {
        final spoken = applySpeechRules(_at.paragraph, _rules);
        final from = spoken.spokenOffset(_at.offset);
        if (spoken.text.substring(from).trim().isNotEmpty) {
          final (engine, voice) = await _voices.chosen();
          if (run != _run) return;
          if (!identical(engine, _engine)) {
            await _engine.stop();
            if (run != _run) return;
            _engine = engine;
            if (_ahead != null) _keepAudio();
          }
          if (voice != _voice) _pace.forget();
          _voice = voice;
          _prepare();
          _pace.cut();
          _uttered = _now();
          final bool whole;
          try {
            whole = await engine.speak(
              spoken.text,
              from: from,
              scope: _part!.scope,
              voice: voice,
              rate: _speed,
              pitch: _pitch,
              onWord: (start, end) {
                if (run != _run) return;
                grace.letGo();
                _heard(spoken.sourceRange(start, end));
              },
            );
          } on SpeechEngineError catch (e) {
            if (run != _run) return;
            if (identical(engine, _voices.local) || !e.fallback) rethrow;
            AppLogger.log(
              "[read aloud] the system's voice takes over: $e",
              logLevel: LogLevel.warning,
            );
            _voices.cloudFailed = true;
            _at.stay();
            _fallbackController.add(e.message);
            continue;
          }
          if (run != _run) return;
          // The system cut it off: play says when to go on.
          if (!whole) return _cutOff();
          // A platform that reports no words: the utterance's time tells.
          if (_uttered case final at?
              when !_at.heardAny && identical(engine, _voices.local)) {
            _pace.heardWhole(_at.paragraph, _at.offset, at, _speed);
          }
        }
        grace.hold();
        if (_at.index + 1 < _at.paragraphs.length) {
          _place(_at.index + 1, 0);
          _emitPosition();
        } else if (!await _goOn(run, skipped: false)) {
          return;
        }
      }
    } catch (e) {
      if (run != _run) return;
      AppLogger.log('[read aloud] engine error: $e');
      _errorController.add('$e');
      _cutOff(); // play tries again
    } finally {
      grace.letGo();
    }
  }

  /// Pauses where the voice got to, its utterance gone.
  void _cutOff() {
    _at.stay();
    _heldByEngine = false;
    if (_state == TtsState.playing) _setState(TtsState.paused);
    _audio.releaseLater();
  }

  void _heard((int, int) word) {
    final (start, end) = word;
    _at.heard(start, end);
    _pace.heard(_at.paragraph, start, _speed);
    _wordProgressController.add(_at.spoken);
  }

  /// At the end of the text: asks for the next part and takes its place.
  /// False when there is none or a command came first.
  Future<bool> _goOn(int run, {required bool skipped}) async {
    final ask = onEnd;
    if (ask == null) {
      _chapterDoneController.add(skipped);
      _setState(TtsState.stopped);
      _audio.releaseLater();
      return false;
    }
    _loading = true;
    SpeechPart? next;
    try {
      next = await ask(skipped);
    } catch (e) {
      AppLogger.log('[read aloud] could not read on: $e');
      if (run != _run) return false;
      _loading = false;
      _place(_at.index, _at.paragraph.length);
      _errorController.add('$e');
      if (_state == TtsState.playing) _setState(TtsState.paused);
      _audio.releaseLater();
      return false;
    }
    if (run != _run) return false;
    _loading = false;
    if (next == null || next.paragraphs.isEmpty) {
      await stop();
      return false;
    }
    _load(next);
    _emitPosition();
    return true;
  }

  Future<void> toggle() => _state == TtsState.playing ? pause() : resume();

  /// Whether the voice is paused by [wait] alone.
  bool get waiting => _waiting;
  bool _waiting = false;

  /// Pauses until [goOn], while the listener looks a word up.
  void wait() {
    if (_state != TtsState.playing) return;
    unawaited(pause());
    _waiting = true;
  }

  /// Reads on after [wait], unless it was paused or stopped since: by hand,
  /// by a call, or with the headphones gone.
  void goOn() {
    if (_waiting) unawaited(resume());
  }

  /// Pauses in the middle of the utterance when the engine can and [hold]
  /// asks for it; otherwise [resume] speaks on from the current word.
  Future<void> pause({bool hold = true}) async {
    _waiting = false;
    if (_state != TtsState.playing) return;
    _at.stay();
    _uttered = null;
    _pace.cut();
    _setState(TtsState.paused);
    _audio
      ..doubt()
      ..releaseLater();
    if (_loading) return;
    final run = _run;
    final held = hold && await _engine.pause();
    if (run != _run || _state != TtsState.paused) {
      // Resumed before the platform had paused.
      if (held && run == _run) await _engine.resume();
      return;
    }
    _heldByEngine = held;
    if (held) return;
    _run++;
    await _engine.stop();
  }

  Future<void> resume() async {
    if (_state != TtsState.paused) return;
    _audio.keep();
    final held = _heldByEngine;
    _heldByEngine = false;
    _voices.cloudFailed = false;
    _setState(TtsState.playing);
    final run = _run;
    await _audio.claim();
    if (run != _run || _state != TtsState.playing || _loading) return;
    if (held) {
      if (await _engine.resume()) return;
      if (run != _run || _state != TtsState.playing) return;
    }
    await _moveTo(_at.index, _at.offset);
  }

  /// Before the audio goes back to other apps: whether nothing speaks. A
  /// paused utterance would resume in silence, so it is dropped.
  Future<bool> _quietAudio() async {
    if (_state == TtsState.playing) return false;
    if (_heldByEngine) {
      _heldByEngine = false;
      _run++;
      await _engine.stop();
    }
    return _state != TtsState.playing;
  }

  Future<void> stop() async {
    final run = ++_run;
    _loading = false;
    _audio.keep();
    _restartTimer?.cancel();
    _heldByEngine = false;
    _setState(TtsState.stopped);
    _at.reset();
    if (!isSupported) return;
    await _engine.stop();
    if (run == _run) await _audio.release();
  }

  /// ⏭: to the next sentence, or past the last one to the next text. Paused,
  /// the voice stays paused there.
  Future<void> skipNext() async {
    if (_state == TtsState.stopped || _loading) return;
    if (_at.next case (final index, final offset)) {
      return _moveTo(index, offset);
    }
    return _skipToNextText();
  }

  /// Moves about [by] of speech on, or back for a negative one. Past the end
  /// it goes on as ⏭ does, and it never goes back into the text before.
  Future<void> skipBy(Duration by) async {
    if (_state == TtsState.stopped || _loading && !by.isNegative) return;
    final to = speechJump(
      _at.paragraphs,
      _at.index,
      _at.position,
      (by.inMilliseconds / 1000 * _pace.perSecond(_speed)).round(),
    );
    if (to == null) return _skipToNextText();
    final (index, offset) = to;
    if (index == _at.index && offset == _at.position) return;
    return _moveTo(index, offset);
  }

  Future<void> _skipToNextText() async {
    final run = ++_run;
    _heldByEngine = false;
    await _engine.stop();
    if (run != _run) return;
    final grace = SpeechGrace()..hold();
    try {
      if (await _goOn(run, skipped: true) && _state == TtsState.playing) {
        unawaited(_play(run));
      }
    } finally {
      grace.letGo();
    }
  }

  /// ⏮: to the start of the sentence, or the one before when it has hardly
  /// begun.
  Future<void> skipPrevious() async {
    if (_state == TtsState.stopped) return;
    // Where the platform reports no words, the time tells.
    final begun = _at.wordsHeard == 0
        ? _readFor > const Duration(seconds: 3)
        : _at.wordsHeard > 2;
    final (index, offset) = _at.previous(begun: begun);
    return _moveTo(index, offset);
  }

  /// Moves the voice to a place in the text, speaking on if it was.
  Future<void> _moveTo(int index, int offset) async {
    final run = ++_run;
    _loading = false;
    _place(index, offset);
    _emitPosition();
    await _engine.stop();
    if (run == _run && _state == TtsState.playing) unawaited(_play(run));
  }

  /// Counts the words asked for, so that one overtaken or ended before it is
  /// said stays unsaid.
  int _words = 0;

  /// Says [word] once, for the lookup card, unless the voice is reading: with
  /// [recording] when that plays, else in the system's voice.
  Future<void> speakWord(
    String word,
    String language, {
    Future<bool> Function()? recording,
  }) async {
    if (!isSupported || _state == TtsState.playing || word.isEmpty) return;
    final asked = ++_words;
    // A paused voice goes on after it from its place.
    if (_state == TtsState.paused && !_loading) {
      _run++;
      _heldByEngine = false;
    }
    if (recording != null && await recording()) return;
    await _voices.load();
    // The voice went on meanwhile.
    if (_state == TtsState.playing || asked != _words) return;
    await _voices.system.speak(
      word,
      voice: _voices.systemVoice(language),
      rate: 1,
      pitch: 1,
    );
  }

  /// Ends what [speakWord] is saying. A voice of the system's that reads on
  /// has ended it already, one of the cloud's reads over it.
  Future<void> endWord() async {
    _words++;
    if (!isSupported) return;
    if (_state != TtsState.playing || !identical(_engine, _voices.system)) {
      await _voices.system.stop();
    }
  }
}
