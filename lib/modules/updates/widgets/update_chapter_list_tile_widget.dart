import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/modules/manga/detail/widgets/chapter_swipe.dart';
import 'package:mangayomi/modules/manga/download/download_page_widget.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/widgets/deferred_cover_image.dart';
import 'package:mangayomi/providers/installed_sources_provider.dart';
import 'package:mangayomi/modules/widgets/tv_row_button.dart';
import 'package:shiori/shiori.dart';

class UpdateChapterListTileWidget extends ConsumerWidget {
  final Chapter chapter;
  final Manga manga;
  const UpdateChapterListTileWidget({
    required this.chapter,
    required this.manga,
    super.key,
  });

  /// The cover, the title and the chapter. [openDetail] lets the cover open
  /// the series on its own, which only a pointer can reach.
  ShioriListRow _row(
    BuildContext context,
    WidgetRef ref, {
    VoidCallback? onTap,
    bool openDetail = false,
    Widget? trailing,
  }) {
    final height = context.shiori.density.rowHeight - ShioriSpace.s8;
    return ShioriListRow(
      leading: ShioriThumbnail(
        height: height,
        semanticLabel: openDetail ? manga.name : null,
        onTap: openDetail
            ? () => context.push('/manga-reader/detail', extra: manga.id)
            : null,
        child: DeferredCoverImage(
          width: height * coverAspect,
          height: height,
          builder: (context) => Image(
            image: resolveCoverImage(manga, ref),
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
      title: manga.name!,
      subtitle: chapter.name,
      dimmed: chapter.isRead ?? false,
      onTap: onTap,
      trailing: trailing,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sources = ref.watch(installedSourcesProvider).asData?.value;
    final sourceExist = sources != null && hasInstalledSource(sources, manga);
    // Two focusable targets on TV, matching the Browse source rows: the entry
    // itself, and its download control. The cover's tap-to-detail is folded
    // into the entry, since a third stop for it would only slow the remote
    // down, and the detail is a press away from the reader anyway.
    if (isTv) {
      return TvListRow(
        children: [
          Expanded(
            child: TvRowButton(
              onTap: () =>
                  chapter.pushToReaderView(context, ignoreIsRead: true),
              child: _row(context, ref),
            ),
          ),
          if (sourceExist)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: ShioriSpace.s8),
              child: ChapterPageDownload(chapter: chapter),
            ),
        ],
      );
    }
    // The same swipes as in a series' chapter list: mark read, bookmark,
    // download, as Settings › Reader says.
    return ChapterSwipe(
      chapter: chapter,
      builder: (context) => _row(
        context,
        ref,
        openDetail: true,
        onTap: () => chapter.pushToReaderView(context, ignoreIsRead: true),
        trailing: sourceExist ? ChapterPageDownload(chapter: chapter) : null,
      ),
    );
  }
}
