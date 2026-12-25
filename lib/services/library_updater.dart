import 'dart:async';

import 'package:collection/collection.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/utils/connectivity.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/ended_titles.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/bangumi_store.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/services/library_update_rules.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/services/update_errors_provider.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/utils.dart' show getSource;

class LibraryUpdateResult {
  const LibraryUpdateResult({
    this.failures = const [],
    this.waiting = 0,
    this.attempted = const [],
    this.queued = 0,
    this.newChapters = 0,
    this.newTitles = 0,
    this.skipped = 0,
    this.stopped = false,
  });

  final List<UpdateError> failures;

  /// Those of the [failures] that wait until a site's check is passed.
  final int waiting;

  final List<int> attempted;

  /// The caller starts the queue.
  final int queued;

  final int newChapters;
  final int newTitles;

  final int skipped;

  final bool stopped;
}

/// How long a failure takes when the source gives no answer at all.
@visibleForTesting
var stalledAfter = const Duration(seconds: 10);

@visibleForTesting
var overlapAfter = const Duration(milliseconds: 500);

class LibraryUpdateNotifier extends Notifier<bool> {
  var _stop = Completer<void>();

  @override
  bool build() => false;

  void begin() {
    _stop = Completer<void>();
    state = true;
  }

  /// A source's answer can't be called back, so those asked end by themselves.
  void stop() {
    if (!_stop.isCompleted) _stop.complete();
    release();
  }

  void end() {
    release();
    state = false;
  }

  Completer<void>? _held;
  var _holds = 0;

  /// For when the app is about to be suspended.
  void hold() {
    if (!state) return;
    _holds++;
    _held ??= Completer<void>();
  }

  void release() {
    _held?.complete();
    _held = null;
  }

