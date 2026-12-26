import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/widgets/audio_rows.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:shiori/shiori.dart';

class ChapterQuickFilters extends ConsumerWidget {
  const ChapterQuickFilters({super.key, required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = manga.id!;
    final local = manga.isLocalArchive ?? false;
    final unread = chapterFilterUnreadStateProvider(mangaId: id);
    final downloaded = chapterFilterDownloadedStateProvider(mangaId: id);
    final bookmarked = chapterFilterBookmarkedStateProvider(mangaId: id);
    // Hidden groups aren't counted, as they aren't listed.
    final (groups, hidden) = ref.watch(scanlatorsFilterStateProvider(manga));
    final chapters = [
      for (final c in manga.chapters)
        if (!hidden.contains(c.scanlator)) c,
    ];
    final downloadedIds =
        ref.watch(downloadedChapterIdsProvider).asData?.value ?? const <int>{};
    final chips = <(String, int, int, VoidCallback)>[
      (
        isAudioTitle(manga)
            ? l10n.unheard
            : manga.itemType == ItemType.anime
            ? l10n.unwatched
            : l10n.unread,
        _unread(ref, chapters),
        ref.watch(unread),
        () => ref.read(unread.notifier).update(),
      ),
      if (!local)
        (
          l10n.downloaded,
          chapters.where((c) => downloadedIds.contains(c.id)).length,
          ref.watch(downloaded),
          () => ref.read(downloaded.notifier).update(),
        ),
      (
        l10n.bookmarked,
        chapters.where((c) => c.isBookmarked ?? false).length,
        ref.watch(bookmarked),
        () => ref.read(bookmarked.notifier).update(),
      ),
    ];
    final c = context.shiori.color;
    Widget chip({
      required String label,
      required String? count,
      required bool selected,
      required String tooltip,
      required VoidCallback onTap,
      IconData? icon,
      Color? iconColor,
    }) => Padding(
      padding: const EdgeInsetsDirectional.only(end: ShioriSpace.s8),
      child: FilterChip(
        selected: selected,
        // So that the first three fit a phone's width.
        labelPadding: const EdgeInsets.symmetric(horizontal: 2),
        avatar: icon == null ? null : Icon(icon, color: iconColor),
        label: Text.rich(
          TextSpan(
            text: label,
            children: [
              if (count != null)
                TextSpan(
                  text: ' · $count',
                  style: TextStyle(
                    color: c.fgMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
            ],
          ),
        ),
        tooltip: tooltip,
        onSelected: (_) => onTap(),
      ),
    );
    return SizedBox(
      height: MediaQuery.textScalerOf(context)
          .scale(context.shiori.density.minTarget),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
        children: [
          for (final (label, count, state, cycle) in chips)
            chip(
              label: label,
              count: '$count',
              selected: state != 0,
              tooltip: state == 2 ? '${l10n.excluded}: $label' : label,
              onTap: cycle,
              icon: switch (state) {
                0 => null,
                1 => Symbols.check_rounded,
                _ => Symbols.block_rounded,
              },
              iconColor: state == 1 ? c.accentInk : c.error.foreground,
            ),
          // Also for a single group left out, which is brought back here.
          if (groups.length > 1 || hidden.isNotEmpty)
            chip(
              label: l10n.groups,
              count: hidden.isEmpty
                  ? null
                  : '${groups.length - hidden.length}/${groups.length}',
              selected: hidden.isNotEmpty,
              tooltip: l10n.filter_scanlator_groups,
              onTap: () => _pickGroups(context, ref, groups, hidden),
            ),
        ],
      ),
    );
  }

  /// How many rows the Unread filter leaves: of an audiobook, the chapters
  /// inside its files still to hear.
  int _unread(WidgetRef ref, List<Chapter> chapters) {
    final unread = chapters.where((c) => !(c.isRead ?? false));
    if (!isAudioTitle(manga)) return unread.length;
    final named = namedChapterOf(
      manga,
      manga.chapters.toList(),
      incognito: ref.watch(incognitoModeStateProvider),
    );
    var count = 0;
    for (final file in unread) {
      final parts = audioParts(
        file,
        here: file.id == named?.chapter.id,
        name: (_, _) => '',
      );
      count += parts.isEmpty ? 1 : parts.where((p) => !p.heard).length;
    }
    return count;
  }

  Future<void> _pickGroups(
    BuildContext context,
    WidgetRef ref,
    List<String> groups,
    List<String> hidden,
  ) async {
    final l10n = context.l10n;
    final filter = ref.read(scanlatorsFilterStateProvider(manga).notifier);
    // Ticked is shown; what is stored is what is left out.
    final shown = await showShioriMultiChoice<String>(
      context,
      title: l10n.filter_scanlator_groups,
      confirmLabel: l10n.filter,
      selected: {
        for (final g in groups)
          if (!hidden.contains(g)) g,
      },
      options: [for (final g in groups) ShioriChoice(g, g)],
    );
    if (shown == null || !context.mounted) return;
    filter.set([
      for (final g in groups)
        if (!shown.contains(g)) g,
    ]);
  }
}
