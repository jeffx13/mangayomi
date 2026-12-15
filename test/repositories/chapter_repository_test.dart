import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';

void main() {
  late Directory directory;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      await Isar.initializeIsarCore(download: true);
    } finally {
      HttpOverrides.global = overrides;
    }
  });

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('chapter_repository');
    isar = await Isar.open(
      [MangaSchema, ChapterSchema],
      directory: directory.path,
      name: 'chapter_repository_${directory.path.hashCode}',
    );
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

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

  // With no mark at all, a sync would take it for a chapter this device only
  // lists, and bring the bookmark back from another.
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
