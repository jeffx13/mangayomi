import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/history/history_entry.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/haptics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/audio_length.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/services/episode_match.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/chapter_swipe.dart';
import 'package:mangayomi/modules/downloads/download_page_widget.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

class ChapterListTileWidget extends ConsumerWidget {
  final Chapter chapter;
  final Manga manga;
  final List<Chapter> allChapters;
  final bool sourceExist;

  /// Blurred until watched.
  final bool spoiler;
  const ChapterListTileWidget({
    required this.chapter,
    required this.manga,
    required this.allChapters,
    required this.sourceExist,
    this.spoiler = false,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = l10nLocalizations(context)!;
    final isLongPressed = ref.watch(isLongPressedStateProvider);
    // Only this row's selection, so a toggle rebuilds this row alone.
    final selected = ref.watch(
      chaptersListStateProvider.select(
        (list) => list.any((c) => c.id == chapter.id),
      ),
    );
    final tokens = context.shiori;
    final c = tokens.color;
    final web = ref.episodeDetail(manga, chapter);
    final (said, listedFiller) = ref.watch(
      chapterFactsProvider(manga.id!).select(
        (facts) => (
          facts.bangumi[chapter.id]?.name,
          facts.filler.contains(chapter.id),
        ),
      ),
    );
    final filler = (chapter.isFiller ?? false) || listedFiller;
    final released = ref.released(manga, chapter);
    final named = bangumiEpisodeName(
      manga.name ?? '',
      chapter,
      web,
      said,
      l10n.localeName,
    );
    final trailer = chapter.isTrailer ?? false;
    var title = chapterDisplayName(
      chapter,
      manga,
      l10n,
      byNumber: ref.watch(
        chapterNumberDisplayProvider.select((ids) => ids.contains(manga.id)),
      ),
      web: web,
    );
    if (trailer) title = ChapterRecognition.withoutTrailerMark(title);
    // The source's own picture, unless it is only the title's cover again.
    final own = chapter.thumbnailUrl == manga.imageUrl
        ? null
        : chapter.thumbnailUrl;
    final still = (own ?? '').isEmpty ? web?.web.image : null;
    final picture = still ?? chapter.thumbnailUrl;

    return ChapterSwipe(
      chapter: chapter,
      enabled: !isLongPressed,
      // Built again by a swipe, which may have just marked it read.
      builder: (context) {
        final isRead = chapter.isRead!;
        // Dimmed no further: metadata would drop below 4.5:1 contrast.
        final metaColor = c.fgMuted;
        return Material(
          color: selected ? c.chosen : Colors.transparent,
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
              onTap: () async => _handleInteraction(ref, context: context),
              onLongPress: () => _handleInteraction(ref, held: true),
              onSecondaryTap: () => _handleInteraction(ref),
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  start:
                      ShioriSpace.s16 * (1 + (chapter.depth ?? 0).clamp(0, 4)),
                  end: ShioriSpace.s16,
                  top: ShioriSpace.s8,
                  bottom: ShioriSpace.s8,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 3,
                      height: 36,
                      decoration: BoxDecoration(
                        color: isRead ? c.hairline : c.accent,
                        borderRadius: BorderRadius.circular(ShioriShape.pill),
                      ),
                    ),
                    const SizedBox(width: ShioriSpace.s12),
                    if (picture != null)
                      _thumbnailPreview(
                        context,
                        picture,
                        // A frame of the video, not a cover.
                        wide: still != null,
                        blurred: spoiler && !isRead,
                        openable: !isLongPressed && !(spoiler && !isRead),
                      ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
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
                          _secondLine(
                            context,
                            [
                              if (filler)
                                ..._mark(
                                  context,
                                  Symbols.label_rounded,
                                  l10n.filler,
                                ),
                              if (trailer)
                                ..._mark(
                                  context,
                                  Symbols.movie_rounded,
                                  l10n.trailer,
                                ),
                            ],
                            _meta(
                              context,
                              ref,
                              released: released,
                              name: named,
                            ),
                            keepProgress: named != null,
                            color: metaColor,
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

  /// One line, or a long group name overflows. With [keepProgress] what comes
  /// before the progress gives way to it.
  Widget _secondLine(
    BuildContext context,
    List<InlineSpan> marks,
    ({List<String> about, String? progress, List<String> more}) meta, {
    required bool keepProgress,
    required Color color,
  }) {
    final style = context.shiori.text.meta.copyWith(color: color);
    Widget line(List<String> words) => Text.rich(
      TextSpan(
        children: [
          ...marks,
          TextSpan(text: words.join(' · ')),
        ],
      ),
      style: style,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    final (:about, :progress, :more) = meta;
    if (!keepProgress || progress == null) {
      return line([...about, ?progress, ...more]);
    }
    Widget rest(String words) =>
        Text(words, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
    final kept = ' · $progress';
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(
            text: kept,
            style: DefaultTextStyle.of(context).style.merge(style),
          ),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          maxLines: 1,
        )..layout(maxWidth: constraints.maxWidth);
        final width = painter.width.ceilToDouble();
        painter.dispose();
        // The progress first, then the date and name, then what else there is.
        return Row(
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: max(0, constraints.maxWidth - width),
              ),
              child: line(about),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth),
              child: rest(kept),
            ),
            if (more.isNotEmpty)
              Flexible(child: rest(' · ${more.join(' · ')}')),
          ],
        );
      },
    );
  }

  List<InlineSpan> _mark(BuildContext context, IconData icon, String word) {
    final tokens = context.shiori;
    return [
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Icon(
          icon,
          fill: 1,
          size: tokens.scaled(16),
          color: tokens.color.accentInk,
        ),
      ),
      TextSpan(
        text: ' $word  ',
        style: TextStyle(color: tokens.color.fg, fontWeight: FontWeight.w700),
      ),
    ];
  }

