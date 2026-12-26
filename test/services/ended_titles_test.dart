import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/services/discovery/anilist_discovery.dart';
import 'package:mangayomi/services/ended_titles.dart';

import '../support/titles.dart';

AiringShow _show({required bool over, int? total}) =>
    (id: 1, malId: null, title: 'Show', total: total, over: over, ahead: []);

Track _track(TrackerProviders database, int total) => Track(
  syncId: database.syncId,
  status: TrackStatus.watching,
  totalChapter: total,
);

void main() {
  test('which titles have ended with everything here', () {
    List<String> episodes(int from, int to) => [
      for (var n = from; n <= to; n++) 'Episode $n',
    ];
    final twoSeasons = [
      for (var n = 1; n <= 12; n++) ...['S1 Episode $n', 'S2 Episode $n'],
    ];
    const anime = ItemType.anime;
    const book = ItemType.manga;
    const done = Status.completed;
    const goes = Status.ongoing;
    final al = TrackerProviders.anilist;
    final ran = _show(over: true, total: 12);
    for (final (what, type, status, show, tracks, chapters, ended) in [
      ('the source', anime, done, null, <Track>[], episodes(1, 3), true),
      (
        'the source, ongoing',
        anime,
        goes,
        null,
        <Track>[],
        episodes(1, 3),
        false,
      ),
      ('nothing here', anime, done, null, <Track>[], <String>[], false),
      (
        'a database, all here',
        anime,
        goes,
        ran,
        <Track>[],
        episodes(1, 12),
        true,
      ),
      (
        'a database, one missing',
        anime,
        done,
        ran,
        <Track>[],
        episodes(1, 11),
        false,
      ),
      (
        'a database that says it goes on',
        anime,
        done,
        _show(over: false, total: 12),
        <Track>[],
        episodes(1, 12),
        false,
      ),
      (
        'counted on into a later season',
        anime,
        done,
        ran,
        <Track>[],
        episodes(1, 24),
        false,
      ),
      ('two seasons marked', anime, done, ran, <Track>[], twoSeasons, false),
      (
        'over, no total, and the source goes on',
        anime,
        goes,
        _show(over: true),
        <Track>[],
        episodes(1, 3),
        false,
      ),
      (
        'over, no total, by the source too',
        anime,
        done,
        _show(over: true),
        <Track>[],
        episodes(1, 3),
        true,
      ),
      (
        'short of the linked total',
        anime,
        done,
        null,
        [_track(al, 12)],
        episodes(1, 6),
        false,
      ),
      (
        'a total does not say an anime has ended',
        anime,
        goes,
        null,
        [_track(al, 12)],
        episodes(1, 12),
        false,
      ),
      (
        'a comic counted by AniList',
        book,
        goes,
        null,
        [_track(al, 12)],
        episodes(1, 12),
        true,
      ),
      (
        'a comic short of it',
        book,
        done,
        null,
        [_track(al, 12)],
        episodes(1, 9),
        false,
      ),
      (
        'a comic not counted yet',
        book,
        done,
        null,
        [_track(al, 0)],
        episodes(1, 9),
        true,
      ),
      (
        "the local tracker's total is the source's",
        book,
        goes,
        null,
        [_track(TrackerProviders.local, 9)],
        episodes(1, 9),
        false,
      ),
      (
        'a film without a number',
        anime,
        done,
        _show(over: true, total: 1),
        <Track>[],
        ['Movie'],
        true,
      ),
    ]) {
      expect(
        endedInFull(
          testManga(id: 1, name: 'Show', itemType: type)..status = status,
          show: show,
          now: DateTime(2026, 6, 10),
          tracks: tracks,
          chapters: () => [
            for (final name in chapters) Chapter(mangaId: 1, name: name),
          ],
        ),
        ended,
        reason: what,
      );
    }
  });

  test('a show of several entries goes on as long as its source says so', () {
    for (final (status, ended) in [
      (Status.ongoing, false),
      (Status.completed, true),
      (Status.unknown, true),
    ]) {
      expect(
        endedInFull(
          testManga(id: 1, name: '凡人修仙传', itemType: ItemType.anime)
            ..status = status
            ..seasons = ListedSeason.encode(const [
              ListedSeason(aniListId: 7, name: '1', begins: 1, episodes: 12),
              ListedSeason(aniListId: 8, name: '2', begins: 13, episodes: 12),
            ]),
          // Its second entry, by the numbers it has here.
          show: _show(over: true, total: 24),
          now: DateTime(2026, 6, 10),
          tracks: const [],
          chapters: () => [
            for (var n = 1; n <= 24; n++) Chapter(mangaId: 1, name: '第$n集'),
          ],
        ),
        ended,
        reason: '$status',
      );
    }
  });

  test("Bangumi's days say when a show is over", () {
    final now = DateTime(2026, 6, 10, 12);
    // The last one came today, by its number the title's own.
    final days = {
      for (var n = 21; n <= 24; n++)
        n: (day: DateTime(2026, 6, 10 - 7 * (24 - n)), name: ''),
    };
    final ahead = {...days, 25: (day: DateTime(2026, 6, 17), name: '')};
    for (final (what, bangumi, undated, show, here, ended) in [
      ('all here', days, false, null, 24, true),
      ('one is missing', days, false, null, 23, false),
      ('one has a day ahead', ahead, false, null, 24, false),
      ('one has no day yet', days, true, null, 24, false),
      ('AniList knows of more', days, false, _show(over: false), 24, false),
      (
        "AniList's season ends sooner",
        days,
        false,
        _show(over: true, total: 12),
        24,
        true,
      ),
      ('it goes on here', days, false, null, 40, false),
    ]) {
      expect(
        endedInFull(
          testManga(id: 1, name: 'Show', itemType: ItemType.anime)
            ..status = Status.ongoing,
          show: show,
          bangumi: bangumi,
          undated: undated,
          now: now,
          tracks: const [],
          chapters: () => [
            for (var n = 1; n <= here; n++) Chapter(mangaId: 1, name: '第$n集'),
          ],
        ),
        ended,
        reason: what,
      );
    }
  });
}
