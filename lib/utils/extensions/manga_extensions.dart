import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/chapter_gaps.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:mangayomi/utils/frame_gaps.dart';

/// Without hidden scanlators and, with [skipDuplicates], second copies; no
/// other filter, which would hide the new ones.
List<Chapter> newChaptersToDownload(
  String mangaTitle,
  List<Chapter> all,
  Set<int?> newIds, {
  Iterable<String> hiddenScanlators = const [],
  bool skipDuplicates = true,
}) {
  return [
    for (final c in _shown(mangaTitle, all, hiddenScanlators, skipDuplicates))
      if (newIds.contains(c.id) && c.isRead != true) c,
  ];
}

/// [all] without the chapters of [hidden] groups and, with [skipDuplicates],
/// without second copies.
List<Chapter> _shown(
  String mangaTitle,
  List<Chapter> all,
  Iterable<String> hidden,
  bool skipDuplicates,
) {
  final visible = [
    for (final c in all)
      if (!hidden.contains(c.scanlator)) c,
  ];
  return skipDuplicates
      ? ChapterOrder(mangaTitle, visible).withoutCopies(visible)
      : visible;
}

/// Those an update would tell of, by the filters as they are now.
List<Update> listedUpdates(Iterable<Update> updates) =>
    updates.where(_listing()).toList();

/// [listedUpdates] for a count nobody waits for: a few milliseconds at a time,
/// so that a frame can come in between. A title takes about one.
Future<List<Update>> listedUpdatesInPassing(Iterable<Update> updates) async {
  final isListed = _listing();
  final listed = <Update>[];
  final gaps = FrameGaps();
  for (final update in updates) {
    if (isListed(update)) listed.add(update);
    await gaps.leave();
  }
  return listed;
}

bool Function(Update update) _listing() {
  final settings = settingsRepository.current;
  final leftOut = <int, Set<int>>{};
  return (update) {
    final mangaId = update.mangaId;
    if (mangaId == null) return true;
    final out = leftOut[mangaId] ??= _leftOut(mangaId, settings);
    if (out.isEmpty) return true;
    update.chapter.loadSync();
    return !out.contains(update.chapter.value?.id);
  };
}

// The nav bar counts again and again, so a title is read again only once it was
// loaded, chapters came or went, or what hides them changed.
final _leftOutBefore = <int, (String, Set<int>)>{};

/// The chapters of the title [mangaId] that its updates are not listed for.
Set<int> _leftOut(int mangaId, Settings settings) {
  final hidden = [
    for (final f in settings.filterScanlatorList ?? const <FilterScanlator>[])
      if (f.mangaId == mangaId) ...?f.scanlators,
  ];
  final skip = settings.skipDuplicateChapters ?? true;
  if (!skip && hidden.isEmpty) return const {};
  final manga = mangaRepository.findById(mangaId);
  final state =
      '$skip $hidden ${manga?.lastUpdate} ${chapterRepository.sizeOf(mangaId)}';
  final before = _leftOutBefore[mangaId];
  if (before != null && before.$1 == state) return before.$2;
  final all = [...chapterRepository.getAllByMangaId(mangaId)]
    ..sort((a, b) => a.id!.compareTo(b.id!));
  final out = {for (final c in all) c.id!}
    ..removeAll([
      for (final c in _shown(manga?.name ?? '', all, hidden, skip)) c.id,
    ]);
  _leftOutBefore[mangaId] = (state, out);
  return out;
}

/// The order set for every [itemType] title in [settings], if any.
SortChapter? storedChapterSortDefault(Settings settings, ItemType itemType) =>
    switch (itemType) {
      ItemType.manga => settings.defaultMangaChapterSort,
      ItemType.novel => settings.defaultNovelChapterSort,
      ItemType.anime => settings.defaultAnimeChapterSort,
    };

void storeChapterSortDefault(
  Settings settings,
  ItemType itemType,
  SortChapter? sort,
) => switch (itemType) {
  ItemType.manga => settings.defaultMangaChapterSort = sort,
  ItemType.novel => settings.defaultNovelChapterSort = sort,
  ItemType.anime => settings.defaultAnimeChapterSort = sort,
};

/// How [itemType] titles without an order of their own are listed: first to
/// last (`reverse` is ascending) unless set otherwise.
SortChapter defaultChapterSort(Settings settings, ItemType itemType) =>
    storedChapterSortDefault(settings, itemType) ?? SortChapter(reverse: true);

/// The order of the title [mangaId]: its own where one was picked by hand,
/// else its kind's.
SortChapter chapterSortOf(Settings settings, int? mangaId, ItemType itemType) {
  final own = settings.sortChapterList
      ?.where((e) => e.mangaId == mangaId)
      .firstOrNull;
  final chosen =
      own != null &&
      (own.chosen == true || own.index != 1 || own.reverse != false);
  return chosen ? own : defaultChapterSort(settings, itemType);
}

extension MangaExtensions on Manga {
  /// Never loaded from its source: what is here another device sent, which
  /// may be only the episodes watched there.
  bool get neverLoaded => !(isLocalArchive ?? false) && (lastUpdate ?? 0) <= 0;

