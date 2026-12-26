import 'dart:math' as math;
import 'dart:ui';

/// A line as a reader found it, or a column where text runs from top to
/// bottom. Boxes are in pixels of the picture.
class PictureLine {
  const PictureLine(
    this.text,
    this.box,
    this.letters, {
    required this.vertical,
  });

  final String text;
  final Rect box;
  final bool vertical;

  /// A box for each code unit of [text]; the letters of a word may share one.
  final List<Rect> letters;

  double get _thickness => vertical ? box.width : box.height;
  double get _letterSize => (vertical ? box.height : box.width) / text.length;
}

/// Lines that are read as one: a speech bubble, a caption, a subtitle.
class PictureBubble {
  factory PictureBubble(List<PictureLine> lines) {
    final vertical = lines.first.vertical;
    lines.sort(
      vertical
          ? (a, b) => b.box.center.dx.compareTo(a.box.center.dx)
          : (a, b) => a.box.center.dy.compareTo(b.box.center.dy),
    );
    final text = StringBuffer();
    final letters = <Rect>[];
    for (final line in lines) {
      if (letters.isNotEmpty && _spaced(text.toString(), line.text)) {
        text.write(' ');
        letters.add(line.letters.first);
      }
      text.write(line.text);
      letters.addAll(line.letters);
    }
    return PictureBubble._(
      text.toString(),
      _around(lines.map((line) => line.box)),
      letters,
      vertical: vertical,
    );
  }

  const PictureBubble._(
    this.text,
    this.box,
    this.letters, {
    required this.vertical,
  });

  /// All lines, with spaces between them where the language has any.
  final String text;
  final Rect box;
  final bool vertical;

  /// A box for each code unit of [text].
  final List<Rect> letters;

  /// The same, further [by]: a part of a picture read, in the whole's pixels.
  PictureBubble shifted(Offset by) => PictureBubble._(text, box.shift(by), [
    for (final letter in letters) letter.shift(by),
  ], vertical: vertical);

  /// The letter of [text] at [point], or the nearest one.
  int letterAt(Offset point) {
    var nearest = 0;
    var least = double.infinity;
    for (final (i, box) in letters.indexed) {
      final far = _distance(box, point);
      if (far < least) (nearest, least) = (i, far);
    }
    return nearest;
  }

  /// Where the letters from [start] to [end] stand, a box for each line.
  List<Rect> boxesOf(int start, int end) {
    final boxes = <Rect>[];
    for (final box in letters.sublist(start, end)) {
      final last = boxes.lastOrNull;
      final goesOn =
          last != null &&
          (vertical
              ? _overlap(last.left, last.right, box.left, box.right) > 0.5
              : _overlap(last.top, last.bottom, box.top, box.bottom) > 0.5);
      if (goesOn) {
        boxes.last = last.expandToInclude(box);
      } else {
        boxes.add(box);
      }
    }
    return boxes;
  }
}

/// The bubble at [point], or the nearest one within a finger's width of
/// [reach] pixels.
PictureBubble? bubbleAt(
  List<PictureBubble> bubbles,
  Offset point, {
  double reach = 0,
}) {
  PictureBubble? nearest;
  var least = double.infinity;
  for (final bubble in bubbles) {
    final far = _distance(bubble.box, point);
    if (far <= reach && far < least) (nearest, least) = (bubble, far);
  }
  return nearest;
}

/// Joins the lines a reader found to bubbles, from the top of the picture to
/// its foot. After Mangatan's ocr_block_merger.dart, which follows Chimahon's.
List<PictureBubble> joinLines(Iterable<PictureLine> found) {
  var lines = [
    for (final line in found)
      if (line.text.trim().isNotEmpty && !line.box.isEmpty) line,
  ];
  lines = [for (final parts in _connected(lines, _oneLine)) _joined(parts)];
  lines = [
    for (final line in lines)
      if (!lines.any((other) => _isFuriganaOf(line, other))) line,
  ];
  return [
    for (final parts in _connected(lines, _oneBubble)) PictureBubble(parts),
  ]..sort((a, b) => a.box.top.compareTo(b.box.top));
}

/// Pieces of a line a reader broke in two.
bool _oneLine(PictureLine a, PictureLine b) {
  if (a.vertical != b.vertical) return false;
  final space = math.max(a._letterSize, b._letterSize) * 0.5;
  return a.vertical
      ? _overlap(a.box.left, a.box.right, b.box.left, b.box.right) > 0.8 &&
            _gap(a.box.top, a.box.bottom, b.box.top, b.box.bottom) <= space
      : _overlap(a.box.top, a.box.bottom, b.box.top, b.box.bottom) > 0.8 &&
            _gap(a.box.left, a.box.right, b.box.left, b.box.right) <= space;
}

