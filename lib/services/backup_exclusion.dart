import 'dart:io';

import 'package:flutter/services.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:path/path.dart' as p;

const _channel = MethodChannel('com.kodjodevf.mangayomi.lookup');

/// Keeps [path] out of iOS's iCloud and device backups, which count it
/// against the user's iCloud space. Only for what can be downloaded again.
Future<void> excludeFromBackup(String path) async {
  if (!Platform.isIOS) return;
  try {
    await _channel.invokeMethod<bool>('excludeFromBackup', path);
  } on PlatformException {
    // Backed up, which only costs space.
  }
}

/// Excludes the app's own downloads folder. Not the database, the backups or
/// the local books, which sit beside it in the documents folder, nor a folder
/// the user chose for downloads.
Future<void> excludeDownloadsFromBackup() async {
  if (!Platform.isIOS) return;
  final documents = await StorageProvider().getDefaultDirectory();
  if (documents == null) return;
  final downloads = Directory(p.join(documents.path, 'downloads'));
  try {
    await downloads.create(recursive: true);
  } on FileSystemException {
    return;
  }
  await excludeFromBackup(downloads.path);
}
