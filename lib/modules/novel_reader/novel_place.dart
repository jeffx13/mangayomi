import 'dart:async';
import 'dart:math' as math;

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/novel_reader/utils/novel_progress.dart';
import 'package:mangayomi/modules/novel_reader/utils/reading_time.dart';
import 'package:mangayomi/modules/read_aloud/speech_html.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_controller_mixin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Where reading has got to in the chapter, and the saving of it with the
/// time read.
class NovelPlace {
  NovelPlace(
    this._readerController,
    this._chapter, {
    required this.openAt,
    this.onRest,
  }) {
    _watch.start();
    scrollController.addListener(onScroll);
  }

  final NovelReaderController _readerController;
  final Chapter _chapter;

  /// Where the section opens when reached by reading straight on.
  final double? openAt;

  /// The text has lain still a while after a scroll: a computer's window closes
  /// without a word to the reader, so the place is saved then.
  final VoidCallback? onRest;
  Timer? _rest;

  final scrollController = ScrollController();

  final rebuild = StreamController<double>.broadcast();

  double offset = 0;
  double maxOffset = 0;

  /// Whether the saved place was restored, or about to be.
  bool scrolled = false;
  bool restoreScheduled = false;

  /// The page after a continuous chapter's text, which doesn't count as
  /// reading.
  double endPageExtent = 0;

  String? _html;
  String? get html => _html;

  /// How long the chapter takes to read, worked out once when its text
  /// arrives, for the time left beside the progress slider.
  double? minutes;

  set html(String? value) {
    if (value == null || value == _html) return;
    _html = value;
    _length = null;
    minutes = readingMinutes(value);
  }

  final _watch = Stopwatch();
  int _countedSeconds = 0;
  double? _countedTo;
  ({int characters, int words})? _length;
  final _left = LeftPlace();
  bool _closed = false;

  /// How far the text itself scrolls, without the page after it.
  double get textScrollExtent => scrollController.hasClients
      ? math.max(0, scrollController.position.maxScrollExtent - endPageExtent)
      : 0;

  double get fraction =>
      maxOffset > 0 ? (offset / maxOffset).clamp(0.0, 1.0) : 0.0;

  /// Where the chapter was left, as a fraction of it.
  double get savedProgress => openAt ?? savedFraction(_chapter.lastPageRead);

  /// Takes the place [progress] of the way in, where a page was turned to
  /// instead of scrolled to.
  void at(double progress) {
    final whole = maxOffset > 0 ? maxOffset : 100.0;
    offset = progress * whole;
    maxOffset = whole;
  }

  /// A page was turned to, [progress] of the way in; saved unless the page
  /// slider is being dragged.
  void turned(double progress, {required bool scrubbing}) {
    at(progress);
    if (!scrubbing) keepOffset();
    rebuild.add(offset);
  }

  void keepOffset() =>
      _readerController.setChapterOffset(offset, maxOffset, true);

  void onScroll() {
    if (!scrollController.hasClients) return;
    maxOffset = textScrollExtent;
    offset = math.min(scrollController.offset, maxOffset);
    rebuild.add(offset);
    _rest?.cancel();
    if (onRest case final save?) {
      _rest = Timer(const Duration(seconds: 4), save);
    }
  }

  /// Scrolls most of a screen on, or back; false at the end that way.
  bool step(bool next) {
    if (!scrollController.hasClients) return true;
    final p = scrollController.position;
    if (next ? p.extentAfter == 0 : p.extentBefore == 0) return false;
    scrollController.animateTo(
      (p.pixels + (next ? 1 : -1) * p.viewportDimension * 0.9).clamp(
        p.minScrollExtent,
        p.maxScrollExtent,
      ),
      duration: ShioriMotion.fast,
      curve: Curves.linear,
    );
    return true;
  }

  /// Scrolls to the saved place once the text had a moment to lay out, then
  /// calls [done]; only the first time.
  void restoreScroll(VoidCallback done) {
    if (restoreScheduled) return;
    restoreScheduled = true;
    Future.delayed(const Duration(milliseconds: 100), () {
      if (scrolled || _closed || !scrollController.hasClients) return;
      scrollController.jumpTo(textScrollExtent * savedProgress);
      scrolled = true;
      // Measured now, as no scroll may follow.
      onScroll();
      _countedTo = fraction;
      done();
    });
  }

  int get paragraphHere => maxOffset <= 0
      ? 0
      : paragraphAtFraction(extractParagraphs(_html ?? ''), offset / maxOffset);

  void scrollToParagraph(List<String> paragraphs, int index) {
    if (!scrollController.hasClients) return;
    final extent = textScrollExtent;
    scrollController.animateTo(
      (paragraphStartFraction(paragraphs, index) * extent).clamp(0.0, extent),
      duration: ShioriMotion.enter,
      curve: Curves.easeInOut,
    );
  }

  /// Stops the clock while the app is away.
  void pauseClock() => _watch.stop();
  void startClock() => _watch.start();

  /// Whether another device has moved on in this title and nothing was
  /// scrolled here since, so that saving would undo it.
  bool get overtaken => _left.overtaken(_chapter, offset.round());

  /// The text scrolled past in [seconds]; none for a jump or a skim.
  ({int characters, int words}) _passed(int seconds) {
    const none = (characters: 0, words: 0);
    if (!scrolled || maxOffset <= 0) return none;
    final from = _countedTo;
    _countedTo = fraction;
    final html = _html;
    if (from == null || html == null || fraction <= from) return none;
    final length = _length ??= textAmount(html);
    final characters = (length.characters * (fraction - from)).round();
    final words = (length.words * (fraction - from)).round();
    return characters + words * 5 > seconds * 100
        ? none
        : (characters: characters, words: words);
  }

  /// The place only once it was restored, as leaving before saved 0 over it. A
  /// chapter shorter than the screen counts as read.
  void save() {
    if (scrolled) {
      final whole = maxOffset == 0;
      _readerController.setChapterOffset(
        whole ? 1 : offset,
        whole ? 1 : maxOffset,
        true,
      );
    }
    final seconds = _watch.elapsed.inSeconds;
    final (:characters, :words) = _passed(seconds - _countedSeconds);
    final written = _readerController.setHistoryUpdate(
      elapsedSeconds: seconds - _countedSeconds,
      characters: characters,
      words: words,
      glance: _left.glanced(
        _chapter,
        offset.round(),
        seconds - _countedSeconds,
      ),
    );
    _countedSeconds = seconds;
    unawaited(_left.saved(_chapter, offset.round(), written: written));
  }

  void dispose() {
    _closed = true;
    _rest?.cancel();
    _watch.stop();
    scrollController.dispose();
    rebuild.close();
  }
}
