import 'dart:async';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/chapter_consolidation.dart';

bool needsDownload(Download? entry) =>
    entry == null ||
    !((entry.isDownload ?? false) || (entry.isStartDownload ?? false));

class DownloadRepository {
  Future<List<int>> getAllIds() =>
      isar.downloads.where().idProperty().findAll();

  List<Download> getAll() =>
      isar.downloads.filter().idIsNotNull().findAllSync();

  Download? getByChapterId(int? chapterId) =>
      chapterId == null ? null : isar.downloads.getSync(chapterId);

  Download? getById(int id) => isar.downloads.getSync(id);

  List<Download?> getByIds(List<int> ids) => isar.downloads.getAllSync(ids);

  Future<List<int>> downloadedIds() =>
      isar.downloads.where().isDownloadEqualTo(true).idProperty().findAll();

  List<int> getDownloadedIdsAmong(List<int> chapterIds) => isar.downloads
      .where()
      .anyOf(chapterIds, (q, id) => q.idEqualTo(id))
      .filter()
      .isDownloadEqualTo(true)
      .findAllSync()
      .map((d) => d.id!)
      .toList();

  Future<int> countDownloadedByFavoriteItemType(ItemType itemType) => isar
      .downloads
      .filter()
      .chapter(
        (q) =>
            q.manga((m) => m.favoriteEqualTo(true).itemTypeEqualTo(itemType)),
      )
      .isDownloadEqualTo(true)
      .count();

  Stream<List<Download>> watchDownloaded() =>
      isar.downloads.where().isDownloadEqualTo(true).live();

  Stream<void> watchDownloadedChanges() => dbWriteQueue.heard(
    isar.downloads.where().isDownloadEqualTo(true).watchLazy(),
  );

  List<Download> getCompleted() =>
      isar.downloads.where().isDownloadEqualTo(true).findAllSync();

  /// Not over a chapter queued again since.
  Future<void> restore(List<(Download, Chapter)> removed) => dbWriteQueue.run(
    () => isar.writeTxnSync(() {
      for (final (record, chapter) in removed) {
        if (isar.downloads.getSync(record.id!) != null) continue;
        record.chapter.value = chapter;
        isar.downloads.putSync(record);
        record.chapter.saveSync();
      }
    }),
  );

  Stream<void> watchPendingStarted() => dbWriteQueue.heard(
    isar.downloads
        .filter()
        .idIsNotNull()
        .isDownloadEqualTo(false)
        .isStartDownloadEqualTo(true)
        .watchLazy(fireImmediately: true),
  );

  Stream<List<Download>> watchPending() =>
      isar.downloads.filter().idIsNotNull().isDownloadEqualTo(false).live();

  Future<List<Download>> getPendingStarted() => isar.downloads
      .filter()
      .idIsNotNull()
      .isDownloadEqualTo(false)
      .isStartDownloadEqualTo(true)
      .findAll();

  // Failed entries become retryable; completed and active ones are kept.
  // Without [byItself] a record says what it said before.
  Future<Chapter?> enqueue(Chapter chapter, {bool? byItself}) => dbWriteQueue
      .run(() => isar.writeTxnSync(() => _enqueueSync(chapter, byItself)));

  /// One transaction, so one watcher update for a long series.
  Future<List<Chapter>> enqueueAll(List<Chapter> chapters, {bool? byItself}) =>
      dbWriteQueue.run(() {
        return isar.writeTxnSync(() {
          final queued = <Chapter>[];
          for (final chapter in chapters) {
            final result = _enqueueSync(chapter, byItself);
            if (result != null) queued.add(result);
          }
          return queued;
        });
      });

  Chapter? _enqueueSync(Chapter chapter, bool? byItself) {
    final current =
        isar.chapters.getSync(chapter.id!) ??
        isar.chapters.getSync(resolveChapterAlias(isar, chapter.id!));
    if (current == null || current.mangaId != chapter.mangaId) return null;
    chapter = current;
    final existing = isar.downloads.getSync(chapter.id!);
    if (existing?.isDownload == true) return chapter;
    if (existing?.isStartDownload == true) {
      // What is asked for by hand no longer waits with what came by itself.
      if (byItself == false && existing!.byItself == true) {
        isar.downloads.putSync(existing..byItself = false);
      }
      return chapter;
    }
    final download =
        existing ??
        Download(
          id: chapter.id,
          total: 100,
          succeeded: 0,
          failed: 0,
          isDownload: false,
          isStartDownload: true,
        );
    download
      ..succeeded = 0
      ..failed = 0
      ..error = null
      ..subtitlesMissing = null
      ..commentsMissing = null
      ..total = 100
      ..isDownload = false
      ..isStartDownload = true
      ..byItself = byItself ?? existing?.byItself ?? false
      ..chapter.value = chapter;
    isar.downloads.putSync(download);
    download.chapter.saveSync();
    return chapter;
  }

  Future<void> save(Download download) => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.downloads.putSync(download)),
  );

  /// Changes the record [id] as it stands when written; nothing where it is
  /// gone, so that a late word never brings back a cancelled download.
  Future<void> change(int id, void Function(Download record) edit) =>
      dbWriteQueue.run(
        () => isar.writeTxnSync(() {
          final record = isar.downloads.getSync(id);
          if (record == null) return;
          edit(record);
          isar.downloads.putSync(record);
        }),
      );

  Future<void> delete(int id) => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.downloads.deleteSync(id)),
  );

  Future<void> deleteAll(List<int> ids) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      for (final id in ids) {
        isar.downloads.deleteSync(id);
      }
    });
  });

  // For callers already inside a write transaction: these don't queue.
  void putAllSync(List<Download> downloads) =>
      isar.downloads.putAllSync(downloads);

  void deleteSync(int id) => isar.downloads.deleteSync(id);

  void clearSync() => isar.downloads.clearSync();
}

final downloadRepository = DownloadRepository();
