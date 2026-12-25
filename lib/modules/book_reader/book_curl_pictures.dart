import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:mangayomi/modules/book_reader/book_curl.dart';

/// Pictures of the pages before, on and after the screen, ready for a turn.
class CurlPictures {
  CurlPictures({
    required this.look,
    required this.free,
    required this.webTurns,
    required this.redraw,
    required this.inHand,
  });

  final Future<CurlLook> Function(int step) look;

  final bool Function() free;

  final int Function() webTurns;

  final VoidCallback redraw;

  /// The pictures a turn under way shows, which are not to be freed.
  final Iterable<ui.Image?> Function() inHand;

  ui.Image? prev, cur, next;

  /// The page held up while the web view shows a neighbour for its picture.
  ui.Image? cover;

  ui.Image? _blank;
  Color? _blankColor;

  /// [shown] counts changes over the page, [layout] changes of the pages.
  int layout = 0, shown = 0, curShown = 0;

  /// Whether a neighbour was not laid out when last looked for.
  bool _noPrev = false, _noNext = false;

  bool atStart = false, atEnd = false;

  Timer? _idle;
  bool _looking = false;
  bool _closed = false;
  int _busy = 0;

  bool get current => curShown == shown;

  bool isLast({required bool forward}) => forward ? atEnd : atStart;

  void drop(List<ui.Image?> images) {
    final kept = [prev, cur, next, cover, _blank, ...inHand()];
    for (final image in images.nonNulls.toSet()) {
      if (!kept.any((other) => identical(other, image))) image.dispose();
    }
  }

  ui.Image blank(Color paper) {
    if (_blank case final blank? when _blankColor == paper) return blank;
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawPaint(Paint()..color = paper);
    final picture = recorder.endRecording();
    final old = _blank;
    final blank = _blank = picture.toImageSync(1, 1);
    _blankColor = paper;
    picture.dispose();
    drop([old]);
    return blank;
  }

  void dropNeighbours() {
    final old = [prev, next];
    prev = next = null;
    drop(old);
  }

  void pagesChanged() {
    layout++;
    _noPrev = _noNext = false;
    final old = [prev, cur, next];
    prev = cur = next = null;
    drop(old);
  }

  void shownChanged() => shown++;

  /// False where none was missing for want of room.
  bool roomAgain() {
    if (!_noPrev && !_noNext) return false;
    _noPrev = _noNext = false;
    return true;
  }

  void rotate({required bool forward}) {
    final left = current ? cur : null;
    final old = [prev, cur, next];
    if (forward) {
      prev = left;
      cur = next;
      next = null;
    } else {
      next = left;
      cur = prev;
      prev = null;
    }
    curShown = shown;
    _noPrev = _noNext = false;
    drop(old);
  }

  /// However often the page was busy before.
  void wanted() {
    _busy = 0;
    schedule();
  }

  void schedule() {
    _idle?.cancel();
    _idle = Timer(const Duration(milliseconds: 300), () {
      unawaited(_refill());
    });
  }

  Future<void> _refill() async {
    if (_closed) return;
    if (_looking) return schedule();
    _looking = true;
    try {
      while (free()) {
        final int step;
        if (cur == null || !current) {
          step = 0;
        } else if (next == null && !_noNext && !atEnd) {
          step = 1;
        } else if (prev == null && !_noPrev && !atStart) {
          step = -1;
        } else {
          return;
        }
        final before = layout, over = shown, web = webTurns();
        if (step != 0) {
          cover = cur;
          redraw();
          await twoFrames();
          if (!free() || before != layout) return;
        }
        final seen = await look(step);
        // A change or a turn meanwhile has a look of its own scheduled.
        if (_closed || before != layout || web != webTurns()) {
          return seen.image?.dispose();
        }
        if (seen.image case final image?) {
          final old = [prev, cur, next];
          if (step == 0) {
            cur = image;
            curShown = over;
          } else if (step > 0) {
            next = image;
          } else {
            prev = image;
          }
          drop(old);
          if (step == 0 && over != shown) return;
        } else if (seen.none && step != 0) {
          step > 0 ? _noNext = true : _noPrev = true;
        } else {
          // Busy: a few more tries, until the next change.
          if (++_busy < 10) schedule();
          return;
        }
      }
    } finally {
      _looking = false;
      if (!_closed && cover != null) {
        final held = cover;
        cover = null;
        redraw();
        drop([held]);
      }
    }
  }

  void dispose() {
    _closed = true;
    _idle?.cancel();
    final all = {prev, cur, next, cover, _blank, ...inHand()};
    for (final image in all.nonNulls) {
      image.dispose();
    }
  }
}

/// Two frames: what was set is on screen after them.
Future<void> twoFrames() async {
  await SchedulerBinding.instance.endOfFrame;
  await SchedulerBinding.instance.endOfFrame;
}
