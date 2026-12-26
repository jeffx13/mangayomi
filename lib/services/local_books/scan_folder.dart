import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/downloaded_chapter.dart'
    show soundFolderSuffix;
import 'package:mangayomi/services/local_books/local_directory_resolver.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/local_books/local_folder_providers.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';
import 'package:mangayomi/services/local_books/scan_covers.dart';
import 'package:mangayomi/services/local_books/scan_moves.dart';
import 'package:mangayomi/services/local_books/scan_run.dart';
import 'package:mangayomi/services/local_books/scan_save.dart';
import 'package:mangayomi/services/local_books/scan_titles.dart';
import 'package:mangayomi/services/local_books/title_details.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p;

enum FolderListing { listed, absent, failed }

/// A local folder with the entries at its top, each a title or a title's
/// folder, before any of them is read.
class ListedFolder {
  const ListedFolder(
    this.folder,
    this.folders, {
    required this.looseFiles,
    required this.titleFolders,
  });

  final LocalFolder folder;

  /// Every configured folder, this one where it now is.
  final List<LocalFolder> folders;
  final List<File> looseFiles;
  final List<Directory> titleFolders;

  Set<String> get paths => {
    for (final entry in [...looseFiles, ...titleFolders])
      getLocalVirtualPath(folder, entry.path),
  };
}

/// Finds [localFolder] and lists it, null where that is not to be done.
Future<(FolderListing, ListedFolder?)> listFolder(
  ScanRun run,
  LocalFolder localFolder,
  List<LocalFolder> localFolders,
) async {
  final folderName = localFolder.name?.trim();
  final dirPath = localFolder.path?.trim();
  debugPrint(
    '[LocalLibraryScanner] _scanDirectory start: '
    'name=${folderName?.isNotEmpty == true ? folderName : '<empty>'}, '
    'path=${dirPath?.isNotEmpty == true ? dirPath : '<empty>'}, '
    'platform=${Platform.operatingSystem}, '
    'platformVersion=${Platform.operatingSystemVersion}, '
    'configuredFolders=${localFolders.length}',
  );
  debugPrint(
    '[LocalLibraryScanner] configured local folders: '
    '${localFolders.map(describeLocalFolder).join(' | ')}',
  );
  if (dirPath == null || dirPath.isEmpty) {
    debugPrint(
      '[LocalLibraryScanner] _scanDirectory skipped: empty path for '
      'folder=${folderName?.isNotEmpty == true ? folderName : '<empty>'}',
    );
    return (FolderListing.failed, null);
  }

  final resolvedDirectory = await resolveLocalDirectoryPath(
    dirPath,
    logContext: '_scanDirectory',
  );
  final resolvedDirPath = resolvedDirectory.path;
  final dir = Directory(resolvedDirPath);
  if (resolvedDirPath != dirPath) {
    debugPrint(
      '[LocalLibraryScanner] _scanDirectory using resolved path: '
      'original=$dirPath, resolved=$resolvedDirPath',
    );
  }
  if (resolvedDirectory.followed && folderName != null) {
    run.ref
        .read(localFoldersStateProvider.notifier)
        .follow(folderName, dirPath, resolvedDirPath);
  }
  localFolder = LocalFolder(name: localFolder.name, path: resolvedDirPath);
  localFolders = replaceLocalFolder(localFolders, dirPath, localFolder);
  if (!resolvedDirectory.probe.exists) {
    debugPrint(
      '[LocalLibraryScanner] _scanDirectory skipped: directory does not exist '
      'or is not accessible: $dirPath',
    );
    return (FolderListing.absent, null);
  }

  var listed = true;
  final titleEntities = await listLocalDirectory(
    dir,
    logContext: '_scanDirectory root',
    onError: (_) => listed = false,
  );
  if (!listed) return (FolderListing.failed, null);
  final titleFolders = await localDirectories(
    titleEntities,
    logContext: '_scanDirectory root',
  );
  debugPrint(
    '[LocalLibraryScanner] _scanDirectory root entries: '
    'path=$resolvedDirPath, total=${titleEntities.length}, '
    'folders=${titleFolders.length}, '
    'preview=${debugEntityPreview(titleEntities)}',
  );

  // A book, volume, video or audio file at the top level is a title of its
  // own.
  final looseFiles = (await localFiles(
    titleEntities,
    logContext: '_scanDirectory root',
  )).where((f) => _isLooseTitle(f.path)).toList();
  return (
    FolderListing.listed,
    ListedFolder(
      localFolder,
      localFolders,
      looseFiles: looseFiles,
      titleFolders: titleFolders,
    ),
  );
}

