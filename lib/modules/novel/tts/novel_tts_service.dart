import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;
import 'package:mangayomi/modules/novel/tts/azure_speech_settings.dart';
import 'package:mangayomi/modules/novel/tts/sentences.dart';
import 'package:mangayomi/modules/novel/tts/speech_blocks.dart';
import 'package:mangayomi/modules/novel/tts/speech_engine.dart';
import 'package:mangayomi/modules/novel/tts/speech_rules.dart';
import 'package:mangayomi/modules/novel/tts/system_speech_engine.dart';
import 'package:mangayomi/modules/novel/tts/voices.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';

enum TtsState { stopped, playing, paused }

/// The word being spoken, by its place in its paragraph.
class TtsWordProgress {
  final int paragraphIndex;
  final int startOffset;
  final int endOffset;
  const TtsWordProgress({
    required this.paragraphIndex,
    required this.startOffset,
    required this.endOffset,
  });
}

/// A text read aloud in one go, a chapter or a section of a book, and where
/// in it to start.
class SpeechPart {
  const SpeechPart(
    this.paragraphs, {
    this.index = 0,
    this.offset = 0,
    this.id,
    this.scope = '',
  });

  final List<String> paragraphs;

  /// The paragraph to start at, and the character in it.
  final int index;
  final int offset;

  /// Says which part it is, to whoever started it.
  final Object? id;

  /// What a cloud voice keeps its audio by.
  final String scope;
}

/// Reads text aloud, paragraph by paragraph. Each command takes effect at
/// once: what it replaces, still starting or stopping on the platform, finds
/// [_run] changed and gives up.
class NovelTtsService extends ChangeNotifier {
  NovelTtsService({SpeechEngine? engine, this._cloud = azureSpeechEngine})
    : _given = engine;

  /// The app's voice; a test puts its own here.
  static NovelTtsService instance = NovelTtsService();

  /// How long a pause keeps other apps quiet. The lock screen's play button
  /// still resumes after it.
  static const _holdAudio = Duration(seconds: 30);

  bool get isSupported => readAloudAvailable;

  final _system = SystemSpeechEngine();
  final SpeechEngine? _given;
  SpeechEngine get _local => _given ?? _system;

  /// The engine of the [isCloudVoice] ones; null while it has no key.
  final Future<SpeechEngine?> Function() _cloud;

  /// Whether it failed, so the system's voice reads on in its place: until the
  /// next text, or until it is asked again.
  bool _cloudFailed = false;

  /// The engine speaking, and its voice.
  late SpeechEngine _engine = _local;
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

  /// Asked for the part to go on with at the end of one, with whether ⏭ went
  /// past its end; null stops, and an error pauses there, for play to ask
  /// again. Reading counts as playing (or paused) meanwhile, and what it
  /// answers is dropped if a command came first.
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

  /// Drops the audio made for other texts than this one and the next.
  void _keepAudio() => _engine.retain({?_part?.scope, ?_ahead?.scope});

  List<String> _paragraphs = const [];
  List<String> get paragraphs => _paragraphs;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  /// The word last said, or the place the voice starts from; its offsets are
  /// -1 at the beginning of a paragraph.
  TtsWordProgress get spoken => _spoken;
  var _spoken = const TtsWordProgress(
    paragraphIndex: 0,
    startOffset: -1,
    endOffset: -1,
  );

  int _run = 0;
  int _offset = 0; // in the paragraph: where the voice started, or will
  int _wordStart = -1; // the last word heard since
  int _wordsHeard = 0; // in the current sentence
  final _since = Stopwatch(); // the voice started or moved
  bool _loading = false; // waiting for onEnd
  bool _heldByEngine = false; // paused in the middle of an utterance
  bool _hasAudio = false; // the spoken-audio session is known to be ours
  Timer? _audioTimer;
  Timer? _restartTimer;

  double _speed = 1.0;
  double _pitch = 1.0;
  String? _language;
  Map<String, Map<String, String>> _voices = const {};
  List<SpeechRule> _rules = const [];

