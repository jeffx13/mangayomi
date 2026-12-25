import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';

class SyncPreferenceRepository {
  SyncPreference? getById(int id) => isar.syncPreferences.getSync(id);

  bool get isConnected => getById(1)?.isConnected ?? false;

  Stream<List<SyncPreference>> watchAllWithSyncId() =>
      isar.syncPreferences.filter().syncIdIsNotNull().live();

  // No updatedAt: sync preferences are never synced.
  Future<void> save(SyncPreference preference) => dbWriteQueue.run(
    () => isar.writeTxnSync(() => isar.syncPreferences.putSync(preference)),
  );

  /// Read and written in one go, keeping what else was saved meanwhile.
  Future<void> update(int id, void Function(SyncPreference row) change) =>
      dbWriteQueue.run(
        () => isar.writeTxnSync(() {
          final row = isar.syncPreferences.getSync(id);
          if (row == null) return;
          change(row);
          isar.syncPreferences.putSync(row);
        }),
      );
}

final syncPreferenceRepository = SyncPreferenceRepository();
