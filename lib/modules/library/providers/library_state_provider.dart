import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/tri_state_filter.dart';
import 'package:mangayomi/modules/manga/detail/chapter_bulk_actions.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'library_state_provider.g.dart';

@riverpod
class LibraryDisplayTypeState extends _$LibraryDisplayTypeState {
  @override
  DisplayType build({required ItemType itemType, required Settings settings}) {
    switch (itemType) {
      case ItemType.manga:
        return settings.displayType;
      case ItemType.anime:
        return settings.animeDisplayType;
      default:
        return settings.novelDisplayType;
    }
  }

  String getLibraryDisplayTypeName(
    DisplayType displayType,
    BuildContext context,
  ) {
    final l10n = context.l10n;
    return switch (displayType) {
      DisplayType.compactGrid => l10n.compact_grid,
      DisplayType.comfortableGrid => l10n.comfortable_grid,
      DisplayType.coverOnlyGrid => l10n.cover_only_grid,
      _ => l10n.list,
    };
  }

  void setLibraryDisplayType(DisplayType displayType) {
    state = displayType;
    settingsRepository.update((s) {
      switch (itemType) {
        case ItemType.manga:
          s.displayType = displayType;
          break;
        case ItemType.anime:
          s.animeDisplayType = displayType;
          break;
        default:
          s.novelDisplayType = displayType;
      }
    });
  }
}

@riverpod
class LibraryGridSizeState extends _$LibraryGridSizeState {
  @override
  int? build({required ItemType itemType}) {
    switch (itemType) {
      case ItemType.manga:
        return settings.mangaGridSize;
      case ItemType.anime:
        return settings.animeGridSize;
      default:
        return settings.novelGridSize;
    }
  }

  Settings get settings => settingsRepository.current;

  void set(int? value, {bool end = false}) {
    state = value;
    if (end) {
      settingsRepository.update((s) {
        switch (itemType) {
          case ItemType.manga:
            s.mangaGridSize = value;
            break;
          case ItemType.anime:
            s.animeGridSize = value;
            break;
          default:
            s.novelGridSize = value;
        }
      });
    }
  }
}

@riverpod
class MangaFilterDownloadedState extends _$MangaFilterDownloadedState
    with TriStateFilterField, TriStateFilterCycle {
  @override
  int build({
    required List<Manga> mangaList,
    required ItemType itemType,
    required Settings settings,
  }) {
    state = getType();
    return getType();
  }

  @override
  TriStateFilterFields get fields => TriStateFilterFields(
    read: (s, t) => switch (t) {
      ItemType.manga => s.libraryFilterMangasDownloadType!,
      ItemType.anime => s.libraryFilterAnimeDownloadType!,
      _ => s.libraryFilterNovelDownloadType ?? 0,
    },
    write: (s, t, type) => switch (t) {
      ItemType.manga => s..libraryFilterMangasDownloadType = type,
      ItemType.anime => s..libraryFilterAnimeDownloadType = type,
      _ => s..libraryFilterNovelDownloadType = type,
    },
  );
}

@riverpod
class MangaFilterUnreadState extends _$MangaFilterUnreadState
    with TriStateFilterField, TriStateFilterCycle {
  @override
  int build({
    required List<Manga> mangaList,
    required ItemType itemType,
    required Settings settings,
  }) {
    state = getType();
    return getType();
  }

  @override
  TriStateFilterFields get fields => TriStateFilterFields(
    read: (s, t) => switch (t) {
      ItemType.manga => s.libraryFilterMangasUnreadType!,
      ItemType.anime => s.libraryFilterAnimeUnreadType!,
      _ => s.libraryFilterNovelUnreadType ?? 0,
    },
    write: (s, t, type) => switch (t) {
      ItemType.manga => s..libraryFilterMangasUnreadType = type,
      ItemType.anime => s..libraryFilterAnimeUnreadType = type,
      _ => s..libraryFilterNovelUnreadType = type,
    },
  );
}

