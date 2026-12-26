import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/migration/services/mass_migration_service.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';

import '../../support/test_db.dart';

int _title(String source, {required bool favorite}) => app.isar.mangas.putSync(
  Manga(
    name: 'Title',
    source: source,
    sourceId: source == 'New' ? 2 : 1,
    lang: 'en',
    link: '/title-$source',
    itemType: ItemType.novel,
    author: '',
    artist: '',
    genre: const [],
    imageUrl: null,
    description: '',
    status: Status.ongoing,
    favorite: favorite,
  ),
);

int _chapter(int title, int number, {void Function(Chapter)? marks}) {
  final chapter = Chapter(
    mangaId: title,
    name: 'Chapter $number',
    url: '/new/$number',
  );
  marks?.call(chapter);
  return app.isar.chapters.putSync(
    chapter..manga.value = app.isar.mangas.getSync(title),
  );
}

void _read(int title, int chapter, {required String date, int seconds = 0}) =>
    app.isar.historys.putSync(
      History(
        mangaId: title,
        chapterId: chapter,
        itemType: ItemType.novel,
        date: date,
        readingTimeSeconds: seconds,
        // Both are off the Continue row, which a move doesn't undo.
        offContinue: true,
      )..chapter.value = app.isar.chapters.getSync(chapter),
    );

String? _note(String id) => encodeAnnotations([
  BookAnnotation(id: id, cfi: '/4/2', text: id, created: 1, updated: 1),
]);

