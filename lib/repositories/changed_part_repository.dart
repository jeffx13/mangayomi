import 'dart:convert';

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

// The sync engine's local outbox: one row per pending change to push on the
// next sync. [writeTxn] on the write methods below mirrors the original
// call sites - false means the caller already has a write transaction open
// (e.g. inside another repository's queued transaction) and this must NOT
// open or queue one of its own, since Isar only allows one at a time.
class ChangedPartRepository {
  List<ChangedPart> getAll() =>
      isar.changedParts.filter().idIsNotNull().findAllSync();

  List<ChangedPart> getByActions(List<ActionType> actionTypes) {
    var query = isar.changedParts
        .filter()
        .idIsNotNull()
        .and()
        .actionTypeEqualTo(actionTypes.first);
    for (final at in actionTypes.skip(1)) {
      query = query.or().actionTypeEqualTo(at);
    }
    return query.findAllSync();
  }

  void recordIfConnected(
    ActionType action,
    int? isarId,
    Object data,
    bool writeTxn, {
    int? clientId,
    int syncId = 1,
  }) {
    if (!(syncPreferenceRepository.getById(syncId)?.isConnected ?? false)) {
      return;
    }
    add(action, isarId, data, writeTxn, clientId: clientId);
  }

  void add(
    ActionType action,
    int? isarId,
    Object data,
    bool writeTxn, {
    int? clientId,
  }) {
    final changedPart = isar.changedParts
        .where()
        .isarIdEqualTo(isarId)
        .filter()
        .actionTypeEqualTo(action)
        .findFirstSync();
    void putChangedPart() {
      if (changedPart != null) {
        isar.changedParts.putSync(
          changedPart
            ..clientId = clientId ?? changedPart.clientId
            ..data = jsonEncode(data)
            ..clientDate = DateTime.now().millisecondsSinceEpoch,
        );
      } else {
        isar.changedParts.putSync(
          ChangedPart(
            actionType: action,
            isarId: isarId,
            clientId: clientId,
            data: jsonEncode(data),
            clientDate: DateTime.now().millisecondsSinceEpoch,
          ),
        );
      }
    }

    if (writeTxn) {
      dbWriteQueue.run(() => isar.writeTxnSync(putChangedPart));
    } else {
      putChangedPart();
    }
  }

  Future<void> addAsync(
    ActionType action,
    int? isarId,
    Object data,
    bool writeTxn, {
    int? clientId,
  }) async {
    final changedPart = isar.changedParts
        .where()
        .isarIdEqualTo(isarId)
        .filter()
        .actionTypeEqualTo(action)
        .findFirstSync();
    Future<void> putChangedPart() async {
      if (changedPart != null) {
        await isar.changedParts.put(
          changedPart
            ..clientId = clientId ?? changedPart.clientId
            ..data = jsonEncode(data)
            ..clientDate = DateTime.now().millisecondsSinceEpoch,
        );
      } else {
        await isar.changedParts.put(
          ChangedPart(
            actionType: action,
            isarId: isarId,
            clientId: clientId,
            data: jsonEncode(data),
            clientDate: DateTime.now().millisecondsSinceEpoch,
          ),
        );
      }
    }

    if (writeTxn) {
      await dbWriteQueue.run(() => isar.writeTxn(putChangedPart));
    } else {
      await putChangedPart();
    }
  }

  Future<void> deleteIds(List<int> ids) async {
    if (ids.isEmpty) return;
    await dbWriteQueue.run(
      () => isar.writeTxn(() => isar.changedParts.deleteAll(ids)),
    );
  }

  void clearAll(bool txn) {
    if (txn) {
      dbWriteQueue.run(
        () => isar.writeTxnSync(() => isar.changedParts.clearSync()),
      );
    } else {
      isar.changedParts.clearSync();
    }
  }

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

// Hosts that knew a chapter by its title and section alone took a book's
// volumes, whose sections share their ids, for one and the same, and gave
// their chapters one id. The first file keeps it, on every device alike.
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