  void _handleInteraction(
    WidgetRef ref, {
    BuildContext? context,
    bool held = false,
  }) {
    final isLongPressed = ref.read(isLongPressedStateProvider);
    if (isLongPressed) {
      // A second hold, or a shift-click, takes everything up to the last one.
      if (held) selectionHaptic();
      if (held || HardwareKeyboard.instance.isShiftPressed) {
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

  /// The second line's words: when it came out and [name], then how far one is.
  ({List<String> about, String? progress, List<String> more}) _meta(
    BuildContext context,
    WidgetRef ref, {
    required int? released,
    String? name,
  }) {
    final l10n = context.l10n;
    final progress = chapter.lastPageRead ?? '';
    final novelPercent = ((double.tryParse(progress) ?? 0).clamp(0, 1) * 100)
        .round();
    // One of one's own audio files: how long it is, and what is left.
    final audio =
        (manga.isLocalArchive ?? false) &&
            isAudioFile(chapter.archivePath ?? '')
        ? audioFileMeta(l10n, chapter)
        : null;
    return (
      about: [
        if (!(manga.isLocalArchive ?? false) && released != null)
          dateFormat('$released', ref: ref, context: context),
        ...?audio,
        ?name,
      ],
      progress:
          audio == null &&
              !chapter.isRead! &&
              progress.isNotEmpty &&
              progress != "1" &&
              // Still at the top: nothing to show.
              !(manga.itemType == ItemType.novel && novelPercent == 0)
          ? switch (manga.itemType) {
              ItemType.anime => historyProgress(manga.itemType, chapter, l10n),
              ItemType.manga => l10n.page(progress),
              // A novel's progress is a fraction of the chapter, not a page.
              ItemType.novel => '$novelPercent%',
            }
          : null,
      more: [
        // A trailer's says no more than its mark.
        if (!(chapter.isTrailer ?? false) &&
            (chapter.scanlator?.isNotEmpty ?? false))
          chapter.scanlator!,
        ?chapter.downloadSize,
      ],
    );
  }

  /// No marquee: every long row moved at once, even with Reduce Motion.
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
    String imageUrl, {
    required bool wide,
    required bool blurred,
    required bool openable,
  }) {
    final imageProvider = CustomExtendedNetworkImageProvider(
      toImgUrl(imageUrl),
    );
    // A thumbnail here; the full picture is only for the zoom.
    final thumbnailProvider = coverProvider(toImgUrl(imageUrl));
    final picture = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ShioriShape.cover),
        image: DecorationImage(
          image: thumbnailProvider,
          fit: BoxFit.cover,
          // A picture that cannot be had leaves its place empty.
          onError: (_, _) {},
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        end: ShioriSpace.s8,
        top: ShioriSpace.s4,
        bottom: ShioriSpace.s4,
      ),
      child: GestureDetector(
        onTap: openable ? () => _openImage(context, imageProvider) : null,
        child: SizedBox(
          width: wide ? 96 : 50,
          height: wide ? 54 : 65,
          child: blurred
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(ShioriShape.cover),
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: 8,
                      sigmaY: 8,
                      // Without it the edges fade into the row.
                      tileMode: TileMode.clamp,
                    ),
                    child: picture,
                  ),
                )
              : picture,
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
                    return const ShioriLoading();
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
