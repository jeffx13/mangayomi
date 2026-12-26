import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/providers/tri_state_filter.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:shiori/shiori.dart';

class ActiveFilterChipsState extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.showActiveFilterChips ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.showActiveFilterChips = value);
  }
}

final activeFilterChipsProvider =
    NotifierProvider<ActiveFilterChipsState, bool>(ActiveFilterChipsState.new);

/// Whether a filter or a picked source narrows the library of [itemType].
bool libraryIsFiltered(WidgetRef ref, ItemType itemType) =>
    LibraryFilter.values.any(
      (filter) =>
          ref.watch(
            libraryFilterStateProvider(itemType: itemType, filter: filter),
          ) !=
          0,
    ) ||
    ref.watch(librarySourceIdsProvider(itemType: itemType)).isNotEmpty;

void resetLibraryFilters(WidgetRef ref, ItemType itemType) {
  for (final filter in LibraryFilter.values) {
    ref
        .read(
          libraryFilterStateProvider(
            itemType: itemType,
            filter: filter,
          ).notifier,
        )
        .set(0);
  }
  ref
      .read(libraryPickedSourcesStateProvider(itemType: itemType).notifier)
      .set(const []);
}

/// Says why a library looks short, in one row that scrolls.
class ActiveFilterChips extends ConsumerWidget {
  const ActiveFilterChips({
    super.key,
    required this.kinds,
    this.first,
    this.named = false,
  });

  final List<ItemType> kinds;

  /// Stands before them.
  final Widget? first;

  /// Whether each says whose filter it is.
  final bool named;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chips = [
      ?first,
      if (ref.watch(activeFilterChipsProvider))
        for (final kind in kinds) ..._of(context, ref, kind),
    ];
    if (chips.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: context.shiori.density.minTarget,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
        itemCount: chips.length,
        separatorBuilder: (_, _) => const SizedBox(width: ShioriSpace.s8),
        itemBuilder: (_, i) => chips[i],
      ),
    );
  }

  List<Widget> _of(BuildContext context, WidgetRef ref, ItemType itemType) {
    final l10n = context.l10n;
    final c = context.shiori.color;
    final anime = itemType == ItemType.anime;
    final whose = named ? '${itemType.localized(l10n)} · ' : '';

    final filters = [
      for (final filter in LibraryFilter.of(itemType))
        (
          switch (filter) {
            LibraryFilter.downloaded => l10n.downloaded,
            LibraryFilter.unread => anime ? l10n.unwatched : l10n.unread,
            LibraryFilter.started => l10n.started,
            LibraryFilter.bookmarked => l10n.bookmarked,
            LibraryFilter.completed => l10n.completed,
            LibraryFilter.tracking => l10n.tracked,
            LibraryFilter.finished => l10n.book_is_finished,
          },
          ref.watch(
            libraryFilterStateProvider(itemType: itemType, filter: filter),
          ),
          () => ref
              .read(
                libraryFilterStateProvider(
                  itemType: itemType,
                  filter: filter,
                ).notifier,
              )
              .set(0),
        ),
    ].where((f) => f.$2 != 0).toList();
    // Those that narrow the list: a picked one without titles does not.
    final sources = ref.watch(librarySourceIdsProvider(itemType: itemType));
    final sourceFilter = libraryPickedSourcesStateProvider(itemType: itemType);
    return [
      for (final (label, value, clear) in filters)
        InputChip(
          avatar: Icon(
            value == 1 ? Symbols.check_rounded : Symbols.block_rounded,
            color: value == 1 ? c.accentInk : c.error.foreground,
          ),
          label: Text('$whose$label'),
          tooltip: value == 1 ? label : '${l10n.excluded}: $label',
          deleteButtonTooltipMessage: l10n.remove_filter,
          onDeleted: clear,
        ),
      for (final source in sources)
        InputChip(
          avatar: Icon(Symbols.check_rounded, color: c.accentInk),
          label: Text('$whose$source'),
          tooltip: source,
          deleteButtonTooltipMessage: l10n.remove_filter,
          onDeleted: () => ref
              .read(sourceFilter.notifier)
              .set([...ref.read(sourceFilter)]..remove(source)),
        ),
    ];
  }
}
