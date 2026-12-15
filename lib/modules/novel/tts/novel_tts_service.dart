import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_tts/flutter_tts.dart';
import 'package:html/parser.dart' as html_parser;
import 'package:html/dom.dart' as dom;
import 'package:mangayomi/services/now_playing.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';

enum TtsState { stopped, playing, paused }

/// Word-level progress info emitted during TTS playback.
class TtsWordProgress {
  final int paragraphIndex;
  final int startOffset;
  final int endOffset;
  final String word;
  const TtsWordProgress({
    required this.paragraphIndex,
    required this.startOffset,
    required this.endOffset,
    required this.word,
  });
}

class NovelTtsService {
  NovelTtsService._();
  static final NovelTtsService instance = NovelTtsService._();
  static const _staleCallbackWindow = Duration(milliseconds: 500);
  bool get isSupported => readAloudAvailable;

  FlutterTts? _flutterTts;
  final _stateController = StreamController<TtsState>.broadcast();
  final _paragraphIndexController = StreamController<int>.broadcast();
  final _wordProgressController = StreamController<TtsWordProgress>.broadcast();

  Stream<TtsState> get stateStream => _stateController.stream;
  Stream<int> get paragraphIndexStream => _paragraphIndexController.stream;
  Stream<TtsWordProgress> get wordProgressStream =>
      _wordProgressController.stream;
  final _errorController = StreamController<String>.broadcast();

  /// The engine's message when it fails to speak.
  Stream<String> get errorStream => _errorController.stream;
  final _chapterDoneController = StreamController<bool>.broadcast();

  /// Emits when the text given to [speak] was read to its end: true when ⏭
  /// went past its last paragraph, which asks for the next chapter.
  Stream<bool> get chapterDoneStream => _chapterDoneController.stream;

  /// Set when a reader opens the next chapter to read aloud: it continues
  /// from this paragraph, and closing the reader leaves the voice alone.
  int? readOnFrom;

  TtsState _state = TtsState.stopped;
  TtsState get state => _state;

  List<String> _paragraphs = [];
  List<String> get paragraphs => _paragraphs;

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;
  int _currentWordStart = -1;
  int _currentWordEnd = -1;
  int _resumeOffset = 0;
  int _currentUtteranceOffset = 0;
  bool _pausedNatively = false;

  double _speed = 0.5;
  double _pitch = 1.0;
  String? _language;
  bool _utteranceLive = false;
  int _staleCallbacks = 0;
  DateTime? _staleCallbackUntil;

  Future<void> _ensureInitialized() async {
    if (!isSupported) return;
    if (_flutterTts != null) return;
    // Only assigned on full success below, so a failed init can be retried
    // instead of leaving _flutterTts non-null with nothing wired up.
    final tts = FlutterTts();
    try {
      tts.setCompletionHandler(() {
        if (_isStaleCallback) return;
        _onParagraphComplete();
      });

      tts.setCancelHandler(() {
        if (_isStaleCallback) return;
        _setState(TtsState.stopped);
      });

      tts.setErrorHandler((msg) {
        AppLogger.log('[read aloud] engine error: $msg');
        _errorController.add('$msg');
        _utteranceLive = false;
        _setState(TtsState.stopped);
      });

      tts.setProgressHandler((
        String text,
        int startOffset,
        int endOffset,
        String word,
      ) {
        if (_state == TtsState.playing) {
          final absoluteStart = startOffset + _currentUtteranceOffset;
          final absoluteEnd = endOffset + _currentUtteranceOffset;
          _currentWordStart = absoluteStart;
          _currentWordEnd = absoluteEnd;
          _wordProgressController.add(
            TtsWordProgress(
              paragraphIndex: _currentIndex,
              startOffset: absoluteStart,
              endOffset: absoluteEnd,
              word: word,
            ),
          );
        }
      });

      await tts.awaitSpeakCompletion(true);
      _flutterTts = tts;
    } catch (_) {
      _flutterTts = null;
      rethrow;
    }
  }

