import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/utils/connectivity.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/library_update_rules.dart';
import 'package:mangayomi/services/update_errors_provider.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/utils.dart' show getSource;

/// Tracks whether a library update is running and lets the UI request its
/// cancellation. The update loop checks [LibraryUpdateState.cancelRequested]
/// between entries and stops early.
class LibraryUpdateState {
  final bool running;
  final bool cancelRequested;
  const LibraryUpdateState({
    this.running = false,
    this.cancelRequested = false,
  });
  LibraryUpdateState copyWith({bool? running, bool? cancelRequested}) =>
      LibraryUpdateState(
        running: running ?? this.running,
        cancelRequested: cancelRequested ?? this.cancelRequested,
      );
}

/// What a library update did.
class LibraryUpdateResult {
  const LibraryUpdateResult({
    this.failures = const [],
    this.attempted = const [],
    this.queued = 0,
    this.cancelled = false,
  });

  /// The entries that failed to update.
  final List<UpdateError> failures;

  /// The ids of the entries that were tried, whether they succeeded or not.
  final List<int> attempted;

  /// New chapters added to the download queue; the queue itself is started
  /// by the caller.
  final int queued;

  /// Whether Stop or Cancel was pressed during the run, even during its last
  /// entry.
  final bool cancelled;
}

class LibraryUpdateNotifier extends Notifier<LibraryUpdateState> {
  @override
  LibraryUpdateState build() => const LibraryUpdateState();
  void begin() => state = const LibraryUpdateState(running: true);
  void requestCancel() {
    if (!state.running) return;
    state = state.copyWith(cancelRequested: true);
    release();
  }

  void end() {
    release();
    state = const LibraryUpdateState();
  }

  Completer<void>? _held;
  var _holds = 0;

  /// Stops the run before its next entry, for when the app is about to be
  /// suspended; [release] carries on from there.
  void hold() {
    if (!state.running) return;
    _holds++;
    _held ??= Completer<void>();
  }

  void release() {
    _held?.complete();
    _held = null;
  }

  /// Refreshes [manga], once more if it failed while the run was held: the
  /// request was cut off by the suspension, not by the source.
  Future<void> _refresh(Manga manga) async {
    final provider = updateMangaDetailProvider(
      mangaId: manga.id,
      isInit: false,
      showToast: false,
    );
    final holds = _holds;
    try {
      await ref.read(provider.future);
    } catch (_) {
      if (_holds == holds) rethrow;
      await _held?.future;
      ref.invalidate(provider);
      await ref.read(provider.future);
    }
  }