PictureLine _joined(List<PictureLine> parts) {
  if (parts.length == 1) return parts.single;
  final vertical = parts.first.vertical;
  parts.sort(
    (a, b) => vertical
        ? a.box.top.compareTo(b.box.top)
        : a.box.left.compareTo(b.box.left),
  );
  final text = StringBuffer();
  final letters = <Rect>[];
  for (final part in parts) {
    if (letters.isNotEmpty && _spaced(text.toString(), part.text)) {
      text.write(' ');
      letters.add(part.letters.first);
    }
    text.write(part.text);
    letters.addAll(part.letters);
  }
  return PictureLine(
    text.toString(),
    _around(parts.map((part) => part.box)),
    letters,
    vertical: vertical,
  );
}

final _kana = RegExp(r'^[\u3041-\u30ff\s]+$');

/// The small kana beside characters, which say how those are read.
bool _isFuriganaOf(PictureLine line, PictureLine main) {
  if (line.vertical != main.vertical && line.text.length > 1) return false;
  if (!_kana.hasMatch(line.text)) return false;
  final (small, along, away) = main.vertical
      ? (
          line.box.width,
          _overlap(
            line.box.top,
            line.box.bottom,
            main.box.top,
            main.box.bottom,
          ),
          line.box.left - main.box.right,
        )
      : (
          line.box.height,
          _overlap(
            line.box.left,
            line.box.right,
            main.box.left,
            main.box.right,
          ),
          main.box.top - line.box.bottom,
        );
  return small < main._thickness * 0.62 &&
      along > 0.5 &&
      away.abs() <= main._thickness * 0.8;
}

final _east = RegExp(r'[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af]');

/// Subtitles in two languages stand close together.
bool _otherLanguage(PictureLine a, PictureLine b) =>
    math.min(a.text.length, b.text.length) > 3 &&
    _east.hasMatch(a.text) != _east.hasMatch(b.text);

bool _oneBubble(PictureLine a, PictureLine b) {
  if (a.vertical != b.vertical || _otherLanguage(a, b)) return false;
  final thin = math.min(a._thickness, b._thickness);
  final thick = math.max(a._thickness, b._thickness);
  if (thick > thin * 1.8) return false;
  final whole = a.box.expandToInclude(b.box);
  if (_area(a.box) + _area(b.box) < _area(whole) * 0.48) return false;
  return a.vertical
      ? _gap(a.box.left, a.box.right, b.box.left, b.box.right) <=
                thick * 1.25 &&
            _overlap(a.box.top, a.box.bottom, b.box.top, b.box.bottom) > 0.25
      : _gap(a.box.top, a.box.bottom, b.box.top, b.box.bottom) <=
                thick * 1.25 &&
            _overlap(a.box.left, a.box.right, b.box.left, b.box.right) > 0.25;
}

/// [items] in groups in which each is linked to another by [link].
List<List<T>> _connected<T>(List<T> items, bool Function(T, T) link) {
  final left = [...items];
  final groups = <List<T>>[];
  while (left.isNotEmpty) {
    final group = [left.removeAt(0)];
    for (var i = 0; i < group.length; i++) {
      left.removeWhere((item) {
        if (!link(group[i], item)) return false;
        group.add(item);
        return true;
      });
    }
    groups.add(group);
  }
  return groups;
}

/// Chinese and Japanese go on without a space, Korean as other scripts.
bool _spaced(String before, String after) {
  bool wide(int unit) =>
      unit >= 0x2e80 && !(unit >= 0xac00 && unit <= 0xd7af) || unit == 0x2026;
  return !wide(before.codeUnits.last) && !wide(after.codeUnits.first);
}

double _area(Rect box) => box.width * box.height;

Rect _around(Iterable<Rect> boxes) =>
    boxes.reduce((a, b) => a.expandToInclude(b));

double _gap(double a0, double a1, double b0, double b1) =>
    math.max(0, math.max(a0, b0) - math.min(a1, b1));

/// How much of the shorter one lies beside the other, from 0 to 1.
double _overlap(double a0, double a1, double b0, double b1) =>
    math.max(0, math.min(a1, b1) - math.max(a0, b0)) /
    math.max(1e-9, math.min(a1 - a0, b1 - b0));

double _distance(Rect box, Offset point) => Offset(
  _gap(box.left, box.right, point.dx, point.dx),
  _gap(box.top, box.bottom, point.dy, point.dy),
).distance;
