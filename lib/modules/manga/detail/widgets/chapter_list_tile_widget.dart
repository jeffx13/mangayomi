import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/haptics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/modules/widgets/progress_center.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';
import 'package:mangayomi/modules/manga/detail/widgets/chapter_swipe.dart';
import 'package:mangayomi/modules/manga/download/download_page_widget.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

class ChapterListTileWidget extends ConsumerWidget {
  final Chapter chapter;
  final Manga manga;
  final List<Chapter> allChapters;
  final bool sourceExist;
  const ChapterListTileWidget({
    required this.chapter,
    required this.manga,
    required this.allChapters,
    required this.sourceExist,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final isLongPressed = ref.watch(isLongPressedStateProvider);
    // Watch only this row's selection, so a toggle rebuilds this row, not the
    // whole page.
    final selected = ref.watch(
      chaptersListStateProvider.select(
        (list) => list.any((c) => c.id == chapter.id),
      ),
    );
    final tokens = context.shiori;
    final c = tokens.color;
    final title = chapterDisplayName(
      chapter,
      manga,
      l10n,
      byNumber: ref.watch(
        chapterNumberDisplayProvider.select((ids) => ids.contains(manga.id)),
      ),
    );

    return ChapterSwipe(
      chapter: chapter,
      enabled: !isLongPressed,
      // Built again by a swipe, which may have just marked it read.
      builder: (context) {
        final isRead = chapter.isRead!;
        // Read chapters are dimmed by their title and edge; their metadata
        // stays readable (dimming it further dropped it below 4.5:1 contrast).
        final metaColor = c.fgMuted;
        return Material(
          color: selected
              ? c.accent.withValues(alpha: Alphas.accentTint)
              : (chapter.isFiller ?? false)
              ? c.accent.withValues(alpha: Alphas.tint)
              : Colors.transparent,
          child: Semantics(
            selected: selected,
            value: [
              switch ((manga.itemType, isRead)) {
                (ItemType.anime, true) => l10n.watched_count,
                (ItemType.anime, false) => l10n.unwatched,
                (_, true) => l10n.read_count,
                (_, false) => l10n.unread,
              },
              if (chapter.isBookmarked ?? false) l10n.bookmarked,
            ].join(', '),
            child: InkWell(
              onTap: () async => _handleInteraction(ref, context),
              onLongPress: () => _handleInteraction(ref),
              onSecondaryTap: () => _handleInteraction(ref),
              child: Padding(
                // Indent a book's chapters under their part.
                padding: EdgeInsetsDirectional.only(
                  start:
                      ShioriSpace.s16 * (1 + (chapter.depth ?? 0).clamp(0, 4)),
                  end: ShioriSpace.s16,
                  top: ShioriSpace.s12,
                  bottom: ShioriSpace.s12,
                ),
                child: Row(
                  children: [
                    // Unread chapters have an accent along their edge, so the
                    // place to resume is visible at a glance.
                    Container(
                      width: 3,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isRead ? c.hairline : c.accent,
                        borderRadius: BorderRadius.circular(ShioriShape.pill),
                      ),
                    ),
                    const SizedBox(width: ShioriSpace.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (chapter.thumbnailUrl != null)
                                _thumbnailPreview(
                                  context,
                                  chapter.thumbnailUrl,
                                  // A tap while selecting toggles the row.
                                  openable: !isLongPressed,
                                ),
                              if (chapter.isBookmarked!)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: ShioriSpace.s4,
                                  ),
                                  child: Icon(
                                    Symbols.bookmark_rounded,
                                    fill: 1,
                                    size: tokens.scaled(16),
                                    color: c.accentInk,
                                    semanticLabel: l10n.bookmarked,
                                  ),
                                ),
                              chapter.description != null
                                  ? Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          _buildTitle(title, context),
                                          Text(
                                            chapter.description!,
                                            style: tokens.text.meta.copyWith(
                                              color: metaColor,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    )
                                  : Expanded(
                                      child: _buildTitle(title, context),
                                    ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          // One line, truncated: a long group name or a large
                          // text size overflowed the row.
                          Text.rich(
                            TextSpan(
                              children: [
                                if (chapter.isFiller ?? false) ...[
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Icon(
                                      Symbols.label_rounded,
                                      fill: 1,
                                      size: tokens.scaled(16),
                                      color: c.accentInk,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' ${l10n.filler}  ',
                                    style: TextStyle(color: c.accentInk),
                                  ),
                                ],
                                TextSpan(text: _meta(context, ref).join(' · ')),
                              ],
                            ),
                            style: tokens.text.meta.copyWith(color: metaColor),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (selected) ...[
                      const SizedBox(width: ShioriSpace.s8),
                      Icon(
                        Symbols.check_circle_rounded,
                        fill: 1,
                        size: tokens.scaled(20),
                        color: c.accentInk,
                      ),
                    ],
                    if (!isTv &&
                        sourceExist &&
                        !(manga.isLocalArchive ?? false)) ...[
                      const SizedBox(width: ShioriSpace.s8),
                      ChapterPageDownload(chapter: chapter),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _handleInteraction(WidgetRef ref, [BuildContext? context]) {
    final isLongPressed = ref.read(isLongPressedStateProvider);
    if (isLongPressed) {
      // Shift-click range selection on desktop
      if (HardwareKeyboard.instance.isShiftPressed) {
        ref
            .read(chaptersListStateProvider.notifier)
            .selectRange(chapter, allChapters);
      } else {
        ref.read(chaptersListStateProvider.notifier).update(chapter);
      }
    } else {
      if (context != null) {
        chapter.pushToReaderView(context, ignoreIsRead: true);
      } else {
        selectionHaptic();
        ref.read(chaptersListStateProvider.notifier).update(chapter);
        ref.read(isLongPressedStateProvider.notifier).update(!isLongPressed);
      }
    }
  }

  /// The row's second line: its date, progress, group and size, whichever it
  /// has.
  List<String> _meta(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final progress = chapter.lastPageRead ?? '';
    final novelPercent = ((double.tryParse(progress) ?? 0).clamp(0, 1) * 100)
        .round();
    return [
      if (!(manga.isLocalArchive ?? false) &&
          (chapter.dateUpload ?? '').isNotEmpty)
        dateFormat(chapter.dateUpload!, ref: ref, context: context),
      if (!chapter.isRead! &&
          progress.isNotEmpty &&
          progress != "1" &&
          // Still at the top: nothing to show.
          !(manga.itemType == ItemType.novel && novelPercent == 0))
        manga.itemType == ItemType.anime
            ? l10n.episode_progress(
                Duration(milliseconds: int.tryParse(progress) ?? 0)
                    .toString()
                    .substringBefore("."),
              )
            : manga.itemType == ItemType.manga
            ? l10n.page(progress)
            // A novel's progress is a fraction of the chapter, not a page.
            : '$novelPercent%',
      if (chapter.scanlator?.isNotEmpty ?? false) chapter.scanlator!,
      ?chapter.downloadSize,
    ];
  }

  /// The title on up to two lines, then truncated: a scrolling marquee moved
  /// on every long row at once, even with Reduce Motion.
  Widget _buildTitle(String text, BuildContext context) {
    final tokens = context.shiori;
    return Text(
      text,
      style: tokens.text.row.copyWith(
        color: chapter.isRead! ? tokens.color.fgMuted : tokens.color.fg,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _thumbnailPreview(
    BuildContext context,
    String? imageUrl, {
    required bool openable,
  }) {
    final imageProvider = CustomExtendedNetworkImageProvider(
      toImgUrl(imageUrl ?? ""),
    );
    // Decode the 50x65 preview at thumbnail resolution; the full-resolution
    // provider is only handed to the zoom dialog.
    final thumbnailProvider = coverProvider(toImgUrl(imageUrl ?? ""));
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        end: ShioriSpace.s8,
        top: ShioriSpace.s4,
        bottom: ShioriSpace.s4,
      ),
      child: GestureDetector(
        onTap: openable ? () => _openImage(context, imageProvider) : null,
        child: SizedBox(
          width: 50,
          height: 65,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ShioriShape.cover),
              image: DecorationImage(
                image: thumbnailProvider,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openImage(BuildContext context, ImageProvider imageProvider) {
    showDialog(
      context: context,
      builder: (context) {
        return Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: PhotoViewGallery.builder(
                  backgroundDecoration: const BoxDecoration(
                    color: Colors.transparent,
                  ),
                  itemCount: 1,
                  builder: (context, index) {
                    return PhotoViewGalleryPageOptions(
                      imageProvider: imageProvider,
                      minScale: PhotoViewComputedScale.contained,
                      maxScale: 2.0,
                    );
                  },
                  loadingBuilder: (context, event) {
                    return const ProgressCenter();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