@riverpod
class MangaFilterStartedState extends _$MangaFilterStartedState
    with TriStateFilterField, TriStateFilterCycle {
  @override
  int build({
    required List<Manga> mangaList,
    required ItemType itemType,
    required Settings settings,
  }) {
    state = getType();
    return getType();
  }

  @override
  TriStateFilterFields get fields => TriStateFilterFields(
    read: (s, t) => switch (t) {
      ItemType.manga => s.libraryFilterMangasStartedType!,
      ItemType.anime => s.libraryFilterAnimeStartedType!,
      _ => s.libraryFilterNovelStartedType ?? 0,
    },
    write: (s, t, type) => switch (t) {
      ItemType.manga => s..libraryFilterMangasStartedType = type,
      ItemType.anime => s..libraryFilterAnimeStartedType = type,
      _ => s..libraryFilterNovelStartedType = type,
    },
  );
}

@riverpod
class MangaFilterBookmarkedState extends _$MangaFilterBookmarkedState
    with TriStateFilterField, TriStateFilterCycle {
  @override
  int build({
    required List<Manga> mangaList,
    required ItemType itemType,
    required Settings settings,
  }) {
    state = getType();
    return getType();
  }

  @override
  TriStateFilterFields get fields => TriStateFilterFields(
    read: (s, t) => switch (t) {
      ItemType.manga => s.libraryFilterMangasBookMarkedType!,
      ItemType.anime => s.libraryFilterAnimeBookMarkedType!,
      _ => s.libraryFilterNovelBookMarkedType ?? 0,
    },
    write: (s, t, type) => switch (t) {
      ItemType.manga => s..libraryFilterMangasBookMarkedType = type,
      ItemType.anime => s..libraryFilterAnimeBookMarkedType = type,
      _ => s..libraryFilterNovelBookMarkedType = type,
    },
  );
}

// ── Completed filter ──────────────────────────────────────────────────────────

@riverpod
class MangaFilterCompletedState extends _$MangaFilterCompletedState
    with TriStateFilterField, TriStateFilterCycle {
  @override
  int build({
    required List<Manga> mangaList,
    required ItemType itemType,
    required Settings settings,
  }) {
    state = getType();
    return getType();
  }

  @override
  TriStateFilterFields get fields => TriStateFilterFields(
    read: (s, t) => switch (t) {
      ItemType.manga => s.libraryFilterMangasCompletedType ?? 0,
      ItemType.anime => s.libraryFilterAnimeCompletedType ?? 0,
      _ => s.libraryFilterNovelCompletedType ?? 0,
    },
    write: (s, t, type) => switch (t) {
      ItemType.manga => s..libraryFilterMangasCompletedType = type,
      ItemType.anime => s..libraryFilterAnimeCompletedType = type,
      _ => s..libraryFilterNovelCompletedType = type,
    },
  );
}

// ── Tracking filter ───────────────────────────────────────────────────────────

@riverpod
class MangaFilterTrackingState extends _$MangaFilterTrackingState
    with TriStateFilterField, TriStateFilterCycle {
  @override
  int build({
    required List<Manga> mangaList,
    required ItemType itemType,
    required Settings settings,
  }) {
    state = getType();
    return getType();
  }

  @override
  TriStateFilterFields get fields => TriStateFilterFields(
    read: (s, t) => switch (t) {
      ItemType.manga => s.libraryFilterMangasTrackingType ?? 0,
      ItemType.anime => s.libraryFilterAnimeTrackingType ?? 0,
      _ => s.libraryFilterNovelTrackingType ?? 0,
    },
    write: (s, t, type) => switch (t) {
      ItemType.manga => s..libraryFilterMangasTrackingType = type,
      ItemType.anime => s..libraryFilterAnimeTrackingType = type,
      _ => s..libraryFilterNovelTrackingType = type,
    },
  );
}

/// The sources the library of [itemType] is narrowed to, as saved.
List<String> selectedLibrarySources(Settings settings, ItemType itemType) =>
    switch (itemType) {
      ItemType.manga => settings.libraryFilterMangasSourceIds ?? [],
      ItemType.anime => settings.libraryFilterAnimeSourceIds ?? [],
      _ => settings.libraryFilterNovelSourceIds ?? [],
    };

