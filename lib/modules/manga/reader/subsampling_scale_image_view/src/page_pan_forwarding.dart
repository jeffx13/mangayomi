import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/painting.dart';

/// How far to scroll the surrounding PageView for a pan the image could not
/// absorb, as a change to its scroll offset.
///
/// [excess] is the finger movement left over once the image hit its edge, in
/// screen coordinates. A PageView's offset grows towards its next page, which
/// on screen is to the right of the finger for a normal horizontal PageView
/// but to the left of it for a reversed (right-to-left) one, and likewise up
/// or down for a vertical one. So dragging the content follows the finger
/// only once the sign is taken from [axisDirection].
double pageScrollDeltaForPan(AxisDirection axisDirection, Offset excess) =>
    switch (axisDirection) {
      AxisDirection.right => -excess.dx,
      AxisDirection.left => excess.dx,
      AxisDirection.down => -excess.dy,
      AxisDirection.up => excess.dy,
    };

/// Shares one finger's [move] between a picture and the page it is on.
///
/// The picture pans until it meets its edge. What is left over turns the page
/// when the drag began with the picture against that edge ([from] is where it
/// stood), as in Photos: the drag that brings a zoomed picture to its end
/// stops there. With [always] it turns the page wherever the drag began. A
/// page already [turned] from its place, in screen pixels, goes back there
/// before the picture pans again.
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

/// The page a PageView dragged by the image should settle on when the finger
/// lifts at fractional [page], moving at [velocity] (screen pixels/second).
///
/// Like PageView's own physics, a fling turns the page in its direction even
/// when it was dragged less than halfway; a slow release goes to the nearest
/// page.
int settlePage(double page, AxisDirection axisDirection, Offset velocity) {
  final scrollVelocity = pageScrollDeltaForPan(axisDirection, velocity);
  if (scrollVelocity.abs() < kMinFlingVelocity) return page.round();
  return scrollVelocity > 0 ? page.ceil() : page.floor();
}
