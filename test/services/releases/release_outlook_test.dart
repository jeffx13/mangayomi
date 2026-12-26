import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/release_plan.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';

/// A Wednesday.
final _now = DateTime(2026, 6, 10, 12);
final _today = dayNumber(_now);

Manga _title(ItemType kind, {Status status = Status.ongoing}) => Manga(
  id: 1,
  source: 'Demo',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: '/series',
  name: 'Series',
  status: status,
  description: '',
  sourceId: null,
  favorite: true,
  itemType: kind,
);

/// Something every Friday for twelve weeks, the last one five days ago.
final _fridays = ReleaseHistory(
  days: [for (var week = 11; week >= 0; week--) _today - 5 - 7 * week],
  numbers: [for (var i = 1; i <= 12; i++) (first: i, last: i)],
  minute: 18 * 60,
  newest: 12,
  count: 12,
);

AiringShow _show(
  List<(int, DateTime)> ahead, {
  bool over = false,
  int? total,
}) => (
  id: 1,
  malId: null,
  title: 'Series',
  total: total,
  over: over,
  ahead: [
    for (final (episode, at) in ahead)
      (episode: episode, at: at.millisecondsSinceEpoch),
  ],
);

void main() {
  ReleaseOutlook of({
    ItemType kind = ItemType.anime,
    Status status = Status.ongoing,
    ReleaseHistory? history,
    ReleasePlan? plan,
    AiringShow? show,
    int? stated,
    DateTime? now,
    Map<int, DateTime>? bangumi,
    bool undated = false,
  }) => outlookOf(
    _title(kind, status: status)..nextUpdate = stated,
    history: history ?? _fridays,
    from: now ?? _now,
    plan: plan,
    bangumi: bangumi == null
        ? null
        : {
            for (final MapEntry(:key, :value) in bangumi.entries)
              key: (day: value, name: ''),
          },
    undated: undated,
    airing: show == null ? null : (name: 'Series', asked: 0, show: show),
  );

  test('the person goes before the source, the source before AniList, and '
      'AniList before a guess', () {
    final stated = DateTime(2026, 6, 11, 8);
    final airs = DateTime(2026, 6, 12, 17, 30);
    final show = _show([(13, airs), (14, DateTime(2026, 6, 19, 17, 30))]);
    const plan = ReleasePlan({DateTime.monday}, minute: 9 * 60);
    Release next({ReleasePlan? plan, int? stated, AiringShow? show}) =>
        of(plan: plan, stated: stated, show: show).next!;
    expect(
      next(plan: plan, stated: stated.millisecondsSinceEpoch, show: show),
      (
        at: DateTime(2026, 6, 15, 9),
        timed: true,
        number: 13,
        by: ReleaseWord.person,
        chance: 1.0,
      ),
    );
    final bySource = next(stated: stated.millisecondsSinceEpoch, show: show);
    expect((bySource.at, bySource.by), (stated, ReleaseWord.source));
    final byAniList = next(show: show);
    expect((byAniList.at, byAniList.number), (airs, 13));
    expect(of(show: show).ahead, hasLength(2));
    final guess = next();
    expect(
      (guess.at, guess.by, guess.number),
      (DateTime(2026, 6, 12, 18), ReleaseWord.guess, 13),
    );
    expect(guess.chance, greaterThan(.9));
  });

  test("Bangumi's days go before AniList, and take its time", () {
    // AniList counts by season, and has the first one's time alone.
    final outlook = of(
      bangumi: {
        12: DateTime(2026, 6, 5),
        13: DateTime(2026, 6, 13),
        14: DateTime(2026, 6, 20),
      },
      show: _show([(1, DateTime(2026, 6, 12, 19))]),
    );
    expect(
      [for (final r in outlook.ahead) (r.number, r.at, r.timed, r.by)],
      [
        (13, DateTime(2026, 6, 12, 19), true, ReleaseWord.bangumi),
        (14, DateTime(2026, 6, 20), false, ReleaseWord.bangumi),
      ],
    );
  });

  test("AniList's time is not lent to the episode of the next day", () {
    final outlook = of(
      bangumi: {13: DateTime(2026, 6, 12), 14: DateTime(2026, 6, 13)},
      show: _show([(1, DateTime(2026, 6, 12, 19))]),
    );
    expect(
      [for (final r in outlook.ahead) (r.at, r.timed)],
      [(DateTime(2026, 6, 12, 19), true), (DateTime(2026, 6, 13), false)],
    );
  });

  test('a day of Bangumi that is over is waited for, and a show it knows to '
      'be over gets nothing more', () {
    final late = of(bangumi: {13: DateTime(2026, 6, 9)});
    expect((late.next, late.over, late.due), (null, false, _now));
    final done = {11: DateTime(2026, 5, 29), 12: DateTime(2026, 6, 5)};
    expect(of(bangumi: done).over, isTrue);
    // One without a day is still to come.
    expect(of(bangumi: done, undated: true).over, isFalse);
    // Unless AniList knows of more.
    final more = of(
      bangumi: done,
      show: _show([(13, DateTime(2026, 6, 12, 17, 30))]),
    );
    expect((more.next!.by, more.next!.number), (ReleaseWord.aniList, 13));
  });

  test('a source far behind the show keeps days of its own', () {
    final days = {
      for (var n = 13; n <= 20; n++) n: DateTime(2026, 5, 13 + 7 * (n - 13)),
    };
    // Four are out and not here, then five.
    expect(
      of(bangumi: days, now: DateTime(2026, 6, 9)).next!.by,
      ReleaseWord.bangumi,
    );
    expect(
      of(bangumi: days, now: DateTime(2026, 6, 11)).next!.by,
      ReleaseWord.guess,
    );
  });

  test('days of the week, every so many weeks counted from the last one', () {
    // The last one came on Friday the 5th.
    final outlook = of(
      plan: const ReleasePlan({DateTime.monday, DateTime.friday}, every: 2),
    );
    expect(
      [for (final release in outlook.ahead.take(3)) release.at],
      [DateTime(2026, 6, 15), DateTime(2026, 6, 19), DateTime(2026, 6, 29)],
    );
    expect(outlook.next!.timed, isFalse);
    expect(of(plan: ReleasePlan.nothingMore).over, isTrue);
  });

  test("a source's own count and its lag decide what AniList's times tell", () {
    final next = [(13, DateTime(2026, 6, 12, 17, 30))];
    // Three seasons in one list.
    ReleaseHistory upTo(int newest) =>
        ReleaseHistory(days: _fridays.days, newest: newest, count: 12);
    expect(of(history: upTo(36), show: _show(next)).next!.number, 37);
    // Dubbed, it is five behind and has days of its own.
    expect(of(history: upTo(7), show: _show(next)).next!.by, ReleaseWord.guess);
    // Up before it airs.
    final early = _show([...next, (14, DateTime(2026, 6, 19, 17, 30))]);
    expect(of(history: upTo(13), show: early).next!.number, 14);
    // Aired this morning, and the source hasn't got it yet.
    final late = of(show: _show([(13, DateTime(2026, 6, 10, 9))]), now: _now);
    expect((late.next!.number, late.due), (13, _now));
  });

  test('a finished show gets nothing more, unless the source is behind it', () {
    expect(of(show: _show(const [], over: true, total: 12)).over, isTrue);
    expect(of(show: _show(const [], over: true, total: 24)).over, isFalse);
    // Its list goes on past the season AniList was asked about.
    expect(of(show: _show(const [], over: true, total: 5)).over, isFalse);
    expect(of(status: Status.completed).over, isTrue);
    // Silent for a month, a weekly one is over.
    expect(of(now: DateTime(2026, 7, 20)).over, isTrue);
  });

  test('a running title without dates has no day, one of unknown state none '
      'to tell', () {
    const none = ReleaseHistory();
    final running = of(kind: ItemType.manga, history: none);
    expect(running.over, isFalse);
    expect(running.ahead, isEmpty);
    expect(
      of(kind: ItemType.manga, history: none, status: Status.unknown).over,
      isTrue,
    );
  });

  test('a source states a date itself or by a chapter dated ahead', () {
    int ms(int day) => DateTime(2026, 6, day, 12).millisecondsSinceEpoch;
    int? stated(Object? nextUpdate, List<int> days) => statedNextUpdate(
      MManga.fromJson({
        'nextUpdate': nextUpdate,
        'chapters': [
          for (final day in days) {'dateUpload': '${ms(day)}'},
        ],
      }),
      now: _now,
    );
    expect(stated(ms(20), [15]), ms(20));
    expect(stated('${ms(20)}', const []), ms(20));
    // Past, so the chapters dated ahead speak: the first of them.
    expect(stated(ms(9), [8, 19, 15]), ms(15));
    // Up to a day ahead is a date in another time zone.
    expect(stated(null, [11]), isNull);
    // Today's is told until the day is over.
    expect(of(stated: ms(10)).next!.at, DateTime(2026, 6, 10, 12));
  });
}