@riverpod
class MangaFilterSourceState extends _$MangaFilterSourceState {
  @override
  (List<String>, List<String>) build({
    required List<Manga> mangaList,
    required ItemType itemType,
    required Settings settings,
  }) {
    final available = _getSources();
    final persisted = _getFilterSources().where(available.contains).toList();
    return (available, persisted);
  }

  List<String> _getSources() {
    final names = <String>{};
    for (final m in mangaList) {
      if (m.source?.isNotEmpty ?? false) {
        names.add(m.source!);
      }
    }
    return names.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  }

  List<String> _getFilterSources() =>
      selectedLibrarySources(settings, itemType);

  void _persist(List<String> names) {
    settingsRepository.update((s) {
      switch (itemType) {
        case ItemType.manga:
          s.libraryFilterMangasSourceIds = names;
          break;
        case ItemType.anime:
          s.libraryFilterAnimeSourceIds = names;
          break;
        default:
          s.libraryFilterNovelSourceIds = names;
      }
    });
  }

  void set(List<String> names) {
    _persist(names);
    state = (_getSources(), names);
  }
}

@riverpod
class MangasFilterResultState extends _$MangasFilterResultState {
  @override
  bool build({
    required List<Manga> mangaList,
    required ItemType itemType,
    required Settings settings,
  }) {
    final downloadFilterType = ref.watch(
      mangaFilterDownloadedStateProvider(
        mangaList: mangaList,
        itemType: itemType,
        settings: settings,
      ),
    );
    final unreadFilterType = ref.watch(
      mangaFilterUnreadStateProvider(
        mangaList: mangaList,
        itemType: itemType,
        settings: settings,
      ),
    );
    final startedFilterType = ref.watch(
      mangaFilterStartedStateProvider(
        mangaList: mangaList,
        itemType: itemType,
        settings: settings,
      ),
    );
    final bookmarkedFilterType = ref.watch(
      mangaFilterBookmarkedStateProvider(
        mangaList: mangaList,
        itemType: itemType,
        settings: settings,
      ),
    );
    final completedFilterType = ref.watch(
      mangaFilterCompletedStateProvider(
        mangaList: mangaList,
        itemType: itemType,
        settings: settings,
      ),
    );
    final trackingFilterType = ref.watch(
      mangaFilterTrackingStateProvider(
        mangaList: mangaList,
        itemType: itemType,
        settings: settings,
      ),
    );
    final sourceFilterType = ref
        .watch(
          mangaFilterSourceStateProvider(
            mangaList: mangaList,
            itemType: itemType,
            settings: settings,
          ),
        )
        .$2;
    return downloadFilterType == 0 &&
        unreadFilterType == 0 &&
        startedFilterType == 0 &&
        bookmarkedFilterType == 0 &&
        completedFilterType == 0 &&
        trackingFilterType == 0 &&
        sourceFilterType.isEmpty;
  }
}

@riverpod
class LibraryShowCategoryTabsState extends _$LibraryShowCategoryTabsState {
  @override
  bool build({required ItemType itemType, required Settings settings}) {
    switch (itemType) {
      case ItemType.manga:
        return settings.libraryShowCategoryTabs!;
      case ItemType.anime:
        return settings.animeLibraryShowCategoryTabs!;
      default:
        return settings.novelLibraryShowCategoryTabs ?? false;
    }
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) {
      switch (itemType) {
        case ItemType.manga:
          s.libraryShowCategoryTabs = value;
          break;
        case ItemType.anime:
          s.animeLibraryShowCategoryTabs = value;
          break;
        default:
          s.novelLibraryShowCategoryTabs = value;
      }
    });
  }
}

