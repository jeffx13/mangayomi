import 'dart:math';

import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

const _dayMs = Duration.millisecondsPerDay;

class ReleaseHistory {
  const ReleaseHistory({
    this.days = const [],
    this.numbers = const [],
    this.minute,
    this.newest,
    this.count = 0,
  });

  /// Days count from 1970, each once, the first first.
  final List<int> days;

  /// The first and the last number of each of [days].
  final List<({int? first, int? last})> numbers;

  /// The time of day, in minutes, that the last ones keep to.
  final int? minute;

  final int? newest;

  final int count;

  /// Whether they were put up all at once, which tells of no rhythm.
  bool get atOnce => days.length == 1 && count > 2;
}

int dayNumber(DateTime at) =>
    DateTime.utc(at.year, at.month, at.day).millisecondsSinceEpoch ~/ _dayMs;

DateTime dateOfDay(int day, [int minute = 0]) =>
    DateTime(1970, 1, 1 + day, 0, minute);

/// Sources say "3 weeks ago", which comes to a whole number of days before the
/// moment it was read. A date on a whole minute was stated as such, and only
/// looks like that around midnight.
int? _wholeDaysAgo(int at, int now) {
  if (at % Duration.millisecondsPerMinute == 0) return null;
  // An hour off across a clock change.
  for (final shift in const [0, -1, 1]) {
    final ago = now - at + shift * Duration.millisecondsPerHour;
    final days = (ago / _dayMs).round();
    if (days > 0 &&
        (ago - days * _dayMs).abs() < 2 * Duration.millisecondsPerMinute) {
      return days;
    }
  }
  return null;
}

/// Told in weeks or months, a date is stored with one millisecond, which no
/// source's own nor hardly a moment of fetching has.
const _roughMs = 1;

bool _rough(int days) => days >= 28 || days >= 7 && days % 7 == 0;

/// [said] marked where it was told roughly, which only shows as it is told.
String? markRough(String? said, int now) {
  final at = int.tryParse(said ?? '');
  return at != null && _rough(_wholeDaysAgo(at, now) ?? 0)
      ? '${at - at % 1000 + _roughMs}'
      : said;
}

/// "3 weeks ago" would move on with each look, so the first date stays.
String? dateToKeep(String? kept, String? said, int now) {
  if ((said ?? '').isEmpty) return kept;
  final before = int.tryParse(kept ?? '');
  final at = int.tryParse(said!);
  if (before == null || at == null) return said;
  final sinceHour = (now - at) % Duration.millisecondsPerHour;
  final step = switch (_wholeDaysAgo(at, now)) {
    null =>
      now - at > Duration.millisecondsPerHour ~/ 2 &&
              min(sinceHour, Duration.millisecondsPerHour - sinceHour) <
                  2 * Duration.millisecondsPerMinute
          ? Duration.millisecondsPerHour
          : Duration.millisecondsPerMinute,
    >= 360 => 366 * _dayMs,
    >= 28 => 31 * _dayMs,
    final days => days % 7 == 0 ? 7 * _dayMs : _dayMs,
  };
  return (before - at).abs() < step ? kept : said;
}

/// Told in weeks or months as it was read, [at] says little of the day. A row
/// stored unmarked tells only while nothing has stamped it since.
bool toldRoughly(int at, Chapter chapter) =>
    at % 1000 == _roughMs ||
    _rough(_wholeDaysAgo(at, chapter.updatedAt ?? 0) ?? 0);

/// Whether [date] is told to the millisecond, as the moment a list was fetched
/// is; a source's own comes in seconds, minutes or days.
bool mayBeFetched(String? date) =>
    (int.tryParse(date ?? '') ?? 0) % 1000 > _roughMs;

/// Those of a list's [dates] that say when it was fetched, not when each came
/// out: to the millisecond, and on three or more.
Set<String> fetchedDates(Iterable<String?> dates) {
  final carried = <String, int>{};
  for (final date in dates.nonNulls.where(mayBeFetched)) {
    carried[date] = (carried[date] ?? 0) + 1;
  }
  return {
    for (final MapEntry(:key, :value) in carried.entries)
      if (value > 2) key,
  };
}

/// When [chapter] came out, as a list shows it, in epoch ms: the day it aired
/// by [bangumiDay] or [airedAt], else the date stored, which is the source's or
/// the day it was found, unless it only says when the list was [fetched].
int? releasedAt(
  Chapter chapter, {
  required bool fetched,
  required DateTime now,
  DateTime? bangumiDay,
  int? airedAt,
}) {
  for (final aired in [bangumiDay?.millisecondsSinceEpoch, airedAt]) {
    if (aired != null && aired <= now.millisecondsSinceEpoch) return aired;
  }
  return fetched ? null : int.tryParse(chapter.dateUpload ?? '');
}

