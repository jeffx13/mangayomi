/// Lines a book's own sentences up with the words heard in its sound.
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:mangayomi/services/book_voice/words.dart';

/// One sentence and when it is heard, in milliseconds of its file. Those of
/// one [paragraph] belong together.
typedef Sentence = ({int start, int end, String text, int paragraph});

/// A sentence of the book, with the paragraph it stands in.
typedef BookSentence = ({String text, int paragraph});

/// A word as it was heard, and when, in milliseconds of its file.
typedef HeardWord = ({String text, int from, int to});

/// The sentences of [book] heard in [heard], each with its time. One that was
/// not heard takes its time from the neighbors; what was never near the sound
/// is left out.
List<Sentence> lineUp(List<BookSentence> book, List<HeardWord> heard) {
  final ids = <String, int>{};
  int id(String word) => ids[word] ??= ids.length;

  final words = <int>[], sentenceOf = <int>[], first = <int>[];
  var unspaced = 0;
  for (final (i, sentence) in book.indexed) {
    first.add(words.length);
    for (final word in wordsOf(sentence.text)) {
      if (isUnspaced(word)) unspaced++;
      words.add(id(word));
      sentenceOf.add(i);
    }
  }
  first.add(words.length);

  final said = <int>[], from = <int>[], to = <int>[];
  for (final (:text, from: start, to: end) in heard) {
    final parts = wordsOf(text);
    final letters = parts.fold(0, (n, w) => n + w.length);
    var at = 0;
    for (final word in parts) {
      // Figures and their words are one, however many the piece holds.
      if (word == numberWord && said.isNotEmpty && said.last == id(word)) {
        to.last = start + (end - start) * (at += word.length) ~/ letters;
        continue;
      }
      said.add(id(word));
      from.add(start + (end - start) * at ~/ letters);
      at += word.length;
      to.add(start + (end - start) * at ~/ letters);
    }
  }
  if (words.isEmpty || said.isEmpty) return const [];

  // Chinese and Japanese go by the character, so their runs are longer.
  final run = unspaced * 2 > words.length ? 6 : 4;
  final matched = _match(words, said, run);
  return _times(book, matched, first, sentenceOf, from, to);
}

/// The place of every run of [length] words that stands only once.
Map<int, int> _runs(List<int> words, int length) {
  final found = <int, int>{};
  for (var i = 0; i + length <= words.length; i++) {
    var key = 0;
    for (var j = i; j < i + length; j++) {
      key = key * 1000003 + words[j] + 1;
    }
    found[key] = found.containsKey(key) ? -1 : i;
  }
  return found;
}

/// A run of anchors going the same way through the book and the sound.
class _Stretch {
  _Stretch(this.anchors);

  /// (heard, book), rising in both.
  final List<(int, int)> anchors;

  int get weight => anchors.length;
}

/// For each word of the book, which word heard is it; -1 where none.
Int32List _match(List<int> book, List<int> heard, int run) {
  final inBook = _runs(book, run), inHeard = _runs(heard, run);
  final anchors = <(int, int)>[];
  for (final MapEntry(:key, value: h) in inHeard.entries) {
    final b = inBook[key];
    if (h < 0 || b == null || b < 0) continue;
    for (var i = 0; i < run; i++) {
      if (heard[h + i] == book[b + i]) anchors.add((h + i, b + i));
    }
  }
  anchors.sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);

  // Anchors go on a stretch whose place in the book they continue; an
  // introduction, a chapter elsewhere or a part left out begins another.
  final stretches = <_Stretch>[], open = <_Stretch>[];
  for (final (h, b) in anchors) {
    open.removeWhere((s) => h - s.anchors.last.$1 > 400);
    _Stretch? best;
    var off = 1 << 30;
    for (final s in open) {
      final (h0, b0) = s.anchors.last;
      final dh = h - h0, db = b - b0;
      if (dh <= 0 || db <= 0 || db > 2 * dh + 40 || dh > 2 * db + 40) continue;
      if ((db - dh).abs() < off) {
        off = (db - dh).abs();
        best = s;
      }
    }
    if (best != null) {
      best.anchors.add((h, b));
    } else {
      final stretch = _Stretch([(h, b)]);
      stretches.add(stretch);
      open.add(stretch);
    }
  }

  // The longest stretches have their place; a shorter one only takes what
  // is free of both.
  stretches.sort((a, b) => b.weight - a.weight);
  final matched = Int32List(book.length)..fillRange(0, book.length, -1);
  final used = Uint8List(heard.length);
  final kept = <List<(int, int)>>[];
  final heardSpans = <(int, int)>[], bookSpans = <(int, int)>[];
  bool inside(List<(int, int)> spans, int at) =>
      spans.any((s) => at >= s.$1 && at <= s.$2);
  for (final stretch in stretches) {
    final free = [
      for (final (h, b) in stretch.anchors)
        if (!inside(heardSpans, h) && !inside(bookSpans, b)) (h, b),
    ];
    if (free.length <= run) continue;
    heardSpans.add((free.first.$1, free.last.$1));
    bookSpans.add((free.first.$2, free.last.$2));
    kept.add(free);
  }

  for (final anchors in kept) {
    for (final (h, b) in anchors) {
      matched[b] = h;
      used[h] = 1;
    }
  }
  for (final anchors in kept) {
    for (var i = 1; i < anchors.length; i++) {
      final (h0, b0) = anchors[i - 1];
      final (h1, b1) = anchors[i];
      _fill(book, heard, matched, used, h0 + 1, h1, b0 + 1, b1);
    }
    // Past the ends, as far as nobody else has a claim.
    const reach = 80;
    var (h, b) = anchors.first;
    var h0 = h, b0 = b;
    while (h0 > 0 && h - h0 < reach && used[h0 - 1] == 0) {
      h0--;
    }
    while (b0 > 0 && b - b0 < reach && matched[b0 - 1] < 0) {
      b0--;
    }
    _fill(book, heard, matched, used, h0, h, b0, b, freeStart: true);
    (h, b) = anchors.last;
    var h1 = h + 1, b1 = b + 1;
    while (h1 < heard.length && h1 - h <= reach && used[h1] == 0) {
      h1++;
    }
    while (b1 < book.length && b1 - b <= reach && matched[b1] < 0) {
      b1++;
    }
    _fill(book, heard, matched, used, h + 1, h1, b + 1, b1, freeEnd: true);
  }
  return matched;
}

