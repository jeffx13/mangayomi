import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

/// The panels of a drawn page in reading order, told apart by its gutters, as
/// parts of its width and height from 0 to 1. Empty where it has none.
List<Rect> findPanels(
  Uint8List rgba,
  int width,
  int height, {
  required bool rightToLeft,
}) {
  var best = const <Rect>[];
  // White gutters, or dark ones.
  for (final light in [true, false]) {
    final ground = _ground(rgba, width, height, light: light);
    if (ground == null) continue;
    final found = <Rect>[];
    final cutter = _Cutter(ground, width, height, rightToLeft);
    // Two pages scanned as one picture are read one after the other.
    if (cutter.spine() case final spine?) {
      final halves = [(0, spine), (spine, width)];
      for (final (from, to) in rightToLeft ? halves.reversed : halves) {
        cutter.cut(from, 0, to, height, found);
      }
    } else {
      cutter.cut(0, 0, width, height, found);
    }
    if (found.length > best.length) best = found;
  }
  if (best.length < 2) return const [];
  return [
    for (final panel in best)
      Rect.fromLTRB(
        panel.left / width,
        panel.top / height,
        panel.right / width,
        panel.bottom / height,
      ),
  ];
}

/// The paper between the panels: what has its shade and hangs together with
/// the page's edge, so that a white face inside a frame is not paper.
Uint8List? _ground(
  Uint8List rgba,
  int width,
  int height, {
  required bool light,
}) {
  bool paper(int i) {
    final p = i * 4;
    final shade = (rgba[p] * 3 + rgba[p + 1] * 6 + rgba[p + 2]) ~/ 10;
    return light ? shade >= 215 : shade <= 40;
  }

  final ground = Uint8List(width * height);
  final open = Int32List(width * height);
  var count = 0;
  void take(int i) {
    if (ground[i] != 0 || !paper(i)) return;
    ground[i] = 1;
    open[count++] = i;
  }

  for (var x = 0; x < width; x++) {
    take(x);
    take((height - 1) * width + x);
  }
  for (var y = 0; y < height; y++) {
    take(y * width);
    take(y * width + width - 1);
  }
  for (var next = 0; next < count; next++) {
    final i = open[next], x = i % width;
    if (x > 0) take(i - 1);
    if (x < width - 1) take(i + 1);
    if (i >= width) take(i - width);
    if (i < ground.length - width) take(i + width);
  }
  return count < ground.length / 200 ? null : ground;
}

/// Cuts a page at the gutters that cross it from side to side, rows before
/// columns, and each piece again.
class _Cutter {
  _Cutter(this.ground, this.width, this.height, this.rightToLeft)
    : gap = max(3, (width * 0.006).round());

  final Uint8List ground;
  final int width, height;
  final bool rightToLeft;

  /// The narrowest gutter.
  final int gap;

  /// How much of the line from [from] to [to] is paper.
  double _paper(int line, int from, int to, {required bool row}) {
    var count = 0;
    for (var i = from; i < to; i++) {
      count += ground[row ? line * width + i : i * width + line];
    }
    return count / (to - from);
  }

  /// The middle of the wide margin between the two pages of a spread, null
  /// where the picture is none.
  int? spine() {
    if (width <= height) return null;
    // Wider than a gutter between panels.
    final least = (width * 0.03).round();
    int? start;
    for (var x = width * 2 ~/ 5; x <= width * 3 ~/ 5; x++) {
      if (_paper(x, 0, height, row: false) >= 0.98) {
        start ??= x;
        if (x - start >= least) return start + least ~/ 2;
      } else {
        start = null;
      }
    }
    return null;
  }

  /// The stretches of [from] to [to] between gutters.
  List<(int, int)> _between(
    int from,
    int to,
    int otherFrom,
    int otherTo, {
    required bool row,
  }) {
    final pieces = <(int, int)>[];
    int? start;
    var blank = 0;
    for (var line = from; line < to; line++) {
      // A little may reach into a gutter: a tail, a sound.
      if (_paper(line, otherFrom, otherTo, row: row) >= 0.98) {
        blank++;
        if (blank == gap && start != null) {
          pieces.add((start, line - gap + 1));
          start = null;
        }
      } else {
        start ??= line;
        blank = 0;
      }
    }
    if (start != null) pieces.add((start, to - blank));
    return pieces;
  }

  void cut(int left, int top, int right, int bottom, List<Rect> panels) {
    final rows = _between(top, bottom, left, right, row: true);
    if (rows.isEmpty) return;
    if (rows.length > 1) {
      for (final (from, to) in rows) {
        cut(left, from, right, to, panels);
      }
      return;
    }
    final (from, to) = rows.single;
    final columns = _between(left, right, from, to, row: false);
    if (columns.isEmpty) return;
    if (columns.length > 1) {
      for (final (start, end) in rightToLeft ? columns.reversed : columns) {
        cut(start, from, end, to, panels);
      }
      return;
    }
    final (start, end) = columns.single;
    // Narrower now, a gutter between rows may show.
    if (start != left || end != right || from != top || to != bottom) {
      return cut(start, from, end, to, panels);
    }
    final w = (end - start) / width, h = (to - from) / height;
    // A page number or a stray sound is no panel.
    if (w < 0.12 || h < 0.07 || w * h < 0.025) return;
    panels.add(
      Rect.fromLTRB(
        start.toDouble(),
        from.toDouble(),
        end.toDouble(),
        to.toDouble(),
      ),
    );
  }
}
