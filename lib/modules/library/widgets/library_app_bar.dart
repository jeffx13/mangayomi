import 'package:mangayomi/modules/library/providers/library_settings_provider.dart';
import 'package:mangayomi/modules/library/providers/library_pages.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_pager.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_titles.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/widgets/add_torrent_dialog.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/widgets/library_dialogs.dart';
import 'package:mangayomi/modules/library/widgets/library_selection.dart';
import 'package:mangayomi/modules/library/widgets/library_settings_sheet.dart';
import 'package:mangayomi/modules/library/widgets/search_text_form_field.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/modules/library/widgets/library_update_runner.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/title/widgets/manga_image_card_widget.dart';
import 'package:mangayomi/modules/widgets/tv_menu.dart';
import 'package:shiori/shiori.dart';

class LibraryAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const LibraryAppBar({
    super.key,
    required this.page,
    required this.kinds,
    required this.position,
    required this.onKind,
    required this.searchOpen,
    required this.ignoreFilters,
    required this.query,
    required this.onSearchOpened,
    required this.onSearchClosed,
    required this.onQuery,
    required this.onIgnoreFilters,
  });

  final LibraryPage page;
  final List<ItemType> kinds;

  final KindPagerPosition position;
  final ValueChanged<ItemType> onKind;
  final bool searchOpen;
  final bool ignoreFilters;
  final TextEditingController query;
  final VoidCallback onSearchOpened;
  final VoidCallback onSearchClosed;
  final VoidCallback onQuery;
  final ValueChanged<bool> onIgnoreFilters;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  void _onLibraryMenu(BuildContext context, WidgetRef ref, int value) {
    final itemType = page.kind;
    if (value == 0) {
      // Every title of the type; pulling a tab down updates that tab.
      mangaRepository.getFavoritesNonLocalArchiveByItemType(itemType).then((
        all,
      ) {
        if (!context.mounted) return;
        updateLibrary(
          ref: ref,
          context: context,
          mangaList: all,
          itemType: itemType,
          wholeLibrary: true,
        );
      });
    } else if (value == 4) {
      updateLibrary(
        ref: ref,
        context: context,
        mangaList: ref.read(libraryTitlesProvider(page)).value ?? const [],
        itemType: itemType,
      );
    } else if (value == 1) {
      final entries = ref.read(libraryPageProvider(page)).value ?? const [];
      if (entries.isEmpty) return;
      final randomManga = (entries.toList()..shuffle()).first;
      pushToMangaReaderDetail(
        ref: ref,
        archiveId: randomManga.isLocalArchive ?? false ? randomManga.id : null,
        context: context,
        lang: randomManga.lang ?? '',
        mangaM: randomManga,
        source: randomManga.source ?? '',
        sourceId: randomManga.sourceId,
      );
    } else if (value == 2) {
      showImportLocalDialog(context, itemType);
    } else if (value == 3 && itemType == ItemType.anime) {
      addTorrent(context);
    }
  }

  int? _count(WidgetRef ref, Settings? settings) {
    if (settings == null ||
        !ref.watch(
          librarySwitchStateProvider(
            itemType: page.kind,
            settings: settings,
            which: LibrarySwitch.numbersOfItems,
          ),
        )) {
      return null;
    }
    final all = (
      kind: page.kind,
      tab: page.tab == LibraryTab.search ? page.tab : LibraryTab.all,
      query: page.query,
      ignoreFilters: page.ignoreFilters,
    );
    final count = ref.watch(
      libraryPageProvider(all).select((titles) => titles.value?.length ?? 0),
    );
    return count == 0 ? null : count;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemType = page.kind;
    if (ref.watch(isLongPressedStateProvider)) {
      return LibrarySelectionAppBar(
        itemType: itemType,
        entries: ref.watch(libraryPageProvider(page)).value ?? const [],
      );
    }
    final l10n = l10nLocalizations(context)!;
    final settings = ref.watch(librarySettingsProvider(itemType));
    final isNotFiltering = ref.watch(
      libraryUnfilteredProvider(itemType: itemType),
    );
    // One tab of several, which an update can be for.
    final isCategory = page.tab is int || page.tab == LibraryTab.uncategorized;

    final actions = [
      searchOpen
          ? SeachFormTextField(
              onChanged: (_) => onQuery(),
              onPressed: onSearchClosed,
              controller: query,
              onSuffixPressed: () {
                query.clear();
                onQuery();
              },
            )
          : IconButton(
              splashRadius: 20,
              onPressed: onSearchOpened,
              tooltip: MaterialLocalizations.of(context).searchFieldLabel,
              icon: const Icon(Symbols.search_rounded),
            ),
      // Searches past the filters set.
      if (searchOpen && !isNotFiltering)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isMobile
                  ? l10n.ignore_filters.replaceFirst(' ', '\n')
                  : l10n.ignore_filters.replaceAll('\n', ''),
              textAlign: TextAlign.center,
            ),
            Checkbox(
              value: ignoreFilters,
              onChanged: (val) => onIgnoreFilters(val ?? false),
            ),
          ],
        ),
      IconButton(
        splashRadius: 20,
        onPressed: settings == null
            ? null
            : () => showLibrarySettingsSheet(
                context: context,
                settings: settings,
                itemType: itemType,
                entries:
                    ref
                        .read(
                          libraryCategoryMangaProvider(
                            itemType: itemType,
                            categoryId: null,
                            withoutCategories: false,
                          ),
                        )
                        .value ??
                    const [],
              ),
        tooltip: l10n.filter,
        // A library that looks short is never a mystery.
        icon: Icon(
          Symbols.filter_list_rounded,
          fill: isNotFiltering ? 0 : 1,
          color: isNotFiltering ? null : context.shiori.color.accentInk,
        ),
      ),
      // The values are not indices: torrent is anime only.
      if (isTv)
        Builder(
          builder: (context) {
            final entries = <(String, int)>[
              (context.l10n.update_library, 0),
              if (isCategory) (l10n.update_category, 4),
              (l10n.open_random_entry, 1),
              (l10n.import, 2),
              if (itemType == ItemType.anime) (l10n.torrent_stream, 3),
            ];
            return IconButton(
              tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
              icon: const Icon(Symbols.more_vert_rounded),
              onPressed: () async {
                final picked = await showTvMenu(
                  context,
                  title: l10n.library,
                  options: [for (final e in entries) TvMenuOption(e.$1)],
                );
                if (picked != null && context.mounted) {
                  _onLibraryMenu(context, ref, entries[picked].$2);
                }
              },
            );
          },
        )
      else
        ShioriMenuButton(
          tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
          items: [
            ShioriMenuItem(
              label: l10n.update_library,
              icon: Symbols.refresh_rounded,
              onSelected: () => _onLibraryMenu(context, ref, 0),
            ),
            if (isCategory)
              ShioriMenuItem(
                label: l10n.update_category,
                icon: Symbols.label_rounded,
                onSelected: () => _onLibraryMenu(context, ref, 4),
              ),
            ShioriMenuItem(
              label: l10n.open_random_entry,
              icon: Symbols.shuffle_rounded,
              onSelected: () => _onLibraryMenu(context, ref, 1),
            ),
            ShioriMenuItem(
              label: l10n.import,
              icon: Symbols.file_open_rounded,
              onSelected: () => _onLibraryMenu(context, ref, 2),
            ),
            if (itemType == ItemType.anime)
              ShioriMenuItem(
                label: l10n.torrent_stream,
                icon: Symbols.podcasts_rounded,
                onSelected: () => _onLibraryMenu(context, ref, 3),
              ),
          ],
        ),
    ];

    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      // The search field has its own back button.
      automaticallyImplyLeading: !searchOpen,
      title: searchOpen
          ? null
          : KindTitles(
              kinds: kinds,
              selected: itemType,
              position: position,
              count: _count(ref, settings)?.toString(),
              onSelected: onKind,
            ),
      actions: actions,
    );
  }
}
