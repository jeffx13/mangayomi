import 'package:mangayomi/modules/updates/widgets/update_menu.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/downloads/download_page_widget.dart';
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

  /// What a tap reads, where that is not [chapter]: an older unread one.
  final Chapter? opens;

  /// Under its title's own row, which has the cover and the name.
  final bool underTitle;

  const UpdateChapterListTileWidget({
    required this.chapter,
    required this.manga,
    this.opens,
    this.underTitle = false,
    super.key,
  });

  Chapter get _target => opens ?? chapter;

  void _read(BuildContext context) => (_target..manga.value = manga)
      .pushToReaderView(context, ignoreIsRead: true);

  /// Only a pointer can reach [openDetail] on the cover.
  ShioriListRow _row(
    BuildContext context,
    WidgetRef ref, {
    VoidCallback? onTap,
    VoidCallback? onHold,
    bool openDetail = false,
    Widget? trailing,
  }) {
    final height = context.shiori.density.rowHeight - ShioriSpace.s8;
    final l10n = context.l10n;
    final name = nameOfChapter(chapter, manga, l10n);
    if (underTitle) {
      return ShioriListRow(
        leading: SizedBox(width: height * coverAspect),
        title: name,
        titleMaxLines: 2,
        subtitle: chapter.scanlator,
        dimmed: chapter.isRead ?? false,
        onTap: onTap,
        onLongPress: onHold,
        onSecondaryTap: onHold,
        trailing: trailing,
      );
    }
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
            image: resolveCoverImage(manga, ref, line: true),
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      ),
      title: manga.name!,
      subtitle: _target.id == chapter.id || (_target.isRead ?? false)
          ? name
          : '$name · ${l10n.next_named(nameOfChapter(_target, manga, l10n))}',
      dimmed: chapter.isRead ?? false,
      onTap: onTap,
      onLongPress: onHold,
      onSecondaryTap: onHold,
      trailing: trailing,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sources = ref.watch(installedSourcesProvider).asData?.value;
    final sourceExist = sources != null && hasInstalledSource(sources, manga);
    void menu() => showUpdateMenu(context, manga, [chapter]);
    // Two focus stops on a TV: the entry, cover included, and its download.
    if (isTv) {
      return TvListRow(
        children: [
          Expanded(
            child: TvRowButton(
              onTap: () => _read(context),
              onLongPress: menu,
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
    return _row(
      context,
      ref,
      openDetail: true,
      onTap: () => _read(context),
      onHold: menu,
      trailing: sourceExist ? ChapterPageDownload(chapter: chapter) : null,
    );
  }
}