/// [last] is the one stored last, which may have no date.
ReleaseHistory releaseHistoryOf(
  String title,
  Iterable<Chapter> chapters, {
  required DateTime now,
  Chapter? last,
}) {
  final recognition = ChapterRecognition();
  double? numberOf(Chapter chapter) {
    final (season, number) = recognition.seasonAndNumberOf(title, chapter);
    return number == null || number >= ChapterRecognition.largestChapterNumber
        ? null
        : season * ChapterRecognition.largestChapterNumber + number;
  }

  final came = <({DateTime at, double? number})>[];
  for (final chapter in chapters) {
    final at = int.tryParse(chapter.dateUpload ?? '') ?? 0;
    if (at <= 0 ||
        at > now.millisecondsSinceEpoch + _dayMs ||
        (chapter.isExtra ?? false)) {
      continue;
    }
    if (toldRoughly(at, chapter)) continue;
    came.add((
      at: DateTime.fromMillisecondsSinceEpoch(at),
      number: numberOf(chapter),
    ));
  }
  came.sort((a, b) => a.at.compareTo(b.at));

  final numbered = came.where((release) => release.number != null).toList();
  final going = numbered.length * 2 < came.length
      ? came
      : [
          for (final i in _goingUp([for (final r in numbered) r.number!]))
            numbered[i],
        ];
  final days = _daysOf([for (final release in going) release.at]);
  final byDay = <int, ({int? first, int? last})>{};
  for (final (i, (at: _, :number)) in going.indexed) {
    final before = byDay[days[i]];
    final here = _inSeason(number);
    byDay[days[i]] = (first: before?.first ?? here, last: here ?? before?.last);
  }
  return ReleaseHistory(
    days: byDay.keys.toList(),
    numbers: byDay.values.toList(),
    minute: _minuteOf([for (final release in going) release.at]),
    newest: _inSeason(
      [
        going.lastOrNull?.number,
        if (last != null) numberOf(last),
      ].nonNulls.maxOrNull,
    ),
    count: going.length,
  );
}

int? _inSeason(double? number) => number == null
    ? null
    : (number % ChapterRecognition.largestChapterNumber).floor();

/// Another group's copy or an old chapter put up again is no release.
List<int> _goingUp(List<double> numbers) {
  // By length, where the run of that length with the lowest end stops.
  final ends = <int>[];
  final before = List.filled(numbers.length, -1);
  for (final (i, number) in numbers.indexed) {
    final length = lowerBound(
      ends,
      i,
      compare: (end, _) {
        return numbers[end].compareTo(number);
      },
    );
    if (length < ends.length && numbers[ends[length]] == number) continue;
    if (length > 0) before[i] = ends[length - 1];
    if (length == ends.length) {
      ends.add(i);
    } else {
      ends[length] = i;
    }
  }
  final run = <int>[];
  for (var i = ends.lastOrNull ?? -1; i >= 0; i = before[i]) {
    run.add(i);
  }
  return run.reversed.toList();
}

int _minuteOfDay(DateTime at) => at.hour * 60 + at.minute;

/// By the usual hour, so one around midnight keeps its weekday.
List<int> _daysOf(List<DateTime> times) {
  var x = 0.0, y = 0.0;
  for (final at in times) {
    final angle = _minuteOfDay(at) * 2 * pi / 1440;
    x += cos(angle);
    y += sin(angle);
  }
  final steady = sqrt(x * x + y * y) > .7 * times.length;
  final usual = steady ? atan2(y, x) * 1440 / (2 * pi) % 1440 : null;
  return [
    for (final at in times)
      dayNumber(at) +
          switch (usual == null ? 0 : _minuteOfDay(at) - usual) {
            > 720 => 1,
            < -720 => -1,
            _ => 0,
          },
  ];
}

/// Three of the last four releases within 45 minutes; else none.
int? _minuteOf(List<DateTime> times) {
  final last = times.reversed.take(4).toList();
  if (last.length < 3 ||
      last.every((at) => at.millisecondsSinceEpoch % _dayMs == 0) ||
      // Midnight, or noon to be on the safe side.
      last.every((at) => at.hour % 12 == 0 && at.minute + at.second == 0)) {
    return null;
  }
  for (final at in last) {
    final minute = _minuteOfDay(at);
    final near = [
      for (final other in last)
        if ((_minuteOfDay(other) - minute + 720) % 1440 - 720 case final apart
            when apart.abs() <= 45)
          apart,
    ]..sort();
    if (near.length >= 3) {
      return ((minute + near[near.length ~/ 2]) / 5).round() * 5 % 1440;
    }
  }
  return null;
}
