import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/title/providers/isar_providers.dart';
import 'package:mangayomi/modules/title/providers/per_manga_tri_state_filter.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'state_providers.g.dart';

/// By id: the chapters are new copies each time the title is saved.
@riverpod
class ChaptersListState extends _$ChaptersListState {
  @override
  List<Chapter> build() {
    return [];
  }

  bool isSelected(Chapter chapter) => state.any((c) => c.id == chapter.id);

  void update(Chapter value) {
    final newList = state.toList();
    final at = newList.indexWhere((c) => c.id == value.id);
    if (at >= 0) {
      newList.removeAt(at);
    } else {
      newList.add(value);
    }
    if (newList.isEmpty) {
      ref.read(isLongPressedStateProvider.notifier).update(false);
    }
    state = newList;
  }

  void selectMany(Iterable<Chapter> chapters) {
    final ids = {for (final c in state) c.id};
    state = [
      ...state,
      for (final c in chapters)
        if (ids.add(c.id)) c,
    ];
  }

  void invert(List<Chapter> chapters) {
    final ids = {for (final c in state) c.id};
    state = [
      for (final c in chapters)
        if (!ids.contains(c.id)) c,
    ];
    if (state.isEmpty) {
      ref.read(isLongPressedStateProvider.notifier).update(false);
    }
  }

  void selectRange(Chapter clicked, List<Chapter> allChapters) {
    if (state.isEmpty) {
      update(clicked);
      return;
    }
    final lastSelected = state.last;
    final lastIdx = allChapters.indexWhere((c) => c.id == lastSelected.id);
    final clickedIdx = allChapters.indexWhere((c) => c.id == clicked.id);
    if (lastIdx == -1 || clickedIdx == -1) {
      update(clicked);
      return;
    }
    final start = lastIdx < clickedIdx ? lastIdx : clickedIdx;
    final end = lastIdx < clickedIdx ? clickedIdx : lastIdx;
    selectMany(allChapters.sublist(start, end + 1));
    // The clicked chapter is the anchor of the next range.
    state = [
      for (final c in state)
        if (c.id != clicked.id) c,
      clicked,
    ];
  }

  /// The selection's own copies may be older than later saves.
  List<Chapter> fresh(Manga? manga) => [
    for (final c in chapterRepository.getAllByIds([
      for (final c in state)
        if (c.id != null) c.id!,
    ]))
      if (c != null) c..manga.value = manga ?? c.manga.value,
  ];

  void clear() {
    state = [];
  }
}

@riverpod
class IsLongPressedState extends _$IsLongPressedState {
  @override
  bool build() {
    return false;
  }

  void update(bool value) {
    state = value;
  }
}

/// Its own where one was picked by hand, else its kind's default.
@riverpod
class SortChapterState extends _$SortChapterState {
  @override
  SortChapter build({required int mangaId}) {
    ref.watch(settingsRowProvider);
    return chapterSortOf(
      settingsRepository.current,
      mangaId,
      mangaRepository.findById(mangaId)?.itemType ?? ItemType.manga,
    );
  }

  /// Kept even where it is the default's: the default may change.
  void choose(ChapterSortBy by, {required bool ascending}) {
    final value = SortChapter(
      mangaId: mangaId,
      index: by.index,
      reverse: ascending,
      chosen: true,
    );
    settingsRepository.update(
      (s) => s.sortChapterList = [..._others(s), value],
    );
    state = value;
  }

  /// Returns what takes it back.
  void Function() useForKind(ItemType itemType, SortChapter shown) {
    final settings = settingsRepository.current;
    final before = storedChapterSortDefault(settings, itemType);
    final own = settings.sortChapterList
        ?.where((e) => e.mangaId == mangaId)
        .firstOrNull;
    final value = SortChapter(index: shown.index, reverse: shown.reverse);
    settingsRepository.update((s) {
      storeChapterSortDefault(s, itemType, value);
      s.sortChapterList = _others(s);
    });
    state = value;
    return () async {
      await settingsRepository.update((s) {
        storeChapterSortDefault(s, itemType, before);
        s.sortChapterList = [..._others(s), ?own];
      });
      // The page may be gone by now.
      if (ref.mounted) ref.invalidateSelf();
    };
  }

  List<SortChapter> _others(Settings settings) => [
    for (final e in settings.sortChapterList ?? const <SortChapter>[])
      if (e.mangaId != mangaId) e,
  ];
}

