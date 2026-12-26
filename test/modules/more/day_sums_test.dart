import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/reading_day.dart';
import 'package:mangayomi/modules/more/statistics/day_sums.dart';

void main() {
  final today = DateTime(2027, 1, 1); // a Friday

  ReadingDay row(
    int day, {
    int seconds = 60,
    List<String> episodes = const [],
  }) => ReadingDay(day: day, name: 'A', seconds: seconds, episodes: episodes);

  test('a week starts on the day the language has it, over a new year', () {
    final week = barsOf(Stretch.week, today, 1);
    expect(week.first, DateTime(2026, 12, 28));
    expect(week.last, DateTime(2027, 1, 3));
    expect(barsOf(Stretch.week, today, 0).first, DateTime(2026, 12, 27));
    expect(barsOf(Stretch.month, DateTime(2027, 2, 3), 1), hasLength(28));
  });

  test('a day without reading yet does not end the row of days', () {
    final rows = [row(20261230), row(20261231)];
    expect(daysInARow(rows, today), 2);
    expect(daysInARow([...rows, row(20270101)], today), 3);
    expect(daysInARow([row(20261229)], today), 0);
  });

  test('the rows of two devices for one title are one line', () {
    final sum = byTitle([
      row(20270101, episodes: ['1', '2']),
      row(20270101, seconds: 30, episodes: ['2']),
    ]).single;
    expect((sum.seconds, sum.episodes.length), (90, 2));
  });
}
