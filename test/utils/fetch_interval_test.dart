import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/utils/fetch_interval.dart';

DateTime _day(int n) => DateTime(2025, 1, 1).add(Duration(days: n));

Chapter _uploaded(DateTime d) =>
    Chapter(mangaId: 1, name: 'c', dateUpload: '${d.millisecondsSinceEpoch}');

void main() {
  group('calculateInterval', () {
    test('is the median gap between distinct upload days', () {
      final chapters = [
        for (final n in [0, 3, 10, 13]) _uploaded(_day(n)),
      ];
      // Last three distinct days 13, 10, 3: gaps 3 and 7, lower median 3.
      expect(FetchInterval.calculateInterval(chapters), 3);
    });

    test('counts several uploads in one day once', () {
      final chapters = [
        _uploaded(_day(0)),
        _uploaded(_day(0)),
        _uploaded(_day(5)),
      ];
      expect(FetchInterval.calculateInterval(chapters), 7);
    });

    test('is capped at 28 days', () {
      final chapters = [
        for (final n in [0, 60, 120]) _uploaded(_day(n)),
      ];
      expect(FetchInterval.calculateInterval(chapters), 28);
    });

    test('falls back to the fetch dates, then to 7 days', () {
      final fetched = [
        for (final n in [0, 2, 4])
          Chapter(
            mangaId: 1,
            name: 'c',
            updatedAt: _day(n).millisecondsSinceEpoch,
          ),
      ];
      expect(FetchInterval.calculateInterval(fetched), 2);
      expect(FetchInterval.calculateInterval([_uploaded(_day(0))]), 7);
    });
  });

  group('computeExpectedDate', () {
    final latest = _day(0).millisecondsSinceEpoch;

    test('is the start of the next cycle', () {
      final date = FetchInterval.computeExpectedDate(
        lastChapterDateMs: latest,
        lastUpdateMs: null,
        interval: 7,
        now: _day(9),
      );
      expect(date, _day(14));
    });

    test('doubles the interval after more than 10 missed cycles', () {
      final date = FetchInterval.computeExpectedDate(
        lastChapterDateMs: latest,
        lastUpdateMs: null,
        interval: 2,
        now: _day(23),
      );
      // Past 10 missed cycles of 2 days the cycle is 4 days: 5 are over.
      expect(date, _day(12));
    });

    test('a chapter dated in the future is due its interval after it', () {
      final date = FetchInterval.computeExpectedDate(
        lastChapterDateMs: _day(10).millisecondsSinceEpoch,
        lastUpdateMs: null,
        interval: 7,
        now: _day(0),
      );
      expect(date, _day(17));
    });

    test('has no date without an interval or a reference', () {
      expect(
        FetchInterval.computeExpectedDate(
          lastChapterDateMs: latest,
          lastUpdateMs: null,
          interval: null,
        ),
        isNull,
      );
      expect(
        FetchInterval.computeExpectedDate(
          lastChapterDateMs: null,
          lastUpdateMs: 0,
          interval: 7,
        ),
        isNull,
      );
    });
  });
}