  /// Refreshes every entry in [mangaList], reporting progress through
  /// [onProgress] rather than touching the UI, so the same loop can run both
  /// behind the library's update button and unattended on launch.
  ///
  /// Returns the entries that failed and the new chapters queued for
  /// download. Honours the Stop button: the caller has already marked the run
  /// as started, and this checks for a cancellation between entries.
  ///
  /// Entries the update restrictions leave out are dropped first; with
  /// [wholeLibrary], so are those in a category set to skip updates.
  Future<LibraryUpdateResult> runUpdate({
    required List<Manga> mangaList,
    required String itemtype,
    bool wholeLibrary = false,
    void Function(int done, int failed, int total)? onProgress,
    void Function(Manga manga)? onEntryDone,
  }) async {
    mangaList = filterForUpdate(mangaList, wholeLibrary: wholeLibrary);
    final settings = settingsRepository.current;
    final downloadNew = settings.downloadNewChapters ?? false;
    final includedCategories = existingCategoryIds(
      settings.downloadNewChaptersCategories ?? const [],
      [for (final category in categoryRepository.getAll()) category.id!],
    );
    final failures = <UpdateError>[];
    final attempted = <int>[];
    var queued = 0;
    BackgroundWork.begin(BackgroundWorkKind.libraryUpdate);
    try {
      for (var i = 0; i < mangaList.length; i++) {
        await _held?.future;
        // Stop early if the user pressed Stop.
        if (state.cancelRequested) break;
        final manga = mangaList[i];
        try {
          // The chapters known before the update, to tell the new ones apart.
          // An entry with none yet is new to the library: its whole list is
          // "new", and downloading all of it is not what was asked.
          final before =
              downloadNew &&
                  downloadsNewChaptersOf(
                    manga,
                    included: includedCategories,
                    excluded:
                        settings.downloadNewChaptersExcludedCategories ??
                        const [],
                  )
              ? chapterRepository.idsByMangaId(manga.id).toSet()
              : const <int>{};
          // One whose source was removed counted as updated, though it never
          // was.
          if (!(manga.isLocalArchive ?? false) &&
              manga.lang != null &&
              manga.source != null &&
              getSource(
                    manga.lang!,
                    manga.source!,
                    manga.sourceId,
                    installedOnly: true,
                  ) ==
                  null) {
            throw localizedMessage((l) => l.source_not_added);
          }
          await _refresh(manga);
          if (before.isNotEmpty) {
            queued += await _queueNewChapters(manga, before);
          }
        } catch (e) {
          AppLogger.log(
            "Failed to update $itemtype:",
            logLevel: LogLevel.error,
          );
          AppLogger.log(e.toString(), logLevel: LogLevel.error);
          failures.add(
            UpdateError(
              mangaId: manga.id!,
              name: manga.name ?? "Unknown $itemtype",
              error: e.toString(),
            ),
          );
        }
        if (manga.id != null) attempted.add(manga.id!);
        onEntryDone?.call(manga);
        onProgress?.call(i + 1, failures.length, mangaList.length);
        BackgroundWork.report(
          BackgroundWorkKind.libraryUpdate,
          BackgroundWorkProgress(
            done: i + 1,
            total: mangaList.length,
            detail: manga.name,
          ),
        );
      }
    } finally {
      BackgroundWork.end(BackgroundWorkKind.libraryUpdate);
    }
    return LibraryUpdateResult(
      failures: failures,
      attempted: attempted,
      queued: queued,
      cancelled: state.cancelRequested,
    );
  }

  /// Queues the unread chapters of [manga] that are not in [before], oldest
  /// first, and returns how many were queued.
  Future<int> _queueNewChapters(Manga manga, Set<int> before) async {
    final settings = settingsRepository.current;
    final hidden = settings.filterScanlatorList
        ?.where((f) => f.mangaId == manga.id)
        .expand((f) => f.scanlators ?? const <String>[]);
    final all = [...chapterRepository.getAllByMangaId(manga.id)]
      ..sort((a, b) => a.id!.compareTo(b.id!));
    final fresh = newChaptersToDownload(
      manga.name ?? '',
      all,
      {
        for (final c in all)
          if (!before.contains(c.id)) c.id,
      },
      hiddenScanlators: hidden ?? const [],
      skipDuplicates: settings.skipDuplicateChapters ?? true,
    );
    return (await downloadRepository.enqueueAll(fresh)).length;
  }