/// Reads the titles of [listed] and saves them.
Future<void> scanFolder(
  ScanRun run,
  ListedFolder listed,
  SavedTitles saved,
) async {
  final ListedFolder(folder: localFolder, folders: localFolders) = listed;
  final scan = _FolderScan(run, localFolder, localFolders, saved);
  for (final file in listed.looseFiles) {
    await scan.looseFile(file);
  }
  for (final folder in listed.titleFolders) {
    await scan.titleFolder(folder);
  }
  final plans = scan.plans;
  run.ahead.remove(localFolder.path);
  followRenamed(run, saved, localFolders, plans);

  run.titleCounts[localFolder.name?.trim() ?? ''] = plans.length;
  run.seen.addAll(plans.map((plan) => plan.path));
  debugPrint(
    '[LocalLibraryScanner] _scanDirectory scan summary: '
    'folder=${localFolder.path}, titles=${plans.length}',
  );

  // Title by title, so a scan cut short keeps what it read.
  for (final plan in plans) {
    try {
      await saveTitle(run, plan, saved, localFolders);
    } catch (e, stack) {
      toastError(
        e,
        stack: stack,
        source: 'local_scan',
        message: localizedMessage(
          (l) => l.library_save_failed(errorToastMessage(e, maxLength: 120)),
        ),
      );
    }
  }
}

bool _isLooseTitle(String path) =>
    !p.basename(path).startsWith('.') &&
    (isBookFile(path) ||
        isArchiveFile(path) ||
        isVideoFile(path) ||
        isAudioFile(path));

bool _isIgnoredSubDirectory(Directory dir) {
  final name = p.basename(dir.path);
  return name.startsWith('.') ||
      name.endsWith('_subtitles') ||
      name.endsWith(soundFolderSuffix);
}

class _FolderScan {
  _FolderScan(this.run, this.folder, this.folders, this.saved);

  final ScanRun run;
  final LocalFolder folder;
  final List<LocalFolder> folders;
  final SavedTitles saved;
  final plans = <TitlePlan>[];
  final _dateNow = DateTime.now().millisecondsSinceEpoch;

  TitlePlan _plan(Manga manga, String path) {
    final plan = TitlePlan(manga, path);
    plans.add(plan);
    return plan;
  }

  Manga _newTitle(String name, String link, ItemType itemType) => Manga(
    favorite: false,
    source: 'local',
    author: '',
    artist: '',
    genre: [],
    imageUrl: '',
    lang: '',
    link: link,
    name: name,
    status: Status.unknown,
    description: '',
    isLocalArchive: true,
    itemType: itemType,
    dateAdded: _dateNow,
    lastUpdate: _dateNow,
    sourceId: null,
  );

  Future<void> _addChapters(
    TitlePlan plan,
    List<FileSystemEntity> items,
    bool imageFolder,
  ) async {
    for (final chapter in items) {
      final relPath = getLocalVirtualPath(folder, chapter.path).trim();
      // Skip if the relative path is empty (invalid entry).
      if (relPath.isEmpty) continue;
      if (await foundFile(chapter, relPath, imageFolder) case final found?) {
        plan.found.add(found);
      }
    }
  }

  Future<void> looseFile(File file) async {
    final relativePath = getLocalVirtualPath(folder, file.path);
    final itemType = isBookFile(file.path)
        ? ItemType.novel
        : isVideoFile(file.path) || isAudioFile(file.path)
        ? ItemType.anime
        : ItemType.manga;
    if (itemType == ItemType.novel &&
        !saved.mangas.containsKey(relativePath) &&
        await run.books.known(file.path)) {
      run.unreadable.add(
        run.books.report(file.path, relativePath, relativePath),
      );
      return;
    }
    final carried = <Chapter>[];
    final manga =
        saved.mangas[relativePath] ??
        reattachTitle(
          run,
          saved,
          folders,
          path: relativePath,
          type: itemType,
          carried: carried,
        ) ??
        _newTitle(
          p.basenameWithoutExtension(file.path),
          relativePath,
          itemType,
        );
    final plan = _plan(manga, relativePath);
    if (carried.isNotEmpty || manga.link != relativePath) plan.changed = true;
    plan.moved.addAll(carried);
    if (itemType == ItemType.manga &&
        await takeArchiveCover(run, manga, file)) {
      plan.changed = true;
    }
    await _addChapters(plan, [file], false);
  }

