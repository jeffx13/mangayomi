import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';

import '../../support/test_db.dart';
import '../../support/titles.dart';

void main() {
  setUp(openTestDb);

  /// A reader of a chapter left on its page 3.
  (ReaderController, int) open() {
    final chapter = Chapter(
      mangaId: 1,
      name: 'Chapter 1',
      lastPageRead: '3',
      updatedAt: 100,
    )..manga.value = isar.mangas.getSync(1);
    final id = isar.writeTxnSync(() => isar.chapters.putSync(chapter));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final reader = container.read(
      readerControllerProvider(chapter: isar.chapters.getSync(id)!).notifier,
    );
    return (reader, id);
  }

  final pages = List.filled(20, null);

  Future<(String?, int?)> stored(int id) async {
    await dbWriteQueue.run(() {});
    final chapter = isar.chapters.getSync(id)!;
    return (chapter.lastPageRead, chapter.updatedAt);
  }

  test('leaving without turning a page keeps what another device read '
      'meanwhile', () async {
    final (reader, id) = open();
    isar.writeTxnSync(
      () => isar.chapters.putSync(
        isar.chapters.getSync(id)!
          ..lastPageRead = '10'
          ..updatedAt = 200,
      ),
    );

    reader.setPageIndex(2, true, pages);

    expect(await stored(id), ('10', 200));
  });

  test('a page turned is saved', () async {
    final (reader, id) = open();

    reader.setPageIndex(3, true, pages);

    final (page, updatedAt) = await stored(id);
    expect(page, '4');
    expect(updatedAt, greaterThan(100));
  });

  test(
    'a chapter read to its end waits to be deleted, once that is on',
    () async {
      isar.writeTxnSync(() {
        final title = testManga(id: 1);
        isar.mangas.putSync(title);
        isar.settings.putSync(Settings()..deleteDownloadAfterReading = true);
      });
      addTearDown(() => PendingDownloadDeletions.flush((_) async {}));
      final (reader, id) = open();

      reader.setPageIndex(19, true, pages);
      await stored(id);

      expect(PendingDownloadDeletions.chapters.map((c) => c.id), [id]);
    },
  );
}
