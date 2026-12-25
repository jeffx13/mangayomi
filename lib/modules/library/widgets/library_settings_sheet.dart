import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/library/widgets/active_filter_chips.dart';
import 'package:mangayomi/modules/library/widgets/continue_shelf.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/providers/tri_state_filter.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/library/providers/library_source_badge_provider.dart';
import 'package:mangayomi/modules/title/widgets/chapter_filter_list_tile_widget.dart';
import 'package:mangayomi/modules/title/widgets/chapter_sort_list_tile_widget.dart';
import 'package:mangayomi/modules/widgets/tabbed_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// [entries] is unfiltered: its extensions are the ones offered.
void showLibrarySettingsSheet({
  required BuildContext context,
  required Settings settings,
  required ItemType itemType,
  required List<Manga> entries,
}) {
  final l10n = l10nLocalizations(context)!;
  showTabbedSheet(
    context,
    of: SheetOf.library,
    tabs: [
      Tab(text: l10n.filter),
      Tab(text: l10n.sort),
      Tab(text: l10n.display),
    ],
    children: [
      _FilterTab(itemType: itemType, settings: settings, entries: entries),
      _SortTab(itemType: itemType, settings: settings),
      _DisplayTab(itemType: itemType, settings: settings),
    ],
  );
}

class _FilterTab extends ConsumerWidget {
  final ItemType itemType;
  final Settings settings;
  final List<Manga> entries;

  const _FilterTab({
    required this.itemType,
    required this.settings,
    required this.entries,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final available = librarySources(entries);
    final picked = ref
        .watch(libraryPickedSourcesStateProvider(itemType: itemType))
        .where(available.contains)
        .toList();
    return Column(
      children: [
        for (final filter in LibraryFilter.values)
          ListTileChapterFilter(
            label: switch (filter) {
              LibraryFilter.downloaded => l10n.downloaded,
              LibraryFilter.unread =>
                itemType != ItemType.anime ? l10n.unread : l10n.unwatched,
              LibraryFilter.started => l10n.started,
              LibraryFilter.bookmarked => l10n.bookmarked,
              LibraryFilter.completed => l10n.completed,
              LibraryFilter.tracking => l10n.tracked,
            },
            type: ref.watch(
              libraryFilterStateProvider(itemType: itemType, filter: filter),
            ),
            onTap: () => ref
                .read(
                  libraryFilterStateProvider(
                    itemType: itemType,
                    filter: filter,
                  ).notifier,
                )
                .cycle(),
          ),
        // While one is picked, the filter must stay to be lifted.
        if (available.length > 1 || picked.isNotEmpty)
          ShioriSettingRow(
            icon: Symbols.filter_list_rounded,
            title: l10n.extensions,
            // The ones shown; all of them when none is ticked.
            subtitle: picked.isEmpty ? null : picked.join(', '),
            onTap: () async {
              final chosen = await showShioriMultiChoice<String>(
                context,
                title: l10n.extensions,
                confirmLabel: l10n.filter,
                selected: picked.toSet(),
                options: [for (final s in available) ShioriChoice(s, s)],
              );
              if (chosen == null) return;
              ref
                  .read(
                    libraryPickedSourcesStateProvider(itemType: itemType)
                        .notifier,
                  )
                  .set(chosen.toList());
            },
          ),
      ],
    );
  }
}

class _SortTab extends ConsumerWidget {
  final ItemType itemType;
  final Settings settings;

  const _SortTab({required this.itemType, required this.settings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reverse = ref
        .read(
          sortLibraryMangaStateProvider(
            itemType: itemType,
            settings: settings,
          ).notifier,
        )
        .isReverse();
    final reverseChapter = ref.watch(
      sortLibraryMangaStateProvider(itemType: itemType, settings: settings),
    );
    return Column(
      children: [
        for (var i = 0; i < 7; i++)
          ListTileChapterSort(
            label: _getSortNameByIndex(i, context, itemType),
            // The row's `reverse` is ascending, the library's is descending.
            reverse: !reverse,
            onTap: () {
              ref
                  .read(
                    sortLibraryMangaStateProvider(
                      itemType: itemType,
                      settings: settings,
                    ).notifier,
                  )
                  .set(i);
            },
            showLeading: reverseChapter.index == i,
          ),
      ],
    );
  }
}

String _getSortNameByIndex(int index, BuildContext context, ItemType itemType) {
  final l10n = l10nLocalizations(context)!;
  return switch (index) {
    0 => l10n.alphabetically,
    1 => itemType != ItemType.anime ? l10n.last_read : l10n.last_watched,
    2 => l10n.last_update_check,
    3 => itemType != ItemType.anime ? l10n.unread_count : l10n.unwatched_count,
    4 => itemType != ItemType.anime ? l10n.total_chapters : l10n.total_episodes,
    5 => itemType != ItemType.anime ? l10n.latest_chapter : l10n.latest_episode,
    _ => l10n.date_added,
  };
}

class _DisplayTab extends ConsumerWidget {
  final ItemType itemType;
  final Settings settings;

