import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/releases/release_history.dart';

final _now = DateTime(2026, 6, 20, 12);

Chapter _chapter(Object name, DateTime at, {DateTime? read, bool? extra}) =>
    Chapter(
      mangaId: 1,
      name: name is int ? 'Chapter $name' : '$name',
      dateUpload: '${at.millisecondsSinceEpoch}',
      updatedAt: (read ?? _now.subtract(const Duration(hours: 5, minutes: 7)))
          .millisecondsSinceEpoch,
      isExtra: extra ?? false,
    );

ReleaseHistory _history(List<Chapter> chapters, {Chapter? last}) =>
    releaseHistoryOf('Series', chapters, now: _now, last: last);

List<DateTime> _dates(ReleaseHistory history) => [
  for (final day in history.days) dateOfDay(day),
];

void main() {
  test('copies, old chapters put up again and extras are no releases', () {
    final history = _history([
      _chapter(1, DateTime(2026, 6, 1, 18)),
      _chapter(2, DateTime(2026, 6, 8, 18, 5)),
      // Another group's copy a day later, and an extra.
      _chapter(2, DateTime(2026, 6, 9, 18)),
      _chapter('Side story', DateTime(2026, 6, 10, 18), extra: true),
      _chapter(3, DateTime(2026, 6, 15, 17, 50)),
      _chapter(4, DateTime(2026, 6, 15, 18, 10)),
      _chapter(1, DateTime(2026, 6, 16, 18)),
      // Dated ahead: not out yet.
      _chapter(5, DateTime(2026, 6, 29, 18)),
    ]);
    expect(_dates(history), [
      for (final day in [1, 8, 15]) DateTime(2026, 6, day),
    ]);
    expect(history.numbers, [
      (first: 1, last: 1),
      (first: 2, last: 2),
      (first: 3, last: 4),
    ]);
    expect(history.newest, 4);
    expect(history.minute, 18 * 60 + 5);
  });

  test('a list shows the day an episode aired, and no date that says when '
      'the list was fetched', () {
    final fetched = DateTime(2026, 12, 4, 9, 12, 30, 417);
    final own = DateTime(2026, 6, 1, 18);
    final chapters = [
      for (var n = 1; n <= 3; n++) _chapter(n, fetched),
      for (var n = 4; n <= 7; n++) _chapter(n, own),
    ];
    final dates = fetchedDates(chapters.map((c) => c.dateUpload));
    int? shown(int i, {DateTime? bangumiDay, DateTime? airedAt}) => releasedAt(
      chapters[i],
      fetched: dates.contains(chapters[i].dateUpload),
      now: DateTime(2026, 12, 24),
      bangumiDay: bangumiDay,
      airedAt: airedAt?.millisecondsSinceEpoch,
    );
    expect(shown(0), isNull);
    // Put up together, which its source says.
    expect(shown(3), own.millisecondsSinceEpoch);
    final day = DateTime(2026, 11, 28), aired = DateTime(2026, 11, 29, 3);
    expect(
      shown(0, bangumiDay: day, airedAt: aired),
      day.millisecondsSinceEpoch,
    );
    expect(shown(0, airedAt: aired), aired.millisecondsSinceEpoch);
    // Not yet aired.
    expect(shown(3, bangumiDay: DateTime(2027)), own.millisecondsSinceEpoch);
  });

  test('one around midnight stays on its weekday, by the usual hour', () {
    final history = _history([
      _chapter(1, DateTime(2026, 6, 1, 23, 55)),
      _chapter(2, DateTime(2026, 6, 9, 0, 10)),
      _chapter(3, DateTime(2026, 6, 15, 23, 50)),
    ]);
    expect(
      [for (final day in _dates(history)) day.weekday],
      [DateTime.monday, DateTime.monday, DateTime.monday],
    );
  });

  test('dates without a time tell none', () {
    final history = _history([
      for (final (i, day) in [1, 8, 15].indexed)
        _chapter(i + 1, DateTime(2026, 6, day)),
    ]);
    expect((history.days.length, history.minute), (3, null));
  });

  test('"3 weeks ago" says little of the day, "2 days ago" enough', () {
    final read = DateTime(2026, 6, 19, 9, 30, 12);
    final history = _history([
      for (final (i, ago) in [60, 30, 21, 14, 7, 2].indexed)
        _chapter(i + 1, read.subtract(Duration(days: ago)), read: read),
    ]);
    expect(_dates(history), [DateTime(2026, 6, 17)]);
  });

  test('a rough date stays one after the chapter is read', () {
    final fetched = DateTime(2026, 6, 19, 9, 30, 12, 345);
    int told(int days) => int.parse(
      markRough(
        '${fetched.subtract(Duration(days: days)).millisecondsSinceEpoch}',
        fetched.millisecondsSinceEpoch,
      )!,
    );
    // Reading stamps the row anew.
    final history = _history([
      for (final (i, ago) in [21, 2].indexed)
        _chapter(
          i + 1,
          DateTime.fromMillisecondsSinceEpoch(told(ago)),
          read: _now,
        ),
    ]);
    expect(_dates(history), [DateTime(2026, 6, 17)]);
    expect(mayBeFetched('${told(21)}'), isFalse);
  });

  test('a list put up at once tells of no rhythm', () {
    final once = _history([
      for (var i = 1; i <= 12; i++) _chapter(i, DateTime(2026, 6, 1, 18)),
    ]);
    expect((once.atOnce, once.newest), (true, 12));
    expect(_history([_chapter(1, DateTime(2026, 6, 1))]).atOnce, isFalse);
  });

  test('the chapter stored last gives the number where none has a date', () {
    final history = _history(
      const [],
      last: Chapter(mangaId: 1, name: 'Chapter 12.5'),
    );
    expect(history.days, isEmpty);
    expect(history.newest, 12);
  });

  test('a date said again more roughly stays as it was', () {
    final loaded = DateTime(2026, 6, 1, 20, 0, 12);
    final kept = loaded.subtract(const Duration(hours: 2));
    String? after(Duration later, Duration ago) => dateToKeep(
      '${kept.millisecondsSinceEpoch}',
      '${loaded.add(later).subtract(ago).millisecondsSinceEpoch}',
      loaded.add(later).millisecondsSinceEpoch,
    );
    final same = '${kept.millisecondsSinceEpoch}';
    // Three hours later "5 hours ago", then "1 day ago", then "3 weeks ago".
    expect(after(const Duration(hours: 3), const Duration(hours: 5)), same);
    expect(
      after(const Duration(days: 1, hours: 9), const Duration(days: 1)),
      same,
    );
    expect(after(const Duration(days: 26), const Duration(days: 21)), same);
    // Another date altogether is taken.
    expect(
      after(const Duration(days: 26), const Duration(days: 3)),
      isNot(same),
    );
    expect(dateToKeep(null, '5', 9), '5');
    expect(dateToKeep(same, '', 9), same);
    final day = DateTime(2026, 5, 30).millisecondsSinceEpoch;
    expect(dateToKeep(same, '$day', loaded.millisecondsSinceEpoch), '$day');
  });

  test('a stated day is no rough date for a look at midnight', () {
    String day(int day) => '${DateTime(2026, 6, day).millisecondsSinceEpoch}';
    final midnight = DateTime(2026, 7, 6).millisecondsSinceEpoch;
    expect(markRough(day(1), midnight), day(1));
    expect(dateToKeep(day(1), day(2), midnight), day(2));
  });
}
