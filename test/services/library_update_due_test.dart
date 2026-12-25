import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/library_updater.dart';

void main() {
  const hour = Duration.millisecondsPerHour;
  const now = 1000 * hour;

  test('a refresh is due once its interval has passed', () {
    final cases = [
      ('never, however long ago', 0, 0, false, false),
      ('never, with none run yet', 0, null, false, false),
      ('none run yet', 24, null, false, true),
      ('one cut short', 24, now - hour, true, true),
      ('a clock that moved backwards', 24, now + 5 * hour, false, false),
      for (final hours in libraryUpdateIntervals.where((h) => h > 0)) ...[
        (
          'an hour before $hours',
          hours,
          now - (hours - 1) * hour,
          false,
          false,
        ),
        ('after $hours hours', hours, now - hours * hour, false, true),
      ],
    ];
    for (final (what, interval, lastRun, unfinished, due) in cases) {
      expect(
        isLibraryUpdateDue(
          intervalHours: interval,
          lastRun: lastRun,
          now: now,
          unfinished: unfinished,
        ),
        due,
        reason: what,
      );
    }
  });
}