  /// The system's voices worth choosing; null until it was asked.
  List<Voice>? _installed;

  /// Where the voice is in the paragraph.
  int get position => _position;
  int get _position => _wordStart >= 0 ? _wordStart : _offset;

  void _setState(TtsState s) {
    _state = s;
    _waiting = false;
    if (s == TtsState.stopped) _part = null;
    _stateController.add(s);
    notifyListeners();
    _showNowPlaying();
  }

  // ── iOS lock screen ───────────────────────────────────────────────────────
  ({
    String title,
    String? artist,
    String? artworkKey,
    Future<Uint8List?> Function()? artwork,
  })?
  _about;
  String? _artworkFor;
  Uint8List? _artwork;
  bool _resumeAfterInterruption = false;

  /// What the lock screen and Control Center show while reading aloud: the
  /// chapter, the book, and its cover, loaded when first shown.
  void describe({
    required String title,
    String? artist,
    String? artworkKey,
    Future<Uint8List?> Function()? artwork,
  }) {
    _about = (
      title: title,
      artist: artist,
      artworkKey: artworkKey,
      artwork: artwork,
    );
    _showNowPlaying();
  }

  void _showNowPlaying() {
    if (_state == TtsState.stopped) return NowPlaying.release(this);
    // A video may have taken it over while the voice was paused.
    if (_state == TtsState.playing) {
      NowPlaying.claim(this, _onNowPlayingCommand);
    }
    if (!NowPlaying.supported) return;
    final about = _about;
    final key = about?.artworkKey;
    if (key != _artworkFor) {
      _artworkFor = key;
      _artwork = null;
      final load = about?.artwork;
      if (load != null) {
        unawaited(
          load().then((bytes) {
            if (_artworkFor != key || bytes == null) return;
            _artwork = bytes;
            _showNowPlaying();
          }, onError: (_) {}),
        );
      }
    }
    NowPlaying.update(
      this,
      title: about?.title ?? '',
      artist: about?.artist,
      position: Duration.zero,
      rate: _state == TtsState.playing ? 1 : 0,
      artworkKey: key,
      artwork: _artwork,
      commands: const {'play', 'pause', 'toggle', 'next', 'previous'},
    );
  }

  void _onNowPlayingCommand(NowPlayingCommand command, double? _) {
    switch (command) {
      case NowPlayingCommand.play:
        resume();
      case NowPlayingCommand.pause:
        pause();
      case NowPlayingCommand.toggle:
        toggle();
      case NowPlayingCommand.next:
        skipNext();
      case NowPlayingCommand.previous:
        skipPrevious();
      case NowPlayingCommand.interrupted:
        _resumeAfterInterruption = _state == TtsState.playing;
        pause(hold: false);
        // The audio is a call's now, and iOS gives it back after.
        _audioTimer?.cancel();
      case NowPlayingCommand.resume:
        if (_resumeAfterInterruption) resume();
        _resumeAfterInterruption = false;
      case NowPlayingCommand.routeLost:
        _resumeAfterInterruption = false;
        pause(hold: false);
      case NowPlayingCommand.interruptionEnded:
        _resumeAfterInterruption = false;
        _releaseAudioLater();
      case NowPlayingCommand.replaced:
        _resumeAfterInterruption = false;
        pause(hold: false);
        // Any later, it would take the sound of the video playing by then.
        _releaseAudioLater(Duration.zero);
      case NowPlayingCommand.skipForward ||
          NowPlayingCommand.skipBackward ||
          NowPlayingCommand.seek:
        _resumeAfterInterruption = false;
    }
  }

  // ── Settings ──────────────────────────────────────────────────────────────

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

  /// The language of what is read; null for the system's.
  void setLanguage(String? language) {
    if (language == _language) return;
    _language = language;
    _changed();
  }

  /// The voice kept for each language, by [voiceKey], as name, locale and
  /// identifier. A language without one, or whose voice is not among
  /// [getVoices] (anymore), is read in the cloud's or the best one installed
  /// for it.
  void setVoices(Map<String, Map<String, String>> voices) {
    if (mapEquals(_voices.map(_flat), voices.map(_flat))) return;
    _voices = voices;
    _cloudFailed = false;
    _changed();
  }

