import 'dart:io';

import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
part 'storage_usage.g.dart';

@riverpod
class TotalChapterCacheSizeState extends _$TotalChapterCacheSizeState {
  @override
  String build() {
    _getTotalDiskSpace().then((value) {
      if (!ref.mounted) return;
      state = value.formattedFileSize();
    });
    return "0.00 B";
  }

  final _storage = StorageProvider();

  Future<void> clearCache({bool showToast = true}) async {
    String? msg;
    try {
      final dir = await _storage.getCacheDirectory('cacheimagemanga');
      if (dir.existsSync()) {
        await dir.delete(recursive: true);
      }
      final chapterCacheDir = await _storage.getCacheDirectory(
        'chapter_disk_cache',
      );
      if (chapterCacheDir.existsSync()) {
        await chapterCacheDir.delete(recursive: true);
      }
      msg = "0.00 B";
    } catch (_) {}
    try {
      final pageTmp = pageTempDirectory();
      if (await pageTmp.exists()) await pageTmp.delete(recursive: true);
    } catch (_) {}
    try {
      await _storage.deleteTmpDirectory();
    } catch (_) {}
    if (msg != null && showToast) {
      state = msg;
      botToast(localizedMessage((l10n) => l10n.cache_cleared));
    }
  }

  Future<int> _getTotalDiskSpace() async {
    try {
      final imageCacheSize = await _getdirectorySize(
        await _storage.getCacheDirectory('cacheimagemanga'),
      );
      final chapterCacheSize = await _getdirectorySize(
        await _storage.getCacheDirectory('chapter_disk_cache'),
      );
      return imageCacheSize + chapterCacheSize;
    } catch (_) {}
    return 0;
  }

  Future<int> _getdirectorySize(Directory directory) async {
    try {
      if (await directory.exists()) {
        return await directory
            .list(recursive: true, followLinks: false)
            .where((entity) => entity is File)
            .cast<File>()
            .fold(0, (total, file) {
              return total + file.lengthSync();
            });
      }
    } catch (_) {}
    return 0;
  }
}

/// The space downloads take in the download folder, formatted.
@riverpod
Future<String> downloadsSize(Ref ref) async {
  final dir = await StorageProvider().getDirectory();
  if (dir == null) return 0.formattedFileSize();
  return (await _directorySize(Directory('${dir.path}/downloads')))
      .formattedFileSize();
}

/// Deletes every downloaded chapter and episode, files and records,
/// through the chapter, so nothing besides their own files is deleted.
Future<void> deleteAllDownloads() async {
  final ids = await downloadRepository.getAllIds();
  for (final chapter in chapterRepository.getAllByIds(ids)) {
    if (chapter == null || chapter.manga.value == null) continue;
    await chapter.deleteDownloadedFiles();
  }
  // Records whose chapter no longer exists.
  for (final id in await downloadRepository.getAllIds()) {
    await downloadRepository.delete(id);
  }
}

Future<int> _directorySize(Directory directory) async {
  try {
    if (await directory.exists()) {
      return await directory
          .list(recursive: true, followLinks: false)
          .where((entity) => entity is File)
          .cast<File>()
          .fold<int>(0, (total, file) => total + file.lengthSync());
    }
  } catch (_) {}
  return 0;
}

@riverpod
class ClearChapterCacheOnAppLaunchState
    extends _$ClearChapterCacheOnAppLaunchState {
  @override
  bool build() {
    return settingsRepository.current.clearChapterCacheOnAppLaunch ?? false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.clearChapterCacheOnAppLaunch = value);
  }
}
