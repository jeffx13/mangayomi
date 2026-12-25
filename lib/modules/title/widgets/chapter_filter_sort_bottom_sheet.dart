import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart' show SortChapter;
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:mangayomi/modules/title/providers/isar_providers.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/chapter_sort_labels.dart';
import 'package:mangayomi/modules/title/widgets/chapter_sort_list_tile_widget.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/modules/widgets/tabbed_sheet.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/chapter_order.dart';
import 'package:shiori/shiori.dart';

void showChapterFilterSortBottomSheet({
  required BuildContext context,
  required Manga manga,
  required ItemType itemType,
}) {
  final l10n = l10nLocalizations(context)!;
  showTabbedSheet(
    context,
    of: SheetOf.title,
    tabs: [
      Tab(text: l10n.sort),
      Tab(text: l10n.display),
    ],
    children: [
      Consumer(builder: (context, ref, _) => _SortTab(manga: manga)),
      Consumer(
        builder: (context, ref, _) {
          final byNumber = ref.watch(
            chapterNumberDisplayProvider.select(
              (ids) => ids.contains(manga.id),
            ),
          );
          void set(bool value) => ref
              .read(chapterNumberDisplayProvider.notifier)
              .set(manga.id!, byNumber: value);
          return Column(
            children: [
              ChapterDisplayChoiceRow(
                label: l10n.source_title,
                selected: !byNumber,
                onTap: () => set(false),
              ),
              ChapterDisplayChoiceRow(
                label: itemType != ItemType.anime || isAudioTitle(manga)
                    ? l10n.chapter_number
                    : l10n.episode_number,
                selected: byNumber,
                onTap: () => set(true),
              ),
            ],
          );
        },
      ),
    ],
  );
}

class _SortTab extends ConsumerWidget {
  const _SortTab({required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final chapters =
        ref
            .watch(getChaptersStreamProvider(mangaId: manga.id!))
            .asData
            ?.value ??
        manga.chapters.toList();
    final sort = ref.watch(sortChapterStateProvider(mangaId: manga.id!));
    final notifier = ref.read(
      sortChapterStateProvider(mangaId: manga.id!).notifier,
    );
    final ways = chapterSortsFor(manga.name ?? '', chapters);
    final picked = ChapterSortBy.values.elementAtOrNull(sort.index!);
    final shown = ways.contains(picked) ? picked! : ChapterSortBy.order;
    final ascending = sort.reverse!;
    final useForAll = switch (manga.itemType) {
      ItemType.manga => l10n.use_for_all_manga,
      ItemType.novel => l10n.use_for_all_novels,
      ItemType.anime => l10n.use_for_all_anime,
    };
    return Column(
      children: [
        for (final by in ways)
          ListTileChapterSort(
            label: by.label(l10n),
            reverse: ascending,
            direction: by.direction(l10n, ascending: ascending),
            showLeading: by == shown,
            // The one in use turns round; another keeps the direction.
            onTap: () => notifier.choose(
              by,
              ascending: by == shown ? !ascending : ascending,
            ),
          ),
        const Divider(height: 1),
        Material(
          type: MaterialType.transparency,
          child: ListTile(
            dense: true,
            minTileHeight: context.shiori.density.minTarget,
            leading: Icon(
              Symbols.done_all_rounded,
              color: context.shiori.color.fgMuted,
              size: context.shiori.scaled(24),
            ),
            title: Text(
              useForAll,
              style: context.shiori.text.row.copyWith(
                color: context.shiori.color.fg,
              ),
            ),
            onTap: () {
              final undo = notifier.useForKind(
                manga.itemType,
                SortChapter(index: shown.index, reverse: ascending),
              );
              // Done with the sheet, which the message would cover.
              Navigator.pop(context);
              botToast(
                l10n.default_order_changed,
                tone: ShioriToastTone.success,
                actions: [ShioriToastAction(l10n.undo, undo)],
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The Sort tab's rows: Material's radio tiles sit further in.
class ChapterDisplayChoiceRow extends StatelessWidget {
  const ChapterDisplayChoiceRow({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    return MergeSemantics(
      child: Semantics(
        checked: selected,
        inMutuallyExclusiveGroup: true,
        child: Material(
          type: MaterialType.transparency,
          child: ListTile(
            dense: true,
            minTileHeight: tokens.density.minTarget,
            leading: Icon(
              selected
                  ? Symbols.radio_button_checked_rounded
                  : Symbols.radio_button_unchecked_rounded,
              color: selected ? c.accentInk : c.fgMuted,
              size: tokens.scaled(24),
            ),
            title: Text(label, style: tokens.text.row.copyWith(color: c.fg)),
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}
