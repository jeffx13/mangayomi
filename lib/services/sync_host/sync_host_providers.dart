import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/sync_host/host_row.dart';
import 'package:mangayomi/services/sync_host/isar_sync_store.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:path/path.dart' as p;

/// What the host stores, in a database of its own next to the library's:
/// the host device syncs its library with it like any other device.
final syncHostEngineProvider = FutureProvider<SyncEngine>((ref) async {
  ref.keepAlive();
  final dir = await StorageProvider().getDatabaseDirectory();
  final db = await Isar.open(
    [HostRowSchema],
    directory: dir!.path,
    name: 'mangayomiSyncHost',
    inspector: false,
  );
  ref.onDispose(db.close);
  return SyncEngine(IsarSyncStore(db));
});

/// The backups other devices keep on this one.
final syncBackupShelfProvider = FutureProvider<BackupShelf>((ref) async {
  ref.keepAlive();
  final dir = await StorageProvider().getDatabaseDirectory();
  return BackupShelf(Directory(p.join(dir!.path, 'sync_backups')));
});

/// Their list, for the host's page.
final keptBackupsProvider = FutureProvider.autoDispose<List<KeptBackup>>(
  (ref) async => (await ref.watch(syncBackupShelfProvider.future)).list(),
);
