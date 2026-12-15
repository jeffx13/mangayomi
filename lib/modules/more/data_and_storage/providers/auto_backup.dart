import 'dart:io';

import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:path/path.dart' as p;
part 'auto_backup.g.dart';

@riverpod
class BackupFrequencyState extends _$BackupFrequencyState {
  @override
  int build() {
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
  // Kept alive while it runs, then released: the timer reads it again on
  // each tick, and keeping it forever returned the first run's result.
  final link = ref.keepAlive();
  try {
    await _checkAndBackup(ref);
  } finally {
    link.close();
  }
}

/// When a scheduled backup last failed: the next try waits an hour, and only
/// the first failure is shown, since the cause (a full disk, a lost password)
/// is rarely gone by the next check.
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
    final directory = await _backupDirectory(ref);
    await StorageProvider().createDirectorySafely(directory.path);
    await ref.read(
      doBackUpProvider(
        list: defaultBackupParts,
        path: directory.path,
        context: null,
        scheduled: true,
      ).future,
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

Future<Directory> _backupDirectory(Ref ref) async {
  final storage = StorageProvider();
  if (Platform.isIOS) return (await storage.getIosBackupDirectory())!;
  final chosen = ref.read(autoBackupLocationStateProvider).$2;
  if (chosen.isNotEmpty) return Directory(chosen);
  return Directory(
    p.join((await storage.getDefaultDirectory())!.path, "backup"),
  );
}

/// When the newest backup in the backup folder was written, so the reader can
/// see the schedule works; null without one.
@riverpod
Future<DateTime?> lastBackup(Ref ref) async {
  ref.watch(autoBackupLocationStateProvider);
  final directory = await _backupDirectory(ref);
  if (!await directory.exists()) return null;
  DateTime? newest;
  await for (final entity in directory.list()) {
    if (entity is! File || !entity.path.endsWith('.backup')) continue;
    final written = await entity.lastModified();
    if (newest == null || written.isAfter(newest)) newest = written;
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
