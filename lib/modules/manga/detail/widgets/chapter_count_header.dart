import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/library_screen.dart';
import 'package:mangayomi/modules/manga/detail/widgets/missing_chapters_label.dart';
import 'package:mangayomi/modules/manga/detail/widgets/split_chapters_dialog.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:shiori/shiori.dart';

/// The row above the chapter list: how many chapters, which are missing, the
/// Current chapter jump and, for a local title, Add chapters. [panel] paints
/// the count on the tablet info panel's background.
class ChapterCountHeader extends ConsumerWidget {
  final Manga manga;
  final int chapterLength;
  final bool isLocalArchive;
  final VoidCallback? onJumpToCurrent;
  final bool panel;

  const ChapterCountHeader({
    super.key,
    required this.manga,
    required this.chapterLength,
    required this.isLocalArchive,
    required this.onJumpToCurrent,
    this.panel = false,
  });

  Future<void> _addChapters(BuildContext context, WidgetRef ref) async {
    if (manga.source == "torrent") {
      addTorrent(context, manga: manga);
      return;
    }
    try {
      final splitChapters = manga.itemType == ItemType.novel
          ? await showSplitChaptersDialog(context)
          : true;
      if (!context.mounted || splitChapters == null) return;
      await ref.read(
        importArchivesFromFileProvider(
          itemType: manga.itemType,
          manga,
          splitChapters: splitChapters,
        ).future,
      );
    } catch (e, stack) {
      toastError(e, stack: stack, source: 'add chapters');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final isAnime = manga.itemType == ItemType.anime;
    Widget count = Padding(
      padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            isAnime
                ? l10n.n_episodes(chapterLength)
                : l10n.n_chapters(chapterLength),
            style: context.shiori.text.section.copyWith(
              color: context.shiori.color.fg,
            ),
          ),
          MissingChaptersLabel(manga: manga),
        ],
      ),
    );
    if (panel) {
      count = Container(
        height: chapterLength == 0 ? context.height(1) : null,
        color: context.shiori.color.ink0,
        child: count,
      );
    }
    return Padding(
      padding: const EdgeInsets.all(ShioriSpace.s8),
      child: Row(
        children: [
          Expanded(child: count),
          // Wrapped: both buttons are wider than a phone leaves for them.
          if (onJumpToCurrent != null || isLocalArchive)
            Flexible(
              flex: 2,
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: ShioriSpace.s8,
                children: [
                  if (onJumpToCurrent != null)
                    ShioriButton.quiet(
                      icon: Symbols.my_location_rounded,
                      label: isAnime
                          ? l10n.current_episode
                          : l10n.current_chapter,
                      onPressed: onJumpToCurrent,
                    ),
                  if (isLocalArchive)
                    ShioriButton.secondary(
                      icon: Symbols.add_rounded,
                      label: isAnime ? l10n.add_episodes : l10n.add_chapters,
                      onPressed: () => _addChapters(context, ref),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
