import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_match.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_service.dart';
import 'package:mangayomi/repositories/chapter_consolidation.dart';
import 'package:mangayomi/services/discovery/title_match.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/modules/migration/models/mass_migration_models.dart';

double _score(String title, String candidate) => scoreMassMigrationCandidate(
  manga: Manga(
    source: 's',
    sourceId: null,
    author: '',
    artist: '',
    genre: const [],
    imageUrl: '',
    lang: 'ja',
    link: '',
    name: title,
    status: Status.ongoing,
    description: '',
  ),
  candidate: MManga(name: candidate),
);

MassMigrationResolvedItem _item(List<MChapter>? chapters) =>
    MassMigrationResolvedItem(
      sourceItem: Manga(
        source: 's',
        sourceId: null,
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '',
        name: 'Title',
        status: Status.ongoing,
        description: '',
      ),
      searchResult: const MassMigrationSearchResult(candidates: []),
      selectedCandidate: MManga(name: 'Title', link: '/t'),
      destinationPreview: MManga(name: 'Title', chapters: chapters),
    );

void main() {
  test('the same title in any script is a full match, ticked', () {
    expect(_score('進撃の巨人', '進撃の巨人'), 100);
    expect(_score('나 혼자만 레벨업', '나 혼자만 레벨업!'), 100);
    expect(_score('Pokémon Adventures', 'Ｐｏｋｅｍｏｎ Adventures'), 100);
    expect(
      _score('The Apothecary Diaries', 'Apothecary Diaries'),
      greaterThanOrEqualTo(massMigrationPreselectScore),
    );
  });

  test('another title is offered but not ticked', () {
    expect(_score('進撃の巨人', 'ワンピース'), lessThan(massMigrationPreselectScore));
    expect(
      _score('Solo Leveling', 'Solo Leveling: Ragnarok'),
      lessThan(massMigrationPreselectScore),
    );
  });

  test('part of a name, a sequel or another season is not ticked', () {
    for (final (title, candidate) in [
      ("JoJo's Bizarre Adventure: Steel Ball Run", "JoJo's Bizarre Adventure"),
      ('Spider-Man', 'Spider'),
      ('Overlord', 'Overlord2'),
      ('Mob Psycho 100', 'Mob Psycho 100 II'),
      ('Frieren Season 2', 'Frieren'),
      ('Frieren (Season 2)', 'Frieren'),
    ]) {
      expect(
        _score(title, candidate),
        lessThan(massMigrationPreselectScore),
        reason: '$title / $candidate',
      );
    }
    expect(_score('Mob Psycho 100', 'Mob Psycho 100'), 100);
    expect(_score('Hunter x Hunter (2011)', 'Hunter x Hunter'), 100);
  });

  test('a season written another way is the same one', () {
    expect(_score('斗罗大陆 第二季', '斗罗大陆第2季'), 100);
    expect(_score('Frieren Season 2', 'Frieren 2nd Season'), 100);
    // Searched for without it too.
    expect(withoutSeason('斗罗大陆 第二季'), '斗罗大陆');
  });

  test('a dub or a part written another way does not look like a sequel', () {
    expect(_score('Mob Psycho 100', 'Mob Psycho 100 (Dub)'), 100);
    expect(_score('斗罗大陆2', '斗罗大陆2（国语）'), 100);
    expect(_score('Frieren Part 2', 'Frieren 第2部分'), 100);
    expect(
      _score('Overlord', 'Overlord 2 (Dub)'),
      lessThan(massMigrationPreselectScore),
    );
  });

  test(
    'old chapters sharing a number keep the read, bookmark and furthest page',
    () {
      Chapter old({bool read = false, bool mark = false, String page = ''}) =>
          Chapter(
            mangaId: 1,
            name: 'Chapter 5',
            isRead: read,
            isBookmarked: mark,
            lastPageRead: page,
          );
      final merged = Chapter(mangaId: 1, name: 'Chapter 5');
      final note = BookAnnotation(
        id: 'a',
        cfi: '/4/2',
        text: 'words',
        note: 'mine',
        created: 1,
        updated: 1,
      );
      mergeChapterProgress(merged, [
        old(read: true, mark: true, page: '12'),
        old(page: '3')..annotations = encodeAnnotations([note]),
      ]);
      expect(merged.isRead, isTrue);
      expect(merged.isBookmarked, isTrue);
      expect(merged.lastPageRead, '12');
      expect(decodeAnnotations(merged.annotations).single.note, 'mine');
    },
  );

  // The replacement of each of [olds], by name, as the new source lists
  // [news].
  Map<String, String?> replacements(List<String> olds, List<String> news) {
    List<Chapter> rows(List<String> names) => [
      for (final (i, name) in names.indexed)
        Chapter(id: i, mangaId: 1, name: name)..place = i,
    ];
    final found = chapterReplacements('Old', rows(olds), 'New', rows(news));
    return {for (final (i, name) in olds.indexed) name: found[i]?.name};
  }

  test('progress moves to the same episode of the same season', () {
    List<String> seasons(String first, String second) => [
      for (var e = 1; e < 5; e++) '$first$e',
      for (var e = 1; e < 5; e++) '$second$e',
    ];
    expect(
      replacements(
        seasons('Episode ', 'Season 2 Episode '),
        seasons('S1 Ep ', 'S2 Ep '),
      ),
      {
        for (var e = 1; e < 5; e++) ...{
          'Episode $e': 'S1 Ep $e',
          'Season 2 Episode $e': 'S2 Ep $e',
        },
      },
    );
    // Volumes on one side, numbers that run on through them on both.
    expect(
      replacements(
        [for (var c = 1; c < 9; c++) '第${c < 5 ? 1 : 2}卷 第$c章'],
        [for (var c = 1; c < 9; c++) 'Chapter $c'],
      ).values,
      [for (var c = 1; c < 9; c++) 'Chapter $c'],
    );
  });

  test('seasons that count from 1 match a list that runs on, and back', () {
    const names = {1: '一', 2: '二', 3: '三'};
    final seasons = [
      for (final (season, length) in [(1, 5), (2, 3), (3, 4)])
        for (var e = 1; e <= length; e++) '第${names[season]}季 第$e集',
    ];
    final running = [for (var e = 1; e <= 12; e++) '第$e集'];
    expect(replacements(seasons, running).values, running);
    expect(replacements(running, seasons).values, seasons);
    // Without the second season nobody knows where the third begins.
    final gap = seasons.where((name) => !name.contains('二')).toList();
    expect(replacements(gap, running)['第三季 第1集'], isNot('第6集'));
  });

  test('a side story\'s progress stays off the chapter with its number', () {
    final olds = [
      for (var c = 1; c < 6; c++) 'Chapter $c',
      'Side Story 1: The Cat',
      'Side Story 2: The Dog',
    ];
    final news = [
      for (var c = 1; c < 6; c++) 'Ch. $c',
      'Side Story 1 - the cat',
      'Epilogue',
    ];
    expect(replacements(olds, news), {
      for (var c = 1; c < 6; c++) 'Chapter $c': 'Ch. $c',
      'Side Story 1: The Cat': 'Side Story 1 - the cat',
      'Side Story 2: The Dog': null,
    });
  });

  test('a destination without chapters cannot be migrated to', () {
    expect(_item(null).canMigrate, isFalse);
    expect(_item(const []).canMigrate, isFalse);
    expect(_item([MChapter(name: 'Chapter 1', url: '/1')]).canMigrate, isTrue);
  });
}