  /// Has the cloud voice read on, its key having been set up anew.
  void retryCloud() {
    _cloudFailed = false;
    _changed();
  }

  static MapEntry<String, String> _flat(String key, Map<String, String> v) =>
      MapEntry(key, '${v['locale']} ${v['name']} ${v['identifier']}');

  /// The pronunciation rules applied to each paragraph before it is spoken.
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
    _restartTimer?.cancel();
    if (_state != TtsState.playing) return;
    _restartTimer = Timer(const Duration(milliseconds: 250), () {
      if (_state == TtsState.playing && !_loading) {
        unawaited(_moveTo(_currentIndex, _position));
      }
    });
  }

  Future<List<dynamic>> getLanguages() async =>
      isSupported ? await _system.languages() : const [];

  /// The system's voices worth choosing. Asked again after a voice was
  /// downloaded, so that the reading can use it too.
  Future<List<Voice>> getVoices() async {
    if (!isSupported) return const [];
    try {
      final voices = await _system.voices();
      return _installed = isApple ? [...voices.where(isNaturalVoice)] : voices;
    } catch (e) {
      AppLogger.log('[read aloud] no voices: $e');
      return const [];
    }
  }

  static String _localeOf(String? language) => speechLocale(
    language ?? PlatformDispatcher.instance.locale.toLanguageTag(),
  );

  /// The system's voice for [language], as its engine names it.
  String _voiceFor(String? language) {
    final locale = _localeOf(language);
    final kept = _voices[voiceKey(locale)];
    final installed = _installed;
    final voice =
        kept != null &&
            !isCloudVoice(kept) &&
            (installed == null || installed.any((v) => sameVoice(v, kept)))
        ? kept
        : bestVoice(installed ?? const [], locale);
    return jsonEncode({'locale': locale, ...?voice});
  }

  /// The engine to read with, and its voice: the one kept for the language,
  /// else the cloud's while it has a key.
  Future<(SpeechEngine, String)> _chosen() async {
    final key = voiceKey(_localeOf(_language));
    final voice = _voices[key] ?? azureVoiceFor(key);
    if (voice != null && isCloudVoice(voice) && !_cloudFailed) {
      if (await _cloud() case final engine?) return (engine, voice['name']!);
    }
    return (_local, _voiceFor(_language));
  }

  /// Gives the engine what comes next, as it will be spoken.
  void _prepare() => _engine.prepare(
    () sync* {
      for (final (part, from) in [
        if (_part case final part?) (part, _currentIndex + 1),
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

  // ── Reading ───────────────────────────────────────────────────────────────

  List<String> extractParagraphs(String htmlContent) {
    final body = html_parser.parse(htmlContent).body;
    if (body == null) return [];
    return [for (final b in speechBlocks(body)) b.text.trim()];
  }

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
    _cloudFailed = false;
    _paragraphs = part.paragraphs;
    _place(part.index.clamp(0, _paragraphs.length - 1), part.offset);
  }

  /// Sets where the voice goes on from, with the settings as they are.
  void _place(int index, int offset) {
    _restartTimer?.cancel();
    _currentIndex = index;
    _offset = offset.clamp(0, _paragraphs[index].length);
    _wordStart = -1;
    _wordsHeard = 0;
    _heldByEngine = false;
    _since
      ..reset()
      ..start();
  }

  void _emitPosition() {
    final paragraph = _paragraphs[_currentIndex];
    if (_offset == 0) {
      _spoken = TtsWordProgress(
        paragraphIndex: _currentIndex,
        startOffset: -1,
        endOffset: -1,
      );
      _paragraphIndexController.add(_currentIndex);
    } else if (_offset < paragraph.length) {
      var end = math.min(_offset + 1, paragraph.length);
      // A whole word where words are spaced; a character where they are not.
      while (end < paragraph.length &&
          paragraph.codeUnitAt(end - 1) < 0x2e80 &&
          !isSpeechSpace(paragraph.codeUnitAt(end))) {
        end++;
      }
      _wordProgressController.add(
        _spoken = TtsWordProgress(
          paragraphIndex: _currentIndex,
          startOffset: _offset,
          endOffset: end,
        ),
      );
    }
    notifyListeners();
  }

  /// Speaks from the current place until the text ends or a command comes.
  Future<void> _play(int run) async {
    // iOS keeps an app alive in the background while it is heard, not while
    // the next paragraph or chapter is on its way.
    final grace = _Grace()..hold();
    try {
      await _claimAudio();
      if (run != _run) return;
      while (run == _run && _state == TtsState.playing) {
        final spoken = applySpeechRules(_paragraphs[_currentIndex], _rules);
        final from = spoken.spokenOffset(_offset);
        if (spoken.text.substring(from).trim().isNotEmpty) {
          final (engine, voice) = await _chosen();
          if (run != _run) return;
          if (!identical(engine, _engine)) {
            await _engine.stop();
            if (run != _run) return;
            _engine = engine;
            if (_ahead != null) _keepAudio();
          }
          _voice = voice;
          _prepare();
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
            if (identical(engine, _local) || !e.fallback) rethrow;
            AppLogger.log(
              "[read aloud] the system's voice takes over: $e",
              logLevel: LogLevel.warning,
            );
            _cloudFailed = true;
            _offset = _position;
            _fallbackController.add(e.message);
            continue;
          }
          if (run != _run) return;
          // The system cut it off: play says when to go on.
          if (!whole) return _cutOff();
        }
        grace.hold();
        if (_currentIndex + 1 < _paragraphs.length) {
          _place(_currentIndex + 1, 0);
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
    _offset = _position;
    _heldByEngine = false;
    if (_state == TtsState.playing) _setState(TtsState.paused);
    _releaseAudioLater();
  }

  /// The starts of the current paragraph's sentences.
  List<int> get _sentences {
    final paragraph = _paragraphs[_currentIndex];
    if (!identical(paragraph, _sentencesOf)) {
      _sentencesOf = paragraph;
      _starts = sentenceStarts(paragraph);
    }
    return _starts;
  }

  String? _sentencesOf;
  List<int> _starts = const [0];

  void _heard((int, int) word) {
    final (start, end) = word;
    final starts = _sentences;
    _wordsHeard = sentenceAt(starts, start) == sentenceAt(starts, _position)
        ? _wordsHeard + 1
        : 1;
    _wordStart = start;
    _wordProgressController.add(
      _spoken = TtsWordProgress(
        paragraphIndex: _currentIndex,
        startOffset: start,
        endOffset: end,
      ),
    );
  }

  /// At the end of the text: asks for the next part and takes its place.
  /// False when there is none or a command came first.
  Future<bool> _goOn(int run, {required bool skipped}) async {
    final ask = onEnd;
    if (ask == null) {
      _chapterDoneController.add(skipped);
      _setState(TtsState.stopped);
      _releaseAudioLater();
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
      _place(_currentIndex, _paragraphs[_currentIndex].length);
      _errorController.add('$e');
      if (_state == TtsState.playing) _setState(TtsState.paused);
      _releaseAudioLater();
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
    _offset = _position;
    _setState(TtsState.paused);
    _hasAudio = false;
    _releaseAudioLater();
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
    _audioTimer?.cancel();
    final held = _heldByEngine;
    _heldByEngine = false;
    _cloudFailed = false;
    _setState(TtsState.playing);
    final run = _run;
    await _claimAudio();
    if (run != _run || _state != TtsState.playing || _loading) return;
    if (held) {
      if (await _engine.resume()) return;
      if (run != _run || _state != TtsState.playing) return;
    }
    await _moveTo(_currentIndex, _offset);
  }

  Future<void> _claimAudio() async {
    _audioTimer?.cancel();
    if (_hasAudio) return;
    _hasAudio = true;
    await NowPlaying.spokenAudio(true);
  }

  Future<void> _releaseAudio() async {
    _hasAudio = false;
    await NowPlaying.spokenAudio(false);
  }

  /// Gives the audio back to other apps once a pause has lasted.
  void _releaseAudioLater([Duration after = _holdAudio]) {
    _audioTimer?.cancel();
    _audioTimer = Timer(after, () async {
      if (_state == TtsState.playing) return;
      // Its audio gone, a paused utterance would resume in silence.
      if (_heldByEngine) {
        _heldByEngine = false;
        _run++;
        await _engine.stop();
      }
      if (_state != TtsState.playing) await _releaseAudio();
    });
  }

  Future<void> stop() async {
    final run = ++_run;
    _loading = false;
    _audioTimer?.cancel();
    _restartTimer?.cancel();
    _heldByEngine = false;
    _setState(TtsState.stopped);
    _currentIndex = 0;
    _offset = 0;
    _wordStart = -1;
    if (!isSupported) return;
    await _engine.stop();
    if (run == _run) await _releaseAudio();
  }

  /// ⏭: to the next sentence, or past the last one to the next text. Paused,
  /// the voice stays paused there.
  Future<void> skipNext() async {
    if (_state == TtsState.stopped || _loading) return;
    final starts = _sentences;
    final at = sentenceAt(starts, _position);
    if (at + 1 < starts.length) return _moveTo(_currentIndex, starts[at + 1]);
    if (_currentIndex + 1 < _paragraphs.length) {
      return _moveTo(_currentIndex + 1, 0);
    }
    final run = ++_run;
    _heldByEngine = false;
    await _engine.stop();
    if (run != _run) return;
    final grace = _Grace()..hold();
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
    final starts = _sentences;
    final at = sentenceAt(starts, _position);
    // Where the platform reports no words, the time tells.
    final begun = _wordsHeard == 0
        ? _since.elapsed > const Duration(seconds: 3)
        : _wordsHeard > 2;
    if (begun) return _moveTo(_currentIndex, starts[at]);
    if (at > 0) return _moveTo(_currentIndex, starts[at - 1]);
    if (_currentIndex == 0) return _moveTo(0, 0);
    return _moveTo(
      _currentIndex - 1,
      sentenceStarts(_paragraphs[_currentIndex - 1]).last,
    );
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

  /// Says [word] once in [language], for the book reader's lookup card,
  /// unless the voice is reading: with [recording] when that plays, else in
  /// the system's voice.
  Future<void> speakWord(
    String word,
    String language, {
    Future<bool> Function()? recording,
  }) async {
    if (!isSupported || _state == TtsState.playing || word.isEmpty) return;
    // A paused voice goes on after it from its place.
    if (_state == TtsState.paused && !_loading) {
      _run++;
      _heldByEngine = false;
    }
    if (recording != null && await recording()) return;
    if (_installed == null) await getVoices();
    if (_state == TtsState.playing) return; // it went on meanwhile
    await _system.speak(
      word,
      voice: _voiceFor(language.isEmpty ? _language : language),
      rate: 1,
      pitch: 1,
    );
  }

  /// Returns the same HTML with `data-tts-index` on every readable block,
  /// `data-tts-active="true"` on the active paragraph, and an inline
  /// `<span data-tts-word="true">` around the word at [wordStart]..[wordEnd]
  /// within the active paragraph. Also returns the total block count.
  (String, int) highlightHtml(
    String htmlContent,
    int activeIndex, {
    int wordStart = -1,
    int wordEnd = -1,
  }) {
    final doc = html_parser.parse(htmlContent);
    final body = doc.body;
    if (body == null) return (htmlContent, 0);
    final blocks = speechBlocks(body);
    if (blocks.isEmpty) return (htmlContent, 0);

    for (int i = 0; i < blocks.length; i++) {
      blocks[i].attributes['data-tts-index'] = '$i';
      if (i == activeIndex) {
        blocks[i].attributes['data-tts-active'] = 'true';
        // Inject word-level highlight if offsets are valid.
        if (wordStart >= 0 && wordEnd > wordStart) {
          _highlightWordInElement(blocks[i], wordStart, wordEnd);
        }
      } else {
        blocks[i].attributes.remove('data-tts-active');
      }
    }

    return (doc.outerHtml, blocks.length);
  }

  /// [highlightHtml] for HTML whose blocks are already numbered, like a page
  /// cut from it: marks the blocks numbered [activeIndex], and the current
  /// word in a whole one (a paragraph split across pages loses its markup).
  String highlightNumberedHtml(
    String html,
    int activeIndex, {
    int wordStart = -1,
    int wordEnd = -1,
  }) {
    if (!html.contains('data-tts-index="$activeIndex"')) return html;
    final body = html_parser.parse(html).body;
    if (body == null) return html;
    for (final block in body.querySelectorAll(
      '[data-tts-index="$activeIndex"]',
    )) {
      block.attributes['data-tts-active'] = 'true';
      if (!block.attributes.containsKey('data-tts-part') &&
          wordStart >= 0 &&
          wordEnd > wordStart) {
        _highlightWordInElement(block, wordStart, wordEnd);
      }
    }
    return body.innerHtml;
  }

  /// Walk the text nodes of [element] and wrap the character range
  /// [startOffset]..[endOffset] (in plain-text coordinates) with a
  /// `<span data-tts-word="true">`.
  void _highlightWordInElement(
    dom.Element element,
    int startOffset,
    int endOffset,
  ) {
    final textNodes = <dom.Text>[];
    _collectTextNodes(element, textNodes);

    // Account for leading whitespace trimmed in extractParagraphs.
    final fullText = element.text;
    final trimmedText = fullText.trimLeft();
    final leadingOffset = fullText.length - trimmedText.length;
    final adjStart = startOffset + leadingOffset;
    final adjEnd = endOffset + leadingOffset;

    int currentOffset = 0;
    for (final textNode in textNodes) {
      final nodeText = textNode.text;
      final nodeStart = currentOffset;
      final nodeEnd = currentOffset + nodeText.length;

      // Check whether the word range overlaps this text node.
      if (adjStart < nodeEnd && adjEnd > nodeStart) {
        final localStart = math.max(0, adjStart - nodeStart);
        final localEnd = math.min(nodeText.length, adjEnd - nodeStart);

        final before = nodeText.substring(0, localStart);
        final word = nodeText.substring(localStart, localEnd);
        final after = nodeText.substring(localEnd);

        final parent = textNode.parent;
        if (parent == null) {
          currentOffset = nodeEnd;
          continue;
        }

        final idx = parent.nodes.indexOf(textNode);
        parent.nodes.removeAt(idx);

        int insertAt = idx;
        if (before.isNotEmpty) {
          parent.nodes.insert(insertAt, dom.Text(before));
          insertAt++;
        }

        final span = dom.Element.tag('span');
        span.attributes['data-tts-word'] = 'true';
        span.append(dom.Text(word));
        parent.nodes.insert(insertAt, span);
        insertAt++;

        if (after.isNotEmpty) {
          parent.nodes.insert(insertAt, dom.Text(after));
        }

        // If the word is fully within this node we're done;
        // otherwise continue to wrap remaining nodes.
        if (adjEnd <= nodeEnd) break;
      }

      currentOffset = nodeEnd;
    }
  }

  /// Recursively collect all [dom.Text] nodes under [node] in DOM order.
  void _collectTextNodes(dom.Node node, List<dom.Text> result) {
    if (node is dom.Text) {
      result.add(node);
    } else {
      for (final child in node.nodes.toList()) {
        _collectTextNodes(child, result);
      }
    }
  }
}

/// iOS background time, held while the voice is not heard yet.
class _Grace {
  Future<String?>? _task;

  void hold() => _task ??= beginIosBackgroundTask('read aloud');

  void letGo() {
    final task = _task;
    _task = null;
    if (task != null) unawaited(task.then(endIosBackgroundTask));
  }
}
