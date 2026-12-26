import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/discovery/bangumi.dart';
import 'package:mangayomi/services/discovery/bangumi_match.dart';

final _today = DateTime(2026, 4, 3);

DateTime _week(DateTime first, int n) =>
    DateTime(first.year, first.month, first.day + 7 * n);

/// A subject with [count] weekly episodes from [first], numbered from [from]
/// through the show's seasons; without [first] no day is known.
BangumiShow _season(
  int id,
  String name, {
  int from = 1,
  int count = 10,
  DateTime? first,
  List<String> others = const [],
  int type = bangumiAnime,
  String platform = 'WEB',
}) => (
  subject: (
    id: id,
    name: name,
    chinese: null,
    others: others,
    type: type,
    platform: platform,
  ),
  episodes: [
    for (var i = 0; i < count; i++)
      (
        sort: from + i,
        ep: i + 1,
        day: first == null ? null : _week(first, i),
        name: '$id-${i + 1}',
      ),
  ],
);

BangumiMatch? _match(
  String title,
  Iterable<int> numbers,
  List<BangumiShow> shows, {
  Map<int, DateTime> known = const {},
}) => matchBangumi(title, numbers, known, shows, today: _today);

List<int> _to(int last, {int from = 1}) => [
  for (var i = from; i <= last; i++) i,
];

void main() {
  final one = DateTime(2025, 1, 4);
  final two = DateTime(2026, 2, 28);
  final show = [
    _season(1, '仙途', first: one),
    _season(2, '仙途 第二季', from: 11, first: two),
  ];

  test('a title counting through several seasons takes them all', () {
    final match = _match('仙途', _to(15), show)!;
    expect(match.subjects, [1, 2]);
    expect(match.byEp, isFalse);
    expect(match.days[16], (day: _week(two, 5), name: '2-6'));
  });

  test('a title that names its season takes that one, counted within', () {
    for (final title in ['仙途 第二季', '仙途第2季', '仙途2（国语版）']) {
      final match = _match(title, _to(5), show)!;
      expect(match.subjects, [2], reason: title);
      expect(match.byEp, isTrue, reason: title);
      expect(match.days[6]!.day, _week(two, 5), reason: title);
    }
  });

  test('a title that names its season may count through all the same', () {
    final match = _match('仙途 第二季', _to(15, from: 11), show)!;
    expect(match.byEp, isFalse);
    expect(match.days[16]!.day, _week(two, 5));
  });

  test('a season known only by other names, and a series by its arc', () {
    final match = _match('仙途 第三季', _to(4), [
      ...show,
      _season(3, '仙途之东海篇', first: two, others: ['仙途 第3季']),
    ])!;
    expect(match.subjects, [3]);
  });

  test('a season Bangumi does not list is not taken for another', () {
    expect(_match('仙途 第四季', _to(5), show), isNull);
  });

  test('the known days tell a season counted from 1 from the first', () {
    final match = _match(
      '仙途',
      _to(5),
      [_season(1, '仙途', first: one), _season(2, '仙途 第二季', first: two)],
      known: {4: _week(two, 3), 5: _week(two, 4)},
    )!;
    expect(match.subjects, [2]);
    expect(match.byEp, isTrue);
  });

  test('a show is refused where most known days differ', () {
    final late = {for (final n in _to(3)) n: _week(one, n + 20)};
    expect(_match('仙途', _to(3), show, known: late), isNull);
    // A day or two behind is an upload's own delay.
    final slow = {
      for (final n in _to(3)) n: _week(one, n - 1).add(const Duration(days: 2)),
    };
    expect(_match('仙途', _to(3), show, known: slow), isNotNull);
  });

  test('a count that would have the newest episodes unaired is not it', () {
    expect(_match('仙途', _to(20), show), isNull);
  });

  test('episodes without a day count, and give none', () {
    final match = _match('仙途', _to(14), [
      _season(1, '仙途'),
      _season(2, '仙途 第二季', from: 11, first: two),
    ])!;
    expect(match.days.keys.first, 11);
  });

  test('several of one number: the series, unless the days say otherwise', () {
    final shows = [
      _season(1, '仙途 特别篇', first: two),
      _season(2, '仙途', first: one),
    ];
    expect(_match('仙途', _to(3), shows)!.subjects, [2]);
  });

  test('a later series that starts over adds no numbers', () {
    final match = _match('神墓', _to(12), [
      _season(1, '神墓', first: one),
      _season(2, '神墓 第二季', from: 11, count: 2, first: two),
      _season(3, '神墓 年番', count: 30, first: two),
    ])!;
    expect(match.days.keys.length, 12);
    expect(
      _match('神墓年番', _to(3), [
        _season(1, '神墓', first: one),
        _season(3, '神墓 年番', count: 30, first: two),
      ])!.subjects,
      [3],
    );
  });

  test('a pilot of one episode does not take the series\' place', () {
    final match = _match('仙途', _to(3), [
      _season(1, '仙途', count: 1, first: one),
      _season(2, '仙途', first: two),
    ])!;
    expect(match.days[1]!.day, two);
    expect(match.days[3]!.day, _week(two, 2));
  });

  test('another show, a live action one and a motion comic are not it', () {
    final others = [
      _season(1, '仙途外传', first: one),
      _season(2, '大仙途', first: one),
    ];
    expect(_match('仙途', _to(3), others), isNull);
    final match = _match('仙途', _to(3), [
      _season(3, '仙途', type: bangumiLive, first: two),
      _season(4, '仙途', platform: '动态漫画', first: two),
      _season(5, '仙途', first: one),
    ])!;
    expect(match.subjects, [5]);
  });

  test('a title is searched for without its season', () {
    expect(bangumiKeyword('武动乾坤第7季'), '武动乾坤');
    expect(bangumiKeyword('一念永恒完结季'), '一念永恒');
    expect(bangumiKeyword('第一序列 第二季'), '第一序列');
  });
}
