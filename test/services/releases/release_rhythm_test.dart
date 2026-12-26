import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/releases/release_rhythm.dart';

/// Real shows and manga, their releases as days since 1970.
const _twiceAWeek = [
  20740, 20743, 20747, 20750, 20754, 20757, 20761, 20764, 20768, 20771, //
  20775, 20778, 20782, 20785,
];
const _everyTwoWeeks = [
  20543, 20550, 20571, 20585, 20599, 20613, 20627, 20641, 20655, 20669, //
  20683, 20697, 20711, 20725, 20739, 20753, 20767, 20781, 20795, 20809,
];
const _weeklyByNow = [
  20574, 20588, 20609, 20623, 20637, 20651, 20672, 20686, 20700, 20714, //
  20735, 20742, 20749, 20756, 20763, 20770, 20777, 20784, 20791, 20798, 20805,
];
const _anyDay = [
  18537, 18538, 18574, 18580, 18587, 18592, 18599, 18610, 18620, 18642, //
  18650, 18661, 18672, 18678, 18681, 18827, 19447,
];

void main() {
  /// The days of the 30 after the last release on which one is likelier than
  /// not, counted from it, and how likely.
  Map<int, double> expected(List<int> days, ReleaseHabits habits) {
    final (:chances, running: _) = ReleaseRhythm(
      days,
      habits,
    ).ahead(days.last + 1, 30);
    return {
      for (final (i, chance) in chances.indexed)
        if (chance >= .5) i + 1: chance,
    };
  }

  test('a show on two days a week comes on both, and on no other', () {
    final rhythm = ReleaseRhythm(_twiceAWeek, ReleaseHabits.shows);
    expect(rhythm.pattern?.weekdays, {DateTime.wednesday, DateTime.saturday});
    expect(_twiceAWeek.every(rhythm.keeps), isTrue);
    final next = expected(_twiceAWeek, ReleaseHabits.shows);
    expect(next.keys, [4, 7, 11, 14, 18, 21, 25, 28]);
    expect(next[4], closeTo(.96, .02));
  });

  test('one that comes every other week is not expected in between', () {
    final rhythm = ReleaseRhythm(_everyTwoWeeks, ReleaseHabits.shows);
    expect(rhythm.pattern?.every, 2);
    expect(rhythm.pattern?.weekdays, {DateTime.tuesday});
    expect(expected(_everyTwoWeeks, ReleaseHabits.shows).keys, [14, 28]);
  });

  test('one that turned to every week is followed', () {
    final next = expected(_weeklyByNow, ReleaseHabits.shows);
    expect(next.keys.first, 7);
    expect(next[7], closeTo(.73, .03));
  });

  test('one that comes on any day is expected on none', () {
    expect(expected(_anyDay, ReleaseHabits.books), isEmpty);
    expect(ReleaseRhythm(_anyDay, ReleaseHabits.books).pattern, isNull);
  });

  test('silence tells that a show is over', () {
    double running(List<int> days, int later) => ReleaseRhythm(
      days,
      ReleaseHabits.shows,
    ).ahead(days.last + later, 1).running;
    expect(running(_twiceAWeek, 1), greaterThan(.95));
    expect(running(_twiceAWeek, 30), lessThan(.2));
  });

  test('a show with one release so far is weekly, as most are', () {
    expect(expected([20800], ReleaseHabits.shows).keys, [7, 14, 21, 28]);
  });
}
