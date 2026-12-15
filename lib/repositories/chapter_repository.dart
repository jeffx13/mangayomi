import 'dart:async';
import 'dart:io';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/chapter_consolidation.dart';

class ChapterRepository {
  Chapter getById(int id) => isar.chapters.getSync(id)!;

  Future<Chapter?> findById(int id) => isar.chapters.get(id);

  Chapter? findByIdSync(int id) => isar.chapters.getSync(id);

  Chapter? findByMangaIdAndName(int? mangaId, String? name) => isar.chapters
      .where()
      .mangaIdEqualToAnyIsRead(mangaId)
      .filter()
      .nameEqualTo(name)
      .findFirstSync();

  Future<Chapter?> findByMangaIdAndNameAsync(int? mangaId, String? name) => isar
      .chapters
      .filter()
      .mangaIdEqualTo(mangaId)
      .nameEqualTo(name)
      .findFirst();

  List<Chapter> getAll() => isar.chapters.filter().idIsNotNull().findAllSync();

  /// The titles with a chapter marked read.
  Set<int> mangaIdsWithReadChapters() => isar.chapters
      .filter()
      .isReadEqualTo(true)
      .mangaIdProperty()
      .findAllSync()
      .nonNulls
      .toSet();

  List<Chapter> getChangedSince(int since) => isar.chapters
      .where()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  Chapter? getByClientId(int clientId) =>
      isar.chapters.where().clientIdEqualTo(clientId).findFirstSync();

  Chapter? findByUrlAndMangaId(String url, int mangaId) => isar.chapters
      .where()
      .mangaIdEqualToAnyIsRead(mangaId)
      .filter()
      .urlEqualTo(url)
      .findFirstSync();

  Future<List<Chapter>> getAllByMangaIds(Iterable<int?> mangaIds) => isar
      .chapters
      .filter()
      .anyOf(mangaIds, (q, id) => q.mangaIdEqualTo(id))
      .findAll();

  List<Chapter?> getAllByIds(List<int> ids) => isar.chapters.getAllSync(ids);

  List<Chapter> getAllByMangaId(int? mangaId) => mangaId == null
      ? const []
      : isar.chapters.where().mangaIdEqualToAnyIsRead(mangaId).findAllSync();

  List<int> idsByMangaId(int? mangaId) => mangaId == null
      ? const []
      : isar.chapters
            .where()
            .mangaIdEqualToAnyIsRead(mangaId)
            .idProperty()
            .findAllSync();

  int countReadByMangaId(int? mangaId) => mangaId == null
      ? 0
      : isar.chapters.where().mangaIdIsReadEqualTo(mangaId, true).countSync();

  Chapter? findLatestByMangaId(int? mangaId) => mangaId == null
      ? null
      : isar.chapters
            .where()
            .mangaIdEqualToAnyIsRead(mangaId)
            .sortByDateUploadDesc()
            .findFirstSync();

  int countByMangaId(int? mangaId) => mangaId == null
      ? 0
      : isar.chapters.where().mangaIdEqualToAnyIsRead(mangaId).countSync();

  Future<int> countByMangaIdAsync(int? mangaId) => mangaId == null
      ? Future.value(0)
      : isar.chapters.where().mangaIdEqualToAnyIsRead(mangaId).count();

  Future<int> countUnreadByMangaId(int? mangaId) => mangaId == null
      ? Future.value(0)
      : isar.chapters.where().mangaIdIsReadEqualTo(mangaId, false).count();

  Future<int> countByFavoriteItemType(ItemType itemType) => isar.chapters
      .filter()
      .manga((q) => q.favoriteEqualTo(true).itemTypeEqualTo(itemType))
      .count();

  Future<int> countReadByFavoriteItemType(ItemType itemType) => isar.chapters
      .filter()
      .manga((q) => q.favoriteEqualTo(true).itemTypeEqualTo(itemType))
      .isReadEqualTo(true)
      .count();

  int countByMangaIds(List<int> mangaIds) => isar.chapters
      .filter()
      .anyOf(mangaIds, (q, id) => q.mangaIdEqualTo(id))
      .countSync();

  // Composite-index where() lookup: every chapter for a manga, any isRead value.
  List<Chapter> getAllByMangaIdIndex(int? mangaId) =>
      isar.chapters.where().mangaIdEqualToAnyIsRead(mangaId).findAllSync();

  /// Emits when a chapter of [mangaIds] is marked read or unread.
  Stream<void> watchReadChangesOf(List<int> mangaIds) => isar.chapters
      .filter()
      .anyOf(mangaIds, (q, int id) => q.mangaIdEqualTo(id))
      .isReadEqualTo(true)
      .watchLazy();

  Stream<List<Chapter>> watchByMangaId(int mangaId) => isar.chapters
      .where()
      .mangaIdEqualToAnyIsRead(mangaId)
      .watch(fireImmediately: true);

