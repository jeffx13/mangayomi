import 'dart:io'; // For I/O-operations
import 'dart:ui' as ui;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/local_books/book_chapters.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/services/local_books/local_directory_resolver.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/title_details.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/archive_reader/providers/archive_reader_providers.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as p; // For manipulating file system paths
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/manga.dart'; // Has Manga model and ItemType enum
import 'package:mangayomi/models/chapter.dart'; // Has Chapter model with archivePath
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:shiori/shiori.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart'; // Annotations for code generation
export 'package:mangayomi/services/local_books/local_folders.dart';
part 'file_scanner.g.dart';

@riverpod
class LocalFoldersState extends _$LocalFoldersState {
  @override
  List<LocalFolder> build() => storedLocalFolders(settingsRepository.current);

  void set(List<LocalFolder> value) {
    final current = settingsRepository.current;
    state = normalizeLocalFolders(value);
    final folders = [LocalFolder(name: 'local'), ...state];
    // A removed books folder falls back to the first, so the setting never
    // names a folder that is gone.
    final booksFolderName =
        folders.any((folder) => folder.name == current.booksFolderName)
        ? current.booksFolderName
        : folders.first.name;
    settingsRepository.update((s) {
      s
        ..localFolders = state.map((e) => e.path ?? '').toList()
        ..namedLocalFolders = state
        ..booksFolderName = booksFolderName;
    });
    ref.invalidate(booksFolderNameStateProvider);
  }
}

/// The local folder new books are added to; the app's own by default.
@riverpod
class BooksFolderNameState extends _$BooksFolderNameState {
  @override
  String build() => settingsRepository.current.booksFolderName ?? 'local';

  void set(String value) {
    state = value;
    settingsRepository.update((s) => s.booksFolderName = value);
  }
}

/// Links of titles whose files a scan downloads on any network: the ones
/// opened before anything was read from them.
final _downloadNow = <String>{};

/// Scans `Mangayomi/local` folder (if exists) for Mangas/Animes and imports in library.
///
/// **Folder structure:**
/// ```
/// Mangayomi/local/MangaName/CustomCover.jpg (optional)
/// Mangayomi/local/MangaName/Chapter1/Page1.jpg
/// Mangayomi/local/MangaName/Chapter2.cbz
/// Mangayomi/local/AnimeName/Episode1.mp4
/// Mangayomi/local/NovelName/NovelName.epub
/// Mangayomi/local/Book.epub (a title on its own; also a CBZ or a video)
/// ```
/// New EPUB books are added to the library; one removed from it stays out.
/// A missing file is never removed: opening it shows that it's missing.
/// **Supported filetypes:** (taken from lib/modules/library/providers/local_archive.dart, line 98)
/// ```
/// Videotypes:   mp4, mov, avi, flv, wmv, mpeg, mkv
/// Imagetypes:   jpg, jpeg, png, webp
/// Archivetypes: cbz, zip, cbt, tar
/// Other types: epub
/// ```
@riverpod
Future<void> scanLocalLibrary(Ref ref) async {
  // Callers often await/ignore .future without listening, which would dispose
  // this auto-dispose provider mid-scan and break every ref use below.
  final keepAlive = ref.keepAlive();
  try {
    await scanLocalFolders(ref);
  } finally {
    keepAlive.close();
  }
}

/// The same scan, when requested (pull to refresh): failures and books
/// still downloading from iCloud Drive are reported.
@riverpod
Future<void> refreshLocalLibrary(Ref ref) async {
  final keepAlive = ref.keepAlive();
  try {
    await scanLocalFolders(ref, asked: true);
  } finally {
    keepAlive.close();
  }
}

Future<void> _lastScan = Future.value();

/// Books this scan found not downloaded: iCloud Drive downloads them on
/// Wi-Fi, or when opened.
int _waiting = 0;

/// Books this scan could not read.
final _unreadable = <String>[];

/// Folders already reported as unreachable, so a scan on every start does
/// not repeat it.
final _toldUnreachable = <String>{};

/// Configured folders this scan could not open or list.
final _unreachable = <String>[];

/// Titles whose details.json this scan could not read.
final _badDetails = <String>[];

/// The first error reading a cover from an archive in this scan.
Object? _archiveCoverError;

/// Books that failed to parse, by path, with the size and date they had: one
/// is not parsed again until it changes.
final _unreadableStamps = <String, String>{};