  void _setState(TtsState s) {
    _state = s;
    _stateController.add(s);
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
  bool _showingNowPlaying = false;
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
    if (!NowPlaying.supported) return;
    if (_state == TtsState.stopped) {
      if (_showingNowPlaying) NowPlaying.release(this);
      _showingNowPlaying = false;
      return;
    }
    if (!_showingNowPlaying) {
      NowPlaying.claim(this, _onNowPlayingCommand);
      _showingNowPlaying = true;
    }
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

  /// ⏮ and ⏭ move back or forward a paragraph; ⏭ past the last one moves to
  /// the next chapter.
  void _onNowPlayingCommand(NowPlayingCommand command, double? _) {
    switch (command) {
      case NowPlayingCommand.play:
        resume();
      case NowPlayingCommand.pause:
        pause();
      case NowPlayingCommand.toggle:
        _state == TtsState.playing ? pause() : resume();
      case NowPlayingCommand.next:
        skipNext();
      case NowPlayingCommand.previous:
        skipPrevious();
      case NowPlayingCommand.interrupted:
        _resumeAfterInterruption = _state == TtsState.playing;
        pause();
      case NowPlayingCommand.resume:
        if (_resumeAfterInterruption) resume();
        _resumeAfterInterruption = false;
      case NowPlayingCommand.routeLost:
        _resumeAfterInterruption = false;
        pause();
      case NowPlayingCommand.interruptionEnded ||
          NowPlayingCommand.skipForward ||
          NowPlayingCommand.skipBackward ||
          NowPlayingCommand.seek:
        _resumeAfterInterruption = false;
    }
  }

  /// Whether a callback is the one owed by an utterance this service
  /// stopped, rather than by the one it speaks now. Each stopped utterance
  /// owes one, for [_staleCallbackWindow] at most, so a short paragraph
  /// spoken at once still reports its own end.
  bool get _isStaleCallback {
    final until = _staleCallbackUntil;
    if (until != null &&
        DateTime.now().isBefore(until) &&
        _staleCallbacks > 0) {
      _staleCallbacks--;
      return true;
    }
    _staleCallbacks = 0;
    _utteranceLive = false;
    return false;
  }

  Future<void> _stopCurrentUtterance() async {
    if (!isSupported) return;
    if (_utteranceLive) {
      _utteranceLive = false;
      _staleCallbacks++;
      _staleCallbackUntil = DateTime.now().add(_staleCallbackWindow);
    }
    await _flutterTts?.stop();
  }

  void _emitIndex(int i) {
    _currentIndex = i;
    _paragraphIndexController.add(i);
  }

  void _resetWordProgress() {
    _currentWordStart = -1;
    _currentWordEnd = -1;
    _resumeOffset = 0;
    _currentUtteranceOffset = 0;
    _pausedNatively = false;
  }

  static const _blockTags = {
    'p',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'li',
    'blockquote',
    'div',
  };
  static final _blockSelector = '${_blockTags.join(', ')}, span[data-tts-run]';

  List<String> extractParagraphs(String htmlContent) {
    final doc = html_parser.parse(htmlContent);
    final body = doc.body;
    if (body == null) return [];
    _wrapLooseRuns(body);

    final text = body.text.trim();
    if (text.isEmpty) return [];

    final blocks = _getLeafBlocks(body);
    final paragraphs = <String>[];
    for (final block in blocks) {
      final t = block.text.trim();
      if (t.isNotEmpty) {
        paragraphs.add(t);
      }
    }

    // Fallback: if no block elements found, split by newlines
    if (paragraphs.isEmpty) {
      for (final line in text.split(RegExp(r'\n+'))) {
        final trimmed = line.trim();
        if (trimmed.isNotEmpty) {
          paragraphs.add(trimmed);
        }
      }
    }

    return paragraphs;
  }

  Future<void> setSpeed(double speed) async {
    _speed = speed;
    if (!isSupported) return;
    await _ensureInitialized();
    await _flutterTts!.setSpeechRate(speed);
  }

  Future<void> setPitch(double pitch) async {
    _pitch = pitch;
    if (!isSupported) return;
    await _ensureInitialized();
    await _flutterTts!.setPitch(pitch);
  }

  /// A null [language] goes back to the engine's default.
  Future<void> setLanguage(String? language) async {
    _language = language;
    // A voice for another language would mispronounce this one.
    final voice = _voice?['locale']?.toLowerCase().replaceAll('_', '-');
    if (voice != null &&
        (language == null ||
            !voice.startsWith(
              language.toLowerCase().split(RegExp('[-_]')).first,
            ))) {
      _voice = null;
    }
    if (!isSupported) return;
    await _ensureInitialized();
    await _flutterTts!.setLanguage(
      speechLocale(
        language ?? PlatformDispatcher.instance.locale.toLanguageTag(),
      ),
    );
  }

  /// The chosen voice, applied again whenever the language is set.
  Map<String, String>? _voice;

  Future<void> setVoice(Map<String, String> voice) async {
    _voice = voice;
    if (!isSupported) return;
    await _ensureInitialized();
    await _flutterTts!.setVoice(voice);
  }

  Future<List<dynamic>> getLanguages() async {
    if (!isSupported) return [];
    await _ensureInitialized();
    return await _flutterTts!.getLanguages;
  }

  /// The installed voices, as maps of name, locale and, on Apple's systems,
  /// quality and identifier.
  Future<List<Map<String, String>>> getVoices() async {
    if (!isSupported) return [];
    await _ensureInitialized();
    final all = await _flutterTts!.getVoices;
    return [
      if (all is List)
        for (final v in all)
          if (v is Map) {for (final e in v.entries) '${e.key}': '${e.value}'},
    ];
  }

  Future<void> speak(
    String htmlContent, {
    int startIndex = 0,
    int startOffset = 0,
    List<String>? paragraphs,
  }) async {
    if (!isSupported) {
      _paragraphs = [];
      _currentIndex = 0;
      _resetWordProgress();
      _setState(TtsState.stopped);
      return;
    }
    await _ensureInitialized();
    _paragraphs = paragraphs ?? extractParagraphs(htmlContent);
    if (_paragraphs.isEmpty) return;

    _currentIndex = startIndex.clamp(0, _paragraphs.length - 1);
    _resetWordProgress();
    _resumeOffset = startOffset.clamp(0, _paragraphs[_currentIndex].length);
    _currentWordStart = _resumeOffset;
    _currentWordEnd = _resumeOffset;
    _currentUtteranceOffset = 0;

    await _flutterTts!.setSpeechRate(_speed);
    await _flutterTts!.setPitch(_pitch);
    // Setting the language drops the engine's voice, so the voice comes after.
    final language = speechLocale(
      _language ?? PlatformDispatcher.instance.locale.toLanguageTag(),
    );
    await _flutterTts!.setLanguage(language);
    final voice = _voice ?? bestVoice(await getVoices(), language);
    if (voice != null) await _flutterTts!.setVoice(voice);
    await NowPlaying.spokenAudio(true);

    _setState(TtsState.playing);
    _emitIndex(_currentIndex);
    await _speakCurrent();
  }

  Future<void> _speakCurrent({int? fromOffset}) async {
    if (!isSupported) return;
    if (_currentIndex >= _paragraphs.length) {
      _setState(TtsState.stopped);
      return;
    }
    if (_state != TtsState.playing) return;

    final paragraph = _paragraphs[_currentIndex];
    final startOffset = (fromOffset ?? _resumeOffset).clamp(
      0,
      paragraph.length,
    );
    if (startOffset >= paragraph.length) {
      _onParagraphComplete();
      return;
    }

    _currentUtteranceOffset = startOffset;
    _resumeOffset = startOffset;
    try {
      _utteranceLive = true;
      await _flutterTts!.speak(paragraph.substring(startOffset));
    } catch (_) {
      // Without this, a failed platform-channel call leaves state stuck at
      // playing forever, since no completion/error callback fires for it.
      _setState(TtsState.stopped);
      rethrow;
    }
  }

  void _onParagraphComplete() {
    if (_state != TtsState.playing) return;
    if (_currentIndex < _paragraphs.length - 1) {
      _currentIndex++;
      _resetWordProgress();
      _emitIndex(_currentIndex);
      _speakCurrent();
    } else {
      _finishChapter(false);
    }
  }

  void _finishChapter(bool skipped) {
    _chapterDoneController.add(skipped);
    _setState(TtsState.stopped);
  }

  Future<void> pause() async {
    if (!isSupported) return;
    if (_state == TtsState.playing) {
      if (_currentWordStart >= 0) {
        _resumeOffset = _currentWordStart;
      } else if (_currentWordEnd >= 0) {
        _resumeOffset = _currentWordEnd;
      }

      final result = await _flutterTts?.pause();
      _setState(TtsState.paused);
      _pausedNatively = result == 1;

      if (!_pausedNatively) {
        await _stopCurrentUtterance();
      }
    }
  }

  Future<void> resume() async {
    if (!isSupported) return;
    if (_state == TtsState.paused && _paragraphs.isNotEmpty) {
      await NowPlaying.spokenAudio(true);
      _setState(TtsState.playing);
      _emitIndex(_currentIndex);
      if (_pausedNatively) {
        // flutter_tts resumes native paused speech when speak() is called
        // with the same text on Android, iOS and macOS.
        _pausedNatively = false;
        _utteranceLive = true;
        await _flutterTts!.speak(_paragraphs[_currentIndex]);
      } else {
        await _speakCurrent(fromOffset: _resumeOffset);
      }
    }
  }

  /// Speaks [word] once in [language], for the book reader's lookup card,
  /// but not during read-aloud. Its completion is ignored, since the service
  /// stays stopped.
  Future<void> speakWord(String word, String language) async {
    if (!isSupported || _state != TtsState.stopped || word.isEmpty) return;
    await _ensureInitialized();
    if (language.isNotEmpty) {
      final locale = speechLocale(language);
      await _flutterTts!.setLanguage(locale);
      final voice = bestVoice(await getVoices(), locale);
      if (voice != null) await _flutterTts!.setVoice(voice);
    }
    await _flutterTts!.speak(word);
  }

  Future<void> stop() async {
    _setState(TtsState.stopped);
    _currentIndex = 0;
    _resetWordProgress();
    if (!isSupported) {
      _paragraphs = [];
      return;
    }
    await _stopCurrentUtterance();
    await NowPlaying.spokenAudio(false);
  }

  Future<void> skipNext() async {
    if (!isSupported) return;
    if (_currentIndex < _paragraphs.length - 1) {
      await _stopCurrentUtterance();
      _currentIndex++;
      _resetWordProgress();
      _emitIndex(_currentIndex);
      if (_state == TtsState.playing) {
        await _speakCurrent();
      }
    } else if (_state != TtsState.stopped) {
      await _stopCurrentUtterance();
      _finishChapter(true);
    }
  }

  Future<void> skipPrevious() async {
    if (!isSupported) return;
    if (_currentIndex > 0) {
      await _stopCurrentUtterance();
      _currentIndex--;
      _resetWordProgress();
      _emitIndex(_currentIndex);
      if (_state == TtsState.playing) {
        await _speakCurrent();
      }
    }
  }

  Future<void> jumpTo(int index) async {
    if (!isSupported) return;
    if (index >= 0 && index < _paragraphs.length) {
      await _stopCurrentUtterance();
      _currentIndex = index;
      _resetWordProgress();
      _emitIndex(_currentIndex);
      if (_state == TtsState.playing) {
        await _speakCurrent();
      }
    }
  }

  Future<void> dispose() async {
    _setState(TtsState.stopped);
    if (!isSupported) {
      _paragraphs = [];
      _currentIndex = 0;
      _resetWordProgress();
      return;
    }
    await _flutterTts?.stop();
    await NowPlaying.spokenAudio(false);
    _paragraphs = [];
    _currentIndex = 0;
    _resetWordProgress();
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
    _wrapLooseRuns(body);

    final blocks = _getLeafBlocks(body);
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

  /// Wraps the text a block holds beside other blocks or `<br>` breaks, run
  /// by run, in `<span data-tts-run>` elements, which count as paragraphs.
  /// Lines split by `<br>` and text between blocks are then read and
  /// highlighted like any other paragraph, numbered the same way by
  /// [extractParagraphs] and [highlightHtml].
  void _wrapLooseRuns(dom.Element body) {
    bool isBlockish(dom.Element e) =>
        e.localName == 'br' ||
        _blockTags.contains(e.localName) ||
        e.attributes.containsKey('data-tts-run') ||
        e.querySelector(_blockSelector) != null;
    for (final parent in [body, ...body.querySelectorAll('*')]) {
      final children = parent.nodes.toList();
      final broken = children.any(
        (n) => n is dom.Element && (n.localName == 'br' || isBlockish(n)),
      );
      if (!broken) continue;
      var run = <dom.Node>[];
      void flush() {
        final nodes = run;
        run = [];
        if (nodes.every((n) => (n.text ?? '').trim().isEmpty)) return;
        final span = dom.Element.tag('span')
          ..attributes['data-tts-run'] = 'true';
        parent.insertBefore(span, nodes.first);
        for (final n in nodes) {
          span.append(n);
        }
      }

      for (final n in children) {
        if (n is dom.Element && isBlockish(n)) {
          flush();
        } else if (n is dom.Text || n is dom.Element) {
          run.add(n);
        }
      }
      flush();
    }
  }

  /// Return only "leaf" block elements — blocks that don't contain other
  /// matching block children with text. This prevents a wrapper `<div>`
  /// from being treated as a single paragraph covering the whole chapter.
  List<dom.Element> _getLeafBlocks(dom.Element root) {
    final all = root.querySelectorAll(_blockSelector);
    final allSet = all.toSet();
    final blocks = <dom.Element>[];
    for (final el in all) {
      final t = el.text.trim();
      if (t.isEmpty) continue;
      // Skip this element if it has a descendant block that also has text.
      final childBlocks = el.querySelectorAll(_blockSelector);
      final hasChildBlock = childBlocks.any(
        (child) =>
            child != el &&
            allSet.contains(child) &&
            child.text.trim().isNotEmpty,
      );
      if (!hasChildBlock) {
        blocks.add(el);
      }
    }
    return blocks;
  }
}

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

/// The best of [voices] for [language], a [speechLocale]: an enhanced or
/// premium voice, one of the language's own region first, or null to leave
/// it to the system, which speaks a language with its compact voice. Hong
/// Kong's voices speak Cantonese, so only zh-HK gets one.
Map<String, String>? bestVoice(
  List<Map<String, String>> voices,
  String language,
) {
  final want = language.toLowerCase();
  final base = want.split('-').first;
  String locale(Map<String, String> v) =>
      speechLocale(v['locale'] ?? '').toLowerCase();
  int quality(Map<String, String> v) => switch (v['quality']) {
    'premium' => 0,
    'enhanced' => 1,
    _ => 2,
  };
  int rank(Map<String, String> v) => (locale(v) == want ? 0 : 2) + quality(v);
  return ([
        for (final v in voices)
          if (quality(v) < 2 &&
              locale(v).split('-').first == base &&
              (base != 'zh' || (locale(v) == 'zh-hk') == (want == 'zh-hk')))
            v,
      ]..sort((a, b) {
        final r = rank(a).compareTo(rank(b));
        return r != 0 ? r : '${a['name']}'.compareTo('${b['name']}');
      }))
      .firstOrNull;
}
