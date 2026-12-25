// When a saved word comes back for review: FSRS-5, Anki's own method, at a
// desired retention of 0.9, where the interval in days is the stability.
import 'dart:math';

import 'package:mangayomi/models/vocabulary_word.dart';

enum Grade { again, hard, good, easy }

/// New words a day, the oldest saved first.
const newWordsADay = 10;

/// When a word answered Again is up once more, if its page was left before.
const againAfter = Duration(minutes: 10);

const _w = [
  0.40255, 1.18385, 3.173, 15.69105, 7.1949, 0.5345, 1.4604, 0.0046, //
  1.54575, 0.1192, 1.01925, 1.9395, 0.11, 0.29605, 2.2698, 0.2315, 2.9898,
  0.51655, 0.6621,
];

/// [days] is 0 for [againAfter].
typedef Answer = ({double stability, double difficulty, int days});

double _clamp(double difficulty) => difficulty.clamp(1.0, 10.0);

double _firstDifficulty(int g) => _clamp(_w[4] - exp(_w[5] * (g - 1)) + 1);

/// In UTC, where no day is 23 hours long.
int calendarDays(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

({double stability, double difficulty}) _memory(
  VocabularyWord word,
  int g,
  DateTime now,
) {
  final s = word.stability, d = word.difficulty;
  if (s == null || d == null) {
    return (stability: _w[g - 1], difficulty: _firstDifficulty(g));
  }
  final difficulty = _clamp(
    _w[7] * _firstDifficulty(4) +
        (1 - _w[7]) * (d - _w[6] * (g - 3) * (10 - d) / 9),
  );
  final at = word.reviewedAt;
  final t = at == null
      ? 0
      : calendarDays(DateTime.fromMillisecondsSinceEpoch(at), now);
  if (t < 1) {
    return (
      stability: s * exp(_w[17] * (g - 3 + _w[18])),
      difficulty: difficulty,
    );
  }
  final r = pow(1 + 19 / 81 * t / s, -0.5);
  final stability = g == 1
      ? min(
          s,
          _w[11] *
              pow(d, -_w[12]) *
              (pow(s + 1, _w[13]) - 1) *
              exp(_w[14] * (1 - r)),
        )
      : s *
            (1 +
                exp(_w[8]) *
                    (11 - d) *
                    pow(s, -_w[9]) *
                    (exp(_w[10] * (1 - r)) - 1) *
                    (g == 2 ? _w[15] : 1) *
                    (g == 4 ? _w[16] : 1));
  return (stability: stability, difficulty: difficulty);
}

Map<Grade, Answer> answers(VocabularyWord word, DateTime now) {
  final [again, hard, good, easy] = [
    for (var g = 1; g <= 4; g++) _memory(word, g, now),
  ];
  // Each at least a day after the one before.
  final hardDays = max(1, hard.stability.round());
  final goodDays = max(hardDays + 1, good.stability.round());
  final easyDays = max(goodDays + 1, easy.stability.round());
  Answer of(({double stability, double difficulty}) m, int days) =>
      (stability: m.stability, difficulty: m.difficulty, days: days);
  return {
    Grade.again: of(again, 0),
    Grade.hard: of(hard, hardDays),
    Grade.good: of(good, goodDays),
    Grade.easy: of(easy, easyDays),
  };
}

void answer(VocabularyWord word, Grade grade, DateTime now) {
  final next = answers(word, now)[grade]!;
  final at = now.millisecondsSinceEpoch;
  final reviewed = word.reviewedAt;
  final forgot =
      grade == Grade.again &&
      reviewed != null &&
      calendarDays(DateTime.fromMillisecondsSinceEpoch(reviewed), now) > 0;
  word
    ..stability = next.stability
    ..difficulty = next.difficulty
    // A word due another day is due from that morning on.
    ..due =
        (next.days == 0
                ? now.add(againAfter)
                : DateTime(now.year, now.month, now.day + next.days))
            .millisecondsSinceEpoch
    ..reviewedAt = at
    ..firstReviewedAt ??= at
    ..reviews = (word.reviews ?? 0) + 1
    ..lapses = (word.lapses ?? 0) + (forgot ? 1 : 0)
    ..scheduledAt = at;
}

/// The words due, then new ones up to [limit] a day, and when more are up.
typedef ReviewQueue = ({
  List<VocabularyWord> waiting,
  DateTime? next,
  int started,
  int reviewed,
  bool more,
});

ReviewQueue reviewQueue(
  List<VocabularyWord> words,
  DateTime now, {
  int limit = newWordsADay,
}) {
  final at = now.millisecondsSinceEpoch;
  final today = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
  int count(bool Function(VocabularyWord w) test) => words.where(test).length;
  final started = count((w) => (w.firstReviewedAt ?? 0) >= today);
  final due = [
    for (final w in words)
      if (w.due case final d? when d <= at) w,
  ]..sort((a, b) => a.due!.compareTo(b.due!));
  final unseen = [
    for (final w in words)
      if (w.due == null) w,
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final fresh = unseen.take(max(0, limit - started)).toList();
  final left = unseen.length > fresh.length;
  int? next;
  for (final w in words) {
    if (w.due case final d? when d > at && (next == null || d < next)) {
      next = d;
    }
  }
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  if (left && (next == null || tomorrow.millisecondsSinceEpoch < next)) {
    next = tomorrow.millisecondsSinceEpoch;
  }
  return (
    waiting: [...due, ...fresh],
    next: next == null ? null : DateTime.fromMillisecondsSinceEpoch(next),
    started: started,
    reviewed: count((w) => (w.reviewedAt ?? 0) >= today),
    more: left,
  );
}