Future<String> _stamp(String path) async {
  try {
    final stat = await File(path).stat();
    return '${stat.size}:${stat.modified.millisecondsSinceEpoch}';
  } catch (_) {
    return '';
  }
}

Future<bool> _knownUnreadable(String path) async =>
    _unreadableStamps[path] == await _stamp(path);

/// Scans the local folders after any scan in progress, so files just added
/// are read and no title is created twice. Returns the names of the books
/// that could not be read.
Future<List<String>> scanLocalFolders(Ref ref, {bool asked = false}) {
  final scan = _lastScan.then((_) => _scanAll(ref, asked));
  _lastScan = scan.then((_) {}, onError: (_) {});
  return scan;
}

Future<List<String>> _scanAll(Ref ref, bool asked) async {
  _waiting = 0;
  _unreadable.clear();
  LocalDirectoryAccess.unreachable.clear();
  _unreachable.clear();
  _badDetails.clear();
  _archiveCoverError = null;
  try {
    // Get /local directory
    final defaultFolder = await getDefaultLocalFolder();
    final customFolders = ref.read(localFoldersStateProvider);
    final localFolders = [?defaultFolder, ...customFolders];
    final existing = await _loadExisting(localFolders);
    for (final folder in localFolders) {
      final opened = await _scanDirectory(ref, folder, localFolders, existing);
      // The app's own folder may not exist yet; that is no fault.
      // A folder whose access was lost is told below as one to pick again.
      if (!opened &&
          !identical(folder, defaultFolder) &&
          !LocalDirectoryAccess.unreachable.contains(folder.path)) {
        _unreachable.add(folder.name ?? p.basename(folder.path ?? ''));
      }
    }
    if (asked && _waiting > 0) {
      botToast(localizedMessage((l) => l.local_icloud_waiting(_waiting)));
    }
    final lost = [
      for (final path in LocalDirectoryAccess.unreachable)
        if (_toldUnreachable.add(path) || asked) p.basename(path),
    ];
    if (lost.isNotEmpty) {
      final names = lost.take(3).join(', ');
      botToast(localizedMessage((l) => l.local_folder_unreachable(names)));
    }
    if (asked && _unreadable.isNotEmpty) {
      final names = _unreadable.take(3).join(', ');
      botToast(localizedMessage((l) => l.local_books_unreadable(names)));
    }
    if (asked && _unreachable.isNotEmpty) {
      final names = _unreachable.take(3).join(', ');
      botToast(localizedMessage((l) => l.local_folders_unreachable(names)));
    }
    if (asked && _badDetails.isNotEmpty) {
      final names = _badDetails.take(3).join(', ');
      botToast(
        localizedMessage((l) => l.error_reading_metadata(names)),
        tone: ShioriToastTone.error,
        second: 4,
      );
    }
    final coverError = _archiveCoverError;
    if (asked && coverError != null) {
      botToast(
        localizedMessage(
          (l) => l.error_reading_archive_cover_image(coverError),
        ),
        tone: ShioriToastTone.error,
        second: 4,
      );
    }
    return [..._unreadable];
  } catch (e, st) {
    AppLogger.log('[local] scan failed: $e\n$st', logLevel: LogLevel.error);
    debugPrint('[LocalLibraryScanner] scan failed: $e');
    if (asked) botToast(localizedMessage((l) => l.local_scan_failed('$e')));
    return [];
  }
}

/// Downloads the iCloud Drive files of the local title at [link] that
/// aren't on the device, on any network, and imports them: used when
/// opening a book that arrived on cellular.
@riverpod
Future<void> downloadLocalTitle(Ref ref, String link) async {
  final keepAlive = ref.keepAlive();
  try {
    final path = await resolveLocalArchivePath(link);
    final waiting = LocalDirectoryAccess.notDownloaded.any(
      (f) => f == path || p.isWithin(path, f),
    );
    if (!waiting) return;
    final title = localVirtualPathFromStoredPath(
      link,
      await getAllLocalFolders(),
    );
    _downloadNow.add(title);
    try {
      await scanLocalFolders(ref);
    } finally {
      _downloadNow.remove(title);
    }
  } finally {
    keepAlive.close();
  }
}

/// Whether a file at the top level of a folder is a title on its own.
bool _isLooseTitle(String path) =>
    !p.basename(path).startsWith('.') &&
    (isBookFile(path) || isArchiveFile(path) || isVideoFile(path));

