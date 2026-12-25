import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUp(() async {
    db = await openTestDb();
  });

  /// A series of [chapters], listed by its source newest first.
  Future<Manga> series(
    List<Chapter> chapters, {
    ItemType itemType = ItemType.manga,
  }) async {
    final manga = Manga(
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: '/series',
      name: 'Series',
      status: Status.ongoing,
      description: '',
      sourceId: null,
      itemType: itemType,
    );
    await db.writeTxn(() async {
      await db.mangas.put(manga);
      for (final (i, chapter) in chapters.indexed) {
        chapter
          ..mangaId = manga.id
          ..place = i;
        await db.chapters.put(chapter);
        chapter.manga.value = manga;
        await chapter.manga.save();
      }
    });
    return (await db.mangas.get(manga.id!))!;
  }

  List<Chapter> numbered(int count, {int read = 0}) => [
    for (var i = 1; i <= count; i++)
      Chapter(mangaId: null, name: 'Chapter $i', isRead: i <= read),
  ];

  Future<void> settings(void Function(Settings) change) async {
    final s = (await db.settings.get(227))!;
    change(s);
    await db.writeTxn(() => db.settings.put(s));
  }

  List<String> listed(Manga manga) => [
    for (final c in manga.getSortedFilteredChapters()) c.name!,
  ];

  Future<void> openedLast(Manga manga, String name) async {
    final chapter = (await db.chapters.filter().nameEqualTo(name).findFirst())!;
    await db.writeTxn(() async {
      final history = History(
        mangaId: manga.id,
        chapterId: chapter.id,
        date: '1',
        itemType: manga.itemType,
      )..chapter.value = chapter;
      await db.historys.put(history);
      await history.chapter.save();
    });
  }

  group('the order of a title', () {
    for (final kind in ItemType.values) {
      test('of kind ${kind.name} is first to last unless set', () async {
        final manga = await series(numbered(3), itemType: kind);
        expect(listed(manga), ['Chapter 1', 'Chapter 2', 'Chapter 3']);

        await settings((s) {
          storeChapterSortDefault(
            s,
            kind,
            SortChapter(index: ChapterSortBy.order.index, reverse: false),
          );
          // The other kinds' defaults say nothing about this one.
          for (final other in ItemType.values.where((e) => e != kind)) {
            storeChapterSortDefault(s, other, SortChapter(reverse: true));
          }
        });
        expect(listed(manga), ['Chapter 3', 'Chapter 2', 'Chapter 1']);
      });
    }

    test('is its own where one was picked by hand, either way round', () async {
      final manga = await series(numbered(3));
      Future<void> chosen(bool ascending, bool defaultAscending) =>
          settings((s) {
            s.sortChapterList = [
              SortChapter(mangaId: manga.id, reverse: ascending, chosen: true),
            ];
            s.defaultMangaChapterSort = SortChapter(reverse: defaultAscending);
          });
      await chosen(false, true);
      expect(listed(manga).first, 'Chapter 3');
      await chosen(true, false);
      expect(listed(manga).first, 'Chapter 1');
    });

    test('follows the default past a record that was no choice', () async {
      final manga = await series(numbered(3));
      // What older versions stored for every title opened from its card.
      await settings(
        (s) => s.sortChapterList = [SortChapter(mangaId: manga.id)],
      );
      expect(listed(manga).first, 'Chapter 1');
    });

    test('survives a trip through a backup', () async {
      final manga = await series(numbered(2));
      await settings((s) {
        s.sortChapterList = [SortChapter(mangaId: manga.id, chosen: true)];
        s.defaultNovelChapterSort = SortChapter(index: 2, reverse: false);
      });
      final restored = Settings.fromJson(
        (await db.settings.get(227))!.toJson(),
      );
      expect(restored.sortChapterList!.single.chosen, isTrue);
      expect(restored.defaultNovelChapterSort!.index, 2);
      expect(restored.defaultNovelChapterSort!.reverse, isFalse);
      expect(restored.defaultMangaChapterSort, isNull);
    });

    test('falls back to the order where the way says nothing', () async {
      // All of one date: the sort by date would leave them as the reading
      // order, not as the source lists them.
      final manga = await series([
        for (final n in [2, 3, 1])
          Chapter(mangaId: null, name: 'Chapter $n', dateUpload: '1000'),
      ]);
      await settings(
        (s) => s.defaultMangaChapterSort = SortChapter(
          index: ChapterSortBy.date.index,
          reverse: false,
        ),
      );
      expect(listed(manga), ['Chapter 3', 'Chapter 2', 'Chapter 1']);
    });
  });

  test(
    'use for all sets the default of the kind, and Undo takes it back',
    () async {
      final manga = await series(numbered(3));
      final other = await series(numbered(3));
      await settings(
        (s) => s.sortChapterList = [
          SortChapter(mangaId: manga.id, reverse: false, chosen: true),
        ],
      );
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final provider = sortChapterStateProvider(mangaId: manga.id!);
      container.listen(provider, (_, _) {});
      Future<void> written() => dbWriteQueue.run(() {});

      final undo = container
          .read(provider.notifier)
          .useForKind(ItemType.manga, container.read(provider));
      await written();
      expect(listed(other).first, 'Chapter 3');
      // The title itself follows its kind from now on.
      await settings(
        (s) => s.defaultMangaChapterSort = SortChapter(reverse: true),
      );
      expect(listed(manga).first, 'Chapter 1');

      undo();
      await written();
      expect(listed(manga).first, 'Chapter 3');
      expect(listed(other).first, 'Chapter 1');
      expect((await db.settings.get(227))!.defaultMangaChapterSort, isNull);
    },
  );

  group('the ways offered', () {
    List<ChapterSortBy> ways(List<Chapter> chapters) =>
        chapterSortsFor('Series', chapters);
    Chapter named(String name, {String? date, String? group}) =>
        Chapter(mangaId: 1, name: name, dateUpload: date, scanlator: group);

    test('are the order alone for plainly numbered chapters', () {
      expect(
        ways([
          named('Chapter 1', date: '5', group: 'A'),
          named('Series Ch. 2', date: '5', group: 'A'),
          named('Vol.1 Chapter 3', date: '', group: 'A'),
          named('第4话', group: 'A'),
          named('Episode 5 [HD]', group: 'A'),
          named('Episode 6 [HD]', group: 'A'),
          named('Prologue', group: 'A'),
        ]),
        [ChapterSortBy.order],
      );
    });

    test('gain the date, name and group once they tell chapters apart', () {
      expect(
        ways([
          named('Chapter 1: The Boy', date: '1', group: 'A'),
          named('Chapter 2: The Glass', date: '2', group: 'B'),
          named('第3话 重逢', date: '2', group: 'B'),
        ]),
        [
          ChapterSortBy.order,
          ChapterSortBy.date,
          ChapterSortBy.name,
          ChapterSortBy.group,
        ],
      );
    });
  });

  group('the chapter a title opens at', () {
    String? opening(Manga manga) =>
        openingChapterFor(manga, incognito: false)?.name;

    test('is none for a title not started', () async {
      expect(opening(await series(numbered(3))), isNull);
    });

    test('is none when nothing is left', () async {
      final manga = await series(numbered(3, read: 3));
      await openedLast(manga, 'Chapter 3');
      expect(opening(manga), isNull);
    });

    test('is the one in progress', () async {
      final chapters = numbered(5, read: 2);
      chapters[3].lastPageRead = '7';
      final manga = await series(chapters);
      await openedLast(manga, 'Chapter 4');
      expect(opening(manga), 'Chapter 4');
    });

    test('is a read one taken up again, unless unread only', () async {
      final chapters = numbered(5, read: 3);
      chapters[1].lastPageRead = '7';
      final manga = await series(chapters);
      await openedLast(manga, 'Chapter 2');
      expect(opening(manga), 'Chapter 2');
      // What Updates and Read next open.
      expect(
        openingChapterFor(manga, incognito: false, unreadOnly: true)?.name,
        'Chapter 4',
      );
    });

    test('is the next unread after the one finished last', () async {
      final chapters = numbered(5);
      for (final i in [0, 2]) {
        chapters[i].isRead = true;
      }
      final manga = await series(chapters);
      await openedLast(manga, 'Chapter 3');
      expect(opening(manga), 'Chapter 4');
    });

    test('is the first unread with read marks and no history', () async {
      expect(opening(await series(numbered(5, read: 2))), 'Chapter 3');
    });
  });

  group('where resuming leads', () {
    /// Six chapters, the source's newest first, the first [read] of them read.
    Future<Manga> six({required int read}) =>
        series(numbered(6, read: read).reversed.toList());

    Future<void> keep(Manga manga, String name, String place) async {
      final chapter = manga.chapters.firstWhere((c) => c.name == name);
      await db.writeTxn(() => db.chapters.put(chapter..lastPageRead = place));
    }

    Future<void> forget() => db.writeTxn(() async {
      await db.historys.clear();
      await db.mangas.clear();
      await db.chapters.clear();
    });

    String? resumes(Manga manga) =>
        resumeTargetFor(manga, incognito: false)?.name;

    test(
      'without history, the first unread by number, else the first',
      () async {
        for (final (read, first) in [(0, 1), (2, 3), (6, 1)]) {
          expect(
            firstUnreadChapterFor(await six(read: read))?.name,
            'Chapter $first',
            reason: '$read read',
          );
          await forget();
        }
      },
    );

    test('from the chapter opened last', () async {
      for (final (what, read, opened, target) in [
        ('while it is unread, to itself', 3, 4, 4),
        // Chapters 1 to 5 marked read in bulk after finishing the first.
        ('finished, past what was read ahead', 5, 1, 6),
        ('with nothing unread after it, to the next', 6, 4, 5),
        ('the last one finished, to itself', 6, 6, 6),
      ]) {
        final manga = await six(read: read);
        await openedLast(manga, 'Chapter $opened');
        expect(resumes(manga), 'Chapter $target', reason: what);
        await forget();
      }
    });

    test('a re-read begun goes on at the next chapter', () async {
      final manga = await six(read: 5);
      await keep(manga, 'Chapter 2', '7');
      await openedLast(manga, 'Chapter 1');
      expect(resumes(manga), 'Chapter 2');
    });

    test('a read chapter taken up again goes on at its place', () async {
      final manga = await six(read: 6);
      await keep(manga, 'Chapter 4', '7');
      await openedLast(manga, 'Chapter 4');
      expect(resumes(manga), 'Chapter 4');
      // Also where everything is read, rather than the title from the start.
      final named = namedChapterOf(
        manga,
        manga.chapters.toList(),
        incognito: false,
      );
      expect((named?.chapter.name, named?.again), ('Chapter 4', false));
    });
  });
}
