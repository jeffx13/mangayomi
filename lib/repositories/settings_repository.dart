import 'dart:async';
import 'dart:convert';

import 'package:isar_community/isar.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/models/device_local_settings.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/utils/error_toast.dart';

class SettingsRepository {
  Settings get current => isar.settings.getSync(227)!;

  Settings? get currentOrNull {
    try {
      return isar.settings.getSync(227);
    } catch (error, stackTrace) {
      recordError(error, stack: stackTrace, source: 'settings_repository');
      return null;
    }
  }

  Future<Settings?> get currentAsync => isar.settings.get(227);

  List<Settings> getAll() => isar.settings.filter().idIsNotNull().findAllSync();

  Stream<Settings> watch() =>
      isar.settings.where().idEqualTo(227).live().map((l) => l.first);

  /// `updatedAt`, by which a sync picks settings, moves only for a change other
  /// devices get: not for incognito, nor for what the app [found] by itself.
  Future<void> update(void Function(Settings s) mutate, {bool found = false}) =>
      dbWriteQueue.run(() {
        isar.writeTxnSync(() {
          // A damaged database gets its settings row back instead of a crash.
          final s = currentOrNull ?? Settings();
          final shared = jsonEncode(sharedSettings(s));
          mutate(s);
          if (!found && jsonEncode(sharedSettings(s)) != shared) {
            s.updatedAt = DateTime.now().millisecondsSinceEpoch;
          }
          isar.settings.putSync(s);
        });
      });

  // For callers already inside a write transaction: this does not queue.
  void putSync(Settings s) => isar.settings.putSync(s);

  void putAllSync(List<Settings> settingsList) =>
      isar.settings.putAllSync(settingsList);

  void clearSync() => isar.settings.clearSync();

  Future<T> transaction<T>(FutureOr<T> Function() body) =>
      dbWriteQueue.run(body);

  // Same, but opens the write transaction too, so callers never touch isar.
  Future<T> writeTransaction<T>(T Function() body) =>
      dbWriteQueue.run(() => isar.writeTxnSync(body));

  Future<T> writeTransactionAsync<T>(Future<T> Function() body) =>
      dbWriteQueue.run(() => isar.writeTxn(body));
}

final settingsRepository = SettingsRepository();