/// Whether the device is on Wi-Fi: iCloud Drive files are only downloaded
/// on Wi-Fi, unless requested.
Future<bool> _onWifi() async {
  try {
    final links = await Connectivity().checkConnectivity();
    return links.contains(ConnectivityResult.wifi) ||
        links.contains(ConnectivityResult.ethernet);
  } catch (_) {
    return false;
  }
}

/// Makes [path], a file of the title at [title], available to read,
/// downloading it first if iCloud Drive keeps it off the device (on Wi-Fi,
/// or when the title is being opened).
Future<bool> _onDevice(String path, String title) async {
  if (!LocalDirectoryAccess.notDownloaded.contains(path)) return true;
  if (!_downloadNow.contains(title) && !await _onWifi()) return false;
  return LocalDirectoryAccess.ensureDownloaded(path);
}

/// A file or image folder found in a title's folder that has no chapter yet.
typedef _NewChapter = ({
  String path,
  bool imageFolder,
  String virtualPath,
  String titlePath,
});

/// The local titles and chapters already in the library, read once per scan.
class _Existing {
  _Existing(this.mangas, this.chaptersByManga, this.chapterPaths);

  /// Titles by virtual path.
  final Map<String, Manga> mangas;
  final Map<int, List<Chapter>> chaptersByManga;

  /// Virtual paths of the chapters that have a file.
  final Set<String> chapterPaths;
}

Future<_Existing> _loadExisting(List<LocalFolder> localFolders) async {
  final mangas = await mangaRepository.getAllLocal();
  final chapters = await chapterRepository.getAllByMangaIds(
    mangas.map((m) => m.id),
  );
  final chaptersByManga = <int, List<Chapter>>{};
  final chapterPaths = <String>{};
  for (final chap in chapters) {
    chaptersByManga.putIfAbsent(chap.mangaId!, () => []).add(chap);
    final path = chap.archivePath;
    if (path != null && path.isNotEmpty) {
      chapterPaths.add(localVirtualPathFromStoredPath(path, localFolders));
    }
  }
  return _Existing(
    {
      for (final m in mangas)
        localVirtualPathFromStoredPath(m.link!, localFolders): m,
    },
    chaptersByManga,
    chapterPaths,
  );
}

