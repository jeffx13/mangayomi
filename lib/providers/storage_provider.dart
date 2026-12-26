// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/utils/app_identity.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/looked_up_word.dart';
import 'package:mangayomi/models/reading_day.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/backup_password_fallback.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/tracker_library_cache.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as path;
import 'package:mangayomi/utils/platform_utils.dart';

@visibleForTesting
String? linuxDocumentsFallbackPath(Map<String, String> environment) {
  final home = environment['HOME']?.trim();
  return home == null || home.isEmpty ? null : home;
}

class StorageProvider {
  static final StorageProvider _instance = StorageProvider._internal();
  StorageProvider._internal();
  factory StorageProvider() => _instance;

  /// Minimal Linux desktops lack `xdg-user-dir`, so fall back to HOME.
  Future<Directory> _documentsDirectory() async {
    try {
      return await getApplicationDocumentsDirectory();
    } catch (_) {
      if (!Platform.isLinux) rethrow;
      final home = linuxDocumentsFallbackPath(Platform.environment);
      if (home == null) rethrow;
      return Directory(home);
    }
  }

  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return true;
    // Android has "all files access" from 11 on; before it, the storage
    // permission.
    final sdk = (await DeviceInfoPlugin().androidInfo).version.sdkInt;
    return askPermission(
      sdk < 30 ? Permission.storage : Permission.manageExternalStorage,
    );
  }

  Future<void> deleteTmpDirectory() async {
    final tmpDir = Directory(await _tempDirectoryPath());
    if (await tmpDir.exists()) await tmpDir.delete(recursive: true);
  }

  Future<Directory?> getDefaultDirectory() async {
    Directory? directory;
    if (Platform.isAndroid) {
      directory = Directory("/storage/emulated/0/$appName/");
    } else {
      final dir = await _documentsDirectory();
      // The documents folder on iOS is already named after the app.
      if (Platform.isIOS) return dir;
      directory = Directory(path.join(dir.path, appName));
    }
    return directory;
  }

  Future<Directory?> getMpvDirectory() async {
    final defaultDirectory = await getDefaultDirectory();
    String dbDir = path.join(defaultDirectory!.path, 'mpv');
    // Asks for the permission when it can't, and never throws: playback goes on
    // with mpv's defaults.
    await createDirectorySafely(dbDir);
    final dir = Directory(dbDir);
    return await dir.exists() ? dir : null;
  }

  Future<Directory> getExtensionServerDirectory() async {
    final defaultDirectory = await getDefaultDirectory();
    if (defaultDirectory == null) {
      throw StateError('The app storage directory is unavailable');
    }
    String dbDir = path.join(defaultDirectory.path, 'extension_server');
    await Directory(dbDir).create(recursive: true);
    return Directory(dbDir);
  }

  Future<Directory?> getBtDirectory() async {
    final dbDir = await _btDirectoryPath();
    await createDirectorySafely(dbDir);
    return Directory(dbDir);
  }

  Future<String> _btDirectoryPath() async {
    final defaultDirectory = await getDefaultDirectory();
    return path.join(defaultDirectory!.path, 'torrents');
  }

  Future<Directory?> getTmpDirectory() async {
    final tmpPath = await _tempDirectoryPath();
    await createDirectorySafely(tmpPath);
    return Directory(tmpPath);
  }

  Future<Directory> getCacheDirectory(String? imageCacheFolderName) async {
    final cacheImagesDirectory = path.join(
      (await getApplicationCacheDirectory()).path,
      imageCacheFolderName ?? 'cacheimagecover',
    );
    return Directory(cacheImagesDirectory);
  }

  Future<Directory> createCacheDirectory(String? imageCacheFolderName) async {
    final cachePath = await getCacheDirectory(imageCacheFolderName);
    await createDirectorySafely(cachePath.path);
    return cachePath;
  }

  Future<String> _tempDirectoryPath() async {
    final defaultDirectory = await getDirectory();
    return path.join(defaultDirectory!.path, 'tmp');
  }

  Future<Directory?> getIosBackupDirectory() async {
    final defaultDirectory = await getDefaultDirectory();
    String dbDir = path.join(defaultDirectory!.path, 'backup');
    await createDirectorySafely(dbDir);
    return Directory(dbDir);
  }

  Future<Directory?> getDirectory({Settings? settings}) async {
    Directory? directory;
    String dPath = "";
    try {
      final setting = settings ?? settingsRepository.currentOrNull;
      dPath = setting?.downloadLocation ?? "";
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Could not get downloadLocation from Isar settings: $e");
      }
    }
    if (Platform.isAndroid) {
      directory = Directory(
        dPath.isEmpty ? "/storage/emulated/0/$appName/" : "$dPath/",
      );
    } else {
      final dir = await _documentsDirectory();
      final p = dPath.isEmpty ? dir.path : dPath;
      // The documents folder on iOS is already named after the app, and a path
      // from another install isn't on this one.
      if (Platform.isIOS) {
        return Directory(Directory(p).existsSync() ? p : dir.path);
      }
      directory = Directory(path.join(p, appName));
    }
    return directory;
  }

  /// The settings of each earlier download folder that still exists.
  Future<List<Settings>> getEarlierDownloadSettings({
    Settings? settings,
  }) async {
    final source = settings ?? settingsRepository.currentOrNull;
    final seen = <String>[(await getDirectory(settings: settings))!.path];
    final earlier = <Settings>[];
    for (final location in source?.earlierDownloadLocations ?? const []) {
      final candidate = Settings(downloadLocation: location);
      final directory = await getDirectory(settings: candidate);
      if (directory == null || !directory.existsSync()) continue;
      if (seen.any((known) => path.equals(known, directory.path))) continue;
      seen.add(directory.path);
      earlier.add(candidate);
    }
    return earlier;
  }

  Future<Directory?> getMangaMainDirectory(
    Chapter chapter, {
    Settings? settings,
  }) async {
    final manga = chapter.manga.value!;
    final itemType = chapter.manga.value!.itemType;
    final itemTypePath = itemType == ItemType.manga
        ? "Manga"
        : itemType == ItemType.anime
        ? "Anime"
        : "Novel";
    final dir = await getDirectory(settings: settings);
    return Directory(
      path.join(
        dir!.path,
        'downloads',
        itemTypePath,
        '${manga.source} (${manga.lang!.toUpperCase()})',
        titleFolderName(manga),
      ),
    );
  }

  Future<Directory?> getMangaChapterDirectory(
    Chapter chapter, {
    Directory? mangaMainDirectory,
    bool? namedById,
  }) async {
    final basedir = mangaMainDirectory ?? await getMangaMainDirectory(chapter);
    return Directory(
      path.join(
        basedir!.path,
        chapterFolderName(chapter, namedById: namedById),
      ),
    );
  }

  Future<Directory?> getDatabaseDirectory() async {
    // macOS denies unsigned builds ~/Documents under iCloud's Desktop &
    // Documents sync, and the database then fails to open.
    final dir = Platform.isMacOS
        ? await getApplicationSupportDirectory()
        : await _documentsDirectory();
    String dbDir;
    if (Platform.isAndroid) return dir;
    if (Platform.isIOS) {
      // Put the database files inside /databases like on Windows, Linux
      // So they are not just in the app folders root dir
      dbDir = path.join(dir.path, 'databases');
    } else {
      dbDir = path.join(dir.path, appName, 'databases');
    }
    await createDirectorySafely(dbDir);
    return Directory(dbDir);
  }

  Future<Directory?> getGalleryDirectory() async {
    String gPath;
    if (Platform.isAndroid) {
      gPath = "/storage/emulated/0/Pictures/$appName/";
    } else {
      gPath = path.join((await getDirectory())!.path, 'Pictures');
    }
    await createDirectorySafely(gPath);
    return Directory(gPath);
  }

  Future<void> createDirectorySafely(String dirPath) async {
    final dir = Directory(dirPath);
    try {
      await dir.create(recursive: true);
    } catch (_) {
      if (await requestPermission()) {
        try {
          await dir.create(recursive: true);
        } catch (e) {
          if (kDebugMode) {
            debugPrint('Initial directory creation failed for $dirPath: $e');
          }
        }
      } else {
        if (kDebugMode) {
          debugPrint('Permission denied. Cannot create: $dirPath');
        }
      }
    }
  }

  Future<Isar> initDB(String? path, {bool inspector = false}) async {
    Directory? dir;
    if (path == null) {
      dir = await getDatabaseDirectory();
    } else {
      dir = Directory(path);
    }

    final isar = await Isar.open(
      [
        MangaSchema,
        ChangedPartSchema,
        ChapterSchema,
        CategorySchema,
        CustomButtonSchema,
        UpdateSchema,
        HistorySchema,
        DownloadSchema,
        SourceSchema,
        SettingsSchema,
        TrackPreferenceSchema,
        TrackSchema,
        SyncPreferenceSchema,
        SourcePreferenceSchema,
        SourcePreferenceStringValueSchema,
        BackupPasswordFallbackSchema,
        TrackerLibraryCacheSchema,
        VocabularyWordSchema,
        LookedUpWordSchema,
        ReadingDaySchema,
      ],
      directory: dir!.path,
      name: "mangayomiDb",
      inspector: inspector,
    );
    try {
      final settings = await isar.settings.get(227);
      if (settings == null) {
        // TV defaults to dark on first run (a fresh library). Only the
        // initial Settings row is seeded, so switching to light later sticks.
        await isar.writeTxn(
          () async => isar.settings.put(
            Settings()
              ..themeIsDark = isTv
              ..followSystemTheme = !isTv,
          ),
        );
      }
    } catch (_) {
      if (await requestPermission()) {
        try {
          final settings = await isar.settings.get(227);
          if (settings == null) {
            // TV defaults to dark on first run (a fresh library). Only the
            // initial Settings row is seeded, so switching to light later sticks.
            await isar.writeTxn(
              () async => isar.settings.put(
                Settings()
                  ..themeIsDark = isTv
                  ..followSystemTheme = !isTv,
              ),
            );
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint("Failed after retry with permission: $e");
          }
        }
      } else {
        if (kDebugMode) {
          debugPrint("Permission denied during Database init fallback.");
        }
      }
    }

    final customButton = await isar.customButtons
        .filter()
        .idIsNotNull()
        .findFirst();
    if (customButton == null) {
      await isar.writeTxn(() => isar.customButtons.put(defaultCustomButton()));
    }

    return isar;
  }
}

/// The player's skip button as a script of its own, for those who use mpv's
/// configuration.
CustomButton defaultCustomButton() => CustomButton(
  title: "+85 s",
  codePress: """local intro_length = mp.get_property_native("user-data/current-anime/intro-length")
aniyomi.right_seek_by(intro_length)""",
  codeLongPress: """aniyomi.int_picker("Change intro length", "%ds", 0, 255, 1, "user-data/current-anime/intro-length")""",
  codeStartup: """function update_button(_, length)
  if length ~= nil then
    if length == 0 then
	  aniyomi.hide_button()
	  return
	else
	  aniyomi.show_button()
	end
    aniyomi.set_button_title("+" .. length .. " s")
  end
end

if \$isPrimary then
  mp.observe_property("user-data/current-anime/intro-length", "number", update_button)
end""",
  isFavourite: true,
  pos: 0,
);

/// A device without the screen that grants it throws (Google TV has none for
/// all files access): that answers no.
Future<bool> askPermission(Permission permission) async {
  try {
    if (await permission.isGranted) return true;
    return (await permission.request()).isGranted;
  } catch (e, stack) {
    recordError(e, stack: stack, source: 'permission ${permission.toString()}');
    return false;
  }
}
