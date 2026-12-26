import 'dart:async';
import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/history/history_entry.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/haptics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/audio_length.dart';
import 'package:mangayomi/modules/title/widgets/audio_rows.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';
import 'package:mangayomi/utils/duration_text.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/services/episode_match.dart';
import 'package:mangayomi/services/local_books/local_file_classifier.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/go_to_number_sheet.dart';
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

  /// A chapter inside [chapter], an audiobook's file, to draw in its place;
  /// its row holds, swipes and marks the file.
  final AudioPart? part;

  /// Whether [part] stands under its file's row.
  final bool under;

  /// Whether this audiobook's file without chapters is where one is.
  final bool here;

  const ChapterListTileWidget({
    required this.chapter,
    required this.manga,
    required this.allChapters,
    required this.sourceExist,
    this.spoiler = false,
    this.part,
    this.under = false,
    this.here = false,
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
    title = part?.title ?? title;
    final (url: picture, :wide) = part == null
        ? episodePicture(chapter, manga, web)
        : (url: null, wide: false);
    final line = _heardOfRow();
    final marks = [
      if (filler) ..._mark(context, Symbols.label_rounded, l10n.filler),
      if (trailer) ..._mark(context, Symbols.movie_rounded, l10n.trailer),
    ];
    // The first of a file's chapters stands for it where the file has no row.
    final marked = part == null || !under && part!.index == 0;

    return ChapterSwipe(
      chapter: chapter,
      enabled: !isLongPressed,
      // Built again by a swipe, which may have just marked it read.
      builder: (context) {
        final isRead = part?.heard ?? chapter.isRead!;
        // Dimmed no further: metadata would drop below 4.5:1 contrast.
        final metaColor = c.fgMuted;
        final meta = part == null
            ? _meta(context, ref, released: released, name: named)
            : _partMeta(context);
        // Without a line under it, the name stands in the middle.
        final told =
            marks.isNotEmpty ||
            [...meta.about, ?meta.progress, ...meta.more].isNotEmpty;
        return AnimatedContainer(
          duration: ShioriMotion.of(context, ShioriMotion.standard),
          // Or the mark of a jump by number, gone again in a moment.
          color:
              selected ||
                  ref.watch(
                    flashedChapterProvider.select((id) => id == chapter.id),
                  )
              ? c.chosen
              : c.chosen.withValues(alpha: 0),
          child: Material(
            type: MaterialType.transparency,
            child: Semantics(
              selected: selected,
              value: [
                switch ((manga.itemType, isRead)) {
                  (_, true) when isAudioTitle(manga) => l10n.heard_count,
                  (_, false) when isAudioTitle(manga) => l10n.unheard,
                  (ItemType.anime, true) => l10n.watched_count,
                  (ItemType.anime, false) => l10n.unwatched,
                  (_, true) => l10n.read_count,
                  (_, false) => l10n.unread,
                },
                if (marked && (chapter.isBookmarked ?? false)) l10n.bookmarked,
              ].join(', '),
              child: InkWell(
                onTap: () async => _handleInteraction(ref, context: context),
                onLongPress: () => _handleInteraction(ref, held: true),
                onSecondaryTap: () => _handleInteraction(ref),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start:
                        ShioriSpace.s16 *
                        (1 +
                            (chapter.depth ?? 0).clamp(0, 4) +
                            (under ? 1 : 0)),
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
                          wide: wide,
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
                                if (marked && chapter.isBookmarked!)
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
                                chapter.description != null && part == null
                                    ? Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            _buildTitle(
                                              title,
                                              context,
                                              isRead: isRead,
                                              here: line != null,
                                            ),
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
                                        child: _buildTitle(
                                          title,
                                          context,
                                          isRead: isRead,
                                          here: line != null,
                                        ),
                                      ),
                              ],
                            ),
                            if (told) ...[
                              const SizedBox(height: 2),
                              _secondLine(
                                context,
                                marks,
                                meta,
                                keepProgress: named != null,
                                color: metaColor,
                              ),
                            ],
                            if (line != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: ShioriSpace.s4,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(
                                    ShioriShape.pill,
                                  ),
                                  child: LinearProgressIndicator(
                                    value: line,
                                    minHeight: 3,
                                    backgroundColor: c.hairline,
                                    color: c.accent,
                                  ),
                                ),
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
                        // While selecting it only tells: a tap picks the row.
                        IgnorePointer(
                          ignoring: isLongPressed,
                          child: ExcludeSemantics(
                            excluding: isLongPressed,
                            child: ChapterPageDownload(chapter: chapter),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// How far into the row one is, from 0 to 1; null where one is not in it.
  double? _heardOfRow() {
    if (part case AudioPart(:final at?, :final start, :final end)) {
      final length = (end - start).inMilliseconds;
      return length <= 0 ? 0 : (at - start).inMilliseconds / length;
    }
    if (!here) return null;
    final length = int.tryParse(chapter.duration ?? '') ?? 0;
    final place = int.tryParse(chapter.lastPageRead ?? '') ?? 0;
    return length <= 0 || place <= 1000 ? null : place / length;
  }

  ({List<String> about, String? progress, List<String> more}) _partMeta(
    BuildContext context,
  ) {
    final l10n = context.l10n;
    final (:start, :end, :at, index: _, title: _, heard: _) = part!;
    return (
      about: [
        if (end > start) listeningTime(l10n, end - start),
        if (at != null && end > at)
          l10n.audio_time_left(listeningTime(l10n, end - at)),
      ],
      progress: null,
      more: const [],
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
        unawaited(_open(context));
      } else {
        selectionHaptic();
        ref.read(chaptersListStateProvider.notifier).update(chapter);
        ref.read(isLongPressedStateProvider.notifier).update(!isLongPressed);
      }
    }
  }

  /// A chapter inside a file starts there, the one where one is at one's
  /// place.
  Future<void> _open(BuildContext context) async {
    if (part case final part?) {
      tappedPlace = (chapter.id!, part.at ?? part.start);
    }
    try {
      await chapter.pushToReaderView(context, ignoreIsRead: true);
    } finally {
      // Taken by the player this opened, or by none, never by a later one.
      if (part != null) tappedPlace = null;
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
  Widget _buildTitle(
    String text,
    BuildContext context, {
    required bool isRead,
    required bool here,
  }) {
    final tokens = context.shiori;
    return Text(
      text,
      style: tokens.text.row.copyWith(
        color: isRead ? tokens.color.fgMuted : tokens.color.fg,
        fontWeight: here ? FontWeight.w700 : null,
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