  const _DisplayTab({required this.itemType, required this.settings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final display = ref.watch(
      libraryDisplayTypeStateProvider(itemType: itemType, settings: settings),
    );
    final displayV = ref.read(
      libraryDisplayTypeStateProvider(
        itemType: itemType,
        settings: settings,
      ).notifier,
    );
    Widget toggle(String label, LibrarySwitch which) {
      final provider = librarySwitchStateProvider(
        itemType: itemType,
        settings: settings,
        which: which,
      );
      final on = ref.watch(provider);
      return ListTileChapterFilter(
        label: label,
        type: on ? 1 : 0,
        onTap: () => ref.read(provider.notifier).set(!on),
      );
    }

    final sourceBadge = ref.watch(librarySourceBadgeProvider);
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(l10n.display_mode),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: ShioriSpace.s8,
              horizontal: ShioriSpace.s16,
            ),
            child: Wrap(
              spacing: ShioriSpace.s8,
              runSpacing: ShioriSpace.s8,
              children: [
                for (final e in DisplayType.values)
                  ChoiceChip(
                    label: Text(displayV.getLibraryDisplayTypeName(e, context)),
                    selected: e == display,
                    onSelected: (_) => displayV.setLibraryDisplayType(e),
                  ),
              ],
            ),
          ),

          _GridSizeSlider(itemType: itemType),

          _SectionLabel(l10n.badges),
          Padding(
            padding: const EdgeInsets.only(top: ShioriSpace.s4),
            child: Column(
              children: [
                toggle(
                  itemType != ItemType.anime
                      ? l10n.downloaded_chapters
                      : l10n.downloaded_episodes,
                  LibrarySwitch.downloadedBadge,
                ),
                toggle(l10n.language, LibrarySwitch.languageBadge),
                ListTileChapterFilter(
                  label: l10n.source,
                  type: sourceBadge ? 1 : 0,
                  onTap: () {
                    ref
                        .read(librarySourceBadgeProvider.notifier)
                        .set(!sourceBadge);
                  },
                ),
                toggle(l10n.own_files, LibrarySwitch.ownFilesBadge),
                toggle(
                  itemType != ItemType.anime
                      ? l10n.show_continue_reading_buttons
                      : l10n.show_continue_watching_buttons,
                  LibrarySwitch.continueButton,
                ),
              ],
            ),
          ),

          _SectionLabel(l10n.tabs),
          Padding(
            padding: const EdgeInsets.only(top: ShioriSpace.s4),
            child: Column(
              children: [
                toggle(l10n.show_category_tabs, LibrarySwitch.categoryTabs),
                toggle(
                  l10n.show_numbers_of_items,
                  LibrarySwitch.numbersOfItems,
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final showShelf = ref.watch(continueShelfProvider);
                    return ListTileChapterFilter(
                      label: l10n.show_continue_shelf,
                      type: showShelf ? 1 : 0,
                      onTap: () => ref
                          .read(continueShelfProvider.notifier)
                          .set(!showShelf),
                    );
                  },
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final showChips = ref.watch(activeFilterChipsProvider);
                    return ListTileChapterFilter(
                      label: l10n.show_active_filters,
                      type: showChips ? 1 : 0,
                      onTap: () => ref
                          .read(activeFilterChipsProvider.notifier)
                          .set(!showChips),
                    );
                  },
                ),
              ],
            ),
          ),

          // Only the TV's anime home has these rows.
          if (isTv && itemType == ItemType.anime) ...[
            _SectionLabel(context.l10n.tv_home_rows),
            Padding(
              padding: const EdgeInsets.only(top: ShioriSpace.s4),
              child: Column(
                children: [
                  ListTileChapterFilter(
                    label: context.l10n.genre_rows,
                    type: ref.watch(tvHomeGenreRowsProvider) ? 1 : 0,
                    onTap: () => ref
                        .read(tvHomeGenreRowsProvider.notifier)
                        .set(!ref.read(tvHomeGenreRowsProvider)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      ShioriSpace.s16,
      ShioriSpace.s16,
      ShioriSpace.s16,
      ShioriSpace.s4,
    ),
    child: ShioriGroupLabel(title),
  );
}

class _GridSizeSlider extends ConsumerWidget {
  final ItemType itemType;
  const _GridSizeSlider({required this.itemType});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gridSize =
        ref.watch(libraryGridSizeStateProvider(itemType: itemType)) ?? 0;
    final notifier = ref.read(
      libraryGridSizeStateProvider(itemType: itemType).notifier,
    );
    return ShioriSliderRow(
      title: context.l10n.grid_size,
      value: gridSize.toDouble(),
      min: 0,
      max: 7,
      divisions: 7,
      // 0 lets the screen width decide.
      valueLabel: (v) => v == 0
          ? context.l10n.default0
          : context.l10n.n_per_row(v.round().toString()),
      onChanged: (v) => notifier.set(v.round()),
      onChangeEnd: (v) => notifier.set(v.round(), end: true),
    );
  }
}
