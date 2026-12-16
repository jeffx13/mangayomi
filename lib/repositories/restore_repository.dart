import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/chapter_consolidation.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

// Restore's transactions are large, restore-specific bulk operations (clear +
// replace/merge across mangas, chapters, categories, settings, etc.) that
// don't fit the per-aggregate repositories' intent-named methods - each
// restore path needs its own bespoke logic, not a generic "save" or "putAll".
// This just gives restore its own queued write path, consistent with the
// rest of the app, without forcing that logic into the wrong repository.
class RestoreRepository {
  Future<T> run<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnSync<T>(body));

  /// Inside [run]: deletes the titles of [kinds] with their chapters, history,
  /// updates, trackers' links, download records and the kinds' categories.
  /// Local books are kept, whole; only the deleted categories leave their
  /// lists. Other kinds are not touched.
  void clearKindsSync(Set<ItemType> kinds) {
    for (final kind in kinds) {
      final ids = isar.mangas
          .filter()
          .itemTypeEqualTo(kind)
          .not()
          .isLocalArchiveEqualTo(true)
          .idProperty()
          .findAllSync();
      final chapterIds = [
        for (final id in ids)
          ...isar.chapters
              .where()
              .mangaIdEqualToAnyIsRead(id)
              .idProperty()
              .findAllSync(),
      ];
      isar.downloads.deleteAllSync(chapterIds);
      isar.chapters.deleteAllSync(chapterIds);
      for (final id in ids) {
        isar.historys.where().mangaIdEqualTo(id).deleteAllSync();
        isar.updates.where().mangaIdEqualTo(id).deleteAllSync();
        isar.tracks.where().mangaIdEqualToAnyItemType(id).deleteAllSync();
      }
      isar.mangas.deleteAllSync(ids);

      final gone = isar.categorys
          .filter()
          .forItemTypeEqualTo(kind)
          .idProperty()
          .findAllSync()
          .whereType<int>()
          .toSet();
      isar.categorys.deleteAllSync(gone.toList());
      final kept = isar.mangas
          .filter()
          .itemTypeEqualTo(kind)
          .categoriesIsNotEmpty()
          .findAllSync();
      for (final manga in kept) {
        manga.categories = manga.categories!
            .where((id) => !gone.contains(id))
            .toList();
      }
      isar.mangas.putAllSync(kept);
    }
    clearChapterAliases(isar);
  }
}

final restoreRepository = RestoreRepository();
