import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/chapter_date.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('parseChapterDate & parseDates optimizations', () {
    test('parses pure timestamps (seconds and milliseconds)', () {
      // 10 digits = Unix timestamp in seconds
      final s = parseChapterDate('1696172400', '', '', (_) {});
      expect(s, '1696172400000');

      // 13 digits = Unix timestamp in milliseconds
      final ms = parseChapterDate('1696172400000', '', '', (_) {});
      expect(ms, '1696172400000');
    });

    test('parses ISO-8601 strings instantly', () {
      final iso1 = parseChapterDate('2023-10-01T12:00:00Z', '', '', (_) {});
      expect(
        int.parse(iso1),
        DateTime.parse('2023-10-01T12:00:00Z').millisecondsSinceEpoch,
      );

      final iso2 = parseChapterDate('2023-10-01', '', '', (_) {});
      expect(
        int.parse(iso2),
        DateTime.parse('2023-10-01').millisecondsSinceEpoch,
      );
    });

    test('parses relative dates in various languages', () {
      // Just after midnight, where a separate clock read would differ.
      final now = DateTime(2023, 3, 12, 0, 30);
      String parse(String text) =>
          parseChapterDate(text, '', '', (_) {}, now: now);

      expect(
        int.parse(parse('today')),
        DateTime(2023, 3, 12).millisecondsSinceEpoch,
      );
      expect(
        int.parse(parse('yesterday')),
        DateTime(2023, 3, 11).millisecondsSinceEpoch,
      );
      expect(
        int.parse(parse('2 hours ago')),
        now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
      );
      expect(
        int.parse(parse('hace 3 días')),
        now.subtract(const Duration(days: 3)).millisecondsSinceEpoch,
      );
    });

    test('parses numeric dates with and without provided format', () {
      final d1 = parseChapterDate('24/12/2023', 'dd/MM/yyyy', 'en', (_) {});
      expect(int.parse(d1), DateTime(2023, 12, 24).millisecondsSinceEpoch);

      // Auto-detect numeric format when format is empty
      String detectedFormat = '';
      final d2 = parseChapterDate('2023-12-24', '', '', (v) {
        detectedFormat = v.$1;
      });
      expect(int.parse(d2), DateTime(2023, 12, 24).millisecondsSinceEpoch);
      expect(detectedFormat, 'yyyy-MM-dd');
    });

    test('a field out of range is not rolled into another month or year', () {
      String parse(String text, [String format = '']) =>
          parseChapterDate(text, format, 'en', (_) {});
      final christmas = DateTime(2023, 12, 25).millisecondsSinceEpoch;
      // Month 25 as day and month would be January 2025.
      expect(int.parse(parse('12/25/2023')), christmas);
      // Year, month, day would take it for the year 12.
      expect(int.parse(parse('12-25-2023')), christmas);
      expect(int.parse(parse('12/25/2023', 'dd/MM/yyyy')), christmas);
      // Text after the date is still left over.
      expect(int.parse(parse('25/12/2023 10:00', 'dd/MM/yyyy')), christmas);
      expect(int.parse(parse('2023年12月25日')), christmas);
    });

    test('parses dates with ordinal suffixes (st, nd, rd, th)', () {
      final d1 = parseChapterDate(
        'October 1st, 2023',
        'MMMM d, yyyy',
        'en',
        (_) {},
      );
      expect(int.parse(d1), DateTime(2023, 10, 1).millisecondsSinceEpoch);

      final d2 = parseChapterDate('2nd Dec 2022', 'd MMM yyyy', 'en', (_) {});
      expect(int.parse(d2), DateTime(2022, 12, 2).millisecondsSinceEpoch);
    });

    test('parses textual dates with auto-detected locale', () {
      String detectedFormat = '';
      String detectedLocale = '';

      final frDate = parseChapterDate('12 octobre 2023', '', '', (v) {
        detectedFormat = v.$1;
        detectedLocale = v.$2;
      });
      expect(int.parse(frDate), DateTime(2023, 10, 12).millisecondsSinceEpoch);
      expect(detectedFormat, 'dd MMMM yyyy');
      expect(detectedLocale, 'fr');
    });

    test(
      'parseDates batch processes efficiently and propagates detected format',
      () {
        final inputDates = [
          '12/01/2023',
          '13/01/2023',
          '14/01/2023',
          '15/01/2023',
        ];
        final results = parseDates(inputDates, '', '');
        expect(results.length, 4);
        expect(
          int.parse(results[0]),
          DateTime(2023, 1, 12).millisecondsSinceEpoch,
        );
        expect(
          int.parse(results[1]),
          DateTime(2023, 1, 13).millisecondsSinceEpoch,
        );
      },
    );

    test(
      'handles unrecognized/invalid dates safely without crashing or hanging',
      () {
        final res = parseChapterDate(
          'not-a-valid-date-xyz-12345',
          '',
          '',
          (_) {},
        );
        expect(res, '');
      },
    );

    test('a missing date stays missing in a list of dates', () {
      final res = parseDates(['2023-10-01', null, ' ', 'nope'], '', '');
      expect(res.length, 4);
      expect(res.skip(1), ['', '', '']);
    });

    test('one unreadable date leaves the dates after it readable', () {
      final res = parseDates(
        ['2023-10-03', 'Coming soon', '2023-10-01'],
        '',
        '',
      );
      expect(res[1], '');
      expect(int.parse(res[2]), DateTime(2023, 10, 1).millisecondsSinceEpoch);
    });

    test('relative dates read the unit as a whole word', () {
      const day = 86400000;
      const cases = {
        '10 seconds ago': 10000,
        '5 minutes ago': 5 * 60000,
        '3 hours ago': 3 * 3600000,
        '1 day ago': day,
        '1 week ago': 7 * day,
        '2 weeks ago': 14 * day,
        '1 month ago': 30 * day,
        '5 months ago': 150 * day,
        '3 years ago': 1095 * day,
        'hace 2 semanas': 14 * day,
        'il y a 3 mois': 90 * day,
        'vor 2 Jahren': 730 * day,
        '5d ago': 5 * day,
      };
      final now = DateTime(2024, 6, 15, 12);
      for (final entry in cases.entries) {
        final parsed = int.parse(
          parseChapterDate(entry.key, '', '', (_) {}, now: now),
        );
        expect(
          now.millisecondsSinceEpoch - parsed,
          entry.value,
          reason: entry.key,
        );
      }
    });
  });
}