@riverpod
class ChapterFilterDownloadedState extends _$ChapterFilterDownloadedState
    with PerMangaTriStateFilter<ChapterFilterDownloaded> {
  @override
  int build({required int mangaId}) {
    return getType();
  }

  @override
  List<ChapterFilterDownloaded> currentList() =>
      settingsRepository.current.chapterFilterDownloadedList ?? [];

  @override
  int mangaIdOf(ChapterFilterDownloaded entry) => entry.mangaId!;

  @override
  int typeOf(ChapterFilterDownloaded entry) => entry.type!;

  @override
  ChapterFilterDownloaded create(int mangaId, int type) =>
      ChapterFilterDownloaded(mangaId: mangaId, type: type);

  @override
  void persist(List<ChapterFilterDownloaded> updated) {
    settingsRepository.update((s) => s.chapterFilterDownloadedList = updated);
  }
}

@riverpod
class ChapterFilterUnreadState extends _$ChapterFilterUnreadState
    with PerMangaTriStateFilter<ChapterFilterUnread> {
  @override
  int build({required int mangaId}) {
    return getType();
  }

  @override
  List<ChapterFilterUnread> currentList() =>
      settingsRepository.current.chapterFilterUnreadList ?? [];

  @override
  int mangaIdOf(ChapterFilterUnread entry) => entry.mangaId!;

  @override
  int typeOf(ChapterFilterUnread entry) => entry.type!;

  @override
  ChapterFilterUnread create(int mangaId, int type) =>
      ChapterFilterUnread(mangaId: mangaId, type: type);

  @override
  void persist(List<ChapterFilterUnread> updated) {
    settingsRepository.update((s) => s.chapterFilterUnreadList = updated);
  }
}

@riverpod
class ChapterFilterBookmarkedState extends _$ChapterFilterBookmarkedState
    with PerMangaTriStateFilter<ChapterFilterBookmarked> {
  @override
  int build({required int mangaId}) {
    return getType();
  }

  @override
  List<ChapterFilterBookmarked> currentList() =>
      settingsRepository.current.chapterFilterBookmarkedList ?? [];

  @override
  int mangaIdOf(ChapterFilterBookmarked entry) => entry.mangaId!;

  @override
  int typeOf(ChapterFilterBookmarked entry) => entry.type!;

  @override
  ChapterFilterBookmarked create(int mangaId, int type) =>
      ChapterFilterBookmarked(mangaId: mangaId, type: type);

  @override
  void persist(List<ChapterFilterBookmarked> updated) {
    settingsRepository.update((s) => s.chapterFilterBookmarkedList = updated);
  }
}

@riverpod
class ChapterFilterResultState extends _$ChapterFilterResultState {
  @override
  bool build({required Manga manga}) {
    final downloadFilterType = ref.watch(
      chapterFilterDownloadedStateProvider(mangaId: manga.id!),
    );
    final unreadFilterType = ref.watch(
      chapterFilterUnreadStateProvider(mangaId: manga.id!),
    );

    final bookmarkedFilterType = ref.watch(
      chapterFilterBookmarkedStateProvider(mangaId: manga.id!),
    );
    final scanlators = ref.watch(scanlatorsFilterStateProvider(manga));
    return downloadFilterType == 0 &&
        unreadFilterType == 0 &&
        bookmarkedFilterType == 0 &&
        scanlators.$2.isEmpty;
  }
}

@riverpod
class ScanlatorsFilterState extends _$ScanlatorsFilterState {
  @override
  (List<String>, List<String>) build(Manga manga) {
    // Recomputed as the chapters change, to pick up a refresh's new groups.
    final chapters = ref
        .watch(getChaptersStreamProvider(mangaId: manga.id!))
        .asData
        ?.value;
    final available = _getScanlators(chapters ?? manga.chapters.toList());
    final hidden = (_getFilterScanlator() ?? [])
        .where(available.contains)
        .toList();
    return (available, hidden);
  }

  List<String> _getScanlators(List<Chapter> chapters) => {
    for (final chapter in chapters)
      if (chapter.scanlator?.isNotEmpty ?? false) chapter.scanlator!,
  }.toList();

  void set(List<String> filterScanlators) {
    final settings = settingsRepository.current;
    var value = FilterScanlator()
      ..scanlators = filterScanlators
      ..mangaId = manga.id;
    List<FilterScanlator>? filterScanlatorList = [];
    for (var filterScanlator in settings.filterScanlatorList ?? []) {
      if (filterScanlator.mangaId != manga.id) {
        filterScanlatorList.add(filterScanlator);
      }
    }
    filterScanlatorList.add(value);
    settingsRepository.update(
      (s) => s.filterScanlatorList = filterScanlatorList,
    );
    // Not read back: the write is queued, and has not happened yet.
    state = (state.$1, filterScanlators);
  }

  List<String>? _getFilterScanlator() {
    final scanlators = settingsRepository.current.filterScanlatorList ?? [];
    final filter = scanlators
        .where((element) => element.mangaId == manga.id)
        .toList();
    return filter.isEmpty ? null : filter.first.scanlators;
  }
}
