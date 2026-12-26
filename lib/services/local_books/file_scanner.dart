import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/local_books/folder_rules.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/local_folder_edits.dart';
import 'package:mangayomi/services/local_books/local_folder_providers.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';
import 'package:mangayomi/services/local_books/open_rules.dart'
    show DownloadResult;
import 'package:mangayomi/services/local_books/scan_downloads.dart';
import 'package:mangayomi/services/local_books/scan_folder.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';
import 'package:mangayomi/services/local_books/scan_rules.dart';
import 'package:mangayomi/services/local_books/scan_run.dart';
import 'package:mangayomi/services/local_books/scan_titles.dart';
import 'package:mangayomi/services/local_books/unreadable_books.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shiori/shiori.dart';
export 'package:mangayomi/services/local_books/local_folders.dart';
part 'file_scanner.g.dart';

/// Scans the local folders, reporting what it could not do when `asked`. Its
/// Ref outlives every scan, so one asked for during another follows it.
@Riverpod(keepAlive: true)
Future<List<String>> Function({bool asked}) localScan(Ref ref) =>
    ({bool asked = false}) => scanLocalFolders(ref, asked: asked);

final _gate = ScanGate<List<String>>();

bool _askedNext = false;

@Riverpod(keepAlive: true)
class LocalScanReportState extends _$LocalScanReportState {
  @override
  LocalScanReport build() => const LocalScanReport();

  void set(LocalScanReport report) => state = report;
}

/// The titles each scan missed, in a row.
final _misses = ScanMisses();

var _lastMissing = <String>{};

/// Folders already reported, so a scan on every start does not repeat it.
final _toldUnreachable = <String>{};

final _downloads = ScanDownloads();
final _books = UnreadableBooks();

/// After any scan in progress, so no title is made twice; later requests share
/// one. Returns the books that could not be read.
Future<List<String>> scanLocalFolders(Ref ref, {bool asked = false}) {
  if (asked) _askedNext = true;
  return _gate.run(() {
    final report = _askedNext;
    _askedNext = false;
    return _scanAll(ref, report);
  });
}

Future<List<String>> _scanAll(Ref ref, bool asked) async {
  LocalDirectoryAccess.unreachable.clear();
  _downloads.forget();
  if (asked) _books.forget();
  final run = ScanRun(
    ref,
    downloads: _downloads,
    books: _books,
    lastMissing: _lastMissing,
  );
  try {
    final defaultFolder = await getDefaultLocalFolder();
    final customFolders = ref.read(localFoldersStateProvider);
    final localFolders = [?defaultFolder, ...customFolders];
    final saved = await SavedTitles.load(localFolders);
    // All of them before any is read: a title may have moved from one to
    // another.
    final listings = <LocalFolder, (FolderListing, ListedFolder?)>{};
    for (final folder in localFolders) {
      final listing = listings[folder] = await _guarded(
        folder,
        () => listFolder(run, folder, localFolders),
        orElse: (FolderListing.failed, null),
      );
      // The app's own folder may not exist yet; that is no fault.
      if (listing.$1 == FolderListing.listed ||
          identical(folder, defaultFolder) &&
              listing.$1 == FolderListing.absent) {
        run.reachable.add(_nameOf(folder));
      }
      if (listing.$2 case final listed?) {
        run.ahead[listed.folder.path] = listed.paths;
      }
    }
    for (final folder in localFolders) {
      final name = _nameOf(folder);
      if (listings[folder]!.$2 case final found?) {
        final read = await _guarded(folder, () async {
          await scanFolder(run, found, saved);
          return true;
        }, orElse: false);
        if (!read) run.reachable.remove(name);
      }
      final own = identical(folder, defaultFolder);
      final listed = run.reachable.contains(name);
      // A folder whose access was lost is told below as one to pick again.
      final lost = LocalDirectoryAccess.unreachable.contains(folder.path);
      if (!listed && !own && !lost) run.unreachable.add(name);
      run.folders.add(
        FolderReport(
          name,
          listed
              ? FolderReach.reachable
              : lost
              ? FolderReach.accessLost
              : FolderReach.cantReach,
          run.titleCounts[name] ?? 0,
        ),
      );
    }
    final (missingIds, unlistedIds) = await _settleMissing(run, saved);
    ref
        .read(localScanReportStateProvider.notifier)
        .set(
          LocalScanReport(
            folders: run.folders,
            unreadable: run.unreadable,
            missingIds: missingIds,
            unlistedIds: {...unlistedIds, ...saved.shadowed},
          ),
        );
    unawaited(_downloads.fetch(() => unawaited(scanLocalFolders(ref))));
    if (run.syncedMeanwhile) unawaited(scanLocalFolders(ref));
    final unreadable = [
      for (final u in run.unreadable)
        if (u.reason == UnreadableReason.cantRead) p.basename(u.path),
    ];
    _tell(run, unreadable, asked: asked);
    return unreadable;
  } catch (e, st) {
    AppLogger.log('[local] scan failed: $e\n$st', logLevel: LogLevel.error);
    debugPrint('[LocalLibraryScanner] scan failed: $e');
    if (asked) botToast(localizedMessage((l) => l.local_scan_failed('$e')));
    return [];
  }
}

