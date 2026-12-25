import 'dart:convert';

/// When a title gets something new, as the person set it. No [days] at all
/// say that nothing more comes.
class ReleasePlan {
  const ReleasePlan(this.days, {this.minute, this.every = 1, this.from = 0});

  static const nothingMore = ReleasePlan({});

  /// Weekdays as in [DateTime.weekday]: Monday 1 to Sunday 7.
  final Set<int> days;

  /// The time of day in minutes, where one was given.
  final int? minute;

  /// Every how many weeks, and the day it was set on, counted from 1970.
  final int every;
  final int from;

  /// Whether something comes on [day], where [since] is a day of the last week
  /// that had something. 1970 began on a Thursday.
  bool keeps(int day, {required int since}) =>
      days.contains((day + 3) % 7 + 1) &&
      ((day + 3) ~/ 7 - (since + 3) ~/ 7) % every == 0;

  static ReleasePlan? decode(String? kept) {
    if (kept == null) return null;
    final json = jsonDecode(kept) as Map<String, dynamic>;
    return ReleasePlan(
      {...(json['days'] as List).cast<int>()},
      minute: json['minute'] as int?,
      every: json['every'] as int? ?? 1,
      from: json['from'] as int? ?? 0,
    );
  }

  String encode() => jsonEncode({
    'days': [...days]..sort(),
    'minute': ?minute,
    if (every > 1) ...{'every': every, 'from': from},
  });
}