  /// Runs the scheduled library refresh when one is due, or continues one cut
  /// short. Resolves to the run's result, or null when none ran.
  Future<LibraryUpdateResult?> autoUpdateIfDue() async {
    if (!ref.read(appUnlockedStateProvider)) return null;

    final settings = settingsRepository.current;
    if (!isLibraryUpdateDue(
      intervalHours: settings.autoLibraryUpdateInterval ?? 0,
      lastRun: settings.lastAutoLibraryUpdate,
      now: DateTime.now().millisecondsSinceEpoch,
      unfinished: settings.autoLibraryUpdateCursor != null,
    )) {
      return null;
    }

    if (state.running) return null;
    begin();

    try {
      if (settings.autoLibraryUpdateWifiOnly ?? true) {
        final connectivity = await Connectivity().checkConnectivity();
        if (!isUnmetered(connectivity)) {
          AppLogger.log(
            "Scheduled library update skipped: metered connection.",
          );
          return null;
        }
      }

      // Local archives have no source to refresh from, so they're left out.
      final entries = <Manga>[];
      for (final itemType in ItemType.values) {
        entries.addAll(
          await mangaRepository.getFavoritesNonLocalArchiveByItemType(itemType),
        );
      }
      // A run the system cut short continues after the last entry it
      // finished; entries go in id order so that point means the same later.
      entries.sort((a, b) => a.id!.compareTo(b.id!));
      final cursor = settings.autoLibraryUpdateCursor;
      if (cursor != null) entries.removeWhere((m) => m.id! <= cursor);
      if (entries.isEmpty) {
        await _finishScheduledRun();
        return null;
      }

      AppLogger.log(
        "Starting scheduled library update (${entries.length} entries)...",
      );
      var sinceSaved = 0;
      final result = await runUpdate(
        mangaList: entries,
        itemtype: "Library",
        wholeLibrary: true,
        onEntryDone: (manga) {
          if (++sinceSaved < 10) return;
          sinceSaved = 0;
          settingsRepository.updateLocalState(
            (s) => s.autoLibraryUpdateCursor = manga.id,
          );
        },
      );
      await _finishScheduledRun();
      ref
          .read(updateErrorsProvider.notifier)
          .merge(result.attempted, result.failures);
      AppLogger.log(
        "Scheduled library update finished, ${result.failures.length} of "
        "${entries.length} failed.",
      );
      return result;
    } finally {
      end();
    }
  }

  /// Stamps a finished scheduled run: an unfinished one stays due.
  Future<void> _finishScheduledRun() =>
      settingsRepository.updateLocalState((s) {
        s.lastAutoLibraryUpdate = DateTime.now().millisecondsSinceEpoch;
        s.autoLibraryUpdateCursor = null;
      });
}

/// [mangaList] without the entries the update restrictions leave out; with
/// [wholeLibrary], also without those in a category set to skip updates.
List<Manga> filterForUpdate(
  List<Manga> mangaList, {
  bool wholeLibrary = false,
}) {
  final rules = LibraryUpdateRules.fromSettings(
    settingsRepository.current,
    skippedCategoryIds: wholeLibrary
        ? {
            for (final category in categoryRepository.getAll())
              if (category.shouldUpdate == false) category.id!,
          }
        : const {},
  );
  if (rules.isEmpty) return mangaList;
  return [
    for (final manga in mangaList)
      if (!rules.needsChapterCounts
          ? rules.allows(manga)
          : rules.allows(
              manga,
              chapters: chapterRepository.countByMangaId(manga.id),
              read: chapterRepository.countReadByMangaId(manga.id),
            ))
        manga,
  ];
}

final libraryUpdateProvider =
    NotifierProvider<LibraryUpdateNotifier, LibraryUpdateState>(
      LibraryUpdateNotifier.new,
    );

/// The refresh intervals offered in settings, in hours. 0 means never.
const libraryUpdateIntervals = <int>[0, 12, 24, 48, 168];

/// Whether a scheduled refresh is due, given the configured [intervalHours]
/// (0 meaning never), when the last one started, and the current time. All
/// times are epoch milliseconds. A run that was [unfinished] is due again
/// whatever the time.
///
/// A library that has never refreshed automatically counts as due, so turning
/// the setting on runs one at the next opportunity rather than a day later.
bool isLibraryUpdateDue({
  required int intervalHours,
  required int? lastRun,
  required int now,
  bool unfinished = false,
}) {
  if (intervalHours <= 0) return false;
  if (unfinished) return true;
  return now - (lastRun ?? 0) >= intervalHours * Duration.millisecondsPerHour;
}

/// Runs the scheduled library refresh when one is due, then records when it
/// started so the next launch knows to leave it alone.
Future<LibraryUpdateResult?> autoUpdateLibraryIfDue(dynamic ref) =>
    ref.read(libraryUpdateProvider.notifier).autoUpdateIfDue();
