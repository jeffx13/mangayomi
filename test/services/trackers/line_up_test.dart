import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/services/discovery/discovery_media.dart';
import 'package:mangayomi/services/trackers/line_up.dart';

/// Entries as AniList has them.
DiscoveryMedia _entry(
  int id,
  String native,
  String romaji,
  int? episodes,
  (int, int, int) began, {
  String? english,
  List<String> synonyms = const [],
  String format = 'ONA',
  String status = 'FINISHED',
}) => DiscoveryMedia(
  id: id,
  idMal: id + 1000000,
  native: native,
  romaji: romaji,
  english: english,
  synonyms: synonyms,
  format: format,
  status: status,
  episodes: episodes,
  startYear: began.$1,
  startMonth: began.$2,
  startDay: began.$3,
);

final _mortal = [
  _entry(
    115844,
    '凡人修仙传',
    'Fanren Xiu Xian Zhuan',
    english: "A Record Of Mortal's Journey To Immortality",
    17,
    (2020, 7, 25),
  ),
  _entry(129202, '凡人修仙传 燕家堡之战', 'Fanren Xiu Xian Zhuan: Yanjiabao Pu Zhan', 4, (
    2021,
    1,
    30,
  )),
  _entry(140645, '凡人修仙传 魔道争锋', 'Fanren Xiu Xian Zhuan: Modao Zhengfeng', 25, (
    2021,
    11,
    14,
  )),
  _entry(149071, '凡人修仙传 再别天南', 'Fanren Xiu Xian Zhuan: Zai Bie Tiannan', 14, (
    2022,
    4,
    24,
  )),
  _entry(153200, '凡人修仙传 初入星海', 'Fanren Xiu Xian Zhuan: Chu Ru Xing Hai', 12, (
    2022,
    7,
    31,
  )),
  _entry(
    159599,
    '凡人修仙传之凡人风起天南 重制版',
    'Fanren Xiu Xian Zhuan: Fanren Feng Qi Tian Nan Chongzhi Ban',
    21,
    (2023, 2, 5),
  ),
  _entry(
    171403,
    '凡人修仙传 星海飞驰 序章',
    'Fanren Xiu Xian Zhuan: Xinghai Feichi Prologue',
    4,
    (2023, 7, 30),
  ),
  _entry(156062, '凡人修仙传 星海飞驰', 'Fanren Xiu Xian Zhuan: Xinghai Feichi', 48, (
    2023,
    11,
    25,
  )),
  _entry(185861, '凡人修仙传 第四季', 'Fanren Xiu Xian Zhuan Di Si Ji', 52, (
    2025,
    1,
    18,
  )),
  _entry(202851, '凡人修仙传 第五季', 'Fanren Xiu Xian Zhuan Di Wu Ji', 52, (
    2026,
    6,
    13,
  ), status: 'RELEASING'),
];

final _titans = [
  _entry(16498, '進撃の巨人', 'Shingeki no Kyojin', 25, (2013, 4, 7), format: 'TV'),
  _entry(20811, '進撃の巨人 外伝', 'Shingeki no Kyojin Gaiden', 2, (
    2014,
    12,
    9,
  ), format: 'OVA'),
  _entry(20958, '進撃の巨人 Season２', 'Shingeki no Kyojin Season 2', 12, (
    2017,
    4,
    1,
  ), format: 'TV'),
  _entry(21579, '進撃の巨人 特別編', 'Shingeki no Kyojin Special', 1, (
    2017,
    9,
    1,
  ), format: 'SPECIAL'),
  _entry(
    104578,
    '進撃の巨人 Season３ Part.2',
    'Shingeki no Kyojin Season 3 Part 2',
    10,
    (2019, 4, 29),
    format: 'TV',
  ),
  _entry(162314, '進撃の巨人 完結編', 'Shingeki no Kyojin: Kanketsu-hen', 1, (
    2023,
    11,
    5,
  ), format: 'SPECIAL'),
];

Set<int> _upTo(int last, [int first = 1]) => {
  for (var i = first; i <= last; i++) i,
};

