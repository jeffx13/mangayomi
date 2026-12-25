import 'dart:async';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/manga_repository.dart';

class HistoryRepository {
  History? findByMangaId(int mangaId) =>
      isar.historys.where().mangaIdEqualTo(mangaId).findFirstSync();

  Stream<void> watchLazy() => dbWriteQueue.heard(isar.historys.watchLazy());

  List<History> newestByItemType(ItemType itemType, int count) => isar.historys
      .filter()
      .chapter((q) => q.manga((q) => q.itemTypeEqualTo(itemType)))
      .sortByDateDesc()
      .limit(count)
      .findAllSync();

  /// [search] is part of a title's name.
  List<History> page(
    ItemType itemType, {
    String search = '',
    required int offset,
    required int limit,
  }) => isar.historys
      .filter()
      .chapter(
        (q) => q.manga(
          (q) => q
              .itemTypeEqualTo(itemType)
              .optional(search.isNotEmpty, (q) => q.namedLike(search)),
        ),
      )
      .sortByDateDesc()
      .offset(offset)
      .limit(limit)
      .findAllSync();

  Set<int> mangaIdsByItemType(ItemType itemType) => isar.historys
      .filter()
      .chapter((q) => q.manga((q) => q.itemTypeEqualTo(itemType)))
      .mangaIdProperty()
      .findAllSync()
      .nonNulls
      .toSet();

  Stream<void> watchLazyByMangaId(int mangaId) => dbWriteQueue.heard(
    isar.historys.where().mangaIdEqualTo(mangaId).watchLazy(),
  );

  bool isEmptyForManga(int? mangaId) => mangaId == null
      ? true
      : isar.historys.where().mangaIdEqualTo(mangaId).isEmptySync();

  History? findFirstByMangaId(int? mangaId) => mangaId == null
      ? null
      : isar.historys.where().mangaIdEqualTo(mangaId).findFirstSync();

  List<History> findAllByMangaId(int mangaId) =>
      isar.historys.where().mangaIdEqualTo(mangaId).findAllSync();

  /// The newest row, of [itemType] when given, outside [removedFolders].
  History? getLatestHistory([
    ItemType? itemType,
    Set<String> removedFolders = const {},
  ]) => isar.historys
      .filter()
      .chapterIdIsNotNull()
      .optional(
        itemType != null,
        (q) => q.group(
          (q) => q
              .itemTypeEqualTo(itemType!)
              .or()
              .chapter((q) => q.manga((q) => q.itemTypeEqualTo(itemType))),
        ),
      )
      .optional(
        removedFolders.isNotEmpty,
        (q) => q.chapter(
          (q) => q.manga((q) => q.outsideRemovedFolders(removedFolders)),
        ),
      )
      .sortByDateDesc()
      .findFirstSync();

  Future<History?> findByChapterIdAsync(int chapterId) =>
      isar.historys.where().chapterIdEqualTo(chapterId).findFirst();

  List<History> getAll() => isar.historys.filter().idIsNotNull().findAllSync();

  List<History> getChangedSince(int since) => isar.historys
      .where()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  History? getByClientId(int clientId) =>
      isar.historys.where().clientIdEqualTo(clientId).findFirstSync();

  Stream<List<History>> watchByItemType(ItemType itemType) => isar.historys
      .filter()
      .idIsNotNull()
      .and()
      .chapter((q) => q.manga((q) => q.itemTypeEqualTo(itemType)))
      .live();

  Stream<List<History>> watchByItemTypeAndSearch(
    ItemType itemType,
    String search,
  ) => isar.historys
      .filter()
      .chapter(
        (q) =>
            q.manga((q) => q.itemTypeEqualTo(itemType).and().namedLike(search)),
      )
      .live();

  Future<List<Id>> getIdsByItemType(ItemType itemType) => isar.historys
      .filter()
      .chapter((q) => q.manga((q) => q.itemTypeEqualTo(itemType)))
      .idProperty()
      .findAll();

