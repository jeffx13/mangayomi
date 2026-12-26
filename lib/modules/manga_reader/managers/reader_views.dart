import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/utils/reader_motion.dart';
import 'package:mangayomi/modules/manga_reader/utils/strip_spot.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// The strip and the pager the pages are read in, and how the reader takes
/// them to a page.
class ReaderViews {
  ReaderViews(this.at, {required this.openSpot});

  final ReaderPosition at;

  /// Where the chapter was left within its page, to open there.
  final double? openSpot;

  final list = ListController();
  final strip = ScrollController();
  late final pager = PageController(initialPage: at.currentIndex);

  /// The strip is held on the page it opened on until the reader scrolls.
  bool _opening = false;
  int? _openingAt;

  /// Whether the reader is moving the pages itself, which leaves the bars up
  /// where the reader's own scrolling hides them.
  bool jumping = false;

  /// Whether [stayOn] has yet to take the view to its page: what a strip shows
  /// until then is not where the reader is.
  bool _moving = false;

  void holdOpening() {
    _opening = true;
    _openingAt = at.currentIndex;
  }

  /// The reader's own keys, taps, wheel and slider call this when the user
  /// takes the view somewhere, so nothing holds it to where the chapter opened.
  void navigated() {
    _opening = false;
    _openingAt = null;
  }

  /// Takes the view to the page or spread at [index] at once.
  void jumpTo(int index) {
    jumping = true;
    final spot = _opening ? openSpot ?? 0.0 : 0.0;
    if (spot > 0 &&
        at.mode.value.isContinuous &&
        !at.isDoublePage &&
        index < at.pages.length &&
        list.isAttached &&
        strip.hasClients) {
      jumpToStripSpot(list, strip, at.pages, index, spot);
    } else {
      _jump(index, alignment: at.atEnd && _opening ? 1 : 0);
    }
    jumping = false;
  }

  /// [alignment] is where a strip puts the page: 0 with its start at the
  /// screen's, 1 with its end at the screen's.
  void _jump(int index, {required double alignment}) {
    if (index < 0) return;
    if (!at.mode.value.isContinuous) {
      if (pager.hasClients) pager.jumpToPage(index);
      return;
    }
    if (!list.isAttached || !strip.hasClients) return;
    if (index == 0 && alignment == 0) {
      // The strip's own start, which keeps the first page clear of a notch.
      strip.jumpTo(0);
    } else {
      list.jumpToItem(
        index: index,
        scrollController: strip,
        alignment: alignment,
      );
    }
  }

  /// Keeps the page at [actual] of the pages on show as the view is laid out
  /// anew: its pages, how they pair, or the reading mode changed.
  void stayOn(int actual) {
    final index = at.math.actualToPageViewIndex(actual);
    at.show(index);
    _moving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!at.context.mounted) return;
      jumpTo(index);
      WidgetsBinding.instance.addPostFrameCallback((_) => _moving = false);
    });
  }

  /// Takes the strip back to the page it opened on as images load.
  void pageLoaded() {
    if (!_opening || !at.mode.value.isContinuous) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!at.context.mounted || !_opening) return;
      if (_openingAt case final target?) jumpTo(target);
    });
  }

  /// Holds the strip in place around a page cut in [parts]: [moved] is how far
  /// the page read goes, [held] how far past it the strip is held.
  void stripPageCut(
    int index,
    int parts, {
    required int moved,
    required int held,
  }) {
    if (list.isAttached) {
      list.removeItem(index);
      for (var i = 0; i < parts; i++) {
        list.addItem(index + i);
      }
    }
    at.show(at.currentIndex + moved);
    if (_openingAt case final target? when index < target + held) {
      _openingAt = target + parts - 1;
    }
  }

  /// The first and last entries of the strip on show; null while the reader is
  /// still taking it somewhere, which says nothing of where the user is.
  (int, int)? stripShown({required bool dragging}) {
    if (_moving || !list.isAttached) return null;
    final range = list.visibleRange;
    if (range == null) return null;
    final last = range.$2;
    if (_opening) {
      if (!dragging) {
        if (_openingAt case final target?) {
          at.show(target);
          // Within the page, further than the strip's own jump goes.
          if ((openSpot ?? 0) > 0) jumpTo(target);
        }
        return null;
      }
      navigated();
    }
    if (last >= at.math.pageViewPageCount) return null;
    return (firstOnShow(list, strip.position, range.$1, last), last);
  }

  /// Slides the pager to the page or spread at [index], one beside the one on
  /// show.
  void slideTo(int index, {required bool animate}) {
    if (index < 0 || !pager.hasClients) return;
    if (!animate) return pager.jumpToPage(index);
    // 100 ms a page plus 100 ms, landing softly: a page turned by a tap reads
    // as a slide rather than a cut.
    final position = pager.position;
    final from = pager.page ?? index.toDouble();
    final duration = ReaderMotion.settle(
      distance: (index - from) * position.viewportDimension,
      extent: position.viewportDimension,
    );
    if (duration == Duration.zero) return;
    pager.animateToPage(
      index,
      duration: duration,
      curve: ReaderMotion.quinticOut,
    );
  }

  void dispose() {
    strip.dispose();
    list.dispose();
    pager.dispose();
  }
}