String _nameOf(LocalFolder folder) =>
    folder.name?.trim() ?? p.basename(folder.path ?? '');

/// What [scan] of [folder] gives, or [orElse] with the reason in the log.
Future<T> _guarded<T>(
  LocalFolder folder,
  Future<T> Function() scan, {
  required T orElse,
}) async {
  try {
    return await scan();
  } catch (e, st) {
    AppLogger.log(
      '[local] scan of ${describeLocalFolder(folder)} failed: $e\n$st',
      logLevel: LogLevel.error,
    );
    return orElse;
  }
}

/// Says what the scan could not do: a lost folder every time it is new, the
/// rest only to a user who [asked]. [unreadable] names the books not read.
void _tell(ScanRun run, List<String> unreadable, {required bool asked}) {
  final waiting = run.unreadable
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
  if (!asked) return;
  if (unreadable.isNotEmpty) {
    final names = unreadable.take(3).join(', ');
    botToast(localizedMessage((l) => l.local_books_unreadable(names)));
  }
  if (run.unreachable.isNotEmpty) {
    final names = run.unreachable.take(3).join(', ');
    botToast(localizedMessage((l) => l.local_folders_unreachable(names)));
  }
  if (run.badDetails.isNotEmpty) {
    final names = run.badDetails.take(3).join(', ');
    botToast(
      localizedMessage((l) => l.error_reading_metadata(names)),
      tone: ShioriToastTone.error,
      second: 4,
    );
  }
  if (run.coverError case final error?) {
    botToast(
      localizedMessage((l) => l.error_reading_archive_cover_image(error)),
      tone: ShioriToastTone.error,
      second: 4,
    );
  }
}

/// Titles of reachable folders with no files left. Outside the library two
/// misses in a row drop one, unless read in. Returns missing and unlisted ids.
Future<(Set<int>, Set<int>)> _settleMissing(
  ScanRun run,
  SavedTitles saved,
) async {
  final missing = missingTitles(
    titles: saved.mangas.keys,
    reachable: run.reachable,
    seen: run.seen,
    unsure: run.unsure,
  );
  final gone = _misses.record(missed: missing, seen: run.seen);
  _lastMissing = missing;
  final wipe = <Manga>[];
  final unlisted = <int>{};
  for (final link in gone) {
    final manga = saved.mangas[link];
    if (manga == null || manga.favorite == true) continue;
    final read = titleHasProgress(
      manga,
      saved.chaptersByManga[manga.id] ?? const <Chapter>[],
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
        if (saved.mangas[link]?.id case final id?)
          if (!wiped.contains(id)) id,
    },
    unlisted,
  );
}

/// For a book that arrived on cellular: downloads on any network and imports,
/// without waiting for a scan.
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