  /// With [inLibrary], only the time of titles in the library.
  Future<List<int?>> getReadingTimesByItemType(
    ItemType itemType, {
    bool inLibrary = false,
  }) => isar.historys
      .filter()
      .itemTypeEqualTo(itemType)
      .optional(
        inLibrary,
        (q) => q.chapter((q) => q.manga((q) => q.favoriteEqualTo(true))),
      )
      .readingTimeSecondsProperty()
      .findAll();

  List<History> getAllByMangaId(int? mangaId) => mangaId == null
      ? const []
      : isar.historys.where().mangaIdEqualTo(mangaId).findAllSync();

  int countByMangaIds(List<int> mangaIds) => isar.historys
      .filter()
      .anyOf(mangaIds, (q, id) => q.mangaIdEqualTo(id))
      .countSync();

  List<History> getAllByMangaIdSortedByDate(int? mangaId) =>
      isar.historys.filter().mangaIdEqualTo(mangaId).sortByDate().findAllSync();

  /// [manga] is read or heard now, at [chapter], for [seconds] more. In one
  /// write, so that none comes in between: two at once made two rows. A title
  /// deleted meanwhile stays deleted.
  Future<void> readNow(Manga manga, Chapter chapter, {int seconds = 0}) =>
      writeTransaction(() {
        final now = DateTime.now().millisecondsSinceEpoch;
        if (!mangaRepository.markReadSync(manga.id!, now)) return;
        final history =
            findFirstByMangaId(manga.id) ??
            History(
              mangaId: manga.id,
              itemType: manga.itemType,
              chapterId: chapter.id,
              date: '$now',
            );
        history
          ..chapterId = chapter.id
          ..chapter.value = chapter
          ..date = '$now'
          ..updatedAt = now;
        if (seconds > 0) {
          history.readingTimeSeconds =
              (history.readingTimeSeconds ?? 0) + seconds;
        }
        isar.historys.putSync(history);
        history.chapter.saveSync();
      });

  /// [seconds] more with a title, of which its row keeps the date.
  Future<void> addTime(int mangaId, int seconds) => writeTransaction(() {
    final history = findFirstByMangaId(mangaId);
    if (history == null || seconds <= 0) return;
    isar.historys.putSync(
      history..readingTimeSeconds = (history.readingTimeSeconds ?? 0) + seconds,
    );
  });

  Future<void> deleteAll(List<int> ids) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      for (final id in ids) {
        final clientId = isar.historys.getSync(id)?.clientId;
        isar.historys.deleteSync(id);
        changedPartRepository.recordRemoval(
          ActionType.removeHistory,
          id,
          clientId,
        );
      }
    });
  });

  Future<void> delete(int id) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      final clientId = isar.historys.getSync(id)?.clientId;
      isar.historys.deleteSync(id);
      changedPartRepository.recordRemoval(
        ActionType.removeHistory,
        id,
        clientId,
      );
    });
  });

  // For callers already inside a write transaction: these don't queue.

  void deleteSync(int id) => isar.historys.deleteSync(id);

  void putSync(History history) => isar.historys.putSync(history);

  void putAllSync(List<History> histories) =>
      isar.historys.putAllSync(histories);

  void clearSync() => isar.historys.clearSync();

  /// Within the caller's write transaction.
  Future<void> moveChapterAsync(int from, Chapter to) async {
    for (final history
        in await isar.historys.where().chapterIdEqualTo(from).findAll()) {
      history
        ..chapterId = to.id
        ..chapter.value = to
        ..updatedAt = DateTime.now().millisecondsSinceEpoch;
      await isar.historys.put(history);
      await history.chapter.save();
    }
  }

  // For transactions too specific to name.
  Future<T> transaction<T>(FutureOr<T> Function() body) =>
      dbWriteQueue.run(body);

  // Same, but opens the write transaction too, so callers never touch isar.
  Future<T> writeTransaction<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnSync(body));

  Future<T> writeTransactionAsync<T>(Future<T> Function() body) =>
      dbWriteQueue.run(() => isar.writeTxn(body));
}

final historyRepository = HistoryRepository();
