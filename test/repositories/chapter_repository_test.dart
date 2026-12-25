import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';

import '../support/test_db.dart';
import '../support/titles.dart';

void main() {
  setUp(openTestDb);

  test('a bookmark and the progress read meanwhile keep each other', () async {
    final id = isar.writeTxnSync(
      () => isar.chapters.putSync(Chapter(mangaId: 1, name: 'Chapter 1')),
    );
    // The copies an open reader and its chapter list each hold.
    final readers = isar.chapters.getSync(id)!;

    await chapterRepository.setBookmarked(id, true);
    await chapterRepository.saveProgress(readers..lastPageRead = '7');
    expect(isar.chapters.getSync(id)!.isBookmarked, isTrue);

    await chapterRepository.setBookmarked(id, false);
    final stored = isar.chapters.getSync(id)!;
    expect(stored.isBookmarked, isFalse);
    expect(stored.lastPageRead, '7');
  });

  test('progress leaves what a refresh changed meanwhile', () async {
    final id = isar.writeTxnSync(
      () => isar.chapters.putSync(Chapter(mangaId: 1, name: 'Episode 2')),
    );
    final readers = isar.chapters.getSync(id)!;
    isar.writeTxnSync(
      () => isar.chapters.putSync(
        isar.chapters.getSync(id)!
          ..name = '第2期上'
          ..place = 1,
      ),
    );
    await chapterRepository.saveProgress(readers..lastPageRead = '7');
    final stored = isar.chapters.getSync(id)!;
    expect((stored.name, stored.place, stored.lastPageRead), ('第2期上', 1, '7'));
  });

  test('the spot within a page leaves progress undated, and goes with '
      'progress from elsewhere', () async {
    final id = isar.writeTxnSync(
      () => isar.chapters.putSync(
        Chapter(mangaId: 1, name: 'Chapter 1', lastPageRead: '3', updatedAt: 7),
      ),
    );

    // Another page than the one stored: not noted.
    await chapterRepository.saveSpot(id, 0.5, onPage: (read) => read == '6');
    expect(isar.chapters.getSync(id)!.spotToResume(), isNull);

    await chapterRepository.saveSpot(id, 0.5, onPage: (read) => read == '3');
    var stored = isar.chapters.getSync(id)!;
    expect((stored.spotToResume(), stored.updatedAt), (0.5, 7));

    await chapterRepository.saveProgress(stored..updatedAt = 8);
    expect(isar.chapters.getSync(id)!.spotToResume(), isNull);
  });

  // With no mark at all, a sync would take it for a chapter this device only
  // lists, and bring the bookmark back from another.
  test('one chapter in place of another changes the size of a title', () {
    final title = testManga(id: 1);
    int add(String name) => isar.writeTxnSync(() {
      isar.mangas.putSync(title);
      return isar.chapters.putSync(
        Chapter(mangaId: 1, name: name)..manga.value = title,
      );
    });
    final (first, second) = (add('Chapter 1'), add('Chapter 2'));
    expect(chapterRepository.sizeOf(1), (2, second));
    isar.writeTxnSync(() => isar.chapters.deleteSync(first));
    final third = add('Chapter 3');
    expect(chapterRepository.sizeOf(1), (2, third));
    expect(chapterRepository.sizeOf(2), (0, null));
  });

  test('a bookmark taken off a chapter never opened leaves a mark', () async {
    final id = isar.writeTxnSync(
      () => isar.chapters.putSync(Chapter(mangaId: 1, name: 'Chapter 1')),
    );
    await chapterRepository.setBookmarked(id, true);
    expect(isar.chapters.getSync(id)!.lastPageRead, '');
    await chapterRepository.setBookmarked(id, false);
    expect(isar.chapters.getSync(id)!.lastPageRead, '1');
  });
}