@riverpod
class LibraryDownloadedChaptersState extends _$LibraryDownloadedChaptersState {
  @override
  bool build({required ItemType itemType, required Settings settings}) {
    switch (itemType) {
      case ItemType.manga:
        return settings.libraryDownloadedChapters!;
      case ItemType.anime:
        return settings.animeLibraryDownloadedChapters!;
      default:
        return settings.novelLibraryDownloadedChapters ?? false;
    }
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) {
      switch (itemType) {
        case ItemType.manga:
          s.libraryDownloadedChapters = value;
          break;
        case ItemType.anime:
          s.animeLibraryDownloadedChapters = value;
          break;
        default:
          s.novelLibraryDownloadedChapters = value;
      }
    });
  }
}

@riverpod
class LibraryLanguageState extends _$LibraryLanguageState {
  @override
  bool build({required ItemType itemType, required Settings settings}) {
    switch (itemType) {
      case ItemType.manga:
        return settings.libraryShowLanguage!;
      case ItemType.anime:
        return settings.animeLibraryShowLanguage!;
      default:
        return settings.novelLibraryShowLanguage ?? false;
    }
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) {
      switch (itemType) {
        case ItemType.manga:
          s.libraryShowLanguage = value;
          break;
        case ItemType.anime:
          s.animeLibraryShowLanguage = value;
          break;
        default:
          s.novelLibraryShowLanguage = value;
      }
    });
  }
}

@riverpod
class LibraryLocalSourceState extends _$LibraryLocalSourceState {
  @override
  bool build({required ItemType itemType, required Settings settings}) {
    switch (itemType) {
      case ItemType.manga:
        return settings.libraryLocalSource ?? false;
      case ItemType.anime:
        return settings.animeLibraryLocalSource ?? false;
      default:
        return settings.novelLibraryLocalSource ?? false;
    }
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) {
      switch (itemType) {
        case ItemType.manga:
          s.libraryLocalSource = value;
          break;
        case ItemType.anime:
          s.animeLibraryLocalSource = value;
          break;
        default:
          s.novelLibraryLocalSource = value;
      }
    });
  }
}

@riverpod
class LibraryShowNumbersOfItemsState extends _$LibraryShowNumbersOfItemsState {
  @override
  bool build({required ItemType itemType, required Settings settings}) {
    switch (itemType) {
      case ItemType.manga:
        return settings.libraryShowNumbersOfItems!;
      case ItemType.anime:
        return settings.animeLibraryShowNumbersOfItems!;
      default:
        return settings.novelLibraryShowNumbersOfItems ?? false;
    }
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) {
      switch (itemType) {
        case ItemType.manga:
          s.libraryShowNumbersOfItems = value;
          break;
        case ItemType.anime:
          s.animeLibraryShowNumbersOfItems = value;
          break;
        default:
          s.novelLibraryShowNumbersOfItems = value;
      }
    });
  }
}

@riverpod
class LibraryShowContinueReadingButtonState
    extends _$LibraryShowContinueReadingButtonState {
  @override
  bool build({required ItemType itemType, required Settings settings}) {
    switch (itemType) {
      case ItemType.manga:
        return settings.libraryShowContinueReadingButton!;
      case ItemType.anime:
        return settings.animeLibraryShowContinueReadingButton!;
      default:
        return settings.novelLibraryShowContinueReadingButton ?? true;
    }
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) {
      switch (itemType) {
        case ItemType.manga:
          s.libraryShowContinueReadingButton = value;
          break;
        case ItemType.anime:
          s.animeLibraryShowContinueReadingButton = value;
          break;
        default:
          s.novelLibraryShowContinueReadingButton = value;
      }
    });
  }
}

// Last read, last update check, latest chapter and date added: sorted
// ascending, the oldest come first.
const _timeSorts = {1, 2, 5, 6};

/// The direction [chosen] starts with when picked while [current] is shown
/// ([currentReverse] reversed). A time sort newly chosen starts with the
/// newest; the others keep the direction. Picking the one already shown is
/// flipped by `update`.
bool reverseWhenChoosing(int? current, bool currentReverse, int chosen) =>
    current != chosen && _timeSorts.contains(chosen) || currentReverse;

