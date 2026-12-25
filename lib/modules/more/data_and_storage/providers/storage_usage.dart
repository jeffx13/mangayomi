import 'dart:io';

import 'package:mangayomi/utils/toast.dart';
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
    return 0.formattedFileSize();
  }

  final _storage = StorageProvider();

  static const _chapterCaches = ['cacheimagemanga', 'chapter_disk_cache'];
  static const _coverCache = 'cacheimagecover';

  Future<void> clearCache() async {
    for (final name in [..._chapterCaches, _coverCache]) {
      try {
        final directory = await _storage.getCacheDirectory(name);
        if (await directory.exists()) await directory.delete(recursive: true);
      } catch (_) {}
    }
    try {
      final pageTmp = pageTempDirectory();
      if (await pageTmp.exists()) await pageTmp.delete(recursive: true);
    } catch (_) {}
    try {
      await _storage.deleteTmpDirectory();
    } catch (_) {}
    botToast(localizedMessage((l10n) => l10n.cache_cleared));
    final left = await _getTotalDiskSpace();
    if (ref.mounted) state = left.formattedFileSize();
  }

  Future<int> _getTotalDiskSpace() async {
    var total = 0;
    for (final name in const [..._chapterCaches, _coverCache]) {
      total += await _directorySize(await _storage.getCacheDirectory(name));
    }
    return total;
  }
}

/// The download folder and the earlier ones that still exist.
Future<List<Directory>> _downloadFolders() async {
  final storage = StorageProvider();
  final current = await storage.getDirectory();
  return [
    ?current,
    for (final earlier in await storage.getEarlierDownloadSettings())
      ?await storage.getDirectory(settings: earlier),
  ];
}

/// The space downloads take in the download folder and the earlier ones,
/// formatted.
@riverpod
Future<String> downloadsSize(Ref ref) async {
  var total = 0;
  for (final dir in await _downloadFolders()) {
    total += await _directorySize(Directory('${dir.path}/downloads'));
  }
  return total.formattedFileSize();
}

/// In the app's own folder, files no record names go too; a folder the user
/// chose may hold more than downloads.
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
  final storage = StorageProvider();
  final own = [
    if ((settingsRepository.current.downloadLocation ?? '').isEmpty)
      ?await storage.getDirectory(),
    for (final earlier in await storage.getEarlierDownloadSettings())
      if ((earlier.downloadLocation ?? '').isEmpty)
        ?await storage.getDirectory(settings: earlier),
  ];
  for (final root in own) {
    for (final kind in const ['Manga', 'Anime', 'Novel']) {
      try {
        await Directory('${root.path}/downloads/$kind').delete(recursive: true);
      } catch (_) {}
    }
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
