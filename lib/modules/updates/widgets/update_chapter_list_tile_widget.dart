import 'package:mangayomi/modules/widgets/cover_hero.dart';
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

/// Which chapters are picked, and how to pick or let go some.
class UpdatePicks {
  UpdatePicks(this.picked, this.toggle);

  final Set<int> picked;
  final void Function(Iterable<int> ids) toggle;

  bool get on => picked.isNotEmpty;
}

/// The mark at the end of a line while lines are picked.
class PickMark extends StatelessWidget {
  const PickMark({super.key, required this.picked});

  final bool picked;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: context.shiori.density.minTarget,
    child: picked
        ? Icon(
            Symbols.check_circle_rounded,
            fill: 1,
            color: context.shiori.color.accentInk,
          )
        : null,
  );
}

class UpdateChapterListTileWidget extends ConsumerWidget {
  final Chapter chapter;
  final Manga manga;

  /// What a tap reads, where that is not [chapter]: an older unread one.
  final Chapter? opens;

  /// Under its title's own row, which has the cover and the name.
  final bool underTitle;

  /// Null on a television, where a held line opens its menu.
  final UpdatePicks? picks;

  const UpdateChapterListTileWidget({
    required this.chapter,
    required this.manga,
    this.opens,
    this.underTitle = false,
    this.picks,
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
    bool picked = false,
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
        selected: picked,
        onTap: onTap,
        onLongPress: onHold,
        onSecondaryTap: onHold,
        trailing: trailing,
      );
    }
    final image = resolveCoverImage(manga, ref, line: true);
    return ShioriListRow(
      leading: CoverFlight(
        mangaId: manga.id,
        image: image,
        builder: (context, fly, leaving) => ShioriThumbnail(
          height: height,
          semanticLabel: openDetail ? manga.name : null,
          onTap: openDetail
              ? () {
                  leaving();
                  context.push('/manga-reader/detail', extra: manga.id);
                }
              : null,
          child: fly(
            DeferredCoverImage(
              width: height * coverAspect,
              height: height,
              builder: (context) => RetriedCover(image),
            ),
          ),
        ),
      ),
      title: manga.name!,
      subtitle: _target.id == chapter.id || (_target.isRead ?? false)
          ? name
          : '$name · ${l10n.next_named(nameOfChapter(_target, manga, l10n))}',
      dimmed: chapter.isRead ?? false,
      selected: picked,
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
    final picks = this.picks;
    final picking = picks?.on ?? false;
    final picked = picks?.picked.contains(chapter.id) ?? false;
    void pick() => picks?.toggle([chapter.id!]);
    return _row(
      context,
      ref,
      openDetail: !picking,
      picked: picked,
      onTap: picking ? pick : () => _read(context),
      onHold: pick,
      trailing: picking
          ? PickMark(picked: picked)
          : sourceExist
          ? ChapterPageDownload(chapter: chapter)
          : null,
    );
  }
}
