import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/chapter_gaps.dart';
import 'package:mangayomi/utils/chapter_order.dart';

/// The chapters of [all] that a library update downloads: the unread ones
/// among [newIds], without those from a scanlator in [hiddenScanlators] and,
/// with [skipDuplicates], without a second copy of a chapter already in the
/// series, as the reader would skip it. The other chapter filters do not
/// apply: an unread or downloaded filter would hide exactly the new ones.
List<Chapter> newChaptersToDownload(
  String mangaTitle,
  List<Chapter> all,
  Set<int?> newIds, {
  Iterable<String> hiddenScanlators = const [],
  bool skipDuplicates = true,
}) {
  final visible = [
    for (final c in all)
      if (!hiddenScanlators.contains(c.scanlator)) c,
  ];
  final kept = skipDuplicates
      ? ChapterOrder(mangaTitle, visible).withoutCopies(visible)
      : visible;
  return [
    for (final c in kept)
      if (newIds.contains(c.id) && c.isRead != true) c,
  ];
}

extension MangaExtensions on Manga {
  /// Number of unread chapters, excluding chapters from scanlators the user has
  /// filtered out for this manga. Mirrors the chapter list's scanlator filter,
  /// so the library "unread" badge and the unread sort reflect what the user
  /// actually sees rather than counting duplicate chapters from hidden
  /// scanlators (#796). A variety show's extras count like its episodes.
  int unreadChaptersCount(Settings settings) {
    final filter =
        settings.filterScanlatorList
            ?.where((e) => e.mangaId == id)
            .firstOrNull
            ?.scanlators ??
        const <String>[];
    return chapters
        .where((c) => !(c.isRead ?? false) && !filter.contains(c.scanlator))
        .length;
  }

  ChapterOrder get _order => ChapterOrder(name ?? '', chapters);

  /// Every chapter, in reading order.
  List<Chapter> chaptersInOrder() => _order.chapters;

  /// Filtered chapters respecting the user's active filters (unread,
  /// bookmarked, downloaded, scanlator), in reading order.
  /// Base list — no user-chosen sort, no deduplication.
  List<Chapter> getFilteredChapters() =>
      _filtered(chaptersInOrder(), settingsRepository.current);

  List<Chapter> _filtered(List<Chapter> data, Settings settings) {
    final filterUnread =
        ((settings.chapterFilterUnreadList ?? const [])
                    .where((e) => e.mangaId == id)
                    .firstOrNull ??
                ChapterFilterUnread(mangaId: id, type: 0))
            .type!;

    final filterBookmarked =
        ((settings.chapterFilterBookmarkedList ?? const [])
                    .where((e) => e.mangaId == id)
                    .firstOrNull ??
                ChapterFilterBookmarked(mangaId: id, type: 0))
            .type!;

    final filterDownloaded =
        ((settings.chapterFilterDownloadedList ?? const [])
                    .where((e) => e.mangaId == id)
                    .firstOrNull ??
                ChapterFilterDownloaded(mangaId: id, type: 0))
            .type!;

    final scanlators = settings.filterScanlatorList ?? [];
    final filter = scanlators.where((e) => e.mangaId == id);
    final filterScanlator = filter.firstOrNull?.scanlators ?? [];

    final chapterIds = data.map((c) => c.id).whereType<int>().toList();
    final downloadedIds = (filterDownloaded == 0 || chapterIds.isEmpty)
        ? const <int>{}
        : downloadRepository.getDownloadedIdsAmong(chapterIds).toSet();

    return data
        .where(
          (e) => filterUnread == 1
              ? e.isRead == false
              : filterUnread == 2
              ? e.isRead == true
              : true,
        )
        .where(
          (e) => filterBookmarked == 1
              ? e.isBookmarked == true
              : filterBookmarked == 2
              ? e.isBookmarked == false
              : true,
        )
        .where((e) {
          if (filterDownloaded == 0) return true;
          final dl = downloadedIds.contains(e.id);
          return filterDownloaded == 1 ? dl : !dl;
        })
        .where((e) => !filterScanlator.contains(e.scanlator))
        .toList();
  }

