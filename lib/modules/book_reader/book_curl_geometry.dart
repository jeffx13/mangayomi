import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

const _commitAt = 0.3;

/// Turning back, how far the fold goes for each point the finger does.
const _backGain = 1.3;

class TurnInHand {
  TurnInHand({
    required this.forward,
    required this.start,
    required this.tap,
    required this.layout,
    required this.rubber,
  });

  final bool forward;

  final Offset start;
  final bool tap;

  /// The pages' state it began in.
  final int layout;

  final bool rubber;

  Offset? last;

  /// Pixels a millisecond along the page, as it lifted.
  double velocity = 0;
  bool released = false;
  bool cancelled = false;

  /// Where [under] or [sheet] is null, the web view shows through.
  ui.Image? under, sheet;
  bool shown = false;

  /// Not while the web view has yet to answer.
  bool ready = false;

  bool armed = false;

  /// The web view turned under it, and turns back if the turn is taken back.
  bool provisional = false;

  bool sent = false;

  bool? complete;
  VoidCallback? move;
}

/// [corner] is the point of the page being turned.
class CurlGeometry {
  const CurlGeometry(this.size, this.corner);

  final Size size;
  final Offset corner;

  double get radius => (size.width * 0.09).clamp(22, 60);

  /// Three radii out and level: a slant would leave a wedge in a far corner.
  Offset get away {
    final far = corner.dx == 0
        ? 2 * size.width + 3 * radius
        : -size.width - 3 * radius;
    return Offset(far, corner.dy);
  }

  double sign(TurnInHand t) => t.forward == (corner.dx == 0) ? 1 : -1;

  double _travelled(TurnInHand t, Offset at) =>
      math.max(0, (at.dx - t.start.dx) * sign(t));

  /// Turning back: where the turned point lies for the fold to be [fold] out.
  double _backPoint(double fold) {
    final width = size.width;
    final x = math.min(2 * fold - width + math.pi * radius, width);
    return corner.dx == 0 ? width - x : x;
  }

  double give(double distance) {
    final width = size.width;
    return (1 - 1 / (distance * 0.55 / width + 1)) * width;
  }

  /// Turning back, the fold comes out of the spine; forward, it holds its point.
  Offset follow(TurnInHand t, Offset at) {
    final travelled = _travelled(t, at);
    final along = sign(t) * travelled;
    final down = at.dy - t.start.dy;
    return t.rubber
        ? corner + Offset(sign(t) * give(travelled), 0)
        : _bound(
            t.forward
                ? corner + Offset(along, down)
                : Offset(
                    _backPoint(_backGain * travelled - radius),
                    corner.dy + down,
                  ),
          );
  }

  /// Bound at its spine, a page reaches no farther from either end than its corner.
  Offset _bound(Offset p) {
    final spine = corner.dx == 0 ? size.width : 0.0;
    for (final end in [Offset(spine, 0), Offset(spine, size.height)]) {
      final most = (corner - end).distance;
      final from = p - end;
      if (from.distance > most) p = end + from * (most / from.distance);
    }
    return p;
  }

  bool pastCommit(TurnInHand t, Offset at) =>
      _travelled(t, at) > _commitAt * size.width;

  bool turns(TurnInHand t) {
    if (t.cancelled || t.rubber && !t.forward) return false;
    final speed = t.velocity * sign(t);
    return speed > 0.25 || speed > -0.25 && pastCommit(t, t.last ?? t.start);
  }
}
