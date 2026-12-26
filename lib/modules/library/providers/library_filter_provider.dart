import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/utils/pinyin.dart';
part 'library_filter_provider.g.dart';

/// Reversing the sort must not lift the read ones above those with unread.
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

/// One query for all, not one per chapter.
@riverpod
Stream<Set<int>> downloadedChapterIds(Ref ref) {
  return downloadRepository.watchDownloaded().map(
    (list) => list.map((d) => d.id).whereType<int>().toSet(),
  );
}

/// One watch serves every chapter row: there are few unfinished downloads.
@riverpod
Stream<Map<int, Download>> pendingDownloads(Ref ref) {
  return downloadRepository.watchPending().map(
    (list) => {
      for (final d in list)
        if (d.id != null) d.id!: d,
    },
  );
}

@riverpod
Stream<Set<int>> trackedMangaIds(Ref ref) {
  return trackRepository.watchAll().map(
    (tracks) => {
      for (final t in tracks)
        if (t.onList) ?t.mangaId,
    },
  );
}

/// While the order is kept, no cover moves and no chapters load anew.
final _sortedByProvider = Provider(
  (ref) => <(int, int?), Comparable<dynamic>>{},
);

/// Sorting before the last titles come in would move the covers twice.
final _keepsOrderProvider = NotifierProvider(_KeepsOrder.new);

class _KeepsOrder extends Notifier<bool> {
  @override
  bool build() {
    Timer? settle;
    ref.onDispose(() => settle?.cancel());
    ref.listen(libraryUpdateProvider, (_, now) {
      settle?.cancel();
      if (now) {
        state = true;
      } else {
        settle = Timer(libraryListDelay * 1.2, () => state = false);
      }
    });
    return ref.read(libraryUpdateProvider);
  }
}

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
  int finishedFilterType = 0,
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

  final hidden = {
    for (final f in settings.filterScanlatorList ?? const <FilterScanlator>[])
      if (f.scanlators?.isNotEmpty ?? false) f.mangaId,
  };
  late final unreadByTitle = chapterRepository.unreadByTitle();
  // As the badge counts it: a book by its share, and without hidden groups.
  int unreadOf(Manga manga) => isBookTitle(manga) || hidden.contains(manga.id)
      ? unreadAmount(manga, settings)
      : unreadByTitle[manga.id] ?? 0;

  List<Manga> mangas;

  if (searchQuery.isNotEmpty && ignoreFiltersOnSearch) {
    mangas = data
        .where((element) => _matchesSearchQuery(element, searchQuery))
        .toList();
  } else {
    late final downloaded = chapterRepository.titlesOf(downloadedIds);
    late final started = chapterRepository.startedTitles();
    late final bookmarked = chapterRepository.bookmarkedTitles();
    // A local title's files are never recorded as downloads.
    bool isDownloaded(Manga element) =>
        (element.isLocalArchive ?? false) || downloaded.contains(element.id);
    mangas = data.where((element) {
      if (downloadFilterType == 1 || downloadedOnly) {
        if (!isDownloaded(element)) return false;
      } else if (downloadFilterType == 2) {
        if (isDownloaded(element)) return false;
      }

      // A filter of 1 keeps what is so, one of 2 what is not.
      bool drops(int type, bool Function() isSo) =>
          type != 0 && isSo() != (type == 1);
      if (drops(unreadFilterType, () => unreadOf(element) > 0) ||
          drops(startedFilterType, () => started.contains(element.id)) ||
          drops(bookmarkedFilterType, () => bookmarked.contains(element.id)) ||
          drops(
            completedFilterType,
            () => element.status == Status.completed,
          ) ||
          drops(
            finishedFilterType,
            () => isBookTitle(element) && isBookFinished(element.chapters),
          ) ||
          drops(trackingFilterType, () => trackedIds.contains(element.id))) {
        return false;
      }

      if (sourceIds.isNotEmpty) {
        if (element.source == null || !sourceIds.contains(element.source)) {
          return false;
        }
      }

      if (searchQuery.isNotEmpty) {
        if (!_matchesSearchQuery(element, searchQuery)) return false;
      }

      return true;
    }).toList();
  }

  late final sizes = chapterRepository.countsByTitle();
  late final newest = chapterRepository.newestUploadByTitle();
  final keepsOrder = ref.watch(_keepsOrderProvider);
  final sortedBy = ref.watch(_sortedByProvider);
  Comparable<dynamic> keyOf(Manga manga) {
    final known = sortedBy[(sortType, manga.id)];
    if (keepsOrder && known != null) return known;
    return sortedBy[(sortType, manga.id)] = switch (sortType) {
      1 => manga.lastRead ?? 0,
      2 => manga.lastUpdate ?? 0,
      3 => unreadOf(manga),
      // A book by its volumes, not by their sections.
      4 when isBookTitle(manga) =>
        manga.chapters.map((c) => c.archivePath ?? '').toSet().length,
      4 => sizes[manga.id] ?? 0,
      5 => newest[manga.id] ?? 0,
      6 => manga.dateAdded ?? 0,
      _ => nameToSortBy(manga.name ?? ''),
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
  mergeSort(
    mangas,
    compare: (a, b) => switch ((keys[a]!, keys[b]!)) {
      // Names, their numbers as numbers: "Title 2" before "Title 10".
      (final String x, final String y) => compareNatural(x, y),
      (final x, final y) => x.compareTo(y),
    },
  );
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
        isSpelledLike(manga.name ?? '', keyword) ||
        (manga.author?.toLowerCase().contains(keyword) ?? false) ||
        (manga.artist?.toLowerCase().contains(keyword) ?? false) ||
        (manga.source?.toLowerCase().contains(keyword) ?? false) ||
        (manga.genre?.any((g) => g.toLowerCase().contains(keyword)) ?? false),
  );
}
