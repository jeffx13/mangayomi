import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/history_filters.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/widgets/chapter_filter_list_tile_widget.dart';
import 'package:mangayomi/providers/history_filters_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The filters of Updates, or of History, applied as they are tapped.
Future<void> showActivityFilters(
  BuildContext context,
  ItemType itemType,
  Set<String> sources, {
  required bool updates,
}) => showShioriSheet<void>(
  context,
  title: context.l10n.filter,
  builder: (context) => _ActivityFilterList(itemType, sources, updates),
);

class _ActivityFilterList extends ConsumerWidget {
  const _ActivityFilterList(this.itemType, this.sources, this.updates);

  final ItemType itemType;
  final Set<String> sources;
  final bool updates;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = updates ? updatesFiltersProvider : historyFiltersProvider;
    final filters = ref.watch(
      provider.select((all) => all[itemType] ?? const HistoryFilters()),
    );
    void set(HistoryFilters next) =>
        ref.read(provider.notifier).set(itemType, next);
    // A picked source with nothing left must still be there to be lifted.
    final names = {...sources, ...filters.sources}.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (updates)
          ListTileChapterFilter(
            label: l10n.unread_only,
            type: filters.unfinished,
            onTap: () =>
                set(filters.copyWith(unfinished: 1 - filters.unfinished)),
          )
        else ...[
          ListTileChapterFilter(
            label: l10n.unfinished,
            type: filters.unfinished,
            onTap: () =>
                set(filters.copyWith(unfinished: (filters.unfinished + 1) % 3)),
          ),
          ListTileChapterFilter(
            label: l10n.in_library,
            type: filters.inLibrary,
            onTap: () =>
                set(filters.copyWith(inLibrary: (filters.inLibrary + 1) % 3)),
          ),
        ],
        if (names.length > 1 || filters.sources.isNotEmpty) ...[
          ShioriSectionHeader(title: l10n.sources, overline: true),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
            child: ShioriChips(
              children: [
                for (final name in names)
                  FilterChip(
                    label: Text(name),
                    selected: filters.sources.contains(name),
                    onSelected: (on) => set(
                      filters.copyWith(
                        sources: on
                            ? {...filters.sources, name}
                            : ({...filters.sources}..remove(name)),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: ShioriSpace.s8),
        ],
      ],
    );
  }
}

/// What filters a list, over it, each with its way out.
class ActivityFilterChips extends StatelessWidget {
  const ActivityFilterChips(
    this.filters, {
    super.key,
    required this.onChanged,
    this.updates = false,
  });

  final HistoryFilters filters;
  final ValueChanged<HistoryFilters> onChanged;
  final bool updates;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.shiori.color;
    final chips = <(String, int, VoidCallback)>[
      if (filters.unfinished != 0)
        (
          updates ? l10n.unread_only : l10n.unfinished,
          filters.unfinished,
          () => onChanged(filters.copyWith(unfinished: 0)),
        ),
      if (filters.inLibrary != 0)
        (
          l10n.in_library,
          filters.inLibrary,
          () => onChanged(filters.copyWith(inLibrary: 0)),
        ),
      for (final source in filters.sources)
        (
          source,
          1,
          () => onChanged(
            filters.copyWith(sources: {...filters.sources}..remove(source)),
          ),
        ),
    ];
    return SizedBox(
      height: context.shiori.density.minTarget,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
        children: [
          for (final (label, value, clear) in chips)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: ShioriSpace.s8),
              child: InputChip(
                avatar: Icon(
                  value == 1 ? Symbols.check_rounded : Symbols.block_rounded,
                  color: value == 1 ? c.accentInk : c.error.foreground,
                ),
                label: Text(label),
                tooltip: value == 1 ? label : '${l10n.excluded}: $label',
                deleteButtonTooltipMessage: l10n.remove_filter,
                onDeleted: clear,
              ),
            ),
        ],
      ),
    );
  }
}
