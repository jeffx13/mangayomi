import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'package:mangayomi/modules/manga_reader/utils/reader_motion.dart';

/// [excess], a finger's movement on screen, as a change to the PageView's
/// offset, whose sign follows [axisDirection].
double pageScrollDeltaForPan(AxisDirection axisDirection, Offset excess) =>
    switch (axisDirection) {
      AxisDirection.right => -excess.dx,
      AxisDirection.left => excess.dx,
      AxisDirection.down => -excess.dy,
      AxisDirection.up => excess.dy,
    };

/// The picture pans to its edge; the rest turns the page if the drag began
/// there ([from]) or [always], as in Photos. A [turned] page goes back first.
({Offset translate, double page}) sharePan({
  required Axis axis,
  required Offset translate,
  required Offset from,
  required Offset move,
  required double turned,
  required bool always,
  required Offset Function(Offset translate) clamp,
}) {
  double along(Offset o) => axis == Axis.horizontal ? o.dx : o.dy;
  Offset onAxis(double d) =>
      axis == Axis.horizontal ? Offset(d, 0) : Offset(0, d);

  var page = 0.0;
  final step = along(move);
  if (turned != 0 && step.sign != turned.sign) {
    page = step.sign * min(step.abs(), turned.abs());
  }
  final wanted = translate + move - onAxis(page);
  final shown = clamp(wanted);
  final left = along(wanted - shown);
  if (left != 0) {
    final past = from + onAxis(left.sign);
    if (always ||
        turned.sign == left.sign ||
        along(past) != along(clamp(past))) {
      page += left;
    }
  }
  return (translate: shown, page: page);
}

/// As PageView settles: a fling turns the page its way, else the nearest one.
int settlePage(double page, AxisDirection axisDirection, Offset velocity) {
  final scrollVelocity = pageScrollDeltaForPan(axisDirection, velocity);
  if (scrollVelocity.abs() < kMinFlingVelocity) return page.round();
  return scrollVelocity > 0 ? page.ceil() : page.floor();
}

/// The drag of the surrounding PageView that a page's own drag hands on.
class PageTurnDrag {
  Drag? _drag;

  /// Where the page rested before the drag.
  double _rest = 0;

  bool get isTurning => _drag != null;

  /// [sharePan], turning [pages] with the rest; [finger] is in global terms.
  Offset pan(
    PageController pages, {
    required Offset translation,
    required Offset from,
    required Offset move,
    required bool always,
    required Offset Function(Offset translation) clamp,
    required Offset finger,
  }) {
    final position = pages.position;
    final horizontal = position.axis == Axis.horizontal;
    final reversed = axisDirectionIsReversed(position.axisDirection);
    final (:translate, :page) = sharePan(
      axis: position.axis,
      translate: translation,
      from: from,
      move: move,
      turned: _drag == null
          ? 0
          : (position.pixels - _rest) * (reversed ? 1 : -1),
      always: always,
      clamp: clamp,
    );
    if (page != 0) {
      if (_drag == null) {
        _rest = pages.page!.round() * position.viewportDimension;
        _drag = position.drag(
          DragStartDetails(globalPosition: finger),
          () => _drag = null,
        );
      }
      _drag!.update(
        DragUpdateDetails(
          globalPosition: finger,
          delta: horizontal ? Offset(page, 0) : Offset(0, page),
          primaryDelta: page,
        ),
      );
    }
    return translate;
  }

  /// Lets [pages] come to rest once the finger lifts at [velocity].
  void settle(PageController pages, Offset velocity) {
    final drag = _drag;
    if (drag == null) return;
    final position = pages.position;
    final from = pages.page ?? 0.0;
    final target = settlePage(from, position.axisDirection, velocity);
    // Settled in the time the release speed takes, so the page carries on
    // at the finger's pace rather than speeding up or braking.
    final extent = position.viewportDimension;
    final duration = ReaderMotion.settle(
      distance: (target - from) * extent,
      extent: extent,
      velocity: pageScrollDeltaForPan(position.axisDirection, velocity),
    );
    if (duration == Duration.zero) {
      drag.cancel();
      return;
    }
    pages.animateToPage(
      target,
      duration: duration,
      curve: ReaderMotion.quinticOut,
    );
  }
}
