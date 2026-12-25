// The review schedule: FSRS-5's numbers, and what waits on a day.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/review.dart';

void main() {
  test("FSRS-5's days, stability and difficulty, answer by answer", () {
    // (days since the last answer, the answer, the days under the four
    // buttons, then the stability and difficulty it leaves).
    final runs = {
      'mostly good': [
        (0, Grade.good, [0, 1, 3, 16], 3.1730, 5.2824),
        (3, Grade.good, [0, 5, 11, 26], 10.7389, 5.2730),
        (11, Grade.good, [0, 16, 35, 82], 34.5776, 5.2635),
        (30, Grade.again, [0, 48, 92, 207], 3.7107, 6.7842),
        (0, Grade.good, [0, 3, 5, 9], 5.2238, 6.7679),
        (2, Grade.hard, [0, 6, 9, 16], 6.0880, 7.2736),
        (9, Grade.easy, [0, 9, 19, 45], 44.9292, 6.8146),
      ],
      'again first': [
        (0, Grade.again, [0, 1, 3, 16], 0.4026, 7.1949),
        (0, Grade.good, [0, 1, 2, 3], 0.5667, 7.1766),
        (1, Grade.good, [0, 1, 2, 6], 2.4805, 7.1585),
      ],
      'easy first': [
        (0, Grade.easy, [0, 1, 3, 16], 15.6911, 3.2245),
        (16, Grade.again, [0, 26, 61, 150], 2.7943, 5.4133),
        (0, Grade.hard, [0, 2, 4, 7], 2.3467, 6.1440),
      ],
    };
    for (final MapEntry(key: name, value: steps) in runs.entries) {
      final word = VocabularyWord(word: 'quay');
      var at = DateTime(2026, 3, 1, 21);
      for (final (i, (days, grade, under, s, d)) in steps.indexed) {
        at = DateTime(at.year, at.month, at.day + days, 9);
        final reason = '$name, answer ${i + 1}';
        expect(
          [for (final a in answers(word, at).values) a.days],
          under,
          reason: reason,
        );
        answer(word, grade, at);
        expect(word.stability, closeTo(s, 0.0001), reason: reason);
        expect(word.difficulty, closeTo(d, 0.0001), reason: reason);
      }
    }
  });

  test('a word due another day is due from its morning, Again in 10 min', () {
    final word = VocabularyWord(word: 'quay');
    final evening = DateTime(2026, 3, 1, 23, 55);
    answer(word, Grade.good, evening);
    expect(word.due, DateTime(2026, 3, 4).millisecondsSinceEpoch);
    expect((word.reviews, word.lapses), (1, 0));
    final later = DateTime(2026, 3, 6, 8);
    answer(word, Grade.again, later);
    expect(
      word.due,
      later.add(const Duration(minutes: 10)).millisecondsSinceEpoch,
    );
    expect((word.reviews, word.lapses), (2, 1));
    expect(word.firstReviewedAt, evening.millisecondsSinceEpoch);
  });

  test('the due wait first, then ten new ones a day, oldest first', () {
    final now = DateTime(2026, 3, 10, 12);
    int day(int d, [int hour = 0]) =>
        DateTime(2026, 3, d, hour).millisecondsSinceEpoch;
    final words = [
      for (var i = 15; i >= 1; i--)
        VocabularyWord(word: 'new $i', createdAt: i),
      // Started today, so one new word fewer.
      VocabularyWord(word: 'today')
        ..firstReviewedAt = day(10, 9)
        ..reviewedAt = day(10, 9)
        ..due = day(13),
      VocabularyWord(word: 'due')..due = day(10),
      VocabularyWord(word: 'overdue')..due = day(8),
      VocabularyWord(word: 'later')..due = day(20),
    ];
    final queue = reviewQueue(words, now);
    expect(
      [for (final w in queue.waiting) w.word],
      ['overdue', 'due', for (var i = 1; i <= 9; i++) 'new $i'],
    );
    expect((queue.started, queue.reviewed, queue.more), (1, 1, true));
    // More new ones are up tomorrow, before the word due on the 13th.
    expect(queue.next, DateTime(2026, 3, 11));
    expect(reviewQueue(words, now, limit: 11).waiting, hasLength(12));
    final without = reviewQueue(words.sublist(15), now);
    expect((without.more, without.next), (false, DateTime(2026, 3, 13)));
  });
}
