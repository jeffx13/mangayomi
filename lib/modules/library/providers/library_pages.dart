import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/modules/library/providers/library_settings_provider.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/providers/tri_state_filter.dart';
import 'package:mangayomi/providers/category_providers.dart';
import 'package:mangayomi/providers/downloaded_only_state_provider.dart';

/// The tabs beside the categories, which go by their ids.
enum LibraryTab { all, uncategorized, search }

/// A tab with the words searched for, which only the one of a search has.
typedef LibraryPage = ({
  ItemType kind,
  Object tab,
  String query,
  bool ignoreFilters,
});

final libraryTitlesProvider = Provider.autoDispose
    .family<AsyncValue<List<Manga>>, LibraryPage>(
      (ref, page) => ref.watch(
        libraryCategoryMangaProvider(
          itemType: page.kind,
          categoryId: page.tab is int ? page.tab as int : null,
          withoutCategories: page.tab == LibraryTab.uncategorized,
        ),
      ),
    );

final libraryPageProvider = Provider.autoDispose
    .family<AsyncValue<List<Manga>>, LibraryPage>((ref, page) {
      final kind = page.kind;
      final settings = ref.watch(librarySettingsProvider(kind));
      if (settings == null) return const AsyncLoading();
      int filter(LibraryFilter filter) =>
          ref.watch(libraryFilterStateProvider(itemType: kind, filter: filter));
      final sort = ref.watch(
        sortLibraryMangaStateProvider(itemType: kind, settings: settings),
      );
      return ref
          .watch(libraryTitlesProvider(page))
          .whenData(
            (titles) => ref.watch(
              filteredLibraryMangaProvider(
                data: titles,
                downloadFilterType: filter(LibraryFilter.downloaded),
                unreadFilterType: filter(LibraryFilter.unread),
                startedFilterType: filter(LibraryFilter.started),
                bookmarkedFilterType: filter(LibraryFilter.bookmarked),
                completedFilterType: filter(LibraryFilter.completed),
                trackingFilterType: filter(LibraryFilter.tracking),
                sortType: sort.index ?? 0,
                reverse: sort.reverse ?? false,
                downloadedOnly: ref.watch(downloadedOnlyStateProvider),
                searchQuery: page.query,
                ignoreFiltersOnSearch: page.ignoreFilters,
                sourceIds: ref.watch(librarySourceIdsProvider(itemType: kind)),
                settings: settings,
              ),
            ),
          );
    });

/// Only [LibraryTab.all] where there is no choice, or nothing is known yet.
final libraryTabsProvider = NotifierProvider.autoDispose
    .family<LibraryTabs, List<Object>, ItemType>(LibraryTabs.new);

class LibraryTabs extends Notifier<List<Object>> {
  LibraryTabs(this.kind);

  final ItemType kind;

  @override
  List<Object> build() {
    final settings = ref.watch(librarySettingsProvider(kind));
    final categories = ref
        .watch(getMangaCategorieStreamProvider(itemType: kind))
        .value;
    final without = ref
        .watch(
          libraryCategoryMangaProvider(
            itemType: kind,
            categoryId: null,
            withoutCategories: true,
          ),
        )
        .value;
    if (settings == null || categories == null || without == null) {
      return const [LibraryTab.all];
    }
    final shown = [
      for (final category in categories)
        if (!(category.hide ?? false)) category,
    ]..sort((a, b) => (a.pos ?? 0).compareTo(b.pos ?? 0));
    final tabbed = ref.watch(
      librarySwitchStateProvider(
        itemType: kind,
        settings: settings,
        which: LibrarySwitch.categoryTabs,
      ),
    );
    if (shown.isEmpty || !tabbed) return const [LibraryTab.all];
    return [
      if (without.isNotEmpty) LibraryTab.uncategorized,
      for (final category in shown) category.id!,
    ];
  }

  @override
  bool updateShouldNotify(List<Object> previous, List<Object> next) =>
      !listEquals(previous, next);
}
