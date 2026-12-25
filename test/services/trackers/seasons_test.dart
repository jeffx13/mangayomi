import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/services/skip_show.dart';
import 'package:mangayomi/services/trackers/seasons.dart';

import '../../support/test_db.dart';
import '../../support/titles.dart';

void main() {
  late Isar db;
  setUp(() async => db = await openTestDb());

  TitleSeasons seasonsOf(Iterable<String> names) {
    final manga = testManga(itemType: ItemType.anime);
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      for (final name in names) {
        db.chapters.putSync(
          Chapter(mangaId: manga.id, name: name)..manga.value = manga,
        );
      }
    });
    return TitleSeasons.of(manga);
  }

  /// A show with the episodes [names], and where each stands on an entry.
  double? Function(Track row, String name) show(Iterable<String> names) {
    final seasons = seasonsOf(names);
    return (row, name) => seasons.numberOn(
      row,
      seasons.chapters.firstWhere((chapter) => chapter.name == name),
    );
  }

  Iterable<String> episodes(String before, int first, int last) => [
    for (var i = first; i <= last; i++) '$before$i',
  ];

  Track on(int syncId, {int? season, int total = 0}) => Track(
    syncId: syncId,
    season: season,
    totalChapter: total,
    status: TrackStatus.watching,
  );
  const mal = 1, trakt = 5, local = 6;

  test('an entry for a whole show counts through its seasons', () {
    final at = show([
      ...episodes('S1 E', 1, 12),
      ...episodes('S2 E', 1, 6),
      ...episodes('S3 E', 1, 10),
      'Special 1',
    ]);

    expect(at(on(trakt), 'S3 E2'), 20);
    expect(at(on(trakt), 'Special 1'), isNull);
    expect(at(on(mal), 'S1 E2'), 2);
    expect(at(on(mal), 'S2 E2'), isNull);
    expect(at(on(mal, season: 2), 'S2 E2'), 2);
  });

  test('numbers that go on through the seasons are each season\'s own', () {
    final at = show([
      ...episodes('S1 E', 1, 12),
      ...episodes('S2 E', 13, 24),
      ...episodes('S3 E', 1, 5),
    ]);

    expect(at(on(mal, season: 2), 'S2 E13'), 1);
    expect(at(on(trakt), 'S2 E13'), 13);
    expect(at(on(mal, season: 3), 'S3 E2'), 2);
    expect(at(on(trakt), 'S3 E2'), 26);
  });

  test('episodes without a season are the first beside a second', () {
    final at = show([
      ...episodes('Episode ', 1, 12),
      'Episode 13 - Special Training',
      ...episodes('Season 2 Episode ', 1, 6),
      'OVA 1',
    ]);

    expect(at(on(mal), 'Episode 3'), 3);
    expect(at(on(mal), 'Episode 13 - Special Training'), 13);
    expect(at(on(mal), 'Season 2 Episode 3'), isNull);
    expect(at(on(trakt), 'Season 2 Episode 3'), 16);
    expect(at(on(mal), 'OVA 1'), isNull);
  });

  test('a season listed on its own may be numbered on from another', () {
    final at = show(episodes('Episode ', 26, 37));

    expect(at(on(mal, total: 12), 'Episode 26'), 1);
    expect(at(on(mal, total: 12), 'Episode 37'), 12);
    // Of a show that long, or one whose length nobody knows, it is as said.
    expect(at(on(mal, total: 87), 'Episode 26'), 26);
    expect(at(on(mal), 'Episode 26'), 26);

    // Also where its first numbers would fit the entry.
    final early = show(episodes('Episode ', 7, 18));
    expect(early(on(mal, total: 12), 'Episode 7'), 1);
    expect(early(on(mal, total: 12), 'Episode 18'), 12);
  });

  test('seasons listed without the first count from their own first', () {
    final at = show([...episodes('S2 E', 13, 24), ...episodes('S3 E', 25, 36)]);

    expect(at(on(mal, season: 2, total: 12), 'S2 E13'), 1);
    expect(at(on(mal, season: 3, total: 12), 'S3 E25'), 1);
    expect(at(on(trakt, total: 36), 'S2 E13'), 13);
    expect(at(on(local, total: 24), 'S3 E36'), 24);
  });

  test('what was counted before the length was known is counted anew', () {
    final seasons = seasonsOf(episodes('Episode ', 13, 24));

    expect(seasons.recount(on(mal), 15, 12), 3);
    expect(seasons.recount(on(mal), 15, 24), 15);
    // Set on the card, in the entry's own numbers.
    expect(seasons.recount(on(mal), 3, 12), 3);
    expect(seasons.recount(on(mal, total: 12), 3, 24), 15);
  });

  test('a title counted through its listed entries', () {
    final manga = testManga(itemType: ItemType.anime)
      ..seasons = ListedSeason.encode(const [
        ListedSeason(aniListId: 101, name: '1', begins: 1, episodes: 3),
        ListedSeason(aniListId: 102, name: '2', begins: 4, episodes: 3),
      ]);
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      for (var i = 1; i <= 6; i++) {
        db.chapters.putSync(
          Chapter(
            mangaId: manga.id,
            name: 'Episode $i',
            isRead: i != 2 && i < 5,
          )..manga.value = manga,
        );
      }
    });
    final seasons = TitleSeasons.of(manga);
    final second = on(2)..mediaId = 102;
    Chapter episode(int n) =>
        seasons.chapters.firstWhere((c) => c.name == 'Episode $n');

    expect(seasons.watched, 4);
    expect(seasons.placeNow, 1);
    expect(seasons.isWatched(0), isFalse);
    expect(seasons.numberOn(second, episode(5)), 2);
    expect(seasons.numberOn(second, episode(3)), isNull);
    expect(seasons.readOn(second), 1);
    expect(seasons.recount(second, 2, 12), 2);
  });

  test('openings and danmaku are asked by the season and its number', () async {
    final manga = testManga(itemType: ItemType.anime);
    var begins = 1;
    manga.seasons = ListedSeason.encode([
      for (final (i, count) in [17, 4, 25, 14, 12, 4, 48, 52, 52].indexed)
        ListedSeason(
          malId: 900 + i,
          name: '${i + 1}',
          begins: (begins += count) - count,
          episodes: count,
        ),
    ]);
    db.writeTxnSync(() => db.mangas.putSync(manga));
    final episode = Chapter(mangaId: manga.id, name: 'Episode 206')
      ..manga.value = manga;
    db.writeTxnSync(() {
      db.chapters.putSync(episode);
      episode.manga.saveSync();
    });

    final (show, number) = await skipLookupOf(episode, webInfo: false);

    expect((show!.malId, number), (908, 30));
  });
}
