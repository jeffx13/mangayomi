import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/utils/chapter_gaps.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

import '../support/test_db.dart';
import '../support/titles.dart';

Chapter _chapter(String name) => Chapter(name: name, mangaId: 1, url: name);

List<Chapter> _chapters(Iterable<String> names) => names.map(_chapter).toList();

void main() {
  group('missingNumberRanges', () {
    test('gives each run of absent numbers', () {
      expect(missingNumberRanges([1, 2, 4, 7, 8, 12]), [
        (first: 3, last: 3),
        (first: 5, last: 6),
        (first: 9, last: 11),
      ]);
    });

    test('a decimal extra counts for its whole chapter', () {
      expect(missingNumberRanges([1, 2, 2.5, 3]), isEmpty);
      expect(missingNumberRanges([1, 3.5]), [(first: 2, last: 2)]);
    });

    test('order and duplicates do not matter', () {
      expect(missingNumberRanges([5, 1, 5, 3]), [
        (first: 2, last: 2),
        (first: 4, last: 4),
      ]);
    });

    test('nothing is missing from fewer than two numbers', () {
      expect(missingNumberRanges([]), isEmpty);
      expect(missingNumberRanges([42]), isEmpty);
    });

    test('negative numbers are left out', () {
      expect(missingNumberRanges([-1, 2, 3]), isEmpty);
    });

    test('numberCount adds the runs up', () {
      expect(missingNumberRanges([1, 2, 4, 7, 8, 12]).numberCount, 6);
    });
  });

  group('formatChapterNumberRanges', () {
    test('writes single numbers, pairs and runs', () {
      expect(
        formatChapterNumberRanges([
          (first: 3, last: 3),
          (first: 5, last: 6),
          (first: 9, last: 11),
        ]),
        '3, 5, 6, 9–11',
      );
    });
  });

  group('missingChapterNumberRanges', () {
    test('a gap in a later season is not filled by another season', () {
      final names = [
        for (var i = 1; i <= 12; i++) 'Season 1 Episode $i',
        for (final i in [1, 2, 3, 4, 5, 7, 8]) 'Season 2 Episode $i',
      ];
      expect(missingChapterNumberRanges('Series', _chapters(names)), [
        (first: 6, last: 6),
      ]);
    });
  });

  group('missingNumbersBetween', () {
    List<ChapterNumberRange> between(
      String from,
      String to, [
      List<String> others = const [],
    ]) => missingNumbersBetween(
      'Series',
      _chapter(from),
      _chapter(to),
      _chapters([from, to, ...others]),
    );

    test('gives the numbers skipped from one chapter to the next', () {
      expect(between('Chapter 99', 'Chapter 101'), [(first: 100, last: 100)]);
      expect(between('Chapter 10', 'Chapter 14'), [(first: 11, last: 13)]);
    });

    test('two episodes in one are both here', () {
      final all = [
        for (final name in ['第178集', '第179-180集', '第181集'])
          Chapter(mangaId: 1, name: name),
      ];
      expect(missingChapterNumberRanges('Show', all), isEmpty);
      expect(missingNumbersBetween('Show', all[0], all[1], all), isEmpty);
      expect(missingNumbersBetween('Show', all[1], all[2], all), isEmpty);
    });

    test('nothing is missing between consecutive chapters', () {
      expect(between('Chapter 99', 'Chapter 100'), isEmpty);
      expect(between('Chapter 12', 'Chapter 12.5'), isEmpty);
      expect(between('Chapter 12.5', 'Chapter 13'), isEmpty);
    });

    test('a chapter the series has is not missing, only filtered out', () {
      // Chapter 100 exists, from a hidden scanlator or filtered as read.
      expect(between('Chapter 99', 'Chapter 101', ['Chapter 100']), isEmpty);
      expect(between('Chapter 10', 'Chapter 14', ['Chapter 12']), [
        (first: 11, last: 11),
        (first: 13, last: 13),
      ]);
    });

    test('going back, or to a chapter with no number, skips nothing', () {
      expect(between('Chapter 101', 'Chapter 99'), isEmpty);
      expect(between('Chapter 3', 'Epilogue'), isEmpty);
      expect(between('Prologue', 'Chapter 5'), isEmpty);
    });

    test('one air date to the next skips nothing', () {
      expect(between('20261022期', '20261029期'), isEmpty);
    });

    test('a new season starts its numbering over', () {
      expect(between('Season 1 Episode 12', 'Season 2 Episode 1'), isEmpty);
      expect(between('Season 1 Episode 12', 'Season 2 Episode 15'), isEmpty);
    });
  });

  group('recognizedChapterNumbers', () {
    test('leaves out chapters with no number', () {
      expect(
        recognizedChapterNumbers(
          'Series',
          _chapters(['Chapter 1', 'Special', 'Chapter 3']),
        ),
        [1, 3],
      );
    });

    test('an air date is none, and the source\'s own number comes first', () {
      expect(
        recognizedChapterNumbers('Series', [
          ..._chapters(['20261029(第3期下)', '第4期']),
          Chapter(name: '20261105(第5期)', mangaId: 1, url: 'x', number: 7),
        ]),
        [4, 7],
      );
    });
  });

  test(
    'of local titles, a book misses none and a folder of files may',
    () async {
      final db = await openTestDb();
      List<ChapterNumberRange> missing(ItemType kind) {
        final manga = testManga(itemType: kind, isLocalArchive: true);
        db.writeTxnSync(() {
          db.mangas.putSync(manga);
          for (final name in ['Chapter 1', 'Chapter 2', 'Chapter 5']) {
            db.chapters.putSync(
              Chapter(mangaId: manga.id, name: name)..manga.value = manga,
            );
          }
        });
        return manga.missingChapterRanges();
      }

      expect(missing(ItemType.novel), isEmpty);
      expect(missing(ItemType.manga), [(first: 3, last: 4)]);
    },
  );
}