/// False when the folder could not be opened or listed.
Future<bool> _scanDirectory(
  Ref ref,
  LocalFolder localFolder,
  List<LocalFolder> localFolders,
  _Existing existing,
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
    '${localFolders.map(_debugLocalFolder).join(' | ')}',
  );
  if (dirPath == null || dirPath.isEmpty) {
    debugPrint(
      '[LocalLibraryScanner] _scanDirectory skipped: empty path for '
      'folder=${folderName?.isNotEmpty == true ? folderName : '<empty>'}',
    );
    return true;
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
  localFolder = LocalFolder(name: localFolder.name, path: resolvedDirPath);
  localFolders = replaceLocalFolder(localFolders, dirPath, localFolder);
  // Don't do anything if /local doesn't exist
  if (!resolvedDirectory.probe.exists) {
    debugPrint(
      '[LocalLibraryScanner] _scanDirectory skipped: directory does not exist '
      'or is not accessible: $dirPath',
    );
    return false;
  }

  final dateNow = DateTime.now().millisecondsSinceEpoch;

  final mangaMap = existing.mangas;
  final existingPaths = existing.chapterPaths;
  final chaptersByManga = existing.chaptersByManga;
  List<Manga> processedMangas = <Manga>[];
  final newChapters = <_NewChapter>[];

  // If newMangas > 0, save all collected Mangas in library first to get a Manga ID
  int newMangas = 0;

  /// helper function to add chapters to newChapters list
  void addNewChapters(
    List<FileSystemEntity> items,
    bool imageFolder,
    String titlePath,
  ) {
    for (final chapter in items) {
      final relPath = getLocalVirtualPath(localFolder, chapter.path).trim();
      // Skip if the relative path is empty (invalid entry).
      if (relPath.isEmpty) continue;

      if (!existingPaths.contains(relPath)) {
        newChapters.add((
          path: chapter.path,
          imageFolder: imageFolder,
          virtualPath: relPath,
          titlePath: titlePath,
        ));
        existingPaths.add(relPath);
      }
    }
  }

  Manga newTitle(String name, String link, ItemType itemType) {
    newMangas++;
    return Manga(
      // New books are added to the library right away.
      favorite: itemType == ItemType.novel,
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
      dateAdded: dateNow,
      lastUpdate: dateNow,
      sourceId: null,
    );
  }

  var listed = true;
  final titleEntities = await listLocalDirectory(
    dir,
    logContext: '_scanDirectory root',
    onError: (_) => listed = false,
  );
  if (!listed) return false;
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

  // A book, volume or video at the top level is a title of its own.
  final looseFiles = (await localFiles(
    titleEntities,
    logContext: '_scanDirectory root',
  )).where((f) => _isLooseTitle(f.path)).toList();
  for (final file in looseFiles) {
    final relativePath = getLocalVirtualPath(localFolder, file.path);
    final itemType = isBookFile(file.path)
        ? ItemType.novel
        : isVideoFile(file.path)
        ? ItemType.anime
        : ItemType.manga;
    if (itemType == ItemType.novel &&
        !mangaMap.containsKey(relativePath) &&
        await _knownUnreadable(file.path)) {
      _unreadable.add(p.basename(file.path));
      continue;
    }
    final manga =
        mangaMap[relativePath] ??
        newTitle(p.basenameWithoutExtension(file.path), relativePath, itemType);
    if (itemType == ItemType.manga &&
        manga.customCoverImage == null &&
        await _onDevice(file.path, relativePath)) {
      final cover = (await _readMangaFolderCover(ref, relativePath, const [], [
        file,
      ]))?.coverIfSmall;
      if (cover != null) {
        manga.customCoverImage = cover;
        manga.lastUpdate = dateNow;
      }
    }
    processedMangas.add(manga);
    addNewChapters([file], false, relativePath);
  }

  // Iterate over each sub-directory (each representing a title, Manga or Anime)
  for (final folder in titleFolders) {
    final title = p.basename(folder.path); // Anime/Manga title
    if (title.startsWith('.')) continue; // hidden: .Trash, .thumbnails
    String relativePath = getLocalVirtualPath(localFolder, folder.path);

    // List all folders and files inside a Manga/Anime title
    final children = await listLocalDirectory(
      folder,
      logContext: '_scanDirectory title',
    );
    final subDirs = await localDirectories(
      children,
      logContext: '_scanDirectory title=$title',
    );
    final files = await localFiles(
      children,
      logContext: '_scanDirectory title=$title',
    );

    // Determine itemtype. Only directories with image files are manga chapters;
    // subtitle/temp folders must not make anime entries look like manga.
    final imageChapterDirs = <Directory>[];
    for (final subDir in subDirs) {
      if (_isIgnoredLocalSubDirectory(subDir)) continue;
      if (await _firstImageFileInDirectory(subDir) != null) {
        imageChapterDirs.add(subDir);
      }
    }
    final hasImagesFolders = imageChapterDirs.isNotEmpty;
    final hasArchives = files.any((f) => isArchiveFile(f.path));
    final hasVideos = files.any((f) => isVideoFile(f.path));
    final hasEpubs = files.any((f) => isBookFile(f.path));
    debugPrint(
      '[LocalLibraryScanner] _scanDirectory title scan: '
      'title=$title, relativePath=$relativePath, children=${children.length}, '
      'folders=${subDirs.length}, files=${files.length}, '
      'imageFolders=${imageChapterDirs.length}, archives=$hasArchives, '
      'videos=$hasVideos, epubs=$hasEpubs, '
      'preview=${debugEntityPreview(children)}',
    );
    final itemType = localTitleType(
      hasImageFolders: hasImagesFolders,
      hasArchives: hasArchives,
      hasVideos: hasVideos,
      hasBooks: hasEpubs,
    );
    if (itemType == null) {
      debugPrint(
        '[LocalLibraryScanner] _scanDirectory title skipped: '
        'no supported local content found for $title',
      );
      continue; // nothing to import from this folder
    }
    // Does Manga/Anime already exist in library?
    bool existingManga = mangaMap.containsKey(relativePath);

    // Create new Manga entry if it doesn't already exist
    Manga manga;
    if (existingManga) {
      manga = mangaMap[relativePath]!;
      if (manga.link != relativePath) {
        manga.link = relativePath;
        manga.lastUpdate = dateNow;
      }
    } else {
      manga = newTitle(title, relativePath, itemType);
    }

    // Detect a cover in the item root, otherwise derive one from the first
    // local chapter so local-only folders do not fall back to the blank image.
    final imageFiles = files.where((f) => isLocalImageFile(f.path)).toList();
    final coverFile = _findCoverFile(imageFiles);
    Uint8List? coverBytes;
    if (coverFile != null) {
      try {
        coverBytes = await coverFile.readAsBytes();
        if (itemType == ItemType.manga &&
            await _isMostlyBlankWhiteImage(coverBytes)) {
          coverBytes = await _readMangaFolderCover(
            ref,
            relativePath,
            subDirs,
            files,
          );
        }
      } catch (e) {
        botToast(
          localizedMessage((l10n) => l10n.error_reading_cover_image(e)),
          tone: ShioriToastTone.error,
          second: 4,
        );
      }
    } else if (itemType == ItemType.manga && manga.customCoverImage == null) {
      coverBytes = await _readMangaFolderCover(
        ref,
        relativePath,
        subDirs,
        files,
      );
    }

    if (coverBytes != null) {
      final coverImage = coverBytes.coverIfSmall;
      if (coverImage != null &&
          !_sameBytes(manga.customCoverImage, coverImage)) {
        manga.customCoverImage = coverImage;
        manga.lastUpdate = dateNow;
      }
    }

    final detailsFile = files.where((f) => isDetailsFile(f.path)).firstOrNull;
    if (detailsFile != null) {
      try {
        final details = TitleDetails.parse(await detailsFile.readAsString());
        // Read on every scan, but only a change marks the title as updated.
        if (_applyDetails(manga, details)) manga.lastUpdate = dateNow;
      } catch (e) {
        AppLogger.log(
          '[local] cannot read ${detailsFile.path}: $e',
          logLevel: LogLevel.error,
        );
        _badDetails.add(title);
      }
    }

    processedMangas.add(manga);

    // Scan chapters/episodes
    if (hasImagesFolders) {
      // Each subdirectory is a chapter
      addNewChapters(imageChapterDirs, hasImagesFolders, relativePath);
    } // Possible that image folders and archives are mixed in one manga
    if (hasArchives) {
      // Each .cbz/.zip file is a chapter
      final archives = files.where((f) => isArchiveFile(f.path)).toList();
      addNewChapters(archives, false, relativePath);
    }
    if (hasVideos) {
      // Each .mp4 is an episode
      final videos = files.where((f) => isVideoFile(f.path)).toList();
      addNewChapters(videos, false, relativePath);
    }
    if (hasEpubs) {
      // Each .epub
      final epubs = files.where((f) => isBookFile(f.path)).toList();
      addNewChapters(epubs, false, relativePath);
    }
  }

  debugPrint(
    '[LocalLibraryScanner] _scanDirectory scan summary: '
    'folder=$resolvedDirPath, processedMangas=${processedMangas.length}, '
    'newMangas=$newMangas, newChapters=${newChapters.length}',
  );

  final changedMangas = <Manga>[];
  for (var manga in processedMangas) {
    if (manga.lastUpdate == dateNow) {
      // Filter out items that haven't been changed
      changedMangas.add(manga);
    }
  }
  try {
    // Save all new and changed items to the library
    await mangaRepository.putAll(_freshTitles(changedMangas));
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

  // If new Mangas have been added (no Id to save Chapters)
  if (newMangas > 0) {
    // Copy processedMangas
    List<Manga> newAddedMangas = processedMangas;
    // Fetch all existing mangas in library that are in /local (or \local)
    final savedMangas = await mangaRepository.getAllLocal();
    final processedPaths = {
      for (final m in processedMangas)
        localVirtualPathFromStoredPath(m.link, localFolders),
    };
    newAddedMangas = savedMangas
        .where(
          (m) => processedPaths.contains(
            localVirtualPathFromStoredPath(m.link, localFolders),
          ),
        )
        .toList();
    processedMangas.clear();
    processedMangas = newAddedMangas;
  }

  final chaptersToSave = <Chapter>[];
  final touchedBooks = <Manga>{};
  // Titles with a book that failed to parse.
  final unreadableTitles = <Manga>{};
  // Titles this scan changed. Only these are saved: copies read when the
  // scan started would undo changes made to the others in the meantime.
  final mangasToSave = <Manga>{};
  final mangaByPath = {
    for (var m in processedMangas)
      localVirtualPathFromStoredPath(m.link, localFolders): m,
  };

  for (final newChapter in newChapters) {
    final chapterPath = newChapter.path;
    final virtualChapterPath = newChapter.virtualPath;
    final mangaPath = newChapter.titlePath;
    final manga = mangaByPath[mangaPath];
    if (manga != null) {
      if (manga.itemType == ItemType.novel) {
        // Not downloaded and on cellular: the book is listed, and its sections
        // are read on Wi-Fi or when it's opened.
        if (!await _onDevice(chapterPath, mangaPath)) {
          _waiting++;
          continue;
        }
        if (!isEpubFile(chapterPath)) {
          // Kindle and FB2 books get one chapter; the reader reads their
          // contents.
          chaptersToSave.add(
            Chapter(
              mangaId: manga.id,
              name: p.basenameWithoutExtension(chapterPath),
              archivePath: virtualChapterPath,
            )..manga.value = manga,
          );
          touchedBooks.add(manga);
          if (manga.lastUpdate != dateNow) {
            manga.lastUpdate = dateNow;
            mangasToSave.add(manga);
          }
          continue;
        }
        final EpubStructure book;
        if (await _knownUnreadable(chapterPath)) {
          _unreadable.add(p.basename(chapterPath));
          unreadableTitles.add(manga);
          continue;
        }
        try {
          book = await readEpubStructureInIsolate(chapterPath);
        } catch (e) {
          AppLogger.log('[local] cannot read the book $chapterPath: $e');
          debugPrint('[LocalLibraryScanner] cannot read the book: $e');
          _unreadable.add(p.basename(chapterPath));
          _unreadableStamps[chapterPath] = await _stamp(chapterPath);
          unreadableTitles.add(manga);
          continue;
        }
        _unreadableStamps.remove(chapterPath);

        if (book.cover?.coverIfSmall case final cover?) {
          manga.customCoverImage = cover;
          mangasToSave.add(manga);
        }
        _takeBookDetails(manga, book, loose: mangaPath == virtualChapterPath);
        mangasToSave.add(manga);
        touchedBooks.add(manga);
        // Chapters synced from another device that splits the book into the
        // same sections: use theirs, with their progress. Only this file's
        // chapters (a title's other volumes keep theirs), and none are dropped,
        // since rows matched by URL alone may belong to another device.
        final sections = {for (final c in book.chapterRows) c.id};
        final synced = [
          for (final c in chaptersByManga[manga.id] ?? const <Chapter>[])
            if ((c.archivePath ?? '').isEmpty && sections.contains(c.url)) c,
        ];
        if (book.chapterRows.isNotEmpty) {
          _followContents(
            book,
            synced,
            manga,
            virtualChapterPath,
            chaptersToSave,
          );
        } else {
          chaptersToSave.add(
            Chapter(
              mangaId: manga.id,
              name: book.title.isEmpty
                  ? p.basenameWithoutExtension(chapterPath)
                  : book.title,
              archivePath: virtualChapterPath,
              downloadSize: null,
            )..manga.value = manga,
          );
        }
      } else {
        final chapterFile = File(chapterPath);
        final chap = Chapter(
          mangaId: manga.id,
          name: newChapter.imageFolder
              ? p.basename(chapterPath)
              : p.basenameWithoutExtension(chapterPath),
          dateUpload: dateNow.toString(),
          archivePath: virtualChapterPath,
          downloadSize: chapterFile.existsSync()
              ? chapterFile.lengthSync().formattedFileSize()
              : null,
        );
        chaptersToSave.add(chap);
      }
      if (manga.lastUpdate != dateNow) {
        manga.lastUpdate = dateNow;
        mangasToSave.add(manga);
      }
    }
  }
  try {
    if (mangasToSave.isNotEmpty) {
      await mangaRepository.putAll(_freshTitles(mangasToSave));
    }
  } catch (e) {
    botToast(
      localizedMessage(
        (l10n) => l10n.error_saving_chapter_episode_to_library(e),
      ),
      tone: ShioriToastTone.error,
      second: 4,
    );
  }
  try {
    if (chaptersToSave.isNotEmpty) {
      final mangaMap = {for (final m in processedMangas) m.id: m};
      final rows = _freshChapters(chaptersToSave);
      await chapterRepository.writeTransactionAsync(() async {
        for (final chap in rows) {
          final manga = mangaMap[chap.mangaId];
          if (manga != null) {
            chap.manga.value = manga;
          }
        }
        await chapterRepository.putAllAsync(rows);

        for (final chap in rows) {
          await chap.manga.save();
        }
      });
    }
    for (final manga in touchedBooks) {
      await numberBookFilesAsOne(manga, localFolders);
    }
    // A title this scan made for books that all failed has nothing to open.
    for (final manga in unreadableTitles) {
      if (manga.dateAdded == dateNow &&
          manga.id != null &&
          !chaptersToSave.any((c) => c.mangaId == manga.id)) {
        await mangaRepository.delete(manga.id!);
      }
    }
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
  return true;
}

/// [scanned] titles for saving: the scan's own fields on the rows as they are
/// now, so a title changed while books were read keeps its favorite, categories
/// and progress. New titles are saved as they are.
List<Manga> _freshTitles(Iterable<Manga> scanned) {
  final list = scanned.toList();
  final fresh = {
    for (final m in mangaRepository.getAllByIds([for (final m in list) ?m.id]))
      ?m?.id: ?m,
  };
  return [
    for (final m in list)
      if (m.id == null)
        m
      else if (fresh[m.id] case final row?)
        row
          ..name = m.name
          ..author = m.author
          ..artist = m.artist
          ..description = m.description
          ..genre = m.genre
          ..status = m.status
          ..customCoverImage = m.customCoverImage
          ..link = m.link
          ..lastUpdate = m.lastUpdate,
  ];
}

/// The same for chapters: [scanned] rows that already exist take the scan's
/// fields onto the stored row, which keeps its reading progress.
List<Chapter> _freshChapters(List<Chapter> scanned) {
  final fresh = {
    for (final c in chapterRepository.getAllByIds([
      for (final c in scanned) ?c.id,
    ]))
      ?c?.id: ?c,
  };
  return [
    for (final c in scanned)
      if (c.id == null)
        c
      else if (fresh[c.id] case final row?)
        row
          ..archivePath = c.archivePath
          ..name = c.name
          ..number = c.number
          ..depth = c.depth
          ..manga.value = c.manga.value,
  ];
}

/// Applies the fields [details] gives to [manga]; true when one differs.
bool _applyDetails(Manga manga, TitleDetails details) {
  final index = details.status;
  final status = index == null
      ? null
      : index >= 0 && index < Status.values.length
      ? Status.values[index]
      : Status.unknown;
  final changed =
      (details.name != null && manga.name != details.name) ||
      (details.description != null &&
          manga.description != details.description) ||
      (details.artist != null && manga.artist != details.artist) ||
      (details.author != null && manga.author != details.author) ||
      (details.genre != null && !listEquals(manga.genre, details.genre)) ||
      (status != null && manga.status != status);
  if (!changed) return false;
  manga
    ..name = details.name ?? manga.name
    ..description = details.description ?? manga.description
    ..artist = details.artist ?? manga.artist
    ..author = details.author ?? manga.author
    ..genre = details.genre ?? manga.genre
    ..status = status ?? manga.status;
  return true;
}

/// Matches [existing] rows of [book] to its contents, into [save]: one per
/// chapter, in the book's order, nested, keeping each one's id and
/// progress.
void _followContents(
  EpubStructure book,
  List<Chapter> existing,
  Manga manga,
  String archivePath,
  List<Chapter> save,
) {
  final byId = {for (final c in existing) c.id!: c};
  final plan = planBookRows(book, [
    for (final c in existing) (id: c.id!, url: c.url ?? ''),
  ]);
  for (final row in plan.rows) {
    final chapter =
        byId[row.id] ??
        Chapter(
          mangaId: manga.id,
          name: row.chapter.name,
          archivePath: archivePath,
          url: row.chapter.id,
          downloadSize: null,
        );
    save.add(
      chapter
        ..archivePath = archivePath
        ..name = row.chapter.name
        ..number = row.number.toDouble()
        ..depth = row.chapter.depth
        ..manga.value = manga,
    );
  }
}

/// Numbers a title's book files as one: the files in natural name order,
/// each one's chapters in the book's order.
Future<void> numberBookFilesAsOne(
  Manga manga,
  List<LocalFolder> localFolders,
) async {
  final rows = chapterRepository
      .getAllByMangaId(manga.id)
      .where((c) => (c.archivePath ?? '').isNotEmpty)
      .toList();
  final numbers = renumberAcrossFiles([
    for (final c in rows)
      (
        id: c.id!,
        file: localVirtualPathFromStoredPath(c.archivePath, localFolders),
        number: c.number,
      ),
  ]);
  if (numbers.isEmpty) return;
  await chapterRepository.putAll([
    for (final c in rows)
      if (numbers[c.id] case final n?) c..number = n,
  ]);
}

/// Takes a book's authors and description from the book itself when no
/// details.json gave them; a book on its own also takes its title.
void _takeBookDetails(Manga manga, EpubStructure book, {required bool loose}) {
  final author = book.authors.join(', ');
  if ((manga.author ?? '').isEmpty && author.isNotEmpty) {
    manga.author = author;
  }
  if ((manga.description ?? '').isEmpty && book.description.isNotEmpty) {
    manga.description = book.description;
  }
  if (loose && book.title.isNotEmpty && book.title != 'Untitled') {
    manga.name = book.title;
  }
}

File? _findCoverFile(List<File> imageFiles) {
  if (imageFiles.isEmpty) return null;
  final sorted = [...imageFiles]..sort((a, b) => a.path.compareTo(b.path));
  final namedCover = sorted.where((file) {
    final name = p.basenameWithoutExtension(file.path).toLowerCase();
    return name == 'cover' ||
        name == 'folder' ||
        name == 'poster' ||
        name == 'thumbnail' ||
        name.contains('cover');
  }).firstOrNull;
  return namedCover ?? (sorted.length == 1 ? sorted.first : null);
}

Future<Uint8List?> _readMangaFolderCover(
  Ref ref,
  String title,
  List<Directory> subDirs,
  List<File> files,
) async {
  final chapterDirs =
      subDirs.where((dir) => !dir.path.endsWith("_subtitles")).toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  for (final dir in chapterDirs) {
    final imageFile = await _firstImageFileInDirectory(dir);
    if (imageFile == null) continue;
    try {
      return await imageFile.readAsBytes();
    } catch (e) {
      botToast(
        localizedMessage((l10n) => l10n.error_reading_chapter_cover_image(e)),
        tone: ShioriToastTone.error,
        second: 4,
      );
    }
  }

  final archives = files.where((file) => isArchiveFile(file.path)).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final archive in archives) {
    if (!await _onDevice(archive.path, title) ||
        await _knownUnreadable(archive.path)) {
      continue;
    }
    try {
      final data = await ref.read(
        getArchivesDataFromFileProvider(archive.path).future,
      );
      _unreadableStamps.remove(archive.path);
      return data.$3;
    } catch (e) {
      AppLogger.log(
        '[local] cannot read a cover from ${archive.path}: $e',
        logLevel: LogLevel.error,
      );
      _unreadableStamps[archive.path] = await _stamp(archive.path);
      _archiveCoverError ??= e;
    }
  }
  return null;
}

Future<File?> _firstImageFileInDirectory(Directory dir) async {
  try {
    final entities = await listLocalDirectory(
      dir,
      logContext: '_firstImageFileInDirectory',
    );
    final imageFiles =
        (await localFiles(
            entities,
            logContext: '_firstImageFileInDirectory',
          )).where((file) => isLocalImageFile(file.path)).toList()
          ..sort((a, b) => a.path.compareTo(b.path));
    return imageFiles.firstOrNull;
  } catch (e) {
    debugPrint(
      '[LocalLibraryScanner] _firstImageFileInDirectory failed: '
      'path=${dir.path}, error=$e',
    );
    return null;
  }
}

bool _isIgnoredLocalSubDirectory(Directory dir) {
  final name = p.basename(dir.path);
  return name.startsWith('.') || name.endsWith('_subtitles');
}

bool _sameBytes(List<int>? a, List<int> b) {
  if (a == null || a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

Future<bool> _isMostlyBlankWhiteImage(Uint8List bytes) async {
  try {
    final codec = await ui.instantiateImageCodec(
      bytes,
      targetWidth: 12,
      targetHeight: 12,
    );
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    codec.dispose();
    if (byteData == null) return false;

    final data = byteData.buffer.asUint8List();
    var total = 0;
    var white = 0;
    for (var i = 0; i + 3 < data.length; i += 4) {
      total++;
      if (data[i] >= 250 &&
          data[i + 1] >= 250 &&
          data[i + 2] >= 250 &&
          data[i + 3] >= 250) {
        white++;
      }
    }
    return total > 0 && white / total > 0.95;
  } catch (_) {
    return false;
  }
}

String _debugLocalFolder(LocalFolder folder) {
  final name = folder.name?.trim();
  final path = folder.path?.trim();
  return 'name=${name?.isNotEmpty == true ? name : '<empty>'}, '
      'path=${path?.isNotEmpty == true ? path : '<empty>'}';
}
