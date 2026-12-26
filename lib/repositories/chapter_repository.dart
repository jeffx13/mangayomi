import 'dart:async';
import 'dart:io';

import 'package:collection/collection.dart';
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

  // By the link, not the index: Isar reads on through all that follows in it,
  // fifty times the work.
  static QueryBuilder<Chapter, Chapter, QAfterWhereClause> _of(int mangaId) =>
      // ignore: invalid_use_of_protected_member
      QueryBuilder.apply(
        isar.chapters.where(),
        (query) => query.addWhereClause(
          LinkWhereClause(
            linkCollection: r'Manga',
            linkName: r'chapters',
            id: mangaId,
          ),
        ),
      );

  Chapter? findByMangaIdAndName(int? mangaId, String? name) => mangaId == null
      ? null
      : _of(mangaId).filter().nameEqualTo(name).findFirstSync();

  List<Chapter> getAll() => isar.chapters.filter().idIsNotNull().findAllSync();

  Set<int> mangaIdsWithReadChapters() => isar.chapters
      .filter()
      .isReadEqualTo(true)
      .mangaIdProperty()
      .findAllSync()
      .nonNulls
      .toSet();

  /// The titles with a chapter not marked read, in one pass over the index.
  Future<Set<int>> mangaIdsWithUnreadChapters() async =>
      (await isar.chapters
              .where()
              .isReadNotEqualTo(true)
              .distinctByMangaId()
              .mangaIdProperty()
              .findAll())
          .nonNulls
          .toSet();

  List<Chapter> getChangedSince(int since) => isar.chapters
      .where()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  Chapter? getByClientId(int clientId) =>
      isar.chapters.where().clientIdEqualTo(clientId).findFirstSync();

  Future<List<Chapter>> getAllByMangaIds(Iterable<int?> mangaIds) => isar
      .chapters
      .filter()
      .anyOf(mangaIds, (q, id) => q.mangaIdEqualTo(id))
      .findAll();

  List<Chapter?> getAllByIds(List<int> ids) => isar.chapters.getAllSync(ids);

  Future<List<Chapter?>> findAllByIdsAsync(List<int> ids) =>
      isar.chapters.getAll(ids);

  List<Chapter> getAllByMangaId(int? mangaId) =>
      mangaId == null ? const [] : _of(mangaId).findAllSync();

  /// The dates of a title's chapters, without reading the chapters.
  List<String?> datesOf(int mangaId) =>
      _of(mangaId).dateUploadProperty().findAllSync();

  /// Up to [count] chapters of a title that have a date, the latest first.
  List<Chapter> datedLast(int mangaId, int count) =>
      _of(mangaId)
          .filter()
          .dateUploadIsNotEmpty()
          .sortByDateUploadDesc()
          .limit(count)
          .findAllSync();

  List<int> idsByMangaId(int? mangaId) =>
      mangaId == null ? const [] : _of(mangaId).idProperty().findAllSync();

  /// Without a trailer's.
  Set<int> countedIdsOf(int? mangaId) => mangaId == null
      ? const {}
      : _of(mangaId)
            .filter()
            .not()
            .isTrailerEqualTo(true)
            .idProperty()
            .findAllSync()
            .toSet();

  int countReadByMangaId(int? mangaId) => mangaId == null
      ? 0
      : _of(mangaId)
            .filter()
            .isReadEqualTo(true)
            .not()
            .isTrailerEqualTo(true)
            .countSync();

  /// Without a trailer's, as progress goes by.
  int countedByMangaId(int? mangaId) => mangaId == null
      ? 0
      : _of(mangaId).filter().not().isTrailerEqualTo(true).countSync();

  int countByMangaId(int? mangaId) =>
      mangaId == null ? 0 : _of(mangaId).countSync();

  Future<int> countedByMangaIdAsync(int? mangaId) => mangaId == null
      ? Future.value(0)
      : _of(mangaId).filter().not().isTrailerEqualTo(true).count();

  Future<int> countUnreadByMangaId(int? mangaId) => mangaId == null
      ? Future.value(0)
      : _of(mangaId)
            .filter()
            .not()
            .isReadEqualTo(true)
            .not()
            .isTrailerEqualTo(true)
            .count();

  int unreadOf(int mangaId, {List<String> without = const []}) =>
      _of(mangaId)
          .filter()
          .not()
          .isReadEqualTo(true)
          .not()
          .isTrailerEqualTo(true)
          .optional(
            without.isNotEmpty,
            (q) =>
                q.not().anyOf(without, (q, group) => q.scanlatorEqualTo(group)),
          )
          .countSync();

  Future<int> countByFavoriteItemType(ItemType itemType) => isar.chapters
      .filter()
      .manga((q) => q.favoriteEqualTo(true).itemTypeEqualTo(itemType))
      .not()
      .isTrailerEqualTo(true)
      .count();

  Future<int> countReadByFavoriteItemType(ItemType itemType) => isar.chapters
      .filter()
      .manga((q) => q.favoriteEqualTo(true).itemTypeEqualTo(itemType))
      .isReadEqualTo(true)
      .not()
      .isTrailerEqualTo(true)
      .count();

  int countByMangaIds(List<int> mangaIds) => mangaIds.map(countByMangaId).sum;

  Stream<void> watchReadChanges() => dbWriteQueue.heard(
    isar.chapters.filter().isReadEqualTo(true).watchLazy(),
  );

  Stream<void> watchReadChangesOf(List<int> mangaIds) => dbWriteQueue.heard(
    isar.chapters
        .filter()
        .anyOf(mangaIds, (q, int id) => q.mangaIdEqualTo(id))
        .isReadEqualTo(true)
        .watchLazy(),
  );

  // One query for all titles: one each, or loading chapters, takes far longer.
  Map<int, int> countsByTitle() => _count(
    isar.chapters
        .filter()
        .not()
        .isTrailerEqualTo(true)
        .mangaIdProperty()
        .findAllSync(),
  );

  Map<int, int> unreadByTitle() => _count(
    isar.chapters
        .filter()
        .not()
        .isReadEqualTo(true)
        .not()
        .isTrailerEqualTo(true)
        .mangaIdProperty()
        .findAllSync(),
  );

  static Map<int, int> _count(List<int?> titles) {
    final counts = <int, int>{};
    for (final id in titles) {
      if (id != null) counts[id] = (counts[id] ?? 0) + 1;
    }
    return counts;
  }

  /// The titles with a chapter read, or with a place kept in one.
  Set<int> startedTitles() {
    // "1" is the start over that marking unread leaves.
    final begun = isar.chapters
        .filter()
        .lastPageReadIsNotEmpty()
        .and()
        .not()
        .lastPageReadEqualTo('1');
    final titles = begun.mangaIdProperty().findAllSync();
    final places = begun.lastPageReadProperty().findAllSync();
    return {
      ...isar.chapters
          .filter()
          .isReadEqualTo(true)
          .not()
          .isTrailerEqualTo(true)
          .mangaIdProperty()
          .findAllSync()
          .nonNulls,
      for (final (i, id) in titles.indexed)
        if (id != null && (double.tryParse(places[i] ?? '') ?? 0) > 0) id,
    };
  }

  Set<int> bookmarkedTitles() => isar.chapters
      .where()
      .isBookmarkedEqualTo(true)
      .mangaIdProperty()
      .findAllSync()
      .nonNulls
      .toSet();

  Set<int> titlesOf(Iterable<int> ids) => ids.isEmpty
      ? const {}
      : {
          for (final chapter in isar.chapters.getAllSync(ids.toList()))
            ?chapter?.mangaId,
        };

  Map<int, int> newestUploadByTitle() {
    final titles = isar.chapters.where().mangaIdProperty().findAllSync();
    final dates = isar.chapters.where().dateUploadProperty().findAllSync();
    final newest = <int, int>{};
    for (final (i, id) in titles.indexed) {
      final date = int.tryParse(dates[i] ?? '');
      if (id != null && date != null && date > (newest[id] ?? 0)) {
        newest[id] = date;
      }
    }
    return newest;
  }

  /// A cheap sign that chapters came or went.
  (int, int?) sizeOf(int mangaId) {
    // Isar has no greatest id to give: its `max` of the ids is always null.
    final ids = _of(mangaId).idProperty().findAllSync();
    return (ids.length, ids.lastOrNull);
  }

  /// The one stored last, trailers and other extras aside.
  Chapter? lastCountedOf(int mangaId) {
    final ids = _of(mangaId)
        .filter()
        .not()
        .isExtraEqualTo(true)
        .idProperty()
        .findAllSync();
    return ids.isEmpty ? null : findByIdSync(ids.last);
  }

  // Both by the index: told by the link, they would hear of every chapter.
  Stream<List<Chapter>> watchByMangaId(int mangaId) =>
      isar.chapters.where().mangaIdEqualToAnyIsRead(mangaId).live();

  /// Not told at each save of progress.
  Stream<List<String?>> watchNamesByMangaId(int mangaId) => isar.chapters
      .where()
      .mangaIdEqualToAnyIsRead(mangaId)
      .nameProperty()
      .live()
      .distinct(const ListEquality<String?>().equals);

  // Stamps updatedAt.
  Future<void> save(Chapter chapter) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      chapter.updatedAt = DateTime.now().millisecondsSinceEpoch;
      isar.chapters.putSync(chapter);
    });
  });

  /// On the stored row: a list's copy may predate the progress read since.
  Future<void> setBookmarked(int id, bool bookmarked) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      final stored = isar.chapters.getSync(id);
      if (stored == null) return;
      isar.chapters.putSync(
        stored
          ..setBookmarked(bookmarked)
          ..updatedAt = DateTime.now().millisecondsSinceEpoch,
      );
    });
  });

  /// Keeps a bookmark set in a list since the reader's copy was loaded.
  Future<void> saveProgress(Chapter chapter) =>
      writeTransaction(() => putProgressSync(chapter));

  /// Only what reading changes: the row may have changed since it was taken. One
  /// deleted meanwhile stays deleted.
  void putProgressSync(Chapter chapter) {
    if (chapter.id == null) return;
    final stored = findByIdSync(resolveChapterAlias(isar, chapter.id!));
    if (stored == null) return;
    isar.chapters.putSync(
      stored
        ..isRead = chapter.isRead
        ..lastPageRead = chapter.lastPageRead
        ..pageCount = chapter.pageCount ?? stored.pageCount
        ..duration = chapter.duration
        ..updatedAt = chapter.updatedAt,
    );
  }

  /// Keeps the progress and its date; [onPage] says it is still on that page.
  Future<void> saveSpot(
    int id,
    double spot, {
    required bool Function(String? lastPageRead) onPage,
  }) => writeTransaction(() {
    final stored = findByIdSync(id);
    if (stored == null || !onPage(stored.lastPageRead)) return;
    isar.chapters.putSync(
      stored
        ..pageSpot = spot
        ..pageSpotAt = stored.updatedAt,
    );
  });

  /// Read, with the place back at the start.
  Future<void> markRead(List<int> ids) => writeTransaction(() {
    final now = DateTime.now().millisecondsSinceEpoch;
    final chapters = isar.chapters.getAllSync(ids).nonNulls.toList();
    for (final c in chapters) {
      c
        ..isRead = true
        ..lastPageRead = '1'
        ..position = null
        ..updatedAt = now;
    }
    isar.chapters.putAllSync(chapters);
  });

  Future<void> putAll(List<Chapter> chapters) => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.chapters.putAllSync(chapters)),
  );

  // Writes the title too, for its watchers; the stored one, the caller's may
  // predate a sync or the reader.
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

  // Call once the consolidation's transaction has committed.
  void afterConsolidation(Map<int, Chapter> canonical, Map<int, int?> removed) {
    publishAliases(canonical);
    if (removed.isEmpty) return;
    isar.writeTxnSync(() {
      for (final e in removed.entries) {
        _recordRemoval(e.key, e.value);
      }
    });
  }

  void _recordRemoval(int id, int? clientId) => changedPartRepository
      .recordRemoval(ActionType.removeChapter, id, clientId);

  // For callers already inside a write transaction: these don't queue.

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

  /// The chapters open in a reader or the player.
  Set<int> openIds() => readingChapterIds(isar);

  void publishAliases(Map<int, Chapter> canonical) =>
      publishChapterAliases(isar, canonical);

  Future<int> putAsync(Chapter chapter) => isar.chapters.put(chapter);

  Future<void> putAllAsync(List<Chapter> chapters) =>
      isar.chapters.putAll(chapters);

  Future<void> removeAllAsync(List<int> ids) => isar.chapters.deleteAll(ids);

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

  // For transactions too specific to name.
  Future<T> writeTransaction<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnSync(body));

  Future<T> writeTransactionAsync<T>(Future<T> Function() body) =>
      dbWriteQueue.run(() => isar.writeTxn(body));
}

final chapterRepository = ChapterRepository();
