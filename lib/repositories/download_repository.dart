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
      isar.downloads.filter().idEqualTo(chapterId).findFirstSync();

  Download? getById(int id) => isar.downloads.getSync(id);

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
  Future<Chapter?> enqueue(Chapter chapter) =>
      dbWriteQueue.run(() => isar.writeTxnSync(() => _enqueueSync(chapter)));

  /// One transaction, so one watcher update for a long series.
  Future<List<Chapter>> enqueueAll(List<Chapter> chapters) =>
      dbWriteQueue.run(() {
        return isar.writeTxnSync(() {
          final queued = <Chapter>[];
          for (final chapter in chapters) {
            final result = _enqueueSync(chapter);
            if (result != null) queued.add(result);
          }
          return queued;
        });
      });

  Chapter? _enqueueSync(Chapter chapter) {
    final current =
        isar.chapters.getSync(chapter.id!) ??
        isar.chapters.getSync(resolveChapterAlias(isar, chapter.id!));
    if (current == null || current.mangaId != chapter.mangaId) return null;
    chapter = current;
    final existing = isar.downloads.getSync(chapter.id!);
    if (existing?.isDownload == true || existing?.isStartDownload == true) {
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
      ..total = 100
      ..isDownload = false
      ..isStartDownload = true
      ..chapter.value = chapter;
    isar.downloads.putSync(download);
    download.chapter.saveSync();
    return chapter;
  }

  Future<void> save(Download download) => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.downloads.putSync(download)),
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

  // For transactions too specific to name.
  Future<T> transaction<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.txnSync(body));

  // For callers already inside a write transaction: these don't queue.
  void putAllSync(List<Download> downloads) =>
      isar.downloads.putAllSync(downloads);

  void deleteSync(int id) => isar.downloads.deleteSync(id);

  void clearSync() => isar.downloads.clearSync();
}

final downloadRepository = DownloadRepository();
