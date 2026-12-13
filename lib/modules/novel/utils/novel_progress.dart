import 'dart:math' as math;

/// Whether a chapter shown up to [offset] of [maxOffset] is at its real end.
bool readToEnd(double offset, double maxOffset) => offset >= maxOffset - 1;

/// Where a chapter reopens, as a fraction, from its stored position. "1" is
/// what marking a chapter read or unread writes, not a place.
double savedFraction(String? saved) {
  if (saved == '1') return 0;
  return (double.tryParse(saved ?? '') ?? 0).clamp(0.0, 1.0);
}

/// The position to store for a chapter shown up to [offset] of [maxOffset]:
/// "1", no place, while it is still at the top, so its row shows no 0%.
String savedPosition(double offset, double maxOffset) {
  final fraction = offset / maxOffset;
  return fraction.isFinite && (fraction * 100).round() > 0
      ? fraction.toString()
      : '1';
}

// A paragraph's height is about its length in characters, plus the gap and
// the last short line.
double _weight(String paragraph) => paragraph.length + 40.0;

/// How far into the text paragraph [index] starts, as a fraction.
double paragraphStartFraction(List<String> paragraphs, int index) {
  if (paragraphs.isEmpty) return 0;
  var before = 0.0, total = 0.0;
  for (var i = 0; i < paragraphs.length; i++) {
    if (i < index) before += _weight(paragraphs[i]);
    total += _weight(paragraphs[i]);
  }
  return before / total;
}

/// The paragraph that [fraction] of the way into the text falls in.
int paragraphAtFraction(List<String> paragraphs, double fraction) {
  if (paragraphs.isEmpty) return 0;
  final total = paragraphs.fold(0.0, (sum, p) => sum + _weight(p));
  final target = fraction.clamp(0.0, 1.0) * total;
  var end = 0.0;
  for (var i = 0; i < paragraphs.length; i++) {
    end += _weight(paragraphs[i]);
    if (target < end) return i;
  }
  return math.max(0, paragraphs.length - 1);
}
