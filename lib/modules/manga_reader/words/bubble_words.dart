import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// Han and kana, which are written without spaces between the words.
final _unspaced = RegExp(r'[\u3040-\u30ff\u3400-\u9fff\uf900-\ufaff々]');

final _partOfWord = RegExp(r"[\p{L}\p{M}\p{N}'’\-]", unicode: true);

/// Where the word at [at] of [text] starts and ends, or at the letter nearest
/// to it; null where there is no letter. [segment] names the word at a place
/// in a text without spaces; else it is the one character.
Future<(int, int)?> wordIn(
  String text,
  int at, {
  required Future<String?> Function(String text, int at) segment,
}) async {
  bool letter(int i) =>
      i >= 0 && i < text.length && _partOfWord.hasMatch(text[i]);
  var place = at;
  for (var far = 1; !letter(place) && far < text.length; far++) {
    place = letter(at - far) ? at - far : at + far;
  }
  if (!letter(place)) return null;
  if (_unspaced.hasMatch(text[place])) {
    final word = await segment(text, place);
    if (word != null && word.isNotEmpty) {
      for (var s = math.max(0, place - word.length + 1); s <= place; s++) {
        if (text.startsWith(word, s)) return (s, s + word.length);
      }
    }
    return (place, place + 1);
  }
  bool spaced(int i) => letter(i) && !_unspaced.hasMatch(text[i]);
  var start = place, end = place + 1;
  while (spaced(start - 1)) {
    start--;
  }
  while (spaced(end)) {
    end++;
  }
  return (start, end);
}

/// [text] as it would stand in a book: English comics are lettered in
/// capitals, which dictionaries and translators take for names. The length
/// stays, so places in it do.
String asWritten(String text) {
  if (text != text.toUpperCase() || !RegExp('[A-Z].*[A-Z]').hasMatch(text)) {
    return text;
  }
  return text
      .toLowerCase()
      .replaceAllMapped(
        RegExp(r'(^[^\p{L}]*|[.!?…]["”’)]*\s+["“‘(]*)(\p{Ll})', unicode: true),
        (m) => '${m[1]}${m[2]!.toUpperCase()}',
      )
      .replaceAll(RegExp(r'\bi\b'), 'I');
}

/// The color the words in [box] lie on, and the room around them that is of
/// this color, where a translation can stand. [rgba] is a picture of [width]
/// by [height] pixels.
({Color ground, Rect room}) groundOf(
  Uint8List rgba,
  int width,
  int height,
  Rect box,
) {
  int at(double x, double y) =>
      (y.round().clamp(0, height - 1) * width + x.round().clamp(0, width - 1)) *
      4;
  Iterable<int> along(Offset from, Offset to) sync* {
    const steps = 16;
    for (var i = 0; i <= steps; i++) {
      final p = Offset.lerp(from, to, i / steps)!;
      yield at(p.dx, p.dy);
    }
  }

  Iterable<int> ring(Rect r) => [
    ...along(r.topLeft, r.topRight),
    ...along(r.bottomLeft, r.bottomRight),
    ...along(r.topLeft, r.bottomLeft),
    ...along(r.topRight, r.bottomRight),
  ];

  // The most common color just outside the letters.
  final step = math.max(1.0, box.shortestSide * 0.08);
  final buckets = <int, List<int>>{};
  for (final i in ring(box.inflate(step))) {
    final key =
        (rgba[i] >> 5) << 6 | (rgba[i + 1] >> 5) << 3 | rgba[i + 2] >> 5;
    (buckets[key] ??= []).add(i);
  }
  final most = buckets.values.reduce((a, b) => a.length >= b.length ? a : b);
  int mean(int channel) =>
      most.fold(0, (sum, i) => sum + rgba[i + channel]) ~/ most.length;
  final (r, g, b) = (mean(0), mean(1), mean(2));

  bool plain(Iterable<int> pixels) {
    var same = 0, all = 0;
    for (final i in pixels) {
      all++;
      if ((rgba[i] - r).abs() < 40 &&
          (rgba[i + 1] - g).abs() < 40 &&
          (rgba[i + 2] - b).abs() < 40) {
        same++;
      }
    }
    return same >= all * 0.9;
  }

  var room = box.inflate(step);
  final limit = Rect.fromLTRB(
    box.left - box.width * 0.4,
    box.top - box.height * 0.4,
    box.right + box.width * 0.4,
    box.bottom + box.height * 0.4,
  ).intersect(Offset.zero & Size(width.toDouble(), height.toDouble()));
  for (var grown = true; grown;) {
    grown = false;
    for (final next in [
      Rect.fromLTRB(room.left - step, room.top, room.right, room.bottom),
      Rect.fromLTRB(room.left, room.top, room.right + step, room.bottom),
      Rect.fromLTRB(room.left, room.top - step, room.right, room.bottom),
      Rect.fromLTRB(room.left, room.top, room.right, room.bottom + step),
    ]) {
      // One side at a time, on top of what the others have gained.
      final side = Rect.fromLTRB(
        math.min(room.left, next.left),
        math.min(room.top, next.top),
        math.max(room.right, next.right),
        math.max(room.bottom, next.bottom),
      );
      if (side == room ||
          side.left < limit.left ||
          side.right > limit.right ||
          side.top < limit.top ||
          side.bottom > limit.bottom ||
          !plain(ring(side))) {
        continue;
      }
      room = side;
      grown = true;
    }
  }
  return (ground: Color.fromARGB(255, r, g, b), room: room);
}