void main() {
  setUpAll(openTestDb);

  testWidgets('a title browsed at its new source is not left there twice', (
    tester,
  ) async {
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (_, r, _) {
            ref = r;
            return const SizedBox();
          },
        ),
      ),
    );
    late int old, first, browsed, downloaded;
    app.isar.writeTxnSync(() {
      // Browsed first, so its row comes first.
      browsed = _title('New', favorite: true);
      app.isar.mangas.putSync(
        app.isar.mangas.getSync(browsed)!
          ..categories = [7]
          ..customCoverImage = [1]
          ..dateAdded = 5,
      );
      _chapter(browsed, 1);
      _chapter(
        browsed,
        2,
        marks: (c) => c
          ..lastPageRead = '0.7'
          ..position = '{"cfi":"/6"}'
          ..annotations = _note('new'),
      );
      downloaded = _chapter(browsed, 3, marks: (c) => c.isBookmarked = true);
      app.isar.downloads.putSync(
        Download(
          id: downloaded,
          succeeded: 1,
          failed: 0,
          total: 1,
          isDownload: true,
          isStartDownload: false,
        )..chapter.value = app.isar.chapters.getSync(downloaded),
      );
      _read(browsed, downloaded - 1, date: '2000', seconds: 30);

      old = _title('Old', favorite: true);
      first = _chapter(old, 1, marks: (c) => c.url = '/old/1');
      for (final source in ['Old', 'New']) {
        app.isar.vocabularyWords.putSync(
          VocabularyWord(
            word: source,
            source: source,
            link: '/title-$source',
            chapterUrl: '/${source.toLowerCase()}/1',
          ),
        );
      }
      _chapter(
        old,
        2,
        marks: (c) => c
          ..lastPageRead = '0.2'
          ..annotations = _note('old'),
      );
      _read(old, first, date: '1000', seconds: 600);
    });

    // Read on and put in a category while a match was searched for.
    final asMatched = mangaRepository.getById(old)..chapters.loadSync();
    app.isar.writeTxnSync(() {
      app.isar.chapters.putSync(
        app.isar.chapters.getSync(first)!..isRead = true,
      );
      app.isar.mangas.putSync(mangaRepository.getById(old)..categories = [4]);
    });

    final found = MManga(name: 'Title', link: '/title-New');
    await tester.runAsync(
      () => migrateLibraryItem(
        ref: ref,
        oldManga: asMatched,
        selectedManga: found,
        preview: MManga(
          name: 'Title',
          chapters: [
            for (var n = 3; n > 0; n--)
              MChapter(name: 'Chapter $n', url: '/new/$n'),
          ],
        ),
        destinationSource: Source(id: 2, name: 'New', lang: 'en')
          ..itemType = ItemType.novel,
      ),
    );

    final titles = mangaRepository.getAll();
    expect(titles.map((m) => (m.id, m.favorite)), [(old, true)]);
    // The second copy's own, which went with it.
    final kept = titles.single;
    expect(kept.categories, unorderedEquals([4, 7]));
    expect(kept.customCoverImage, [1]);
    expect(kept.dateAdded, 5);

    final chapters = chapterRepository.getAllByMangaId(old);
    expect(chapters, hasLength(3));
    Chapter named(int n) => chapters.singleWhere((c) => c.name == 'Chapter $n');
    expect(named(1).isRead, isTrue);
    expect(named(2).lastPageRead, '0.7');
    expect(named(2).position, '{"cfi":"/6"}');
    expect(
      decodeAnnotations(named(2).annotations).map((a) => a.id),
      unorderedEquals(['old', 'new']),
    );
    expect(named(3).isBookmarked, isTrue);

    final download = app.isar.downloads.where().findAllSync().single;
    expect(download.id, named(3).id);
    expect(download.chapter.value?.id, named(3).id);

    // A word saved in either leads to the same place as before.
    expect(
      vocabularyRepository.getAll().map(
        (w) => (w.source, w.link, w.chapterUrl),
      ),
      [('New', '/title-New', '/new/1'), ('New', '/title-New', '/new/1')],
    );

    // One place to read on from, the later one, and all the time read.
    final history = historyRepository.getAll().single;
    expect(history.chapter.value?.name, 'Chapter 2');
    expect(history.readingTimeSeconds, 630);
    expect(history.offContinue, isTrue);
  });

  testWidgets("another group's copy of what was read is read too", (
    tester,
  ) async {
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (_, r, _) {
            ref = r;
            return const SizedBox();
          },
        ),
      ),
    );
    late int old;
    app.isar.writeTxnSync(() {
      old = _title('Old', favorite: true);
      for (var n = 1; n <= 3; n++) {
        _chapter(old, n, marks: (c) => c.isRead = n < 3);
      }
    });

    await tester.runAsync(
      () => migrateLibraryItem(
        ref: ref,
        oldManga: mangaRepository.getById(old)..chapters.loadSync(),
        selectedManga: MManga(name: 'Title', link: '/title-Two'),
        preview: MManga(
          name: 'Title',
          chapters: [
            for (var n = 3; n > 0; n--)
              for (final group in ['A', 'B'])
                MChapter(
                  name: 'Chapter $n',
                  url: '/two/$n/$group',
                  scanlator: group,
                ),
          ],
        ),
        destinationSource: Source(id: 2, name: 'Two', lang: 'en')
          ..itemType = ItemType.manga,
      ),
    );

    expect(
      {
        for (final c in chapterRepository.getAllByMangaId(old))
          (c.name, c.scanlator): c.isRead,
      },
      {
        for (var n = 1; n <= 3; n++)
          for (final group in ['A', 'B']) ('Chapter $n', group): n < 3,
      },
    );
  });

  testWidgets('a local title migrated to a source is no longer local', (
    tester,
  ) async {
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (_, r, _) {
            ref = r;
            return const SizedBox();
          },
        ),
      ),
    );
    late int local;
    app.isar.writeTxnSync(() {
      local = _title('local', favorite: true);
      app.isar.mangas.putSync(
        app.isar.mangas.getSync(local)!..isLocalArchive = true,
      );
      final read = _chapter(
        local,
        1,
        marks: (c) => c
          ..archivePath = 'local/Title/1.cbz'
          ..isRead = true,
      );
      _read(local, read, date: '1000');
    });

    await tester.runAsync(
      () => migrateLibraryItem(
        ref: ref,
        oldManga: mangaRepository.getById(local),
        selectedManga: MManga(name: 'Title', link: '/online'),
        preview: MManga(
          name: 'Title',
          chapters: [MChapter(name: 'Chapter 1', url: '/online/1')],
        ),
        destinationSource: Source(id: 2, name: 'New', lang: 'en')
          ..itemType = ItemType.novel,
      ),
    );

    // Left local, the readers would look for files its chapters don't have.
    final title = mangaRepository.getById(local);
    expect((title.source, title.isLocalArchive), ('New', false));
    expect(chapterRepository.getAllByMangaId(local).single.isRead, isTrue);
    // Undated, it would never reach the other devices.
    final line = historyRepository.getAllByMangaId(local).single;
    expect((line.date, line.updatedAt! > 0), ('1000', true));
  });

  testWidgets('a cover the scan found gives way to the source\'s', (
    tester,
  ) async {
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (_, r, _) {
            ref = r;
            return const SizedBox();
          },
        ),
      ),
    );

    Future<Manga> migrated(String? stamp, {String? cover}) async {
      late int local;
      app.isar.writeTxnSync(() {
        local = _title('covers-$stamp-$cover', favorite: true);
        app.isar.mangas.putSync(
          app.isar.mangas.getSync(local)!
            ..isLocalArchive = true
            ..customCoverImage = [1, 2, 3]
            ..coverStamp = stamp,
        );
        _chapter(local, 1);
      });
      final link = '/online-$stamp-$cover';
      await tester.runAsync(
        () => migrateLibraryItem(
          ref: ref,
          oldManga: mangaRepository.getById(local),
          selectedManga: MManga(name: 'Title', link: link, imageUrl: cover),
          preview: MManga(
            name: 'Title',
            imageUrl: cover,
            chapters: [MChapter(name: 'Chapter 1', url: '$link/1')],
          ),
          destinationSource: Source(id: 2, name: 'New', lang: 'en')
            ..itemType = ItemType.novel,
        ),
      );
      return mangaRepository.getById(local);
    }

    const cover = 'https://example.test/cover.jpg';
    expect((await migrated('derived', cover: cover)).customCoverImage, isNull);
    // Chosen in the app, or with nothing to put in its place, it stays.
    expect((await migrated(null, cover: cover)).customCoverImage, [1, 2, 3]);
    expect((await migrated('derived')).customCoverImage, [1, 2, 3]);
  });
}
