import 'dart:async';
import 'dart:io'; // For I/O-operations
import 'dart:math' show max;
import 'dart:ui' as ui;

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:mangayomi/utils/connectivity.dart';
import 'package:collection/collection.dart' show compareNatural;
import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/local_books/book_chapters.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/services/local_books/local_directory_resolver.dart';
import 'package:mangayomi/services/local_books/folder_rules.dart';
import 'package:mangayomi/services/local_books/local_folder_edits.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/removed_folders.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';
import 'package:mangayomi/services/local_books/local_sync.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';
import 'package:mangayomi/services/sync/sync_entity_applier.dart'
    show uniqueChapterNamed;
import 'package:mangayomi/services/local_books/title_details.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/services/local_books/scan_rules.dart';
import 'package:mangayomi/services/archive_reader/providers/archive_reader_providers.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/open_rules.dart'
    show DownloadResult;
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

  /// Saves [value] as the folders. [removing] is the name of a folder that
  /// left: its titles are hidden until a folder of that name comes back.
  void set(List<LocalFolder> value, {String? removing}) {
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
        ..removedLocalFolders = removedFolderNames(
          current.removedLocalFolders ?? const [],
          removing: removing,
          configured: state.map((f) => f.name ?? ''),
        )
        ..booksFolderName = booksFolderName;
    });
    ref.invalidate(booksFolderNameStateProvider);
    ref.invalidate(removedLocalFoldersProvider);
  }

  /// Adds the folder at [path] under its own name, and returns the name.
  String add(String path) {
    set([...state, LocalFolder(name: defaultFolderName(path), path: path)]);
    return state.last.name ?? '';
  }

  /// Renames [name] to [newName] (checked by [checkFolderName]); its titles
  /// and the books folder setting follow.
  Future<void> rename(String name, String newName) async {
    newName = newName.trim();
    if (newName == name) return;
    final booksFolder = settingsRepository.current.booksFolderName;
    await renameFolderRows(name, newName);
    set([
      for (final f in state)
        f.name == name ? LocalFolder(name: newName, path: f.path) : f,
    ]);
    if (booksFolder == name) {
      ref.read(booksFolderNameStateProvider.notifier).set(newName);
    }
  }

  /// Points [name] at [path], keeping its name and titles.
  void changeLocation(String name, String path) {
    final old = state.where((f) => f.name == name).firstOrNull?.path;
    set([
      for (final f in state)
        f.name == name ? LocalFolder(name: name, path: path) : f,
    ]);
    if (old == null) return;
    final kept = overlappingFolder(path, [
      LocalFolder(path: old),
    ], ignoreCase: foldersIgnoreCase);
    // The new place inside the old one needs the access the old one holds.
    if (kept == null || kept.relation == PathRelation.around) {
      LocalDirectoryAccess.release(old);
    }
  }

  /// Takes [name] off the list and gives up its iOS access; its titles stay,
  /// hidden.
  void remove(String name) {
    final path = state.where((f) => f.name == name).firstOrNull?.path;
    set(state.where((f) => f.name != name).toList(), removing: name);
    if (path != null) LocalDirectoryAccess.release(path);
  }

  /// Saves where iOS now has the folder [name] that was at [from].
  void follow(String name, String from, String to) => set([
    for (final f in state)
      f.name == name && f.path == from ? LocalFolder(name: name, path: to) : f,
  ]);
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

/// Scans the local folders for manga, anime and books and saves them as
/// titles; a title joins the library only when the user adds it.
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
/// A title whose files are gone from a reachable folder stays while it is in
/// the library; one outside it leaves after two scans in a row miss it.
/// **Supported filetypes:** (taken from lib/modules/library/providers/local_archive.dart, line 98)
/// ```
/// Videotypes:   mp4, mov, avi, flv, wmv, mpeg, mkv
/// Imagetypes:   jpg, jpeg, png, webp
/// Archivetypes: cbz, zip, cbt, tar
/// Other types: epub
/// ```
///
/// `ref.read(localScanProvider)()` runs it, with `asked: true` when the user
/// asked (pull to refresh) so failures and books still in iCloud Drive are
/// reported. Its Ref outlives every scan, so one asked for while another
/// runs follows it, as [scanLocalFolders] does.
@Riverpod(keepAlive: true)
Future<List<String>> Function({bool asked}) localScan(Ref ref) =>
    ({bool asked = false}) => scanLocalFolders(ref, asked: asked);

final _gate = ScanGate<List<String>>();

/// Whether a request for the next scan asked for its problems to be
/// reported.
bool _askedNext = false;

/// Books this scan found not downloaded (iCloud Drive downloads them on
/// Wi-Fi, or when opened) or could not read.
final _unreadable = <UnreadableFile>[];

/// Title folders this scan found no supported file in.
final _skipped = <String>[];

/// Folders with titles seen, listed, and not, by this scan.
final _folderReports = <FolderReport>[];

/// The scan's report, for the screens: replaced by each scan.
@Riverpod(keepAlive: true)
class LocalScanReportState extends _$LocalScanReportState {
  @override
  LocalScanReport build() => const LocalScanReport();

  void set(LocalScanReport report) => state = report;
}

/// The titles each scan missed, in a row.
final _misses = ScanMisses();

/// The titles the previous scan found missing.
var _lastMissing = <String>{};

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
/// is not parsed again until it changes, or the user asks for a scan.
final _unreadableStamps = <String, String>{};

