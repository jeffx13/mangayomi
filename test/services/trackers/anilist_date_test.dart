import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/trackers/anilist.dart';

void main() {
  test('an entry without a date has none, not 1970', () {
    expect(
      parseAnilistDate({
        'startedAt': {'year': null, 'month': null, 'day': null},
      }, 'startedAt'),
      0,
    );
    expect(parseAnilistDate({}, 'startedAt'), 0);
  });

  test('a date round-trips', () {
    final ms = parseAnilistDate({
      'startedAt': {'year': 2024, 'month': 3, 'day': 9},
    }, 'startedAt');
    expect(anilistFuzzyDate(ms), {'year': 2024, 'month': 3, 'day': 9});
  });

  test('no date, 0 and a 1970 date clear the date', () {
    const none = {'year': null, 'month': null, 'day': null};
    expect(anilistFuzzyDate(null), none);
    expect(anilistFuzzyDate(0), none);
    expect(anilistFuzzyDate(DateTime(1970).millisecondsSinceEpoch), none);
  });
}