  Future<void> titleFolder(Directory titleDir) async {
    final title = p.basename(titleDir.path);
    if (title.startsWith('.')) return; // hidden: .Trash, .thumbnails
    final relativePath = getLocalVirtualPath(folder, titleDir.path);

    var titleListed = true;
    final children = await listLocalDirectory(
      titleDir,
      logContext: '_scanDirectory title',
      onError: (_) => titleListed = false,
    );
    if (!titleListed) {
      run.unsure.add(relativePath);
      return;
    }
    final subDirs = await localDirectories(
      children,
      logContext: '_scanDirectory title=$title',
    );
    final files = await localFiles(
      children,
      logContext: '_scanDirectory title=$title',
    );

    // Only directories with image files are manga chapters; subtitle and temp
    // folders must not make anime entries look like manga.
    final imageChapterDirs = <Directory>[];
    for (final subDir in subDirs) {
      if (_isIgnoredSubDirectory(subDir)) continue;
      // A folder that is a chapter and has not changed since is not listed for
      // pictures again.
      final path = getLocalVirtualPath(folder, subDir.path).trim();
      final stamp = saved.chapterStamps[path];
      if (stamp != null && stamp == await stampOf(subDir.path) ||
          await firstImageIn(subDir) != null) {
        imageChapterDirs.add(subDir);
      }
    }
    final archives = files.where((f) => isArchiveFile(f.path)).toList();
    final videos = files.where((f) => isVideoFile(f.path)).toList();
    final books = files.where((f) => isBookFile(f.path)).toList();
    final audio = files.where((f) => isAudioFile(f.path)).toList();
    final folderType = localTitleType(
      hasImageFolders: imageChapterDirs.isNotEmpty,
      hasArchives: archives.isNotEmpty,
      hasVideos: videos.isNotEmpty,
      // Beside an audiobook's sound, a text file is its notes.
      hasBooks: audio.isEmpty
          ? books.isNotEmpty
          : books.any((f) => !isTxtFile(f.path)),
      hasAudio: audio.isNotEmpty,
    );
    if (folderType == null) return;
    final carried = <Chapter>[];
    final existingManga =
        saved.mangas[relativePath] ??
        reattachTitle(
          run,
          saved,
          folders,
          path: relativePath,
          type: folderType,
          carried: carried,
        );
    final manga = existingManga ?? _newTitle(title, relativePath, folderType);
    final plan = _plan(manga, relativePath);
    plan.moved.addAll(carried);
    if (existingManga != null && manga.link != relativePath) {
      manga.link = relativePath;
      plan.changed = true;
    }
    if (carried.isNotEmpty) plan.changed = true;
    // A row keeps its type: files of another kind are not its chapters.
    final itemType = manga.itemType;
    if (itemType != folderType) {
      AppLogger.log(
        '[local] $relativePath is a ${itemType.name} title, but its folder '
        'now reads as ${folderType.name}: files of the other kind are left out',
      );
    }
    final content = titleContent(
      itemType,
      imageFolders: imageChapterDirs.isNotEmpty,
      archives: archives.isNotEmpty,
      videos: videos.isNotEmpty,
      books: books.isNotEmpty,
      audio: audio.isNotEmpty,
    );

    // The cover set in the app wins, then the folder's image, then the book's
    // own.
    if (await takeFolderCover(run, manga, itemType, subDirs, files)) {
      plan.changed = true;
    }
    await _readDetails(plan, title, files);

    // Image folders and archives may be mixed in one manga.
    if (content.imageFolders) {
      await _addChapters(plan, imageChapterDirs, true);
    }
    if (content.archives) await _addChapters(plan, archives, false);
    if (content.videos) await _addChapters(plan, videos, false);
    if (content.books) await _addChapters(plan, books, false);
    if (content.audio) await _addChapters(plan, audio, false);
  }

  Future<void> _readDetails(
    TitlePlan plan,
    String title,
    List<File> files,
  ) async {
    final file = files.where((f) => isDetailsFile(f.path)).firstOrNull;
    if (file == null || !run.downloads.onDevice(file.path)) return;
    try {
      final details = TitleDetails.parse(await file.readAsString());
      // Read on every scan, but only a change marks the title as changed.
      if (details.applyTo(plan.manga)) plan.changed = true;
    } catch (e) {
      AppLogger.log(
        '[local] cannot read ${file.path}: $e',
        logLevel: LogLevel.error,
      );
      run.badDetails.add(title);
    }
  }
}