Future<String> _stamp(String path) async {
  try {
    final stat = await File(path).stat();
    return fileStamp(stat.size, stat.modified.millisecondsSinceEpoch);
  } catch (_) {
    return '';
  }
}

/// The error each book in [_unreadableStamps] failed with.
final _unreadableErrors = <String, String>{};

Future<bool> _knownUnreadable(String path) async =>
    _unreadableStamps[path] == await _stamp(path);

UnreadableFile _cantRead(String path, String virtualPath, String title) =>
    UnreadableFile(
      path: virtualPath,
      title: title,
      reason: UnreadableReason.cantRead,
      error: _unreadableErrors[path],
    );

/// Scans the local folders after any scan in progress, so files just added
/// are read and no title is created twice; requests made meanwhile share one
/// scan. Returns the names of the books that could not be read.
Future<List<String>> scanLocalFolders(Ref ref, {bool asked = false}) {
  if (asked) _askedNext = true;
  return _gate.run(() {
    final report = _askedNext;
    _askedNext = false;
    return _scanAll(ref, report);
  });
}

/// Local novels an older build put in the library on its own leave it; their
/// chapters, progress and history stay. Checked on every scan, as sync can
/// bring one in, and dated [localNovelsAskedFrom], so that a book added again
/// on another device since wins over this in sync.
Future<void> _leaveOldLibrary() async {
  final novels = [
    for (final m in await mangaRepository.getAllLocal())
      if (leftInLibrary(m))
        m
          ..favorite = false
          ..updatedAt = localNovelsAskedFrom,
  ];
  if (novels.isNotEmpty) await mangaRepository.putAll(novels);
}

/// What the scan saw of the folders, for deciding which titles are missing.
class _Outcome {
  /// Names of the folders whose listing succeeded.
  final reachable = <String>{};

  /// Links of the titles found, and of those whose own folder could not be
  /// listed.
  final seen = <String>{};
  final unsure = <String>{};
  final titleCounts = <String, int>{};
}

enum _Listing { listed, absent, failed }

