import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/reading_day.dart';

enum Stretch { week, month, year }

/// The bars of [stretch] around [today]: the first day of each, a day or a
/// month. A week starts on [firstWeekday], 0 for Sunday.
List<DateTime> barsOf(Stretch stretch, DateTime today, int firstWeekday) {
  final DateTime(:year, :month, :day) = today;
  final back = (today.weekday % 7 - firstWeekday + 7) % 7;
  return switch (stretch) {
    Stretch.week => [
      for (var i = 0; i < 7; i++) DateTime(year, month, day - back + i),
    ],
    Stretch.month => [
      for (var i = 1; i <= DateTime(year, month + 1, 0).day; i++)
        DateTime(year, month, i),
    ],
    Stretch.year => [for (var i = 1; i <= 12; i++) DateTime(year, i)],
  };
}

/// Whether [row] falls on the bar starting at [bar].
bool onBar(ReadingDay row, DateTime bar, Stretch stretch) {
  final day = ReadingDay.dayOf(bar);
  return stretch == Stretch.year
      ? row.day ~/ 100 == day ~/ 100
      : row.day == day;
}

/// The days up to [today] that each had something, without a gap; a day not
/// read yet doesn't end it.
int daysInARow(Iterable<ReadingDay> rows, DateTime today) {
  final days = {
    for (final row in rows)
      if (row.seconds > 0) row.day,
  };
  DateTime before(DateTime d) => DateTime(d.year, d.month, d.day - 1);
  var day = days.contains(ReadingDay.dayOf(today)) ? today : before(today);
  var count = 0;
  while (days.contains(ReadingDay.dayOf(day))) {
    count++;
    day = before(day);
  }
  return count;
}

/// A title's share of a stretch, of every device.
class TitleSum {
  TitleSum(this.first);

  /// One of its rows, for the title's kind and address.
  final ReadingDay first;
  int seconds = 0, characters = 0, words = 0;
  final episodes = <String>{};

  ItemType get itemType => first.itemType;
}

/// By title, the longest first.
List<TitleSum> byTitle(Iterable<ReadingDay> rows) {
  final sums = <(ItemType, bool, String), TitleSum>{};
  for (final row in rows) {
    final sum = sums[(row.itemType, row.audio, row.name)] ??= TitleSum(row);
    sum
      ..seconds += row.seconds
      ..characters += row.characters
      ..words += row.words
      ..episodes.addAll(row.episodes);
  }
  return sums.values.toList()..sort((a, b) => b.seconds.compareTo(a.seconds));
}
