import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/history_repository.dart';

import '../support/test_db.dart';
import '../support/titles.dart';

void main() {
  late Manga title;
  late Chapter chapter;

  setUp(() async {
    await openTestDb();
    title = testManga(id: 1);
    chapter = Chapter(id: 1, mangaId: 1, name: 'Chapter 1');
    isar.writeTxnSync(() {
      isar.mangas.putSync(title);
      isar.chapters.putSync(chapter..manga.value = title);
      chapter.manga.saveSync();
    });
  });

  test('two that read a title at once make one row of it', () async {
    await Future.wait([
      historyRepository.readNow(title, chapter, seconds: 40),
      historyRepository.readNow(title, chapter, seconds: 2),
    ]);
    final row = isar.historys.where().findAllSync().single;
    row.chapter.loadSync();
    expect((row.readingTimeSeconds, row.chapter.value?.id), (42, 1));
    expect(isar.mangas.getSync(1)!.lastRead, int.parse(row.date!));
  });

  test('a line read since it was removed stays', () async {
    await historyRepository.readNow(title, chapter);
    final row = isar.historys.where().findAllSync().single.id!;
    final asOf = historyRepository.datesOf([row]);
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await historyRepository.readNow(title, chapter);
    expect(await historyRepository.deleteUnchanged(asOf), [row]);
    expect(isar.historys.countSync(), 1);
    await historyRepository.deleteUnchanged(historyRepository.datesOf([row]));
    expect(isar.historys.countSync(), 0);
  });

  test('a title taken off Continue is back once read again', () async {
    await historyRepository.readNow(title, chapter);
    await historyRepository.setOffContinue(1, true);
    expect(isar.historys.where().findAllSync().single.offContinue, isTrue);
    await historyRepository.readNow(title, chapter);
    expect(isar.historys.where().findAllSync().single.offContinue, isFalse);
  });

  test('time alone keeps the date', () async {
    await historyRepository.addTime(1, 20);
    expect(isar.historys.countSync(), 0);

    await historyRepository.readNow(title, chapter, seconds: 40);
    final read = isar.historys.where().findAllSync().single;
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await historyRepository.addTime(1, 20);
    final row = isar.historys.where().findAllSync().single;
    expect(
      (row.readingTimeSeconds, row.date, row.updatedAt),
      (60, read.date, read.updatedAt),
    );
  });

  test('nothing of it comes after a restore that was asked for next', () async {
    final read = historyRepository.readNow(title, chapter, seconds: 40);
    await historyRepository.writeTransaction(() {
      isar.historys.clearSync();
      isar.mangas.clearSync();
    });
    await read;
    expect(isar.historys.countSync(), 0);

    // Its title is gone.
    await historyRepository.readNow(title, chapter, seconds: 40);
    expect((isar.historys.countSync(), isar.mangas.countSync()), (0, 0));
  });
}