Future<List<String>> _scanAll(Ref ref, bool asked) async {
  _unreadable.clear();
  _skipped.clear();
  _folderReports.clear();
  LocalDirectoryAccess.unreachable.clear();
  _unreachable.clear();
  _badDetails.clear();
  _archiveCoverError = null;
  _toDownload.clear();
  _syncedMeanwhile = false;
  if (asked) {
    _unreadableStamps.clear();
    _unreadableErrors.clear();
  }
  try {
    await _leaveOldLibrary();
    final defaultFolder = await getDefaultLocalFolder();
    final customFolders = ref.read(localFoldersStateProvider);
    final localFolders = [?defaultFolder, ...customFolders];
    final existing = await _loadExisting(localFolders);
    final outcome = _Outcome();
    for (final folder in localFolders) {
      _Listing listing;
      try {
        listing = await _scanDirectory(
          ref,
          folder,
          localFolders,
          existing,
          outcome,
        );
      } catch (e, st) {
        AppLogger.log(
          '[local] scan of ${_debugLocalFolder(folder)} failed: $e\n$st',
          logLevel: LogLevel.error,
        );
        listing = _Listing.failed;
      }
      final name = folder.name?.trim() ?? p.basename(folder.path ?? '');
      // The app's own folder may not exist yet; that is no fault.
      final own = identical(folder, defaultFolder);
      final listed =
          listing == _Listing.listed || (own && listing == _Listing.absent);
      // A folder whose access was lost is told below as one to pick again.
      final lost = LocalDirectoryAccess.unreachable.contains(folder.path);
      if (listed) {
        outcome.reachable.add(name);
      } else if (!own && !lost) {
        _unreachable.add(name);
      }
      _folderReports.add(
        FolderReport(
          name,
          listed
              ? FolderReach.reachable
              : lost
              ? FolderReach.accessLost
              : FolderReach.cantReach,
          outcome.titleCounts[name] ?? 0,
        ),
      );
    }
    final (missingIds, unlistedIds) = await _settleMissing(existing, outcome);
    ref
        .read(localScanReportStateProvider.notifier)
        .set(
          LocalScanReport(
            folders: [..._folderReports],
            unreadable: [..._unreadable],
            skipped: [..._skipped],
            missingIds: missingIds,
            unlistedIds: {...unlistedIds, ...existing.shadowed},
          ),
        );
    unawaited(_downloadThenScan(ref));
    if (_syncedMeanwhile) unawaited(scanLocalFolders(ref));
    final waiting = _unreadable
        .where((u) => u.reason == UnreadableReason.notDownloaded)
        .length;
    if (asked && waiting > 0) {
      botToast(localizedMessage((l) => l.local_icloud_waiting(waiting)));
    }
    final lost = [
      for (final path in LocalDirectoryAccess.unreachable)
        if (_toldUnreachable.add(path) || asked) p.basename(path),
    ];
    if (lost.isNotEmpty) {
      final names = lost.take(3).join(', ');
      botToast(localizedMessage((l) => l.local_folder_unreachable(names)));
    }
    final unreadable = [
      for (final u in _unreadable)
        if (u.reason == UnreadableReason.cantRead) p.basename(u.path),
    ];
    if (asked && unreadable.isNotEmpty) {
      final names = unreadable.take(3).join(', ');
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
    return unreadable;
  } catch (e, st) {
    AppLogger.log('[local] scan failed: $e\n$st', logLevel: LogLevel.error);
    debugPrint('[LocalLibraryScanner] scan failed: $e');
    if (asked) botToast(localizedMessage((l) => l.local_scan_failed('$e')));
    return [];
  }
}

/// Finds the titles of reachable folders with none of their files, and
/// drops those outside the library that two scans in a row missed, unless
/// something was read in them. Returns the missing titles' ids and those
/// kept unlisted.
Future<(Set<int>, Set<int>)> _settleMissing(
  _Existing existing,
  _Outcome outcome,
) async {
  final missing = missingTitles(
    titles: existing.mangas.keys,
    reachable: outcome.reachable,
    seen: outcome.seen,
    unsure: outcome.unsure,
  );
  final gone = _misses.record(missed: missing, seen: outcome.seen);
  _lastMissing = missing;
  final wipe = <Manga>[];
  final unlisted = <int>{};
  for (final link in gone) {
    final manga = existing.mangas[link];
    if (manga == null || manga.favorite == true) continue;
    final read = titleHasProgress(
      manga,
      existing.chaptersByManga[manga.id] ?? const <Chapter>[],
    );
    if (read) {
      unlisted.add(manga.id!);
    } else {
      wipe.add(manga);
    }
  }
  if (wipe.isNotEmpty) await mangaRepository.wipeMangas(wipe);
  final wiped = {for (final m in wipe) m.id};
  return (
    {
      for (final link in missing)
        if (existing.mangas[link]?.id case final id?)
          if (!wiped.contains(id)) id,
    },
    unlisted,
  );
}

/// Downloads the iCloud Drive files of the local title at [link] that
/// aren't on the device, on any network, and imports them: used when
/// opening a book that arrived on cellular. It does not wait for a scan.
@riverpod
Future<void> downloadLocalTitle(Ref ref, String link) async {
  final keepAlive = ref.keepAlive();
  try {
    String same(String path) =>
        comparablePath(path, ignoreCase: foldersIgnoreCase);
    final path = same(await resolveLocalArchivePath(link));
    final waiting = [
      for (final f in LocalDirectoryAccess.notDownloaded)
        if (same(f) == path || p.isWithin(path, same(f))) f,
    ];
    if (waiting.isNotEmpty) {
      botToast(localizedMessage((l) => l.downloading_file));
      final results = await Future.wait(
        waiting.map(LocalDirectoryAccess.download),
      );
      if (results.contains(DownloadResult.timedOut)) {
        botToast(localizedMessage((l) => l.book_still_downloading));
      } else if (results.contains(DownloadResult.failed)) {
        botToast(
          localizedMessage((l) => l.local_icloud_download_failed),
          tone: ShioriToastTone.error,
        );
      }
    }
    await scanLocalFolders(ref);
  } finally {
    keepAlive.close();
  }
}

/// Whether a file at the top level of a folder is a title on its own.
bool _isLooseTitle(String path) =>
    !p.basename(path).startsWith('.') &&
    (isBookFile(path) || isArchiveFile(path) || isVideoFile(path));

/// Whether the device is on Wi-Fi: a scan only downloads iCloud Drive files
/// on Wi-Fi.
Future<bool> _onWifi() async {
  try {
    final links = await Connectivity().checkConnectivity();
    return isUnmetered(links);
  } catch (_) {
    return false;
  }
}

/// Files this scan found iCloud Drive keeps off the device, to download once
/// it is over.
final _toDownload = <String>{};

/// The files being downloaded for the scans.
final _downloading = <String>{};

/// Whether [path] is on the device to read. One iCloud Drive keeps off it is
/// downloaded after the scan, so a slow download holds up no other book.
bool _onDevice(String path) {
  if (!LocalDirectoryAccess.notDownloaded.contains(path)) return true;
  _toDownload.add(path);
  return false;
}

Timer? _downloadScan;

/// A scan for the files downloads brought in, at most one every few seconds,
/// so a run of downloads is read by a few scans rather than one each.
void _scanForDownloads(Ref ref) {
  _downloadScan ??= Timer(const Duration(seconds: 3), () {
    _downloadScan = null;
    unawaited(scanLocalFolders(ref));
  });
}

/// Downloads the files the scan found iCloud Drive keeps off the device, on
/// Wi-Fi, a few at a time and the first volume first; each one in starts a
/// scan, which reads it. One still downloading after a minute is tried again
/// by a later scan.
Future<void> _downloadThenScan(Ref ref) async {
  final queue = _toDownload.difference(_downloading).toList()
    ..sort(compareNatural);
  _toDownload.clear();
  if (queue.isEmpty || !await _onWifi()) return;
  _downloading.addAll(queue);
  Future<void> next() async {
    while (queue.isNotEmpty) {
      final path = queue.removeAt(0);
      try {
        if (await LocalDirectoryAccess.ensureDownloaded(path)) {
          _scanForDownloads(ref);
        }
      } finally {
        _downloading.remove(path);
      }
    }
  }

  await Future.wait([for (var i = 0; i < 3; i++) next()]);
}

/// A file or image folder found in a title's folder: its stamp ('' when
/// iCloud Drive keeps it off the device) and modification time.
typedef _Found = ({
  String path,
  bool imageFolder,
  String virtualPath,
  String stamp,
  int? modified,
});

/// A title found in a scan, with what its folder holds: saved once its
/// chapters are read.
class _TitlePlan {
  _TitlePlan(this.manga, this.path);

  /// The title; a renamed one's new title gives way to the old one.
  Manga manga;

  /// The title's virtual path.
  final String path;

  /// Whether the scan changed the title's own fields.
  bool changed = false;
  final found = <_Found>[];

  /// Rows that came with the title when it moved to this folder.
  final moved = <Chapter>[];
}

Future<_Found?> _found(
  FileSystemEntity entity,
  String virtualPath,
  bool imageFolder,
) async {
  try {
    final stat = await entity.stat();
    final exists = stat.type != FileSystemEntityType.notFound;
    final listed = listedFile(
      exists: exists,
      offDevice: LocalDirectoryAccess.notDownloaded.contains(entity.path),
      size: stat.size,
      modified: exists ? stat.modified.millisecondsSinceEpoch : null,
    );
    if (listed == null) return null;
    return (
      path: entity.path,
      imageFolder: imageFolder,
      virtualPath: virtualPath,
      stamp: listed.stamp,
      modified: listed.modified,
    );
  } catch (_) {
    return null;
  }
}

/// The local titles and chapters already saved, read once per scan.
class _Existing {
  _Existing(this.mangas, this.chaptersByManga, this.shadowed);

  /// Titles by virtual path.
  final Map<String, Manga> mangas;
  final Map<int, List<Chapter>> chaptersByManga;

  /// Second rows of a title that were read or are in the library, so not
  /// dropped: kept off the Local page.
  final Set<int> shadowed;
}

/// The saved titles, one row per file: of two (a scan and a sync that met, or
/// a folder renamed onto one that left), the one in the library or read is
/// kept, and the other dropped unless it was used too.
Future<_Existing> _loadExisting(List<LocalFolder> localFolders) async {
  final mangas = await mangaRepository.getAllLocal();
  final chapters = await chapterRepository.getAllByMangaIds(
    mangas.map((m) => m.id),
  );
  final chaptersByManga = <int, List<Chapter>>{};
  for (final chap in chapters) {
    chaptersByManga.putIfAbsent(chap.mangaId!, () => []).add(chap);
  }
  final rows = [
    for (final m in mangas)
      (
        id: m.id!,
        link: localVirtualPathFromStoredPath(m.link!, localFolders),
        favorite: m.favorite == true,
        used: titleHasProgress(m, chaptersByManga[m.id] ?? const <Chapter>[]),
      ),
  ];
  final (:keep, :drop, :shadowed) = oneRowPerTitle(rows);
  final byId = {for (final m in mangas) m.id!: m};
  if (drop.isNotEmpty) {
    AppLogger.log('[local] dropping ${drop.length} second rows of a title');
    await mangaRepository.wipeMangas([for (final id in drop) byId[id]!]);
  }
  return _Existing(
    {
      for (final MapEntry(key: link, value: id) in keep.entries)
        link: byId[id]!,
    },
    chaptersByManga,
    shadowed,
  );
}

/// Scans one folder and saves what it holds, title by title.
Future<_Listing> _scanDirectory(
  Ref ref,
  LocalFolder localFolder,
  List<LocalFolder> localFolders,
  _Existing existing,
  _Outcome outcome,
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
    return _Listing.failed;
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
    ref
        .read(localFoldersStateProvider.notifier)
        .follow(folderName, dirPath, resolvedDirPath);
  }
  localFolder = LocalFolder(name: localFolder.name, path: resolvedDirPath);
  localFolders = replaceLocalFolder(localFolders, dirPath, localFolder);
  // Don't do anything if /local doesn't exist
  if (!resolvedDirectory.probe.exists) {
    debugPrint(
      '[LocalLibraryScanner] _scanDirectory skipped: directory does not exist '
      'or is not accessible: $dirPath',
    );
    return _Listing.absent;
  }

  final dateNow = DateTime.now().millisecondsSinceEpoch;

  final mangaMap = existing.mangas;
  final configured = {for (final f in localFolders) f.name?.trim() ?? ''};
  final plans = <_TitlePlan>[];

  _TitlePlan planFor(Manga manga, String path) {
    final plan = _TitlePlan(manga, path);
    plans.add(plan);
    return plan;
  }

  // A title of a folder that is gone, renamed or missing, whose files turned
  // up here: it moves, keeping its progress.
  Manga? reattached(String path, ItemType type, List<Chapter> carried) {
    final from = reattachSource(
      link: path,
      type: type,
      titles: [
        for (final e in mangaMap.entries) (link: e.key, type: e.value.itemType),
      ],
      configuredFolders: configured,
      missing: {
        ..._lastMissing,
        ...missingTitles(
          titles: mangaMap.keys,
          reachable: outcome.reachable,
          seen: outcome.seen,
        ),
      },
    );
    if (from == null) return null;
    final manga = mangaMap.remove(from)!..link = path;
    for (final c in existing.chaptersByManga[manga.id] ?? const <Chapter>[]) {
      final old = localVirtualPathFromStoredPath(c.archivePath, localFolders);
      if (old.isEmpty) continue;
      c.archivePath = rebaseFolder(old, folderOf(from), folderOf(path));
      carried.add(c);
    }
    return mangaMap[path] = manga;
  }

  Future<void> addNewChapters(
    _TitlePlan plan,
    List<FileSystemEntity> items,
    bool imageFolder,
  ) async {
    for (final chapter in items) {
      final relPath = getLocalVirtualPath(localFolder, chapter.path).trim();
      // Skip if the relative path is empty (invalid entry).
      if (relPath.isEmpty) continue;
      if (await _found(chapter, relPath, imageFolder) case final found?) {
        plan.found.add(found);
      }
    }
  }

  Manga newTitle(String name, String link, ItemType itemType) => Manga(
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
    dateAdded: dateNow,
    lastUpdate: dateNow,
    sourceId: null,
  );

  var listed = true;
  final titleEntities = await listLocalDirectory(
    dir,
    logContext: '_scanDirectory root',
    onError: (_) => listed = false,
  );
  if (!listed) return _Listing.failed;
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
      _unreadable.add(_cantRead(file.path, relativePath, relativePath));
      continue;
    }
    final carried = <Chapter>[];
    final manga =
        mangaMap[relativePath] ??
        reattached(relativePath, itemType, carried) ??
        newTitle(p.basenameWithoutExtension(file.path), relativePath, itemType);
    final plan = planFor(manga, relativePath);
    if (carried.isNotEmpty || manga.link != relativePath) plan.changed = true;
    plan.moved.addAll(carried);
    if (itemType == ItemType.manga &&
        manga.customCoverImage == null &&
        _onDevice(file.path)) {
      final cover = await (await _readMangaFolderCover(ref, const [], [
        file,
      ]))?.fitCover();
      if (cover != null) {
        manga
          ..customCoverImage = cover
          ..coverStamp = 'derived';
        plan.changed = true;
      }
    }
    await addNewChapters(plan, [file], false);
  }

  // Iterate over each sub-directory (each representing a title, Manga or Anime)
  for (final folder in titleFolders) {
    final title = p.basename(folder.path); // Anime/Manga title
    if (title.startsWith('.')) continue; // hidden: .Trash, .thumbnails
    String relativePath = getLocalVirtualPath(localFolder, folder.path);

    // List all folders and files inside a Manga/Anime title
    var titleListed = true;
    final children = await listLocalDirectory(
      folder,
      logContext: '_scanDirectory title',
      onError: (_) => titleListed = false,
    );
    if (!titleListed) {
      outcome.unsure.add(relativePath);
      continue;
    }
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
    final folderType = localTitleType(
      hasImageFolders: hasImagesFolders,
      hasArchives: hasArchives,
      hasVideos: hasVideos,
      hasBooks: hasEpubs,
    );
    if (folderType == null) {
      debugPrint(
        '[LocalLibraryScanner] _scanDirectory title skipped: '
        'no supported local content found for $title',
      );
      _skipped.add(relativePath);
      continue; // nothing to import from this folder
    }
    final carried = <Chapter>[];
    final existingManga =
        mangaMap[relativePath] ?? reattached(relativePath, folderType, carried);
    final manga = existingManga ?? newTitle(title, relativePath, folderType);
    final plan = planFor(manga, relativePath);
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
      imageFolders: hasImagesFolders,
      archives: hasArchives,
      videos: hasVideos,
      books: hasEpubs,
    );

    // The cover set in the app wins, then the folder's image, then the
    // book's own (read with the book); a manga with none takes its first
    // chapter's page.
    final imageFiles = files.where((f) => isLocalImageFile(f.path)).toList();
    final coverFile = findCoverFile(
      imageFiles,
      allowUnnamed: itemType != ItemType.novel,
    );
    final folderStamp = coverFile == null ? null : await _stamp(coverFile.path);
    Uint8List? coverBytes;
    String? coverTag;
    if (coverFile != null &&
        folderStamp != null &&
        readFolderCover(
          hasCover: manga.customCoverImage != null,
          coverStamp: manga.coverStamp,
          folderStamp: folderStamp,
        ) &&
        _onDevice(coverFile.path)) {
      coverTag = folderCoverTag(folderStamp);
      try {
        coverBytes = await coverFile.readAsBytes();
        if (itemType == ItemType.manga &&
            await _isMostlyBlankWhiteImage(coverBytes)) {
          coverBytes = await _readMangaFolderCover(ref, subDirs, files);
        }
      } catch (e) {
        botToast(
          localizedMessage((l10n) => l10n.error_reading_cover_image(e)),
          tone: ShioriToastTone.error,
          second: 4,
        );
      }
    } else if (coverFile == null &&
        itemType == ItemType.manga &&
        manga.customCoverImage == null) {
      coverBytes = await _readMangaFolderCover(ref, subDirs, files);
      coverTag = 'derived';
    }

    final coverImage = await coverBytes?.fitCover();
    if (coverImage != null &&
        (!_sameBytes(manga.customCoverImage, coverImage) ||
            manga.coverStamp != coverTag)) {
      manga
        ..customCoverImage = coverImage
        ..coverStamp = coverTag;
      plan.changed = true;
    }

    final detailsFile = files.where((f) => isDetailsFile(f.path)).firstOrNull;
    if (detailsFile != null && _onDevice(detailsFile.path)) {
      try {
        final details = TitleDetails.parse(await detailsFile.readAsString());
        // Read on every scan, but only a change marks the title as changed.
        if (_applyDetails(manga, details)) plan.changed = true;
      } catch (e) {
        AppLogger.log(
          '[local] cannot read ${detailsFile.path}: $e',
          logLevel: LogLevel.error,
        );
        _badDetails.add(title);
      }
    }

    // Possible that image folders and archives are mixed in one manga
    if (content.imageFolders) {
      // Each subdirectory is a chapter
      await addNewChapters(plan, imageChapterDirs, true);
    }
    if (content.archives) {
      // Each .cbz/.zip file is a chapter
      await addNewChapters(
        plan,
        files.where((f) => isArchiveFile(f.path)).toList(),
        false,
      );
    }
    if (content.videos) {
      // Each .mp4 is an episode
      await addNewChapters(
        plan,
        files.where((f) => isVideoFile(f.path)).toList(),
        false,
      );
    }
    if (content.books) {
      // Each .epub
      await addNewChapters(
        plan,
        files.where((f) => isBookFile(f.path)).toList(),
        false,
      );
    }
  }

  // A title renamed or moved in Files: the files its chapters were read from
  // turn up under a new name with their size and date. A new title that
  // matches one vanished title, the only new one to, is that title, with its
  // progress; a copy made alongside leaves it unclear, so both stay new.
  final fresh = [
    for (final plan in plans)
      if (!isStoredId(plan.manga.id)) plan,
  ];
  if (fresh.isNotEmpty) {
    final missing = missingTitles(
      titles: mangaMap.keys,
      reachable: {...outcome.reachable, folderOf(fresh.first.path)},
      seen: {...outcome.seen, for (final plan in plans) plan.path},
      unsure: outcome.unsure,
    );
    final gone = [
      for (final MapEntry(key: link, value: manga) in mangaMap.entries)
        if (missing.contains(link) || !configured.contains(folderOf(link)))
          (
            link: link,
            type: manga.itemType,
            stamps: {
              for (final c
                  in existing.chaptersByManga[manga.id] ?? const <Chapter>[])
                if (c.fileStamp case final stamp? when stamp.isNotEmpty) stamp,
            },
          ),
    ];
    final sources = {
      for (final plan in fresh)
        plan: ?renamedSource(
          type: plan.manga.itemType,
          stamps: {for (final f in plan.found) f.stamp}..remove(''),
          gone: gone,
        ),
    };
    for (final MapEntry(key: plan, value: from) in sources.entries) {
      if (sources.values.where((f) => f == from).length > 1) continue;
      final made = plan.manga;
      final manga = mangaMap.remove(from)!..link = plan.path;
      if (manga.name == p.basename(from) ||
          manga.name == p.basenameWithoutExtension(from)) {
        manga.name = made.name;
      }
      if (manga.customCoverImage == null) {
        manga
          ..customCoverImage = made.customCoverImage
          ..coverStamp = made.coverStamp;
      }
      for (final c in existing.chaptersByManga[manga.id] ?? const <Chapter>[]) {
        final old = localVirtualPathFromStoredPath(c.archivePath, localFolders);
        if (old.isEmpty) continue;
        plan.moved.add(c..archivePath = rebaseFolder(old, from, plan.path));
      }
      mangaMap[plan.path] = plan.manga = manga;
      plan.changed = true;
    }
  }

  outcome.titleCounts[folderName ?? ''] = plans.length;
  outcome.seen.addAll(plans.map((plan) => plan.path));
  debugPrint(
    '[LocalLibraryScanner] _scanDirectory scan summary: '
    'folder=$resolvedDirPath, titles=${plans.length}',
  );

  // Title by title, so a scan cut short keeps what it read.
  for (final plan in plans) {
    try {
      await _saveTitle(plan, existing, localFolders);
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
  return _Listing.listed;
}

/// Reads the books [plan]'s folder gained or changed and saves the title with
/// its chapters. A new title with nothing to open yet (every book unreadable
/// or still in iCloud Drive) is not saved.
Future<void> _saveTitle(
  _TitlePlan plan,
  _Existing existing,
  List<LocalFolder> localFolders,
) async {
  final manga = plan.manga;
  final now = DateTime.now().millisecondsSinceEpoch;
  final modified = {
    for (final f in plan.found)
      if (f.modified != null) f.virtualPath: f.modified!,
  };
  if (modified.isNotEmpty) {
    final newest = modified.values.reduce(max);
    if (manga.lastUpdate != newest) {
      manga.lastUpdate = newest;
      plan.changed = true;
    }
  }
  String uploaded(String path) => '${modified[path] ?? now}';

  final stored = existing.chaptersByManga[manga.id] ?? const <Chapter>[];
  final byPath = <String, List<Chapter>>{};
  for (final c in stored) {
    if ((c.archivePath ?? '').isEmpty) continue;
    final path = localVirtualPathFromStoredPath(c.archivePath, localFolders);
    byPath.putIfAbsent(path, () => []).add(c);
  }
  final files = {for (final f in plan.found) f.virtualPath: f};
  final diff = planTitleFiles(
    [for (final f in plan.found) (path: f.virtualPath, stamp: f.stamp)],
    [
      for (final e in byPath.entries)
        for (final c in e.value)
          (id: c.id!, path: e.key, stamp: c.fileStamp ?? ''),
    ],
  );

  final rows = <Chapter>[...plan.moved];
  final removed = <int>[];
  // A renamed or moved file keeps its rows.
  for (final e in diff.moved.entries) {
    for (final c in byPath[e.key]!) {
      rows.add(
        c
          ..archivePath = e.value.path
          ..fileStamp = e.value.stamp,
      );
    }
  }
  void restamp(String path, String stamp) {
    for (final c in byPath[path] ?? const <Chapter>[]) {
      rows.add(c..fileStamp = stamp);
    }
  }

  final toRead = <_Found>[for (final f in diff.added) files[f.path]!];
  diff.unstamped.forEach((path, stamp) {
    final file = files[path]!;
    // A title that came by sync has no cover yet: its book is read once.
    if (manga.itemType == ItemType.novel &&
        isEpubFile(file.path) &&
        manga.customCoverImage == null) {
      toRead.add(file);
    } else {
      restamp(path, stamp);
    }
  });
  for (final f in diff.changed) {
    final file = files[f.path]!;
    if (manga.itemType == ItemType.novel && isEpubFile(file.path)) {
      toRead.add(file);
    } else {
      restamp(f.path, f.stamp);
    }
  }
  // The first volume is read first, and gives the cover.
  toRead.sort((a, b) => compareNatural(a.virtualPath, b.virtualPath));

  // Rows a sync made before this device had the file: no path yet.
  final unattached = [
    for (final c in stored)
      if ((c.archivePath ?? '').isEmpty) c,
  ];
  Chapter? adopt(String name) {
    final row = uniqueChapterNamed(unattached, name, urlless: true);
    if (row != null) unattached.remove(row);
    return row;
  }

  var wrote = false;
  var readBooks = false;
  for (final file in toRead) {
    final chapterPath = file.path;
    final virtualChapterPath = file.virtualPath;
    if (manga.itemType == ItemType.novel) {
      // Not downloaded: the book is listed, and its sections are read once it
      // is (after the scan on Wi-Fi, or when it's opened).
      if (!_onDevice(chapterPath)) {
        _unreadable.add(
          UnreadableFile(
            path: virtualChapterPath,
            title: plan.path,
            reason: UnreadableReason.notDownloaded,
          ),
        );
        continue;
      }
      if (!isEpubFile(chapterPath)) {
        // Kindle and FB2 books get one chapter; the reader reads their
        // contents.
        final name = p.basenameWithoutExtension(chapterPath);
        rows.add(
          (adopt(name) ?? Chapter(mangaId: manga.id, name: name))
            ..archivePath = virtualChapterPath
            ..fileStamp = file.stamp
            ..dateUpload = uploaded(virtualChapterPath),
        );
        wrote = readBooks = true;
        continue;
      }
      final EpubStructure book;
      if (await _knownUnreadable(chapterPath)) {
        _unreadable.add(_cantRead(chapterPath, virtualChapterPath, plan.path));
        continue;
      }
      // The size and date it had when read: a book still arriving is read
      // again once it has changed.
      final read = file.stamp.isNotEmpty
          ? file.stamp
          : await _stamp(chapterPath);
      try {
        book = await readEpubStructureInIsolate(chapterPath);
      } catch (e) {
        AppLogger.log('[local] cannot read the book $chapterPath: $e');
        debugPrint('[LocalLibraryScanner] cannot read the book: $e');
        _unreadableStamps[chapterPath] = read;
        _unreadableErrors[chapterPath] = '$e';
        _unreadable.add(_cantRead(chapterPath, virtualChapterPath, plan.path));
        continue;
      }
      _unreadableStamps.remove(chapterPath);
      _unreadableErrors.remove(chapterPath);

      final cover =
          takeBookCover(
            hasCover: manga.customCoverImage != null,
            coverStamp: manga.coverStamp,
            file: virtualChapterPath,
          )
          ? await book.cover?.fitCover()
          : null;
      if (cover != null) {
        manga
          ..customCoverImage = cover
          ..coverStamp = epubCoverTag(virtualChapterPath, file.stamp);
      }
      _takeBookDetails(manga, book, loose: plan.path == virtualChapterPath);
      wrote = readBooks = true;
      // This file's rows when it is read again, and chapters synced from
      // another device that splits the book into the same sections: use
      // theirs, with their progress. A title's other volumes keep theirs.
      final own = byPath[virtualChapterPath] ?? const <Chapter>[];
      final sections = {for (final c in book.chapterRows) c.id};
      final synced = [
        for (final c in unattached)
          if (sections.contains(c.url)) c,
      ];
      unattached.removeWhere(synced.contains);
      if (book.chapterRows.isNotEmpty) {
        removed.addAll(
          _followContents(
            book,
            [...own, ...synced],
            manga,
            virtualChapterPath,
            uploaded(virtualChapterPath),
            file.stamp,
            rows,
          ),
        );
      } else {
        final name = book.title.isEmpty
            ? p.basenameWithoutExtension(chapterPath)
            : book.title;
        final reuse = own.where((c) => (c.url ?? '').isEmpty).firstOrNull;
        rows.add(
          (reuse ?? adopt(name) ?? Chapter(mangaId: manga.id, name: name))
            ..name = name
            ..archivePath = virtualChapterPath
            ..fileStamp = file.stamp
            ..dateUpload = uploaded(virtualChapterPath)
            ..downloadSize = null,
        );
      }
    } else {
      final name = file.imageFolder
          ? p.basename(chapterPath)
          : p.basenameWithoutExtension(chapterPath);
      final chapterFile = File(chapterPath);
      rows.add(
        (adopt(name) ?? Chapter(mangaId: manga.id, name: name))
          ..archivePath = virtualChapterPath
          ..fileStamp = file.stamp
          ..dateUpload = uploaded(virtualChapterPath)
          ..downloadSize = chapterFile.existsSync()
              ? chapterFile.lengthSync().formattedFileSize()
              : null,
      );
      wrote = true;
    }
  }
  if (wrote) plan.changed = true;

  // Chapters read before this scan carry the date of their file too.
  final stale = staleChapterDates(modified, [
    for (final c in stored)
      if ((c.archivePath ?? '').isNotEmpty)
        (
          id: c.id!,
          path: localVirtualPathFromStoredPath(c.archivePath, localFolders),
          dateUpload: c.dateUpload,
        ),
  ]);
  final refreshed = [
    for (final c in stored)
      if (stale[c.id] case final date?) c..dateUpload = date,
  ];

  if (!isStoredId(manga.id) && rows.isEmpty) return;
  if (rows.isEmpty && refreshed.isEmpty && removed.isEmpty && !plan.changed) {
    return;
  }
  final saved = await _saveRows(
    manga,
    {...rows, ...refreshed}.toList(),
    saveTitle: plan.changed,
  );
  if (saved && removed.isNotEmpty) await chapterRepository.deleteAll(removed);
  if (saved && readBooks) await numberBookFilesAsOne(manga, localFolders);
}

/// Whether a title this scan found new came by sync while it ran.
var _syncedMeanwhile = false;

/// Writes [chapters] and, when [saveTitle], [scanned] in one transaction, so
/// a title never exists without the chapters read for it. False when the
/// title was deleted, or a new one came by sync, while the scan ran. A title in the library has what the
/// scan changed in it for sync stamped: outside it the scan's writes are not
/// edits to upload.
Future<bool> _saveRows(
  Manga scanned,
  List<Chapter> chapters, {
  required bool saveTitle,
}) {
  // Read before the transaction opens: it takes no synchronous reads.
  final storedChapters = _storedRows(chapters);
  return chapterRepository.writeTransactionAsync(() async {
    var title = scanned;
    var titleChanged = false;
    if (isStoredId(scanned.id)) {
      final stored = await mangaRepository.findByIdAsync(scanned.id!);
      if (stored == null) return false;
      titleChanged = titleSyncedFieldsChanged(stored, scanned);
      title = _withScan(stored, scanned);
    } else if (await mangaRepository.findLocalByLink(
          scanned.link!,
          scanned.itemType,
        ) !=
        null) {
      // It came by sync while the scan ran: the next scan reads the book
      // into that row, with the chapters and progress it brought.
      _syncedMeanwhile = true;
      return false;
    }
    final now = title.favorite == true
        ? DateTime.now().millisecondsSinceEpoch
        : null;
    final rows = _freshChapters(chapters, storedChapters, stampAt: now);
    if (saveTitle) {
      if (now != null && titleChanged) title.updatedAt = now;
      await mangaRepository.putAsync(title);
    }
    for (final chap in rows) {
      chap
        ..mangaId = title.id
        ..manga.value = title;
    }
    await chapterRepository.putAllAsync(rows);
    for (final chap in rows) {
      await chap.manga.save();
    }
    return true;
  });
}

/// [row], the title as stored now, with the scan's own fields from
/// [scanned]: a title changed while books were read keeps its favorite,
/// categories and progress.
Manga _withScan(Manga row, Manga scanned) => row
  ..name = scanned.name
  ..author = scanned.author
  ..artist = scanned.artist
  ..description = scanned.description
  ..genre = scanned.genre
  ..status = scanned.status
  ..customCoverImage = scanned.customCoverImage
  ..coverStamp = scanned.coverStamp
  ..link = scanned.link
  ..lastUpdate = scanned.lastUpdate;

/// The saved rows of [scanned] chapters that already exist, by id.
Map<int, Chapter> _storedRows(List<Chapter> scanned) => {
  for (final c in chapterRepository.getAllByIds([
    for (final c in scanned)
      if (isStoredId(c.id)) c.id!,
  ]))
    ?c?.id: ?c,
};

/// The same for chapters: [scanned] rows that already exist take the scan's
/// fields onto the [stored] row, which keeps its reading progress. With
/// [stampAt], a new row or one whose name or number changed is stamped for
/// sync.
List<Chapter> _freshChapters(
  List<Chapter> scanned,
  Map<int, Chapter> stored, {
  int? stampAt,
}) => [
  for (final c in scanned)
    if (!isStoredId(c.id))
      c..updatedAt = stampAt ?? c.updatedAt
    else if (stored[c.id] case final row?)
      row
        ..updatedAt = stampAt != null && chapterSyncedFieldsChanged(row, c)
            ? stampAt
            : row.updatedAt
        ..archivePath = c.archivePath
        ..fileStamp = c.fileStamp
        ..name = c.name
        ..number = c.number
        ..depth = c.depth
        ..dateUpload = c.dateUpload,
];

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
/// progress. Returns the ids of rows the book no longer has.
List<int> _followContents(
  EpubStructure book,
  List<Chapter> existing,
  Manga manga,
  String archivePath,
  String dateUpload,
  String stamp,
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
        ..fileStamp = stamp
        ..dateUpload = dateUpload
        ..name = row.chapter.name
        ..number = row.number.toDouble()
        ..depth = row.chapter.depth
        ..manga.value = manga,
    );
  }
  return plan.removed.keys.toList();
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

Future<Uint8List?> _readMangaFolderCover(
  Ref ref,
  List<Directory> subDirs,
  List<File> files,
) async {
  final chapterDirs =
      subDirs.where((dir) => !dir.path.endsWith("_subtitles")).toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  // The first chapter or volume gives it: one iCloud keeps off the device
  // is waited for.
  for (final dir in chapterDirs) {
    final imageFile = await _firstImageFileInDirectory(dir);
    if (imageFile == null) continue;
    if (!_onDevice(imageFile.path)) return null;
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
    if (!_onDevice(archive.path)) return null;
    if (await _knownUnreadable(archive.path)) continue;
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
