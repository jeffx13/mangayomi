import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/models/download.dart';
part 'library_filter_provider.g.dart';

/// Sorts unread counts while keeping fully-read entries at the end.
///
/// Reversing the active unread values must not promote the inactive zero
/// value above titles that still have something to read. The sort is stable,
/// so tied titles keep their order.
List<T> sortByUnreadCount<T>(
  Iterable<T> values, {
  required int Function(T value) unreadCountOf,
  bool descending = false,
}) {
  final sorted = values.toList();
  final counts = <T, int>{
    for (final value in sorted) value: unreadCountOf(value),
  };
  mergeSort(
    sorted,
    compare: (a, b) {
      final aCount = counts[a]!;
      final bCount = counts[b]!;
      if (aCount == 0 && bCount != 0) return 1;
      if (bCount == 0 && aCount != 0) return -1;
      return descending ? bCount.compareTo(aCount) : aCount.compareTo(bCount);
    },
  );
  return sorted;
}

/// Whether a title has something on the device: a downloaded chapter, or a
/// local title, whose files are never recorded as downloads.
bool isDownloadedTitle({
  required bool isLocal,
  required Iterable<int?> chapterIds,
  required Set<int> downloadedIds,
}) =>
    isLocal || chapterIds.any((id) => id != null && downloadedIds.contains(id));

/// Pre-fetches all downloaded chapter IDs in a single Isar query.
/// Returns a [Set<int>] for O(1) lookup instead of per-chapter queries.
@riverpod
Stream<Set<int>> downloadedChapterIds(Ref ref) {
  return downloadRepository.watchDownloaded().map(
    (list) => list.map((d) => d.id).whereType<int>().toSet(),
  );
}

/// Unfinished downloads (queued, running or failed) by chapter id. There
/// are few, so one watch serves every chapter row, instead of each row
/// querying and watching its own.
@riverpod
Stream<Map<int, Download>> pendingDownloads(Ref ref) {
  return downloadRepository.watchPending().map(
    (list) => {
      for (final d in list)
        if (d.id != null) d.id!: d,
    },
  );
}

/// Pre-fetches all manga IDs that have at least one tracking entry reactively.
@riverpod
Stream<Set<int>> trackedMangaIds(Ref ref) {
  return trackRepository.watchAll().map(
    (tracks) => tracks.map((t) => t.mangaId).whereType<int>().toSet(),
  );
}

/// What each title was last sorted by, per sort and id. The library keeps to
/// it while [_keepsOrderProvider] says so: no cover moves, and the chapters of
/// every title are not loaded again for each one updated.
final _sortedByProvider = Provider(
  (ref) => <(int, int?), Comparable<dynamic>>{},
);

/// Whether an update runs, or has just ended and its last titles have yet to
/// come in: sorting before they do would move the covers twice.
final _keepsOrderProvider = NotifierProvider(_KeepsOrder.new);

class _KeepsOrder extends Notifier<bool> {
  @override
  bool build() {
    Timer? settle;
    ref.onDispose(() => settle?.cancel());
    final running = libraryUpdateProvider.select((s) => s.running);
    ref.listen(running, (_, now) {
      settle?.cancel();
      if (now) {
        state = true;
      } else {
        settle = Timer(libraryListDelay * 1.2, () => state = false);
      }
    });
    return ref.read(running);
  }
}

