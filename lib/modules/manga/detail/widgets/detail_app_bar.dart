import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/detail/detail_overflow_actions.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';
import 'package:mangayomi/modules/manga/detail/widgets/download_quick_menu.dart';
import 'package:mangayomi/providers/category_providers.dart';
import 'package:mangayomi/modules/widgets/tv_menu.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The detail page's app bar: the normal title/actions bar, or - while a
/// long-press has put the chapter list into multi-select - a count plus
/// select-all/invert-selection actions instead. One widget because which of
/// the two shows is itself reactive (isLongPressedStateProvider).
class DetailAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final Manga manga;
  final ItemType itemType;
  final bool isLocalArchive;

  /// Every chapter currently shown, needed for "select all" - not
  /// derivable from a provider, it's whatever _buildWidget's own sort/filter
  /// pass produced for this build.
  final List<Chapter> chapters;

  final NotifierProvider<Notifier<double>, double> offsetProvider;
  final Future<void> Function(BuildContext context, List<Chapter> chapters)
  onDownload;
  final VoidCallback onShowFilterMenu;
  final Future<void> Function(DetailAction action) onOverflowAction;

  const DetailAppBar({
    super.key,
    required this.manga,
    required this.itemType,
    required this.isLocalArchive,
    required this.chapters,
    required this.offsetProvider,
    required this.onDownload,
    required this.onShowFilterMenu,
    required this.onOverflowAction,
  });

  @override
  Size get preferredSize => Size.fromHeight(AppBar().preferredSize.height);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final isLongPressed = ref.watch(isLongPressedStateProvider);
    final chapterList = ref.watch(chaptersListStateProvider);
    final checkCategoryList =
        ref
            .watch(getMangaCategorieStreamProvider(itemType: itemType))
            .asData
            ?.value
            .isNotEmpty ??
        false;
    final isNotFiltering = ref.watch(
      chapterFilterResultStateProvider(manga: manga),
    );

    // Menu entries in order, null for a divider.
    List<DetailAction?> actions() => [
      DetailAction.refresh,
      if (manga.favorite! && checkCategoryList) DetailAction.setCategories,
      if (!isLocalArchive) DetailAction.share,
      null,
      DetailAction.migrate,
      DetailAction.massMigration,
      null,
      if (!isLocalArchive) DetailAction.extensionSettings,
      DetailAction.exportMetadata,
      if (Platform.isIOS && manga.source == 'local') DetailAction.keepOnDevice,
      if (manga.source == 'local') DetailAction.deleteFiles,
    ];

    return isLongPressed
        ? Container(
            color: context.shiori.color.ink0,
            child: AppBar(
              title: Text(context.l10n.n_selected(chapterList.length)),
              backgroundColor: context.shiori.color.accent.withValues(
                alpha: 0.2,
              ),
              leading: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () {
                  ref.read(chaptersListStateProvider.notifier).clear();
                  ref
                      .read(isLongPressedStateProvider.notifier)
                      .update(!isLongPressed);
                },
                icon: const Icon(Symbols.close_rounded),
              ),
              actions: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context)
                      .selectAllButtonLabel,
                  onPressed: () => ref
                      .read(chaptersListStateProvider.notifier)
                      .selectMany(chapters),
                  icon: const Icon(Symbols.select_all_rounded),
                ),
                IconButton(
                  tooltip: context.l10n.select_between,
                  onPressed: () {
                    final selection = ref.read(
                      chaptersListStateProvider.notifier,
                    );
                    final start = chapters.indexWhere(selection.isSelected);
                    final end = chapters.lastIndexWhere(selection.isSelected);
                    if (start < 0 || end <= start) return;
                    selection.selectMany(chapters.sublist(start, end + 1));
                  },
                  icon: const Icon(Symbols.expand_rounded),
                ),
                IconButton(
                  tooltip: context.l10n.invert_selection,
                  onPressed: () => ref
                      .read(chaptersListStateProvider.notifier)
                      .invert(chapters),
                  icon: const Icon(Symbols.flip_to_back_rounded),
                ),
              ],
            ),
          )
        : AppBar(
            title: ref.watch(offsetProvider.select((val) => val > 200))
                ? Text(
                    manga.name!,
                    style: context.shiori.text.section.copyWith(
                      color: context.shiori.color.fg,
                    ),
                  )
                : null,
            backgroundColor:
                ref.watch(offsetProvider.select((val) => val == 0.0))
                ? Colors.transparent
                : context.shiori.color.ink0,
            actions: [
              // Downloads are hidden on TV.
              if (!isLocalArchive && !isTv) ...[
                DownloadQuickMenu(
                  itemType: itemType,
                  manga: manga,
                  onDownload: onDownload,
                ),
              ],
              IconButton(
                tooltip: context.l10n.filter,
                splashRadius: 20,
                onPressed: onShowFilterMenu,
                icon: Icon(
                  Symbols.filter_list_rounded,
                  fill: isNotFiltering ? 0 : 1,
                  color: isNotFiltering ? null : context.shiori.color.accentInk,
                ),
              ),
              if (isTv)
                Builder(
                  builder: (context) {
                    final entries = actions()
                        .whereType<DetailAction>()
                        .toList();
                    return IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .moreButtonTooltip,
                      icon: const Icon(Symbols.more_vert_rounded),
                      onPressed: () async {
                        final picked = await showTvMenu(
                          context,
                          title: manga.name ?? '',
                          options: [
                            for (final e in entries)
                              TvMenuOption(e.label(l10n)),
                          ],
                        );
                        if (picked != null) {
                          await onOverflowAction(entries[picked]);
                        }
                      },
                    );
                  },
                )
              else
                ShioriMenuButton(
                  tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
                  items: [
                    for (final a in actions())
                      if (a == null)
                        null
                      else
                        ShioriMenuItem(
                          label: a.label(l10n),
                          icon: a.icon,
                          onSelected: () => onOverflowAction(a),
                        ),
                  ],
                ),
            ],
          );
  }
}