  /// A request the suspension cut off is made again, its [time] anew.
  Future<void> _refresh(Manga manga, Stopwatch time) async {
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
      time.reset();
      ref.invalidate(provider);
      await ref.read(provider.future);
    }
  }

  /// A source with three unanswered in a row is down: its others fail unasked,
  /// as they do while its site waits for a person.
  /// [onEntryDone] gets the next entry still to do, null after the last;
  /// [onCheck] the titles whose site wants a person, with what it was asked.
  Future<LibraryUpdateResult> runUpdate({
    required List<Manga> mangaList,
    required String itemtype,
    bool wholeLibrary = false,
    void Function(int done, int failed, int total)? onProgress,
    void Function(Manga? next)? onEntryDone,
    void Function(String check, Manga manga)? onCheck,
  }) async {
    final stop = _stop;
    final asked = mangaList.length;
    await loadForUpdate();
    mangaList = filterForUpdate(mangaList, wholeLibrary: wholeLibrary);
    onProgress?.call(0, 0, mangaList.length);
    final settings = settingsRepository.current;
    final downloadNew = settings.downloadNewChapters ?? false;
    final includedCategories = existingCategoryIds(
      settings.downloadNewChaptersCategories ?? const [],
      [for (final category in categoryRepository.getAll()) category.id!],
    );
    final failures = <UpdateError>[];
    final attempted = <int>[];
    final left = {...mangaList};
    final stalls = <String?, (int, Object)>{};
    final checks = <String?, (String, Object)>{};
    var queued = 0, newChapters = 0, newTitles = 0, waiting = 0;

    Future<void> updateOne(Manga manga) async {
      await _held?.future;
      if (stop.isCompleted) return;
      final time = Stopwatch()..start();
      try {
        if (stalls[manga.source] case (>= 3, final stall)) throw stall;
        if (checks[manga.source] case (final check, final refusal)
            when siteChecks.waitsForPerson(check)) {
          throw refusal;
        }
        // One new to the library, or with only another device's few, downloads
        // nothing of its whole list.
        final firstLoad = manga.neverLoaded;
        final before = firstLoad
            ? const <int>{}
            : chapterRepository.countedIdsOf(manga.id);
        final downloads =
            downloadNew &&
            before.isNotEmpty &&
            downloadsNewChaptersOf(
              manga,
              included: includedCategories,
              excluded:
                  settings.downloadNewChaptersExcludedCategories ?? const [],
            );
        // A removed source must not count as updated.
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
        await _refresh(manga, time);
        stalls.remove(manga.source);
        final found = before.isEmpty
            ? 0
            : chapterRepository
                  .countedIdsOf(manga.id)
                  .difference(before)
                  .length;
        if (found > 0) {
          newChapters += found;
          newTitles++;
        }
        if (downloads) {
          queued += (await downloadRepository.enqueueAll(
            newChaptersSince(manga, before),
          )).length;
        }
      } catch (e) {
        if (stop.isCompleted) return;
        if (checkOf(e) case final check?) {
          checks[manga.source] = (check, e);
          waiting++;
          onCheck?.call(check, manga);
        }
        final stalled = stalls[manga.source]?.$1 ?? 0;
        if (time.elapsed >= stalledAfter) {
          stalls[manga.source] = (stalled + 1, e);
        } else if (stalled < 3) {
          stalls.remove(manga.source);
        }
        AppLogger.log("Failed to update $itemtype:", logLevel: LogLevel.error);
        AppLogger.log(e.toString(), logLevel: LogLevel.error);
        failures.add(
          UpdateError(
            mangaId: manga.id!,
            name: manga.name ?? "Unknown $itemtype",
            error: failureInWords(e),
          ),
        );
      }
      if (stop.isCompleted) return;
      if (manga.id != null) attempted.add(manga.id!);
      left.remove(manga);
      final done = mangaList.length - left.length;
      onEntryDone?.call(left.firstOrNull);
      onProgress?.call(done, failures.length, mangaList.length);
      BackgroundWork.report(
        BackgroundWorkKind.libraryUpdate,
        BackgroundWorkProgress(
          done: done,
          total: mangaList.length,
          detail: manga.name,
        ),
      );
    }

    BackgroundWork.begin(BackgroundWorkKind.libraryUpdate);
    try {
      await Future.any([
        runGrouped(mangaList, (manga) => manga.source, updateOne),
        stop.future,
      ]);
    } finally {
      BackgroundWork.end(BackgroundWorkKind.libraryUpdate);
    }
    return LibraryUpdateResult(
      failures: failures,
      waiting: waiting,
      attempted: attempted,
      queued: queued,
      newChapters: newChapters,
      newTitles: newTitles,
      skipped: asked - mangaList.length,
      stopped: stop.isCompleted,
    );
  }

  /// Also goes on with a run cut short. null when none ran.
  Future<LibraryUpdateResult?> autoUpdateIfDue({
    void Function(String check, Manga manga)? onCheck,
  }) async {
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

    if (state) return null;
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
      // In id order, so that a run cut short goes on at the same place later.
      entries.sort((a, b) => a.id!.compareTo(b.id!));
      final cursor = settings.autoLibraryUpdateCursor;
      if (cursor != null) {
        final due = DateTime.now().subtract(
          Duration(hours: settings.autoLibraryUpdateInterval!),
        );
        entries.removeWhere(
          (m) =>
              m.id! <= cursor &&
              (m.lastUpdate ?? 0) > due.millisecondsSinceEpoch,
        );
      }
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
        onCheck: onCheck,
        onEntryDone: (next) {
          if (next == null || ++sinceSaved < 10) return;
          sinceSaved = 0;
          settingsRepository.update(
            (s) => s.autoLibraryUpdateCursor = next.id! - 1,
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
  Future<void> _finishScheduledRun() => settingsRepository.update((s) {
    s.lastAutoLibraryUpdate = DateTime.now().millisecondsSinceEpoch;
    s.autoLibraryUpdateCursor = null;
  });
}

/// Oldest first, without hidden scanlators' and second copies.
List<Chapter> newChaptersSince(Manga manga, Set<int> before) {
  final settings = settingsRepository.current;
  final hidden = settings.filterScanlatorList
      ?.where((f) => f.mangaId == manga.id)
      .expand((f) => f.scanlators ?? const <String>[]);
  final all = [...chapterRepository.getAllByMangaId(manga.id)]
    ..sort((a, b) => a.id!.compareTo(b.id!));
  return newChaptersToDownload(
    manga.name ?? '',
    all,
    {
      for (final c in all)
        if (!before.contains(c.id)) c.id,
    },
    hiddenScanlators: hidden ?? const [],
    skipDuplicates: settings.skipDuplicateChapters ?? true,
  );
}

/// The largest group first. A slow one gets its next item after [overlapAfter],
/// a quick one, which may count requests, one at a time.
Future<void> runGrouped<T>(
  Iterable<T> items,
  Object? Function(T item) groupOf,
  Future<void> Function(T item) work, {
  int atOnce = 4,
}) async {
  final groups = groupBy(
    items,
    groupOf,
  ).values.sorted((a, b) => b.length.compareTo(a.length));
  final next = groups.iterator;
  Future<void> worker() async {
    while (next.moveNext()) {
      final going = <Future<void>>{};
      for (final item in next.current) {
        late final Future<void> one;
        one = work(item).whenComplete(() => going.remove(one));
        going.add(one);
        await Future.any([
          ...going,
          if (going.length < 3) Future<void>.delayed(overlapAfter),
        ]);
      }
      await Future.wait(going);
    }
  }

  await Future.wait([for (var i = 0; i < atOnce; i++) worker()]);
}

/// What [filterForUpdate] reads that has to be loaded first.
Future<void> loadForUpdate() async {
  if (!(settingsRepository.current.webEpisodeInfo ?? true)) return;
  await airingStore.load();
  await bangumiStore.load();
}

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
  final now = DateTime.now();
  final counts = rules.needsChapterCounts;
  return [
    for (final manga in mangaList)
      if (rules.allows(
        manga,
        chapters: counts ? chapterRepository.countByMangaId(manga.id) : 0,
        read: counts ? chapterRepository.countReadByMangaId(manga.id) : 0,
        ended: () => hasEndedInFull(manga),
        now: now,
      ))
        manga,
  ];
}

final libraryUpdateProvider = NotifierProvider<LibraryUpdateNotifier, bool>(
  LibraryUpdateNotifier.new,
);

/// The refresh intervals offered in settings, in hours. 0 means never.
const libraryUpdateIntervals = <int>[0, 12, 24, 48, 168];

/// Never at 0 hours; at once when none has run or the last was [unfinished].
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
