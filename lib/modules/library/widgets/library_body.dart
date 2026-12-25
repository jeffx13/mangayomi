import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/modules/library/providers/library_settings_provider.dart';
import 'package:mangayomi/modules/library/widgets/other_kind_matches.dart';
import 'package:mangayomi/modules/library/widgets/active_filter_chips.dart';
import 'package:mangayomi/modules/library/widgets/continue_shelf.dart';
import 'package:mangayomi/modules/browse/sourceless/missing_sources.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/modules/library/providers/library_pages.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/app_links/open_files.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/installed_sources_provider.dart';
import 'package:mangayomi/modules/settings/browse/add_repository_dialog.dart';
import 'package:mangayomi/modules/browse/providers/browse_initial_tab_provider.dart';
import 'package:mangayomi/modules/browse/browse_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/library_source_badge_provider.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/widgets/library_gridview_widget.dart';
import 'package:mangayomi/modules/library/widgets/library_listview_widget.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/modules/library/widgets/library_update_runner.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/library/utils/rescan_local_library.dart';

class LibraryBody extends ConsumerWidget {
  const LibraryBody({
    super.key,
    required this.page,
    required this.searchOpen,
    required this.onKind,
  });

  final LibraryPage page;

  final bool searchOpen;

  final ValueChanged<ItemType> onKind;

  Widget _list(BuildContext context, Widget header, List<Widget> slivers) =>
      ColoredBox(
        color: context.shiori.color.ink0,
        child: CustomScrollView(
          primary: true,
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(child: header),
            ...slivers,
          ],
        ),
      );

  Widget _header(WidgetRef ref) {
    final kind = page.kind;
    final search = page.tab == LibraryTab.search;
    return OffWhileSelecting(
      // Dimmed, so that nothing moves.
      selecting: ref.watch(isLongPressedStateProvider),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A television's home leads with what was begun.
          if (!searchOpen) ...[
            const MissingSourcesLine(),
            if (!isTv) ContinueShelf(itemType: kind),
          ],
          ActiveFilterChips(itemType: kind),
          if (search && !isTv) OtherKindMatches(page: page, onOpen: onKind),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final itemType = page.kind;
    final settings =
        ref.watch(librarySettingsProvider(itemType)) ??
        settingsRepository.current;
    bool on(LibrarySwitch which) => ref.watch(
      librarySwitchStateProvider(
        itemType: itemType,
        settings: settings,
        which: which,
      ),
    );
    final displayType = ref.watch(
      libraryDisplayTypeStateProvider(itemType: itemType, settings: settings),
    );
    final continueReaderBtn = on(LibrarySwitch.continueButton);
    final downloadedChapter = on(LibrarySwitch.downloadedBadge);
    final language = on(LibrarySwitch.languageBadge);
    final localSource = on(LibrarySwitch.ownFilesBadge);
    final mangaIdsList = ref.watch(mangasListStateProvider);
    final sourceBadge = ref.watch(librarySourceBadgeProvider);
    final header = _header(ref);
    final searching = page.tab == LibraryTab.search;

    return ref
        .watch(libraryPageProvider(page))
        .when(
          data: (entries) {
            final data =
                ref.watch(libraryTitlesProvider(page)).value ?? entries;

            // The update reports its own progress in a toast.
            Widget refreshable(Widget child) => RefreshIndicator(
              onRefresh: () async {
                await rescanLocalLibrary(ref);
                if (!context.mounted) return;
                unawaited(
                  updateLibrary(
                    ref: ref,
                    context: context,
                    mangaList: searching ? entries : data,
                    itemType: itemType,
                    wholeLibrary: page.tab == LibraryTab.all,
                  ),
                );
              },
              child: child,
            );

            if (entries.isEmpty) {
              final narrowed = searching || data.isNotEmpty;
              final library = ref
                  .watch(
                    getAllMangaStreamProvider(
                      categoryId: null,
                      itemType: itemType,
                    ),
                  )
                  .value;
              final emptyCategory =
                  !narrowed &&
                  page.tab != LibraryTab.all &&
                  (library?.isNotEmpty ?? false);
              // An empty library with nothing to browse needs a source first.
              final noSource =
                  !narrowed &&
                  !emptyCategory &&
                  ref
                          .watch(installedSourcesProvider)
                          .value
                          ?.any(
                            (s) =>
                                s.itemType == itemType &&
                                !(s.name == 'local' && s.lang == ''),
                          ) ==
                      false;
              return refreshable(
                _list(context, header, [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: pageBottomInsets(context),
                      child: emptyCategory
                          ? ShioriEmptyState(
                              mood: ShioriMood.smiling,
                              title: l10n.empty_category,
                              message: l10n.empty_category_hint,
                            )
                          : noSource &&
                                ref
                                    .watch(
                                      extensionsRepoStateProvider(itemType),
                                    )
                                    .isEmpty
                          ? ShioriEmptyState(
                              mood: ShioriMood.smiling,
                              title: l10n.empty_library,
                              message: l10n.onboarding_body,
                              actionLabel: l10n.onboarding_add,
                              onAction: () => showAddRepoDialog(context, ref),
                              secondaryLabel: l10n.onboarding_open_files,
                              onSecondary: () => pickAndOpenFiles(context, ref),
                            )
                          : ShioriEmptyState(
                              mood: narrowed
                                  ? ShioriMood.searching
                                  : ShioriMood.smiling,
                              title: narrowed
                                  ? l10n.no_result
                                  : l10n.empty_library,
                              message: narrowed
                                  ? null
                                  : l10n.empty_library_hint,
                              actionLabel: searching
                                  ? l10n.global_search
                                  : narrowed
                                  ? null
                                  : l10n.browse,
                              onAction: searching
                                  ? () => context.push(
                                      '/globalSearch',
                                      extra: (page.query, itemType),
                                    )
                                  : narrowed
                                  ? null
                                  : () {
                                      ref
                                          .read(
                                            browseInitialTabProvider.notifier,
                                          )
                                          .request(
                                            BrowseTab(
                                              itemType,
                                              noSource
                                                  ? BrowseTabKind.extensions
                                                  : BrowseTabKind.sources,
                                            ),
                                          );
                                      context.go('/browse');
                                    },
                            ),
                    ),
                  ),
                ]),
              );
            }

            return refreshable(
              _list(context, header, [
                displayType == DisplayType.list
                    ? LibraryListViewWidget(
                        entriesManga: entries,
                        continueReaderBtn: continueReaderBtn,
                        downloadedChapter: downloadedChapter,
                        language: language,
                        mangaIdsList: mangaIdsList,
                        localSource: localSource,
                        settings: settings,
                      )
                    : LibraryGridViewWidget(
                        entriesManga: entries,
                        isCoverOnlyGrid:
                            !(displayType == DisplayType.compactGrid),
                        isComfortableGrid:
                            displayType == DisplayType.comfortableGrid,
                        continueReaderBtn: continueReaderBtn,
                        downloadedChapter: downloadedChapter,
                        language: language,
                        sourceBadge: sourceBadge,
                        mangaIdsList: mangaIdsList,
                        localSource: localSource,
                        itemType: itemType,
                        settings: settings,
                      ),
                SliverPadding(padding: pageBottomInsets(context)),
              ]),
            );
          },
          error: (error, _) => ErrorState(
            detail: error,
            onRetry: () => ref.invalidate(
              getAllMangaStreamProvider(categoryId: null, itemType: itemType),
            ),
          ),
          loading: () =>
              LibraryLoading(itemType: itemType, displayType: displayType),
        );
  }
}