  /// [list], of chapters in [order], with [current] at its place in it: a
  /// filter hides the chapter being read too (Unread, once it is read).
  List<Chapter> _keeping(
    Chapter? current,
    List<Chapter> list,
    ChapterOrder order,
  ) {
    if (current == null || list.any((c) => c.id == current.id)) return list;
    final ids = {for (final c in list) c.id, current.id};
    return [
      for (final c in order.chapters)
        if (ids.contains(c.id)) c,
    ];
  }

  /// Filtered chapters for display in the chapter list UI: same filters as
  /// [getFilteredChapters] with the user's chosen sort order and direction
  /// applied. [current], the chapter being read, always stays.
  List<Chapter> getSortedFilteredChapters({Chapter? current}) {
    final settings = settingsRepository.current;

    final sortChapterEntry =
        (settings.sortChapterList ?? const [])
            .where((e) => e.mangaId == id)
            .firstOrNull ??
        SortChapter(mangaId: id, index: 1);
    final sortIndex = sortChapterEntry.index!;
    final reverse = sortChapterEntry.reverse!;

    final order = _order;
    final list = _keeping(current, _filtered(order.chapters, settings), order);
    int date(Chapter c) => int.tryParse(c.dateUpload ?? '') ?? 0;
    final compare = switch (sortIndex) {
      0 => (Chapter a, Chapter b) => (a.scanlator ?? '').compareTo(
        b.scanlator ?? '',
      ),
      // By upload date, none counting as the oldest.
      2 => (Chapter a, Chapter b) => date(a).compareTo(date(b)),
      // By name, its numbers as numbers ("Chapter 2" before "10").
      3 => (Chapter a, Chapter b) => compareNatural(a.name ?? '', b.name ?? ''),
      _ => null,
    };
    // Unlike List.sort, it leaves ties in reading order.
    if (compare != null) mergeSort(list, compare: compare);

    return reverse ? list : list.reversed.toList();
  }

  /// The other copies of [chapter] (another scanlator's, a re-upload), as
  /// [getChapterListForReading] tells them.
  List<Chapter> copiesOf(Chapter chapter) {
    final order = _order;
    return [
      for (final c in order.chapters)
        if (c.id != chapter.id && order.areCopies(chapter, c)) c,
    ];
  }

  /// Filtered chapters ready for sequential reading: same filters as
  /// [getFilteredChapters], with one copy of each chapter, so the reader
  /// advances to the next story chapter rather than another scanlator's copy
  /// of the same one.
  ///
  /// The reader's skip settings decide what goes: filtered chapters, other
  /// copies of a chapter, and, with [current] given (the chapter being read,
  /// which always stays), read chapters. Among copies of a chapter, the one
  /// from [current]'s scanlator is kept.
  ///
  /// With [followSkipSettings] false the list is always filtered and
  /// de-duplicated, as the title's page shows it.
  List<Chapter> getChapterListForReading({
    Chapter? current,
    bool followSkipSettings = true,
  }) {
    final settings = settingsRepository.current;
    // Over every chapter: a filter that hides a season's colliding numbers
    // must not make the seasons look like one.
    final order = _order;
    var list = (!followSkipSettings || (settings.skipFilteredChapters ?? true))
        ? _filtered(order.chapters, settings)
        : order.chapters;
    list = _keeping(current, list, order);
    if (current != null && (settings.skipReadChapters ?? false)) {
      list = [
        for (final c in list)
          if (c.isRead != true || c.id == current.id) c,
      ];
    }
    if (followSkipSettings && !(settings.skipDuplicateChapters ?? true)) {
      return list;
    }
    return order.withoutCopies(list, current: current);
  }

  /// The whole chapter numbers absent from the series, as runs: chapters
  /// 1, 2, 4, 5 present gives 3. Decimal extras (12.5) count for their whole
  /// chapter, as they are not part of the main numbering.
  ///
  /// Over every chapter, not the filtered list: a chapter hidden by a filter
  /// still exists, and was counted as missing.
  List<ChapterNumberRange> missingChapterRanges() =>
      missingChapterNumberRanges(name ?? '', chapters);
}