void main() {
  List<(String, int, int?)> placed(List<ListedSeason> seasons) => [
    for (final (i, season) in seasons.indexed)
      (
        season.season == null ? season.name : '${season.season}',
        season.begins,
        seasons.endOf(i),
      ),
  ];

  test('one long list here is lined up with nine entries there', () {
    final seasons = lineUp(_mortal, name: '凡人修仙传', here: _upTo(205));
    expect(placed(seasons), [
      ('凡人修仙传', 1, 17),
      ('燕家堡之战', 18, 21),
      ('魔道争锋', 22, 46),
      ('再别天南', 47, 60),
      ('初入星海', 61, 72),
      ('星海飞驰 序章', 73, 76),
      ('星海飞驰', 77, 124),
      ('4', 125, 176),
      ('5', 177, 228),
    ]);
    expect(seasons.placeOf(205), 8);
    expect(seasons.last.idOn(2), 202851);
    expect(seasons.last.idOn(1), 1202851);
    // As it is kept on the title.
    final kept = ListedSeason.decode(ListedSeason.encode(seasons));
    expect(placed(kept), placed(seasons));
    expect(kept.last.malId, seasons.last.malId);
  });

  test('films, extras and remakes are not counted along', () {
    expect(
      placed(lineUp(_titans, name: 'Shingeki no Kyojin', here: _upTo(48))),
      [
        ('1', 1, 25),
        ('2', 26, 37),
        ('Season 3 Part 2', 38, 47),
        ('Kanketsu-hen', 48, 48),
      ],
    );
  });

  group('a title named after a later season', () {
    final show = [
      _entry(1, '斗破苍穹', 'Dou Po Cangqiong', 12, (2017, 1, 7)),
      _entry(2, '斗破苍穹 第二季', 'Dou Po Cangqiong 2', 12, (2018, 3, 3)),
      _entry(3, '斗破苍穹 年番', 'Dou Po Cangqiong: Nian Fan', 52, (2022, 7, 31)),
      _entry(4, '斗破苍穹 年番2', 'Dou Po Cangqiong: Nian Fan 2', 53, (2023, 7, 16)),
    ];

    test('counts from that one', () {
      expect(placed(lineUp(show, name: '斗破苍穹年番', here: _upTo(90))), [
        ('年番', 1, 52),
        ('年番2', 53, 105),
      ]);
      expect(lineUp(show, name: '斗破苍穹第2季', here: _upTo(12)), isEmpty);
    });

    test('but not where its numbers run on from the first', () {
      expect(placed(lineUp(show, name: '斗破苍穹年番', here: _upTo(129))).first, (
        '1',
        1,
        12,
      ));
    });

    test('or from the one that began on its day', () {
      final tombs = [
        _entry(1, '神墓', 'Shen Mu', 16, (2022, 7, 21)),
        _entry(2, '神墓 第二季', 'Shen Mu 2', 27, (2024, 8, 10)),
        _entry(3, '神墓 第三季', 'Shen Mu 3', 52, (2025, 8, 8)),
      ];
      expect(
        lineUp(
          tombs,
          name: '神墓年番',
          here: _upTo(52),
          began: DateTime(2025, 8, 8),
        ),
        isEmpty,
      );
      expect(lineUp(tombs, name: '神墓', here: _upTo(43)), hasLength(2));
    });
  });

  test('what one entry has all of is not split', () {
    expect(lineUp(_mortal, name: '凡人修仙传', here: _upTo(17)), isEmpty);
    // Two shows in a row, of which the title is the second.
    final shows = [
      _entry(20, 'NARUTO', 'NARUTO', 220, (2002, 10, 3), format: 'TV'),
      _entry(1735, 'NARUTO 疾風伝', 'NARUTO: Shippuuden', 500, (
        2007,
        2,
        15,
      ), format: 'TV'),
    ];
    expect(
      lineUp(shows, name: 'NARUTO: Shippuuden', here: _upTo(500)),
      isEmpty,
    );
  });

  test('more episodes than there are entries for do not go together', () {
    final show = [
      _entry(1, '大主宰', 'Da Zhuzai', 12, (2019, 8, 8)),
      _entry(2, '大主宰 第二季', 'Da Zhuzai 2', 12, (2020, 8, 8)),
    ];
    expect(lineUp(show, name: '大主宰', here: _upTo(104)), isEmpty);
    // Except where the last still goes on.
    final running = [
      show.first,
      _entry(2, '大主宰 第二季', 'Da Zhuzai 2', 12, (
        2020,
        8,
        8,
      ), status: 'RELEASING'),
    ];
    expect(placed(lineUp(running, name: '大主宰', here: _upTo(26))), [
      ('1', 1, 12),
      ('2', 13, 24),
    ]);
  });

  test('a first episode set by hand moves all after it', () {
    final seasons = lineUp(
      _mortal,
      name: '凡人修仙传',
      here: _upTo(205),
      byHand: const {171403: 75},
    );
    expect(placed(seasons).skip(5), [
      ('星海飞驰 序章', 75, 78),
      ('星海飞驰', 79, 126),
      ('4', 127, 178),
      ('5', 179, 230),
    ]);
    expect([for (final season in seasons) season.byHand].indexOf(true), 5);
  });

  test('one moved by hand takes the later ones along', () {
    final seasons = lineUp(_mortal, name: '凡人修仙传', here: _upTo(205));
    final moved = seasons.beginningAt(7, 130);
    expect(placed(moved).skip(6), [
      ('星海飞驰', 77, 124),
      ('4', 130, 181),
      ('5', 182, 233),
    ]);
    expect(moved[7].byHand, isTrue);
    expect(moved[8].byHand, isFalse);
  });
}
