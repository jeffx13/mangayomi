import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/source/providers/state_provider.dart';
import 'package:mangayomi/modules/widgets/tv_menu.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// The icon of how a source's titles are laid out.
IconData _displayIcon(DisplayType type) => switch (type) {
  DisplayType.comfortableGrid ||
  DisplayType.compactGrid => Symbols.view_module_rounded,
  _ => Symbols.view_list_rounded,
};

/// The layouts of a list of titles, as menu items.
List<ShioriMenuItem> displayModeItems(BuildContext context, WidgetRef ref) {
  final l10n = context.l10n;
  final current = ref.read(mangaHomeDisplayTypeStateProvider);
  return [
    for (final (type, label) in [
      (DisplayType.comfortableGrid, l10n.comfortable_grid),
      (DisplayType.compactGrid, l10n.compact_grid),
      (DisplayType.list, l10n.list),
    ])
      ShioriMenuItem(
        label: label,
        checked: current == type,
        onSelected: () => ref
            .read(mangaHomeDisplayTypeStateProvider.notifier)
            .setMangaHomeDisplayType(type),
      ),
  ];
}

/// How the titles are laid out, and on a phone the saved searches.
class SourceDisplayButton extends ConsumerWidget {
  const SourceDisplayButton({
    super.key,
    required this.focusNode,
    required this.onSaveSearch,
    required this.onSavedSearches,
  });

  /// TV: where a submitted search leaves the focus.
  final FocusNode focusNode;
  final VoidCallback onSaveSearch;
  final VoidCallback onSavedSearches;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final displayType = ref.watch(mangaHomeDisplayTypeStateProvider);
    final displayTypeIcon = _displayIcon(displayType);
    if (isTv) {
      return IconButton(
        tooltip: context.l10n.change_display_mode,
        focusNode: focusNode,
        icon: Icon(displayTypeIcon),
        onPressed: () async {
          const order = [
            DisplayType.comfortableGrid,
            DisplayType.compactGrid,
            DisplayType.list,
          ];
          final current = ref.read(mangaHomeDisplayTypeStateProvider);
          final picked = await showTvMenu(
            context,
            title: context.l10n.display_mode,
            options: [
              TvMenuOption(
                context.l10n.comfortable_grid,
                selected: current == DisplayType.comfortableGrid,
              ),
              TvMenuOption(
                context.l10n.compact_grid,
                selected: current == DisplayType.compactGrid,
              ),
              TvMenuOption(
                context.l10n.list,
                selected: current == DisplayType.list,
              ),
            ],
          );
          if (picked != null) {
            ref
                .read(mangaHomeDisplayTypeStateProvider.notifier)
                .setMangaHomeDisplayType(order[picked]);
          }
        },
      );
    }
    return ShioriMenuButton(
      icon: displayTypeIcon,
      tooltip: l10n.display_mode,
      items: [
        ...displayModeItems(context, ref),
        null,
        ShioriMenuItem(
          label: l10n.save_search,
          icon: Symbols.bookmark_add_rounded,
          onSelected: onSaveSearch,
        ),
        ShioriMenuItem(
          label: l10n.saved_searches,
          icon: Symbols.bookmarks_rounded,
          onSelected: onSavedSearches,
        ),
      ],
    );
  }
}

/// Opening the source's site, and its settings.
class SourceMoreButton extends StatelessWidget {
  const SourceMoreButton({
    super.key,
    required this.title,
    required this.onSelected,
  });

  final String title;

  /// 0 for the site in the web view, 1 for the settings.
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (isTv) {
      return IconButton(
        tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
        icon: const Icon(Symbols.more_vert_rounded, fill: 1),
        onPressed: () async {
          final picked = await showTvMenu(
            context,
            title: title,
            options: [
              TvMenuOption(context.l10n.source_check_open_web),
              TvMenuOption(context.l10n.settings),
            ],
          );
          if (picked != null && context.mounted) onSelected(picked);
        },
      );
    }
    return ShioriMenuButton(
      tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
      items: [
        ShioriMenuItem(
          label: l10n.source_check_open_web,
          icon: Symbols.public_rounded,
          onSelected: () => onSelected(0),
        ),
        ShioriMenuItem(
          label: l10n.settings,
          icon: Symbols.settings_rounded,
          onSelected: () => onSelected(1),
        ),
      ],
    );
  }
}
