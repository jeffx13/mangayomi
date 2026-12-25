// What a scheduled backup is called, and where it goes.
import 'dart:io';

import 'package:mangayomi/providers/storage_provider.dart';
import 'package:path/path.dart' as p;

/// The file name prefix for scheduled backups, so pruning them never
/// touches a backup made by hand.
const autoBackupPrefix = 'tabiyomi_auto_';

/// Mangayomi's scheduled backups too, in a folder taken over from it.
const _autoBackupPrefixes = [autoBackupPrefix, 'mangayomi_auto_'];

/// What follows the prefix of a scheduled backup's name, its time first; null
/// for any other file.
String? autoBackupStamp(String name) {
  for (final prefix in _autoBackupPrefixes) {
    if (name.startsWith(prefix)) return name.substring(prefix.length);
  }
  return null;
}

/// The newest scheduled backup in [fileNames]; null without one.
String? newestAutoBackup(Iterable<String> fileNames) =>
    [
      for (final name in fileNames)
        if (autoBackupStamp(name) != null && name.endsWith('.backup')) name,
    ].fold<String?>(
      null,
      (newest, name) =>
          newest == null ||
              autoBackupStamp(name)!.compareTo(autoBackupStamp(newest)!) > 0
          ? name
          : newest,
    );

/// Where scheduled backups go: the [chosen] folder, else the app's own. An
/// iPhone has no choice of folder.
Future<Directory> automaticBackupDirectory(String chosen) async {
  final storage = StorageProvider();
  if (Platform.isIOS) return (await storage.getIosBackupDirectory())!;
  if (chosen.isNotEmpty) return Directory(chosen);
  return Directory(
    p.join((await storage.getDefaultDirectory())!.path, "backup"),
  );
}
