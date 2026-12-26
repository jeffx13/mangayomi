import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/kotatsu_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore_invalidation.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/restore_repository.dart';

class KotatsuRestoreService {
  const KotatsuRestoreService._();

  static Future<void> restore(Ref ref, Archive archive) async {
    final backup = parseKotatsuBackup(archive);
    // Stamped on every row written, as the other restores do.
    final now = DateTime.now().millisecondsSinceEpoch;
    await restoreRepository.run(() {
      // It holds manga alone, and knows nothing of the other kinds.
      restoreRepository.clearKindsSync({
        if (backup.mangas.isNotEmpty) ItemType.manga,
      });

      final categoryIdMap = <int, int>{};
      for (final category in backup.categories) {
        final restoredId = categoryRepository.putSync(
          Category(
            name: category.name,
            forItemType: ItemType.manga,
            pos: category.position,
            hide: category.hidden,
            updatedAt: now,
          ),
        );
        final sourceId = category.sourceId;
        if (sourceId != null) categoryIdMap[sourceId] = restoredId;
      }

      for (final favourite in backup.mangas) {
        final tempManga = favourite.manga;
        final manga = Manga(
          source: tempManga["source"],
          author: tempManga["author"],
          artist: null,
          genre:
              (tempManga["tags"] as List?)
                  ?.map((t) => t["title"] as String)
                  .toList() ??
              [],
          imageUrl: tempManga["large_cover_url"] ?? tempManga["cover_url"],
          lang: 'en',
          link: tempManga["url"],
          name: tempManga["title"],
          status: _status(tempManga["state"] as String?),
          description: null,
          categories: remapKotatsuCategoryIds(favourite, categoryIdMap),
          itemType: ItemType.manga,
          favorite: true,
          dateAdded: favourite.addedAt ?? now,
          lastRead: favourite.readAt ?? 0,
          sourceId: null,
          updatedAt: now,
        );
        mangaRepository.putSync(manga);
      }
    });
    // The other kinds' unsent deletions stay to be sent.
    invalidateCommonRestoreState(ref, clearPendingChanges: false);
  }

  /// Kotatsu's name for a title's state.
  static Status _status(String? state) => switch (state?.toUpperCase()) {
    'ONGOING' => Status.ongoing,
    'FINISHED' => Status.completed,
    'ABANDONED' => Status.canceled,
    'PAUSED' => Status.onHiatus,
    _ => Status.unknown,
  };
}