/// In the layout the titles will take.
class LibraryLoading extends ConsumerWidget {
  const LibraryLoading({
    super.key,
    required this.itemType,
    required this.displayType,
  });

  final ItemType itemType;
  final DisplayType displayType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comfortable = displayType == DisplayType.comfortableGrid;
    return ShioriLoadingRegion(
      label: context.l10n.loading,
      child: displayType == DisplayType.list
          ? ListView(
              physics: const NeverScrollableScrollPhysics(),
              children: [for (var i = 0; i < 8; i++) const ShioriSkeletonRow()],
            )
          : CustomScrollView(
              physics: const NeverScrollableScrollPhysics(),
              slivers: [
                libraryGrid(
                  context,
                  gridSize: ref.watch(
                    libraryGridSizeStateProvider(itemType: itemType),
                  ),
                  comfortable: comfortable,
                  itemCount: 12,
                  itemBuilder: (context, _) => Padding(
                    // Where a television's covers have their ring.
                    padding: isTv
                        ? const EdgeInsets.all(ShioriSpace.s8)
                        : EdgeInsets.zero,
                    child: const ShioriSkeleton.box(radius: ShioriShape.cover),
                  ),
                ),
              ],
            ),
    );
  }
}

class CategoryBadge extends ConsumerWidget {
  const CategoryBadge({super.key, required this.kind, required this.tab});

  final ItemType kind;
  final Object tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = (kind: kind, tab: tab, query: '', ignoreFilters: false);
    final count = ref.watch(
      libraryPageProvider(page).select((titles) => titles.value?.length),
    );
    if (count == null) return const SizedBox.shrink();
    // The gap lives here so a tab with no badge keeps no trailing space.
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: ShioriSpace.s4),
      child: EntryBadgeChip(label: '$count'),
    );
  }
}
