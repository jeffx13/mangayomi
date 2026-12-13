import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga/detail/providers/isar_providers.dart';
import 'package:mangayomi/modules/manga/detail/providers/per_manga_tri_state_filter.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'state_providers.g.dart';

/// The chapters selected on a title's page, by id: the page's chapters are
/// new copies each time the title is saved (as marking one read does), and
/// the selection outlives them.
@riverpod
class ChaptersListState extends _$ChaptersListState {
  @override
  List<Chapter> build() {
    return [];
  }

  bool isSelected(Chapter chapter) => state.any((c) => c.id == chapter.id);

  void update(Chapter value) {
    var newList = state.reversed.toList();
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

  /// Adds [chapters] to the selection in one update.
  void selectMany(Iterable<Chapter> chapters) {
    final ids = {for (final c in state) c.id};
    state = [
      ...state,
      for (final c in chapters)
        if (ids.add(c.id)) c,
    ];
  }

  /// Selects the chapters of [chapters] that aren't selected, instead of
  /// those that are; none left ends the selection.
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

  /// Select all chapters between the last selected and [clicked] in [allChapters].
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
  }

  /// The selected chapters of [manga] as currently stored, to modify: the
  /// selection's own copies may be older than later saves.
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

@riverpod
class SortChapterState extends _$SortChapterState {
  @override
  SortChapter build({required int mangaId}) {
    // A series opened without passing through its card (from history, a
    // notification, a fresh database) has no sort saved yet.
    return (settingsRepository.current.sortChapterList ?? const [])
            .where((element) => element.mangaId == mangaId)
            .toList()
            .firstOrNull ??
        SortChapter(mangaId: mangaId, index: 1, reverse: false);
  }

  void update(bool reverse, int index) {
    var value = SortChapter()
      ..index = index
      ..mangaId = mangaId
      ..reverse = state.index == index ? !reverse : reverse;
    final settings = settingsRepository.current;
    List<SortChapter>? sortChapterList = [];
    for (var sortChapter in settings.sortChapterList ?? const <SortChapter>[]) {
      if (sortChapter.mangaId != mangaId) {
        sortChapterList.add(sortChapter);
      }
    }
    sortChapterList.add(value);
    settingsRepository.save(settings..sortChapterList = sortChapterList);

    state = value;
  }

  void set(int index) {
    final reverse = isReverse();
    update(reverse, index);
  }

  bool isReverse() {
    return state.reverse!;
  }
}

@riverpod
class ChapterFilterDownloadedState extends _$ChapterFilterDownloadedState
    with PerMangaTriStateFilter<ChapterFilterDownloaded> {
  @override
  int build({required int mangaId}) {
    state = getType();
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
    settingsRepository.save(
      settingsRepository.current..chapterFilterDownloadedList = updated,
    );
  }
}

@riverpod
class ChapterFilterUnreadState extends _$ChapterFilterUnreadState
    with PerMangaTriStateFilter<ChapterFilterUnread> {
  @override
  int build({required int mangaId}) {
    state = getType();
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
    settingsRepository.save(
      settingsRepository.current..chapterFilterUnreadList = updated,
    );
  }
}

@riverpod
class ChapterFilterBookmarkedState extends _$ChapterFilterBookmarkedState
    with PerMangaTriStateFilter<ChapterFilterBookmarked> {
  @override
  int build({required int mangaId}) {
    state = getType();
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
    settingsRepository.save(
      settingsRepository.current..chapterFilterBookmarkedList = updated,
    );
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
class ChaptersListttState extends _$ChaptersListttState {
  @override
  List<Chapter> build() {
    return [];
  }

  void set(List<Chapter> chapters) async {
    // Yield to the event loop to avoid setState during build
    await Future(() {});
    if (!ref.mounted) return;
    state = chapters;
  }
}

@riverpod
class ScanlatorsFilterState extends _$ScanlatorsFilterState {
  @override
  (List<String>, List<String>, List<String>) build(Manga manga) {
    // Recomputed as the chapters change, to pick up a refresh's new groups.
    final chapters = ref
        .watch(getChaptersStreamProvider(mangaId: manga.id!))
        .asData
        ?.value;
    final available = _getScanlators(chapters ?? manga.chapters.toList());
    final persisted = (_getFilterScanlator() ?? [])
        .where(available.contains)
        .toList();
    return (available, persisted, persisted);
  }

  List<String> _getScanlators(List<Chapter> chapters) {
    List<String> scanlators = [];
    for (var a in chapters) {
      if ((a.scanlator?.isNotEmpty ?? false) &&
          !scanlators.contains(a.scanlator)) {
        scanlators.add(a.scanlator!);
      }
    }

    return scanlators;
  }

  void set(List<String> filterScanlators) async {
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
    settingsRepository.save(
      settings..filterScanlatorList = filterScanlatorList,
    );
    state = (state.$1, _getFilterScanlator()!, filterScanlators);
  }

  List<String>? _getFilterScanlator() {
    final scanlators = settingsRepository.current.filterScanlatorList ?? [];
    final filter = scanlators
        .where((element) => element.mangaId == manga.id)
        .toList();
    return filter.isEmpty ? null : filter.first.scanlators;
  }

  void setFilteredList(String scanlator) {
    final available = state.$1;
    List<String> scanlatorFilteredList = List<String>.from(state.$3);
    if (scanlatorFilteredList.contains(scanlator)) {
      scanlatorFilteredList.remove(scanlator);
    } else {
      scanlatorFilteredList.add(scanlator);
    }
    state = (
      available,
      (_getFilterScanlator() ?? []).where(available.contains).toList(),
      scanlatorFilteredList,
    );
  }
}