/// Filters and sorts a list of [Manga] based on library filter/sort settings.
@riverpod
List<Manga> filteredLibraryManga(
  Ref ref, {
  required List<Manga> data,
  required int downloadFilterType,
  required int unreadFilterType,
  required int startedFilterType,
  required int bookmarkedFilterType,
  required int completedFilterType,
  required int trackingFilterType,
  required int sortType,
  required bool reverse,
  required bool downloadedOnly,
  required String searchQuery,
  required bool ignoreFiltersOnSearch,
  required List<String> sourceIds,
  required Settings settings,
}) {
  final downloadedIds =
      ref.watch(downloadedChapterIdsProvider).asData?.value ?? const <int>{};
  final trackedIds =
      ref.watch(trackedMangaIdsProvider).asData?.value ?? const <int>{};

  List<Manga> mangas;

  // Skip all filters, just do search
  if (searchQuery.isNotEmpty && ignoreFiltersOnSearch) {
    mangas = data
        .where((element) => _matchesSearchQuery(element, searchQuery))
        .toList();
  } else {
    bool isDownloaded(Manga element) => isDownloadedTitle(
      isLocal: element.isLocalArchive ?? false,
      chapterIds: element.chapters.map((c) => c.id),
      downloadedIds: downloadedIds,
    );
    mangas = data.where((element) {
      // Filter by download — uses Set lookup instead of per-chapter Isar query
      if (downloadFilterType == 1 || downloadedOnly) {
        if (!isDownloaded(element)) return false;
      } else if (downloadFilterType == 2) {
        if (isDownloaded(element)) return false;
      }

      // Unread as the badge counts it, without extras and hidden scanlators.
      if (unreadFilterType != 0) {
        final hasUnread = unreadAmount(element, settings) > 0;
        if (hasUnread != (unreadFilterType == 1)) return false;
      }
      // Started: at least one chapter read.
      if (startedFilterType != 0) {
        final started = element.chapters.any((chap) => chap.isRead ?? false);
        if (started != (startedFilterType == 1)) return false;
      }

      // Filter by bookmarked
      if (bookmarkedFilterType == 1) {
        final hasBookmarked = element.chapters.any(
          (chap) => chap.isBookmarked ?? false,
        );
        if (!hasBookmarked) return false;
      } else if (bookmarkedFilterType == 2) {
        final allNotBookmarked = element.chapters.every(
          (chap) => !(chap.isBookmarked ?? false),
        );
        if (!allNotBookmarked) return false;
      }

      // Filter by completed status
      if (completedFilterType == 1) {
        if (element.status != Status.completed) return false;
      } else if (completedFilterType == 2) {
        if (element.status == Status.completed) return false;
      }

      // Filter by tracking
      if (trackingFilterType == 1) {
        if (element.id == null || !trackedIds.contains(element.id)) {
          return false;
        }
      } else if (trackingFilterType == 2) {
        if (element.id != null && trackedIds.contains(element.id)) {
          return false;
        }
      }

      // Filter by source
      if (sourceIds.isNotEmpty) {
        if (element.source == null || !sourceIds.contains(element.source)) {
          return false;
        }
      }

      // Search filter
      if (searchQuery.isNotEmpty) {
        if (!_matchesSearchQuery(element, searchQuery)) return false;
      }

      return true;
    }).toList();
  }

  final keepsOrder = ref.watch(_keepsOrderProvider);
  final sortedBy = ref.watch(_sortedByProvider);
  Comparable<dynamic> keyOf(Manga manga) {
    final known = sortedBy[(sortType, manga.id)];
    if (keepsOrder && known != null) return known;
    return sortedBy[(sortType, manga.id)] = switch (sortType) {
      1 => manga.lastRead ?? 0,
      2 => manga.lastUpdate ?? 0,
      // Without extras and hidden scanlators, as the badge counts it.
      3 => unreadAmount(manga, settings),
      4 => titleSize(manga),
      5 => newestUpload(manga.chapters),
      6 => manga.dateAdded ?? 0,
      _ => (manga.name ?? '').toLowerCase(),
    };
  }

  if (sortType == 3) {
    return sortByUnreadCount(
      mangas,
      unreadCountOf: (manga) => keyOf(manga) as int,
      descending: reverse,
    );
  }
  final keys = {for (final manga in mangas) manga: keyOf(manga)};
  mergeSort(mangas, compare: (a, b) => keys[a]!.compareTo(keys[b]!));
  return reverse ? mangas.reversed.toList() : mangas;
}

bool _matchesSearchQuery(Manga manga, String query) {
  final keywords = query
      .toLowerCase()
      .split(',')
      .map((k) => k.trim())
      .where((k) => k.isNotEmpty);

  return keywords.any(
    (keyword) =>
        (manga.name?.toLowerCase().contains(keyword) ?? false) ||
        (manga.author?.toLowerCase().contains(keyword) ?? false) ||
        (manga.artist?.toLowerCase().contains(keyword) ?? false) ||
        (manga.source?.toLowerCase().contains(keyword) ?? false) ||
        (manga.genre?.any((g) => g.toLowerCase().contains(keyword)) ?? false),
  );
}
