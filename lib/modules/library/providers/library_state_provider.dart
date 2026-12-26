import 'package:collection/collection.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/tri_state_filter.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'library_state_provider.g.dart';

@riverpod
class LibraryDisplayTypeState extends _$LibraryDisplayTypeState {
  @override
  DisplayType build({required ItemType itemType, required Settings settings}) =>
      libraryDisplayTypeOf(settings, itemType);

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
          s.novelDisplayChosen = true;
      }
    });
  }
}

/// Novels once defaulted to the name under the cover, others on it.
DisplayType libraryDisplayTypeOf(Settings settings, ItemType itemType) =>
    switch (itemType) {
      ItemType.manga => settings.displayType,
      ItemType.anime => settings.animeDisplayType,
      ItemType.novel
          when settings.novelDisplayChosen != true &&
              settings.novelDisplayType == DisplayType.comfortableGrid =>
        DisplayType.compactGrid,
      ItemType.novel => settings.novelDisplayType,
    };

@riverpod
class LibraryGridSizeState extends _$LibraryGridSizeState {
  @override
  int? build({required ItemType itemType}) {
    ref.watch(settingsRowProvider);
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

/// 0 off, 1 only what matches, 2 only what does not.
@riverpod
class LibraryFilterState extends _$LibraryFilterState {
  @override
  int build({required ItemType itemType, required LibraryFilter filter}) {
    ref.watch(settingsRowProvider);
    return _fields.read(settingsRepository.current, itemType);
  }

  void set(int type) {
    settingsRepository.update((s) => _fields.write(s, itemType, type));
    state = type;
  }

  void cycle() => set((state + 1) % 3);

  TriStateFilterFields get _fields => switch (filter) {
    LibraryFilter.downloaded => TriStateFilterFields(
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
    ),
    LibraryFilter.unread => TriStateFilterFields(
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
    ),
    LibraryFilter.started => TriStateFilterFields(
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
    ),
    LibraryFilter.bookmarked => TriStateFilterFields(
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
    ),
    LibraryFilter.completed => TriStateFilterFields(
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
    ),
    LibraryFilter.finished => TriStateFilterFields(
      read: (s, t) => switch (t) {
        ItemType.novel => s.libraryFilterNovelFinishedType ?? 0,
        _ => 0,
      },
      write: (s, t, type) => switch (t) {
        ItemType.novel => s..libraryFilterNovelFinishedType = type,
        _ => s,
      },
    ),
    LibraryFilter.tracking => TriStateFilterFields(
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
    ),
  };
}

List<String> selectedLibrarySources(Settings settings, ItemType itemType) =>
    switch (itemType) {
      ItemType.manga => settings.libraryFilterMangasSourceIds ?? [],
      ItemType.anime => settings.libraryFilterAnimeSourceIds ?? [],
      _ => settings.libraryFilterNovelSourceIds ?? [],
    };

List<String> librarySources(Iterable<Manga> titles) => {
  for (final m in titles)
    if (m.source?.isNotEmpty ?? false) m.source!,
}.sorted((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

@riverpod
class LibraryPickedSourcesState extends _$LibraryPickedSourcesState {
  @override
  List<String> build({required ItemType itemType}) {
    ref.watch(settingsRowProvider);
    return selectedLibrarySources(settingsRepository.current, itemType);
  }

  void set(List<String> names) {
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
    state = names;
  }
}

/// The same list until it changes: the filtered titles are kept under it.
@riverpod
List<String> librarySourceIds(Ref ref, {required ItemType itemType}) {
  final picked = ref.watch(
    libraryPickedSourcesStateProvider(itemType: itemType),
  );
  if (picked.isEmpty) return const [];
  final shown = ref
      .watch(
        libraryCategoryMangaProvider(
          itemType: itemType,
          categoryId: null,
          withoutCategories: false,
        ),
      )
      .value;
  final available = librarySources(shown ?? const []).toSet();
  return picked.where(available.contains).toList();
}

@riverpod
bool libraryUnfiltered(Ref ref, {required ItemType itemType}) {
  // Every one watched, so that a change to any of them comes through.
  final filters = [
    for (final filter in LibraryFilter.values)
      ref.watch(libraryFilterStateProvider(itemType: itemType, filter: filter)),
  ];
  final sources = ref.watch(librarySourceIdsProvider(itemType: itemType));
  return sources.isEmpty && filters.every((type) => type == 0);
}

/// The switches of the library's Display sheet that each kind keeps its own.
enum LibrarySwitch {
  categoryTabs,
  continueButton,
  numbersOfItems,
  downloadedBadge,
  languageBadge,
  ownFilesBadge,
}

@riverpod
class LibrarySwitchState extends _$LibrarySwitchState {
  @override
  bool build({
    required ItemType itemType,
    required Settings settings,
    required LibrarySwitch which,
  }) {
    final (manga, anime, novel) = switch (which) {
      LibrarySwitch.categoryTabs => (
        settings.libraryShowCategoryTabs,
        settings.animeLibraryShowCategoryTabs,
        settings.novelLibraryShowCategoryTabs,
      ),
      LibrarySwitch.continueButton => (
        settings.libraryShowContinueReadingButton,
        settings.animeLibraryShowContinueReadingButton,
        settings.novelLibraryShowContinueReadingButton,
      ),
      LibrarySwitch.numbersOfItems => (
        settings.libraryShowNumbersOfItems,
        settings.animeLibraryShowNumbersOfItems,
        settings.novelLibraryShowNumbersOfItems,
      ),
      LibrarySwitch.downloadedBadge => (
        settings.libraryDownloadedChapters,
        settings.animeLibraryDownloadedChapters,
        settings.novelLibraryDownloadedChapters,
      ),
      LibrarySwitch.languageBadge => (
        settings.libraryShowLanguage,
        settings.animeLibraryShowLanguage,
        settings.novelLibraryShowLanguage,
      ),
      LibrarySwitch.ownFilesBadge => (
        settings.libraryLocalSource,
        settings.animeLibraryLocalSource,
        settings.novelLibraryLocalSource,
      ),
    };
    return switch (itemType) {
          ItemType.manga => manga,
          ItemType.anime => anime,
          ItemType.novel => novel,
        } ??
        false;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update(
      (s) => switch ((which, itemType)) {
        (LibrarySwitch.categoryTabs, ItemType.manga) =>
          s.libraryShowCategoryTabs = value,
        (LibrarySwitch.categoryTabs, ItemType.anime) =>
          s.animeLibraryShowCategoryTabs = value,
        (LibrarySwitch.categoryTabs, ItemType.novel) =>
          s.novelLibraryShowCategoryTabs = value,
        (LibrarySwitch.continueButton, ItemType.manga) =>
          s.libraryShowContinueReadingButton = value,
        (LibrarySwitch.continueButton, ItemType.anime) =>
          s.animeLibraryShowContinueReadingButton = value,
        (LibrarySwitch.continueButton, ItemType.novel) =>
          s.novelLibraryShowContinueReadingButton = value,
        (LibrarySwitch.numbersOfItems, ItemType.manga) =>
          s.libraryShowNumbersOfItems = value,
        (LibrarySwitch.numbersOfItems, ItemType.anime) =>
          s.animeLibraryShowNumbersOfItems = value,
        (LibrarySwitch.numbersOfItems, ItemType.novel) =>
          s.novelLibraryShowNumbersOfItems = value,
        (LibrarySwitch.downloadedBadge, ItemType.manga) =>
          s.libraryDownloadedChapters = value,
        (LibrarySwitch.downloadedBadge, ItemType.anime) =>
          s.animeLibraryDownloadedChapters = value,
        (LibrarySwitch.downloadedBadge, ItemType.novel) =>
          s.novelLibraryDownloadedChapters = value,
        (LibrarySwitch.languageBadge, ItemType.manga) =>
          s.libraryShowLanguage = value,
        (LibrarySwitch.languageBadge, ItemType.anime) =>
          s.animeLibraryShowLanguage = value,
        (LibrarySwitch.languageBadge, ItemType.novel) =>
          s.novelLibraryShowLanguage = value,
        (LibrarySwitch.ownFilesBadge, ItemType.manga) =>
          s.libraryLocalSource = value,
        (LibrarySwitch.ownFilesBadge, ItemType.anime) =>
          s.animeLibraryLocalSource = value,
        (LibrarySwitch.ownFilesBadge, ItemType.novel) =>
          s.novelLibraryLocalSource = value,
      },
    );
  }
}

// The sorts by time, whose ascending order is oldest first.
const _timeSorts = {1, 2, 5, 6};

/// Picking the one already shown is flipped by `update`.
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
