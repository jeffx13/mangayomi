import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

void main() {
  test('marking titles read can be taken back, places included', () async {
    await Isar.initializeIsarCore(download: true);
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = await Directory.systemTemp.createTemp('mark-all-');
    final db = await StorageProvider().initDB(dir.path);
    app.isar = db;
    addTearDown(() async {
      await db.close(deleteFromDisk: true);
      await dir.delete(recursive: true);
    });
    final manga = Manga(
      id: 1,
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'en',
      link: '/series',
      name: 'Series',
      status: Status.ongoing,
      description: '',
      sourceId: null,
      favorite: true,
    );
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      for (final chapter in [
        Chapter(id: 1, mangaId: 1, name: 'Chapter 1')
          ..isRead = true
          ..lastPageRead = '9',
        Chapter(id: 2, mangaId: 1, name: 'Chapter 2')
          ..lastPageRead = '5'
          ..position = 'place',
        Chapter(id: 3, mangaId: 1, name: 'Chapter 3'),
      ]) {
        db.chapters.putSync(chapter..manga.value = manga);
      }
    });
    List<(bool?, String?, String?)> marks() => [
      for (final c in db.chapters.getAllSync([1, 2]))
        (c!.isRead, c.lastPageRead, c.position),
    ];
    final before = marks();
    final container = ProviderContainer();
    addTearDown(container.dispose);

    for (final read in [true, false]) {
      final undo = container
          .read(
            mangasSetIsReadStateProvider(
              mangaIds: {1},
              markAsRead: read,
            ).notifier,
          )
          .set();
      await dbWriteQueue.run(() {});
      expect([for (final (isRead, _, _) in marks()) isRead], [read, read]);
      await undo();
      expect(marks(), before);
      // Never opened, but marked and unmarked: without a mark of that a sync
      // would keep it read.
      final untouched = db.chapters.getSync(3)!;
      expect((untouched.isRead, untouched.lastPageRead), (false, '1'));
    }
  });
}