  /// Without hidden scanlators, so the badge and the sort match the list.
  int unreadChaptersCount(Settings settings) => id == null
      ? 0
      : chapterRepository.unreadOf(
          id!,
          without:
              settings.filterScanlatorList
                  ?.where((e) => e.mangaId == id)
                  .firstOrNull
                  ?.scanlators ??
              const [],
        );

  ChapterOrder get _order => ChapterOrder(name ?? '', chapters);

  /// Every chapter, in reading order.
  List<Chapter> chaptersInOrder() => _order.chapters;

  /// In reading order, before any chosen sort. [toDownload], what is not
  /// downloaded is not filtered out: it could only leave nothing to download.
  List<Chapter> getFilteredChapters({bool toDownload = false}) => _filtered(
    chaptersInOrder(),
    settingsRepository.current,
    toDownload: toDownload,
  );

  List<Chapter> _filtered(
    List<Chapter> data,
    Settings settings, {
    bool toDownload = false,
  }) {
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

    final filterDownloaded = toDownload
        ? 0
        : ((settings.chapterFilterDownloadedList ?? const [])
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

  /// With the chosen sort; [current], being read, always stays.
  List<Chapter> getSortedFilteredChapters({Chapter? current}) {
    final settings = settingsRepository.current;
    final sort = chapterSortOf(settings, id, itemType);

    final order = _order;
    final list = _keeping(current, _filtered(order.chapters, settings), order);
    var by =
        ChapterSortBy.values.elementAtOrNull(sort.index!) ??
        ChapterSortBy.order;
    // A way that says nothing about these chapters (a source that stopped
    // giving dates, a default for every title) leaves them in order.
    if (!chapterSortApplies(by, name ?? '', order.chapters)) {
      by = ChapterSortBy.order;
    }
    int date(Chapter c) => int.tryParse(c.dateUpload ?? '') ?? 0;
    final compare = switch (by) {
      ChapterSortBy.order => null,
      ChapterSortBy.group => (
        Chapter a,
        Chapter b,
      ) => (a.scanlator ?? '').compareTo(b.scanlator ?? ''),
      // By upload date, none counting as the oldest.
      ChapterSortBy.date => (Chapter a, Chapter b) => date(
        a,
      ).compareTo(date(b)),
      // By name, its numbers as numbers ("Chapter 2" before "10").
      ChapterSortBy.name => (Chapter a, Chapter b) => compareNatural(
        a.name ?? '',
        b.name ?? '',
      ),
    };
    // Unlike List.sort, it leaves ties in reading order.
    if (compare != null) mergeSort(list, compare: compare);

    return sort.reverse! ? list : list.reversed.toList();
  }

  /// The other copies of [of] (another scanlator's, a re-upload), as
  /// [getChapterListForReading] tells them.
  List<Chapter> copiesOf(Iterable<Chapter> of) {
    final order = _order;
    final ids = {for (final c in of) c.id};
    final byNumber = groupBy(of, order.numberOf);
    return [
      for (final c in order.chapters)
        if (!ids.contains(c.id) &&
            (byNumber[order.numberOf(c)]?.any((o) => order.areCopies(o, c)) ??
                false))
          c,
    ];
  }

  /// The copies of [of] that are marked [read], or unread, with them: none
  /// when that is switched off, and none of episodes, whose copies are dubs.
  List<Chapter> copiesToMark(Iterable<Chapter> of, {required bool read}) {
    if (itemType == ItemType.anime ||
        !(settingsRepository.current.markCopiesRead ?? true)) {
      return const [];
    }
    final ids = [for (final c in copiesOf(of)) c.id!];
    // Read anew: a list held since before would save over a later bookmark.
    return [
      for (final c in chapterRepository.getAllByIds(ids).nonNulls)
        if ((c.isRead ?? false) != read) c,
    ];
  }

  /// One copy a chapter, preferring [current]'s scanlator, by the reader's skip
  /// settings unless [followSkipSettings] is false; [toDownload] as in
  /// [getFilteredChapters].
  List<Chapter> getChapterListForReading({
    Chapter? current,
    bool followSkipSettings = true,
    bool toDownload = false,
  }) {
    final settings = settingsRepository.current;
    // Over every chapter: a filter that hides a season's colliding numbers
    // must not make the seasons look like one.
    final order = _order;
    final chosen =
        (!followSkipSettings || (settings.skipFilteredChapters ?? true))
        ? _filtered(order.chapters, settings, toDownload: toDownload)
        : order.chapters;
    var list = _keeping(current, withoutTrailers(chosen), order);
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

  /// Over every chapter: a filtered one is not missing. Nor is any of a local
  /// book, whose file has them all, "1453, May" too.
  List<ChapterNumberRange> missingChapterRanges() =>
      itemType == ItemType.novel && (isLocalArchive ?? false)
      ? const []
      : missingChapterNumberRanges(name ?? '', withoutTrailers(chapters));
}

/// Those that count.
List<Chapter> withoutTrailers(Iterable<Chapter> chapters) => [
  for (final c in chapters)
    if (!(c.isTrailer ?? false)) c,
];