/// The most cells the alignment of one gap may take.
const _cells = 250000;

/// Aligns the words between two anchors, a wrong, extra or lost word at a
/// time. A word alone among others that differ is chance and stays unmatched.
void _fill(
  List<int> book,
  List<int> heard,
  Int32List matched,
  Uint8List used,
  int h0,
  int h1,
  int b0,
  int b1, {
  bool freeStart = false,
  bool freeEnd = false,
}) {
  final n = h1 - h0, m = b1 - b0;
  if (n <= 0 || m <= 0 || n * m > _cells) return;
  final width = m + 1;
  final score = Int32List((n + 1) * width);
  for (var j = 1; j <= m; j++) {
    score[j] = freeStart ? 0 : -j;
  }
  for (var i = 1; i <= n; i++) {
    score[i * width] = freeStart ? 0 : -i;
    for (var j = 1; j <= m; j++) {
      final at = i * width + j;
      final same = heard[h0 + i - 1] == book[b0 + j - 1];
      score[at] = max(
        score[at - width - 1] + (same ? 2 : -1),
        max(score[at - width], score[at - 1]) - 1,
      );
    }
  }
  var i = n, j = m;
  if (freeEnd) {
    var best = score[n * width + m];
    for (var x = 0; x <= n; x++) {
      for (var y = 0; y <= m; y++) {
        if (score[x * width + y] > best) {
          best = score[x * width + y];
          i = x;
          j = y;
        }
      }
    }
  }
  final pairs = <(int, int)>[];
  while (i > 0 && j > 0) {
    final at = i * width + j;
    final same = heard[h0 + i - 1] == book[b0 + j - 1];
    if (score[at] == score[at - width - 1] + (same ? 2 : -1)) {
      i--;
      j--;
      if (same) pairs.add((h0 + i, b0 + j));
    } else if (score[at] == score[at - width] - 1) {
      i--;
    } else {
      j--;
    }
  }
  bool near(int h, int b) {
    bool is_(int x, int y) =>
        x >= 0 && y >= 0 && y < book.length && matched[y] == x;
    for (var d = 1; d <= 2; d++) {
      if (is_(h - d, b - d) || is_(h + d, b + d)) return true;
    }
    return false;
  }

  for (final (h, b) in pairs) {
    matched[b] = h;
  }
  final chance = [
    for (final (h, b) in pairs)
      if (!near(h, b)) (h, b),
  ];
  for (final (h, _) in pairs) {
    used[h] = 1;
  }
  for (final (h, b) in chance) {
    used[h] = 0;
    matched[b] = -1;
  }
}

List<Sentence> _times(
  List<BookSentence> book,
  Int32List matched,
  List<int> first,
  List<int> sentenceOf,
  List<int> from,
  List<int> to,
) {
  // How long a word takes here: the middle one of those heard.
  final lengths = [for (var i = 0; i < from.length; i++) to[i] - from[i]]
    ..sort();
  final pace = max(1, lengths[lengths.length ~/ 2]);

  final starts = List<int?>.filled(book.length, null);
  final ends = List<int?>.filled(book.length, null);
  for (var s = 0; s < book.length; s++) {
    for (var i = first[s]; i < first[s + 1]; i++) {
      final h = matched[i];
      if (h < 0) continue;
      starts[s] ??= max(0, from[h] - (i - first[s]) * pace);
      ends[s] = to[h] + (first[s + 1] - 1 - i) * pace;
    }
  }

  // Between two heard ones in book order, the unheard share the time there
  // is, where the book has about as much as the sound.
  var before = -1;
  for (var s = 0; s < book.length; s++) {
    if (starts[s] == null) continue;
    if (before >= 0 && s > before + 1) {
      final gap = starts[s]! - ends[before]!;
      final count = first[s] - first[before + 1];
      if (gap > -5000 && count <= max(0, gap) * 2 ~/ pace + 60) {
        var at = first[before + 1];
        for (var u = before + 1; u < s; u++) {
          final until = at + first[u + 1] - first[u];
          final base = first[before + 1];
          starts[u] =
              ends[before]! + max(0, gap) * (at - base) ~/ max(1, count);
          ends[u] =
              ends[before]! + max(0, gap) * (until - base) ~/ max(1, count);
          at = until;
        }
      }
    }
    before = s;
  }

  final out = [
    for (var s = 0; s < book.length; s++)
      if (starts[s] case final start?)
        (
          start: start,
          end: max(start, ends[s]!),
          text: book[s].text,
          paragraph: book[s].paragraph,
        ),
  ];
  // Book order, and by time where the sound takes it in another.
  final order = List.generate(out.length, (i) => i)
    ..sort((a, b) {
      final byTime = out[a].start - out[b].start;
      return byTime != 0 ? byTime : a - b;
    });
  return [for (final i in order) out[i]];
}
