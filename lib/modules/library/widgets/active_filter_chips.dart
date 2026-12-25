import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/modules/library/providers/tri_state_filter.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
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

/// Says why a library looks short.
class ActiveFilterChips extends ConsumerWidget {
  const ActiveFilterChips({super.key, required this.itemType});

  final ItemType itemType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(activeFilterChipsProvider)) return const SizedBox.shrink();
    final l10n = context.l10n;
    final anime = itemType == ItemType.anime;

    final filters = [
      for (final filter in LibraryFilter.values)
        (
          switch (filter) {
            LibraryFilter.downloaded => l10n.downloaded,
            LibraryFilter.unread => anime ? l10n.unwatched : l10n.unread,
            LibraryFilter.started => l10n.started,
            LibraryFilter.bookmarked => l10n.bookmarked,
            LibraryFilter.completed => l10n.completed,
            LibraryFilter.tracking => l10n.tracked,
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
    final sourceFilter = libraryPickedSourcesStateProvider(itemType: itemType);
    final sources = ref.watch(sourceFilter);

    if (filters.isEmpty && sources.isEmpty) return const SizedBox.shrink();
    final c = context.shiori.color;
    return SizedBox(
      height: context.shiori.density.minTarget,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
        children: [
          for (final (label, value, clear) in filters)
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
          for (final source in sources)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: ShioriSpace.s8),
              child: InputChip(
                avatar: Icon(Symbols.check_rounded, color: c.accentInk),
                label: Text(source),
                tooltip: source,
                deleteButtonTooltipMessage: l10n.remove_filter,
                onDeleted: () => ref
                    .read(sourceFilter.notifier)
                    .set([...sources]..remove(source)),
              ),
            ),
        ],
      ),
    );
  }
}