  // Stamps updatedAt for callers that just want to persist a mutated Chapter
  // they already hold, without setting the timestamp themselves.
  Future<void> save(Chapter chapter) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      chapter.updatedAt = DateTime.now().millisecondsSinceEpoch;
      isar.chapters.putSync(chapter);
    });
  });

  /// Bookmarks the chapter [id], or not, on the row as stored: a list's copy
  /// may predate the progress read since, which saving it whole would undo.
  Future<void> setBookmarked(int id, bool bookmarked) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      final stored = isar.chapters.getSync(id);
      if (stored == null) return;
      isar.chapters.putSync(
        stored
          ..isBookmarked = bookmarked
          ..updatedAt = DateTime.now().millisecondsSinceEpoch,
      );
    });
  });

  /// Stores the progress of a reader's or the player's own copy of a chapter,
  /// keeping a bookmark set in a list since that copy was loaded.
  Future<void> saveProgress(Chapter chapter) =>
      writeTransaction(() => putProgressSync(chapter));

  /// [saveProgress] within the caller's transaction.
  void putProgressSync(Chapter chapter) {
    final stored = chapter.id == null ? null : findByIdSync(chapter.id!);
    if (stored != null) chapter.isBookmarked = stored.isBookmarked;
    isar.chapters.putSync(chapter);
  }

  Future<void> putAll(List<Chapter> chapters) => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.chapters.putAllSync(chapters)),
  );

  // Same transaction as putAll, plus the parent Manga, so watchers of titles
  // (the library's unread counts) see the change. Uses the stored title: the
  // caller's copy may predate a sync or the reader, whose changes it undid.
  Future<void> putAllWithManga(List<Chapter> chapters, Manga manga) =>
      dbWriteQueue.run(() {
        isar.writeTxnSync(() {
          isar.chapters.putAllSync(chapters);
          final stored = manga.id == null
              ? null
              : isar.mangas.getSync(manga.id!);
          isar.mangas.putSync(stored ?? manga);
        });
      });

  Future<void> deleteAll(List<int> ids) => dbWriteQueue.run(
    () => isar.writeTxnSync(() {
      for (final id in ids) {
        final clientId = isar.chapters.getSync(id)?.clientId;
        isar.chapters.deleteSync(id);
        _recordRemoval(id, clientId);
      }
    }),
  );

  // Publishes a consolidation's aliases and records the chapters it dropped
  // (id to clientId) for sync, once its catalog transaction has committed.
  void afterConsolidation(Map<int, Chapter> canonical, Map<int, int?> removed) {
    publishAliases(canonical);
    if (removed.isEmpty) return;
    isar.writeTxnSync(() {
      for (final e in removed.entries) {
        _recordRemoval(e.key, e.value);
      }
    });
  }

  void _recordRemoval(int id, int? clientId) =>
      changedPartRepository.recordIfConnected(
        ActionType.removeChapter,
        id,
        '{}',
        false,
        clientId: clientId,
      );

  // Sync primitives below are for callers already inside a write transaction
  // opened by transaction()/writeTransaction() — they don't queue on their own.

  void deleteSync(int id) => isar.chapters.deleteSync(id);

  int putSync(Chapter chapter) => isar.chapters.putSync(chapter);

  void putAllSync(List<Chapter> chapters) => isar.chapters.putAllSync(chapters);

  void clearSync() {
    clearChapterAliases(isar);
    isar.chapters.clearSync();
  }

  Chapter resolveForReading(Chapter chapter) {
    final current = isar.chapters.getSync(
      resolveChapterAlias(isar, chapter.id!),
    );
    return current != null && current.mangaId == chapter.mangaId
        ? current
        : chapter;
  }

  void Function() retainForReading(Chapter chapter) =>
      retainReadingChapter(isar, chapter.id!);

  void publishAliases(Map<int, Chapter> canonical) =>
      publishChapterAliases(isar, canonical);

  Future<int> putAsync(Chapter chapter) => isar.chapters.put(chapter);

  Future<void> putAllAsync(List<Chapter> chapters) =>
      isar.chapters.putAll(chapters);

  // Part of the caller's existing catalog transaction; never opens another one.
  Future<ChapterConsolidation> consolidateDuplicatesAsync(
    List<Chapter> chapters, {
    required String mangaName,
    required int now,
    required bool Function(int) isScheduled,
    Future<List<Directory>> Function(Chapter, {Settings? settings})?
    resolveDirectories,
  }) => consolidateChapterDuplicates(
    isar,
    chapters,
    mangaName: mangaName,
    now: now,
    isScheduled: isScheduled,
    resolveDirectories: resolveDirectories,
  );

  // Escape hatch for chapter-rooted transactions too specific to name
  // (linking a fresh batch to their manga, page-index + sibling-chapter
  // combined writes, etc.) — still queued through dbWriteQueue, just without
  // inventing a one-call-site method for each shape.
  Future<T> transaction<T>(FutureOr<T> Function() body) =>
      dbWriteQueue.run(body);

  // Same, but opens the write transaction too, so callers never touch isar.
  Future<T> writeTransaction<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnSync(body));

  Future<T> writeTransactionAsync<T>(Future<T> Function() body) =>
      dbWriteQueue.run(() => isar.writeTxn(body));
}

final chapterRepository = ChapterRepository();