@riverpod
class SortLibraryMangaState extends _$SortLibraryMangaState {
  @override
  SortLibraryManga build({
    required ItemType itemType,
    required Settings settings,
  }) {
    switch (itemType) {
      case ItemType.manga:
        return settings.sortLibraryManga ?? SortLibraryManga();
      case ItemType.anime:
        return settings.sortLibraryAnime ?? SortLibraryManga();
      default:
        return settings.sortLibraryNovel ?? SortLibraryManga();
    }
  }

  void update(bool reverse, int index) {
    var value = SortLibraryManga()
      ..index = index
      ..reverse = state.index == index ? !reverse : reverse;
    settingsRepository.update((s) {
      switch (itemType) {
        case ItemType.manga:
          s.sortLibraryManga = value;
          break;
        case ItemType.anime:
          s.sortLibraryAnime = value;
          break;
        default:
          s.sortLibraryNovel = value;
      }
    });
    state = value;
  }

  void set(int index) =>
      update(reverseWhenChoosing(state.index, isReverse(), index), index);

  bool isReverse() {
    return state.reverse ?? false;
  }
}

@riverpod
class MangasListState extends _$MangasListState {
  @override
  Set<int> build() => {};

  void update(Manga value) {
    var newSet = Set<int>.from(state);
    if (newSet.contains(value.id)) {
      newSet.remove(value.id);
    } else {
      newSet.add(value.id!);
    }
    if (newSet.isEmpty) {
      ref.read(isLongPressedStateProvider.notifier).update(false);
    }
    state = newSet;
  }

  void selectAll(Manga value) => state = {...state, value.id!};

  void selectSome(Manga value) {
    final newSet = Set<int>.from(state);
    if (newSet.contains(value.id)) {
      newSet.remove(value.id);
    } else {
      newSet.add(value.id!);
    }
    state = newSet;
  }

  void clear() => state = {};
}

@riverpod
class MangasSetIsReadState extends _$MangasSetIsReadState {
  @override
  void build({required Set<int> mangaIds, required bool markAsRead}) {}

  /// Marks every chapter of the titles, and returns what takes it back.
  Future<void> Function() set() {
    final allChapters = <Chapter>[];
    final allMangas = <Manga>[];
    final before = <int, (bool?, String?, String?)>{};
    final now = DateTime.now().millisecondsSinceEpoch;
    for (var mangaid in mangaIds) {
      final manga = mangaRepository.getById(mangaid);
      final chapters = manga.chapters;
      if (chapters.isEmpty) continue;
      for (var chapter in chapters) {
        final marks = (chapter.isRead, chapter.lastPageRead, chapter.position);
        before[chapter.id!] = marks;
        chapter.isRead = markAsRead;
        // As the detail page does: it next opens at the start.
        chapter.lastPageRead = "1";
        chapter.position = null;
        chapter.updatedAt = now;
        chapter.manga.value = manga;
        allChapters.add(chapter);
      }
      highestReadEpisode(
        manga.name ?? '',
        chapters,
      )?.updateTrackChapterRead(ref);
      allMangas.add(manga);
    }

    chapterRepository.writeTransaction(() {
      chapterRepository.putAllSync(allChapters);
      mangaRepository.putAllSync(allMangas);
    });

    ref.read(isLongPressedStateProvider.notifier).update(false);
    ref.read(mangasListStateProvider.notifier).clear();
    return () => chapterRepository.writeTransaction(() {
      final chapters = chapterRepository
          .getAllByIds(before.keys.toList())
          .nonNulls
          .toList();
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final chapter in chapters) {
        final (isRead, lastPageRead, position) = before[chapter.id]!;
        chapter
          ..isRead = isRead
          // Never back to no mark at all: a sync would take that for a chapter
          // only listed here, and keep it read.
          ..lastPageRead = (lastPageRead ?? '').isEmpty ? '1' : lastPageRead
          ..position = position
          ..updatedAt = now;
      }
      chapterRepository.putAllSync(chapters);
      mangaRepository.putAllSync(
        mangaRepository.getAllByIds(mangaIds.toList()).nonNulls.toList(),
      );
    });
  }
}
