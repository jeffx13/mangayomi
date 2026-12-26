import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/sync_preference_repository.dart';

/// What was deleted here and the sync host is still to hear of.
class ChangedPartRepository {
  List<ChangedPart> getAll() => isar.changedParts.where().findAllSync();

  /// Nothing is recorded on a device that syncs with none.
  void recordRemoval(ActionType action, int? isarId, int? clientId) {
    if (!syncPreferenceRepository.isConnected) return;
    final known = isar.changedParts
        .where()
        .isarIdEqualTo(isarId)
        .filter()
        .actionTypeEqualTo(action)
        .findFirstSync();
    final now = DateTime.now().millisecondsSinceEpoch;
    isar.changedParts.putSync(
      known ??
            ChangedPart(
              actionType: action,
              isarId: isarId,
              data: '{}',
              clientDate: now,
            )
        ..clientId = clientId ?? known?.clientId
        ..clientDate = now,
    );
  }

  /// Drops a change not sent yet; inside the caller's write transaction.
  void withdraw(ActionType action, int? isarId) => isar.changedParts
      .where()
      .isarIdEqualTo(isarId)
      .filter()
      .actionTypeEqualTo(action)
      .deleteAllSync();

  Future<void> deleteIds(List<int> ids) async {
    if (ids.isEmpty) return;
    await dbWriteQueue.run(
      () => isar.writeTxn(() => isar.changedParts.deleteAll(ids)),
    );
  }

  Future<void> clearAll() => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.changedParts.clearSync()),
  );

  Future<void> backfillMissingClientIds(
    int Function() generateId,
  ) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      for (final row in isar.categorys.where().clientIdIsNull().findAllSync()) {
        isar.categorys.putSync(row..clientId = generateId());
      }
      for (final row in isar.mangas.where().clientIdIsNull().findAllSync()) {
        isar.mangas.putSync(row..clientId = generateId());
      }
      for (final row in isar.chapters.where().clientIdIsNull().findAllSync()) {
        isar.chapters.putSync(row..clientId = generateId());
      }
      for (final row in isar.tracks.where().clientIdIsNull().findAllSync()) {
        isar.tracks.putSync(row..clientId = generateId());
      }
      for (final row in isar.historys.where().clientIdIsNull().findAllSync()) {
        isar.historys.putSync(row..clientId = generateId());
      }
      for (final row in isar.updates.where().clientIdIsNull().findAllSync()) {
        isar.updates.putSync(row..clientId = generateId());
      }
      _tellVolumesApart(generateId);
    });
  });
}

// Hosts that told chapters apart by name alone gave a book's volumes one id:
// the first file keeps it, on every device alike.
void _tellVolumesApart(int Function() generateId) {
  final titles = isar.mangas
      .filter()
      .isLocalArchiveEqualTo(true)
      .idProperty()
      .findAllSync();
  for (final title in titles) {
    final chapters = isar.chapters.where().mangaIdEqualToAnyIsRead(title);
    final ids = chapters.clientIdProperty().findAllSync();
    if (ids.toSet().length == ids.length) continue;
    final rows = chapters.findAllSync()
      ..sort((a, b) => (a.archivePath ?? '').compareTo(b.archivePath ?? ''));
    final seen = <int?>{};
    for (final row in rows) {
      if (seen.add(row.clientId)) continue;
      isar.chapters.putSync(
        row
          ..clientId = generateId()
          ..updatedAt = DateTime.now().millisecondsSinceEpoch,
      );
    }
  }
}

final changedPartRepository = ChangedPartRepository();
