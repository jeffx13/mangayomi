import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/history_filters.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/widgets/chapter_filter_list_tile_widget.dart';
import 'package:mangayomi/providers/history_filters_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

Future<void> showHistoryFilters(
  BuildContext context,
  ItemType itemType,
  Set<String> sources,
) => showShioriSheet<void>(
  context,
  title: context.l10n.filter,
  builder: (context) => _HistoryFilterList(itemType, sources),
);

class _HistoryFilterList extends ConsumerWidget {
  const _HistoryFilterList(this.itemType, this.sources);

  final ItemType itemType;
  final Set<String> sources;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filters = ref.watch(
      historyFiltersProvider.select(
        (all) => all[itemType] ?? const HistoryFilters(),
      ),
    );
    void set(HistoryFilters next) =>
        ref.read(historyFiltersProvider.notifier).set(itemType, next);
    // A picked source with no history left must still be there to be lifted.
    final names = {...sources, ...filters.sources}.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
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
        if (names.length > 1 || filters.sources.isNotEmpty)
          ShioriSettingRow(
            icon: Symbols.filter_list_rounded,
            title: l10n.sources,
            // The ones shown; all of them when none is ticked.
            subtitle: filters.sources.isEmpty
                ? null
                : filters.sources.join(', '),
            onTap: () async {
              final picked = await showShioriMultiChoice<String>(
                context,
                title: l10n.sources,
                confirmLabel: l10n.filter,
                selected: filters.sources,
                options: [for (final name in names) ShioriChoice(name, name)],
              );
              if (picked != null) set(filters.copyWith(sources: picked));
            },
          ),
      ],
    );
  }
}

class HistoryFilterChips extends ConsumerWidget {
  const HistoryFilterChips(this.itemType, this.filters, {super.key});

  final ItemType itemType;
  final HistoryFilters filters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.shiori.color;
    void set(HistoryFilters next) =>
        ref.read(historyFiltersProvider.notifier).set(itemType, next);
    final chips = <(String, int, VoidCallback)>[
      if (filters.unfinished != 0)
        (
          l10n.unfinished,
          filters.unfinished,
          () => set(filters.copyWith(unfinished: 0)),
        ),
      if (filters.inLibrary != 0)
        (
          l10n.in_library,
          filters.inLibrary,
          () => set(filters.copyWith(inLibrary: 0)),
        ),
      for (final source in filters.sources)
        (
          source,
          1,
          () => set(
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
