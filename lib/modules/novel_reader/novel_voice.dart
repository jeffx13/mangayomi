import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/speech_html.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/get_html_content.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

/// The paragraph and the word in it that the voice is at; -1 for none.
typedef NovelSpokenMarks = ({int paragraph, int wordStart, int wordEnd});

const NovelSpokenMarks _unmarked = (paragraph: -1, wordStart: -1, wordEnd: -1);

/// Read aloud as the reader of web novels has it: what of its text is marked,
/// and the reading on into the next chapter.
class NovelVoice {
  NovelVoice(
    this._context,
    this._ref,
    this._readerController,
    this._chapter, {
    required this._changed,
    required this._follow,
    required this._openNext,
  });

  final BuildContext _context;
  final WidgetRef _ref;
  final NovelReaderController _readerController;
  final Chapter _chapter;

  /// The reader is to be drawn again.
  final VoidCallback _changed;

  /// The voice came to this paragraph of the chapter shown.
  final ValueChanged<int> _follow;

  /// Opens the next chapter; false when it did not.
  final Future<bool> Function() _openNext;

  static NovelTtsService get _tts => NovelTtsService.instance;

  /// Whether the voice's controls are shown.
  bool shown = false;

  final marks = ValueNotifier(_unmarked);
  final _subscriptions = <StreamSubscription<Object?>>[];

  /// The chapter being read aloud: this one, or one the voice moved on to
  /// while the app was in the background, which opens on return.
  late Chapter _spoken = _readerController.chapter;

  /// Whether this chapter, read aloud to its end, handed the voice to the
  /// next.
  bool _handingOff = false;

  /// Opened to continue reading aloud from this paragraph, not the screen's.
  int? _readOnAt;

  /// Opened by the chapter read aloud before it: continues reading from this
  /// paragraph once the text has loaded.
  int? _readingOnFrom;

  /// Looked up once: each lookup builds the whole chapter list.
  late final bool _hasNext = _readerController.hasNextChapter;

  /// False while the voice reads a different chapter, which it moved on to in
  /// the background: its paragraphs aren't this chapter's.
  bool get _readingHere => _spoken.id == _chapter.id;

  /// Whether the app is in the background, where nothing is drawn.
  bool get _away => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.paused ||
    AppLifecycleState.hidden ||
    AppLifecycleState.detached => true,
    _ => false,
  };

  void start() {
    _subscriptions.addAll([
      _tts.paragraphIndexStream.listen((i) {
        if (!_readingHere) return;
        marks.value = (paragraph: i, wordStart: -1, wordEnd: -1);
        _follow(i);
      }),
      _tts.stateStream.listen((s) {
        if (s == TtsState.stopped) marks.value = _unmarked;
      }),
      _tts.wordProgressStream.listen((word) {
        if (!_readingHere) return;
        marks.value = (
          paragraph: word.paragraphIndex,
          wordStart: word.startOffset,
          wordEnd: word.endOffset,
        );
      }),
      _tts.chapterDoneStream.listen(_readOn),
    ]);
    // Taken at once, so a chapter that fails to load, or is left before it
    // loads, leaves no read-on position for a later one.
    _readingOnFrom = _tts.readOnFrom;
    _tts.readOnFrom = null;
  }

  /// To be called as the chapter's text is built: reads on into it when the
  /// chapter before opened it for that.
  void textArrived() {
    if (_readingOnFrom == null || !readAloudAvailable) return;
    _readOnAt = _readingOnFrom;
    _readingOnFrom = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_context.mounted) return;
      shown = true;
      _changed();
    });
  }

  /// Where the controls start the reading: [onScreen], unless the chapter was
  /// opened to read on.
  int startParagraph(int onScreen) {
    final at = _readOnAt;
    _readOnAt = null;
    return at ?? onScreen;
  }

  /// Shows the controls, or stops the voice and puts them away.
  void toggle() {
    if (shown) _tts.stop();
    shown = !shown;
    _changed();
  }

  void close() {
    if (!_context.mounted) return;
    shown = false;
    _changed();
  }

  // Read aloud to its end, or past it with ⏭, the chapter opens the next,
  // which continues reading.
  Future<void> _readOn(bool skipped) async {
    if (!_context.mounted || _handingOff) return;
    // Heard to its end: read, wherever the scroll position was left.
    _readerController.setChapterOffset(
      1,
      1,
      true,
      of: _readingHere ? null : _spoken,
    );
    if (!skipped && !_ref.read(ttsReadOnStateProvider)) return;
    if (_away || !_readingHere) return _readOnUnseen();
    if (!_hasNext) return;
    _handingOff = true;
    _tts.readOnFrom = 0;
    if (!await _openNext()) {
      _handingOff = false;
      _tts.readOnFrom = null;
    }
  }

  // In the background nothing is drawn: the voice reads on by itself, marking
  // each chapter read, and the screen catches up on return.
  Future<void> _readOnUnseen() async {
    try {
      for (
        var next = _readerController.chapterAfter(_spoken);
        next != null;
        next = _readerController.chapterAfter(next)
      ) {
        final (html, _) = await _ref.read(
          getHtmlContentProvider(chapter: next).future,
        );
        if (!_context.mounted) return;
        // A page of images has nothing to read.
        if (extractParagraphs(html).isEmpty) {
          _readerController.setChapterOffset(1, 1, true, of: next);
          continue;
        }
        _spoken = next;
        unawaited(_readerController.setHistoryUpdate(of: next));
        unawaited(_tts.speak(html));
        AppLogger.log('[read aloud] on to ${next.name} while away');
        break;
      }
    } catch (e) {
      AppLogger.log('[read aloud] could not read on: $e');
    }
    if (_context.mounted && !_away) catchUp();
  }

  /// Back in the foreground after reading on in the background: opens the
  /// chapter being read at its position, still reading if it was.
  void catchUp() {
    if (!_context.mounted || _handingOff || _readingHere) return;
    final total = _tts.paragraphs.length;
    if (total > 0) {
      _readerController.setChapterOffset(
        _tts.currentIndex.toDouble(),
        total.toDouble(),
        true,
        of: _spoken,
      );
    }
    _handingOff = true;
    if (_tts.state == TtsState.playing) _tts.readOnFrom = _tts.currentIndex;
    unawaited(_tts.stop());
    ReaderChapterNavigation.markNavigatingToChapter();
    pushReplacementMangaReaderView(context: _context, chapter: _spoken);
  }

  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    marks.dispose();
    // Unless the next chapter's reader takes the voice over.
    if (!_handingOff) _tts.stop();
  }
}
