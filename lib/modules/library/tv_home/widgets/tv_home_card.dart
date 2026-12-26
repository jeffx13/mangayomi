import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart';
import 'package:mangayomi/modules/widgets/bottom_text_widget.dart';
import 'package:mangayomi/modules/library/widgets/category_selection_dialog.dart';
import 'package:mangayomi/modules/widgets/cover_view_widget.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

class TvHomeCard extends ConsumerWidget {
  const TvHomeCard({super.key, required this.manga});
  final Manga manga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = chapterRepository.countedByMangaId(manga.id);
    final read = chapterRepository.countReadByMangaId(manga.id);
    final unread = manga.unreadChaptersCount(settingsRepository.current);
    // Episodes watched of all: durations aren't reliably stored.
    final progress = (total > 0 && read > 0 && read < total)
        ? read / total
        : 0.0;
    final source = manga.source ?? '';
    return CoverViewWidget(
      isComfortableGrid: true,
      progress: progress,
      bottomTextWidget: BottomTextWidget(
        text: manga.name ?? '',
        maxLines: 1,
        isComfortableGrid: true,
      ),
      image: resolveCoverImage(manga, ref),
      onFocusChange: (focused) {
        if (focused && context.mounted) {
          // One call walks up both the row and the page.
          Scrollable.ensureVisible(
            context,
            alignment: 0.5,
            duration: ShioriMotion.standard,
            curve: Curves.easeOut,
          );
        }
      },
      onTap: () => onTapEntry(
        isLongPressed: false,
        ref: ref,
        context: context,
        entry: manga,
      ),
      onLongPress: () => showCategorySelectionDialog(
        context: context,
        ref: ref,
        itemType: ItemType.anime,
        singleManga: manga,
      ),
      children: [
        if (unread > 0)
          Positioned(
            top: 0,
            left: 0,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: context.shiori.color.accentInk,
                  borderRadius: BorderRadius.circular(ShioriShape.badge),
                ),
                child: Text(
                  '$unread',
                  style: TextStyle(
                    color: context.shiori.color.ink0,
                    fontSize: ShioriType.reference.badge.fontSize,
                  ),
                ),
              ),
            ),
          ),
        if (source.isNotEmpty)
          Positioned(
            bottom: 0,
            left: 0,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 92),
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: context.shiori.color.ink1,
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(ShioriShape.badge),
                  ),
                ),
                child: Text(
                  source,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.shiori.text.meta,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
