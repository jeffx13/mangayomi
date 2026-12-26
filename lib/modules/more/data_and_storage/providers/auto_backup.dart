import 'dart:io';

import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/automatic_backups.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:path/path.dart' as p;
part 'auto_backup.g.dart';

@riverpod
class BackupFrequencyState extends _$BackupFrequencyState {
  @override
  int build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.backupFrequency ?? 0;
  }

  void set(int value) {
    state = value;
    _setBackupFrequency(value);
  }
}

@riverpod
class AutoBackupLocationState extends _$AutoBackupLocationState {
  @override
  (String, String) build() {
    ref.watch(settingsRowProvider);
    ref.keepAlive();
    _refresh();
    return ("", settingsRepository.current.autoBackupLocation ?? "");
  }

  void set(String location) {
    state = (p.join(_storageProvider!.path, "backup"), location);
    settingsRepository.update((s) => s.autoBackupLocation = location);
  }

  Directory? _storageProvider;

  Future _refresh() async {
    _storageProvider = Platform.isIOS
        ? await StorageProvider().getIosBackupDirectory()
        : await StorageProvider().getDefaultDirectory();
    state = (
      Platform.isIOS
          ? _storageProvider!.path
          : p.join(_storageProvider!.path, "backup"),
      settingsRepository.current.autoBackupLocation ?? "",
    );
  }
}

@riverpod
Future<void> checkAndBackup(Ref ref) async {
  // Released after the run: kept for good, it would answer every later tick
  // with the first result.
  final link = ref.keepAlive();
  try {
    await _checkAndBackup(ref);
  } finally {
    link.close();
  }
}

/// The next try waits an hour and only the first failure is shown: a full disk
/// or a lost password is rarely gone by the next check.
DateTime? _failedAt;

Future<void> _checkAndBackup(Ref ref) async {
  final settings = settingsRepository.current;
  final backupFrequency = _duration(settings.backupFrequency);
  if (backupFrequency == null || settings.startDatebackup == null) return;

  final startDatebackup = DateTime.fromMillisecondsSinceEpoch(
    settings.startDatebackup!,
  );
  final now = DateTime.now();
  if (!now.isAfter(startDatebackup)) return;
  final failedAt = _failedAt;
  if (failedAt != null && now.difference(failedAt) < const Duration(hours: 1)) {
    return;
  }
  try {
    final directory = await automaticBackupDirectory(
      ref.read(autoBackupLocationStateProvider).$2,
    );
    await StorageProvider().createDirectorySafely(directory.path);
    await createBackup(
      ref.container,
      path: directory.path,
      context: null,
      scheduled: true,
    );
    _failedAt = null;
    _setBackupFrequency(settings.backupFrequency!);
  } catch (e, stack) {
    // It stays due.
    _failedAt = now;
    if (failedAt == null) {
      toastBackupFailure(e, stack);
    } else {
      recordError(e, stack: stack, source: 'backup');
    }
  }
}

/// The newest backup in the backup folder, so the reader can see the schedule
/// works and take it elsewhere; null without one.
@riverpod
Future<({String path, DateTime written, int size})?> lastBackup(Ref ref) async {
  ref.watch(autoBackupLocationStateProvider);
  final directory = await automaticBackupDirectory(
    ref.read(autoBackupLocationStateProvider).$2,
  );
  if (!await directory.exists()) return null;
  ({String path, DateTime written, int size})? newest;
  await for (final entity in directory.list()) {
    if (entity is! File || !entity.path.endsWith('.backup')) continue;
    final stat = await entity.stat();
    if (newest == null || stat.modified.isAfter(newest.written)) {
      newest = (path: entity.path, written: stat.modified, size: stat.size);
    }
  }
  return newest;
}

Duration? _duration(int? backupFrequency) {
  return switch (backupFrequency) {
    1 => const Duration(hours: 6),
    2 => const Duration(hours: 12),
    3 => const Duration(days: 1),
    4 => const Duration(days: 2),
    5 => const Duration(days: 7),
    _ => null,
  };
}

void _setBackupFrequency(int value) {
  final duration = _duration(value);
  final now = DateTime.now();
  final startDate = duration != null ? now.add(duration) : null;
  settingsRepository.update(
    (s) => s
      ..backupFrequency = value
      ..startDatebackup = startDate?.millisecondsSinceEpoch,
  );
}
