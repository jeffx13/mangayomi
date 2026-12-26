import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/history/history_entry.dart';
import 'package:mangayomi/modules/reader_common/providers/chapter_display.dart';
import 'package:mangayomi/modules/widgets/chapter_range_chips.dart';
import 'package:mangayomi/modules/widgets/side_panel.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/services/episode_match.dart';
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/date.dart';
import 'package:mangayomi/utils/utils.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// What a row of the chapter list shows to fetch its chapter. The router sets
/// it: this folder may import none of the features.
Widget Function(Chapter chapter)? chapterDownloadButton;

Widget btnToShowChapterListDialog(
  BuildContext context,
  String title,
  Chapter chapter, {
  void Function(bool)? onChanged,
  Color? iconColor,
}) {
  return IconButton(
    tooltip: title,
    onPressed: () async {
      onChanged?.call(false);
      await showChapterListPanel(context, title: title, chapter: chapter);
      onChanged?.call(true);
    },
    icon: Icon(Symbols.format_list_numbered_rounded, color: iconColor),
  );
}

/// The chapters or episodes of [chapter]'s series, opened over the reader or
/// the player without hiding it.
Future<void> showChapterListPanel(
  BuildContext context, {
  required String title,
  required Chapter chapter,
  ReaderPlace? here,
  ValueChanged<Chapter>? onPick,
}) => showReaderPanel(
  context,
  title: title,
  child: ChapterListWidget(chapter: chapter, here: here, onPick: onPick),
);

/// The page a reader is at, counted from 1, of how many the chapter has.
typedef ReaderPlace = ({int page, int of});

/// A side panel on a wide screen, so a video plays beside it, else a sheet.
Future<void> showReaderPanel(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  final size = MediaQuery.sizeOf(context);
  if (size.width <= size.height) {
    return showShioriSheet<void>(
      context,
      title: title,
      maxHeightFactor: 0.8,
      scrollable: false,
      builder: (_) => child,
    );
  }
  return showSidePanel(
    context,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            ShioriSpace.s16,
            ShioriSpace.s8,
            ShioriSpace.s4,
            ShioriSpace.s4,
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: context.shiori.text.section.copyWith(
                      color: context.shiori.color.fg,
                    ),
                  ),
                ),
              ),
              const SidePanelCloseButton(),
            ],
          ),
        ),
        Expanded(child: child),
      ],
    ),
  );
}

class ChapterListWidget extends StatefulWidget {
  final Chapter chapter;

  /// Said on [chapter]'s row; without it, what was saved.
  final ReaderPlace? here;

  /// Takes the chapter picked, where it is not opened on a page of its own.
  final ValueChanged<Chapter>? onPick;

  const ChapterListWidget({
    super.key,
    required this.chapter,
    this.here,
    this.onPick,
  });

  @override
  State<ChapterListWidget> createState() => _ChapterListWidgetState();
}

class _ChapterListWidgetState extends State<ChapterListWidget> {
  final controller = ScrollController();
  final _listController = ListController();
  late final chapterList = () {
    final manga = widget.chapter.manga.value!;
    // As stored now: the reader's copies date from when it opened, before the
    // progress it has made since.
    manga.chapters.loadSync();
    return manga.getSortedFilteredChapters(current: widget.chapter);
  }();

  /// Whether a row can fetch its chapter, as on the title's page: not on a TV,
  /// a title of one's own or one whose source is missing.
  late final canDownload = () {
    final manga = widget.chapter.manga.value!;
    return !isTv &&
        !(manga.isLocalArchive ?? false) &&
        getSource(
              manga.lang!,
              manga.source!,
              manga.sourceId,
              installedOnly: true,
            ) !=
            null;
  }();
  late final currentChapIndex = chapterList.indexWhere(
    (c) => c.id == widget.chapter.id,
  );
  late final ranges = () {
    final manga = widget.chapter.manga.value!;
    return chapterRanges(
      manga.name ?? '',
      chapterList,
      ascending: chapterSortOf(
        settingsRepository.current,
        manga.id,
        manga.itemType,
      ).reverse!,
    );
  }();

  @override
  void initState() {
    super.initState();
    _jumpTo();
  }

  @override
  void dispose() {
    _listController.dispose();
    controller.dispose();
    super.dispose();
  }

  // Scrolled by the list's controller: rows of unequal height defeat arithmetic.
  Future<void> _jumpTo() async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || currentChapIndex < 0) return;
    _listController.jumpToItem(
      index: currentChapIndex,
      scrollController: controller,
      alignment: 0.3,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (ranges.isEmpty) return _list(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChapterRangeChips(
          ranges: ranges,
          onSelected: (start) => _listController.jumpToItem(
            index: start,
            scrollController: controller,
            alignment: 0,
          ),
        ),
        Flexible(child: _list(context)),
      ],
    );
  }

  Widget _list(BuildContext context) {
    return Scrollbar(
      interactive: true,
      // iOS draws its own, thin until it is held.
      thickness: isIOS ? null : 8,
      radius: const Radius.circular(ShioriShape.card),
      controller: controller,
      child: CustomScrollView(
        controller: controller,
        // A short list takes its own height rather than the sheet's whole;
        // a long one stays lazy, and fills it.
        shrinkWrap: chapterList.length <= 20,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.paddingOf(context).bottom,
            ),
            sliver: SuperSliverList.builder(
              listController: _listController,
              itemCount: chapterList.length,
              itemBuilder: (context, index) {
                final chapter = chapterList[index];
                final currentChap =
                    currentChapIndex >= 0 &&
                    chapter == chapterList[currentChapIndex];
                return ChapterListTile(
                  chapter: chapter,
                  currentChap: currentChap,
                  download: canDownload,
                  here: currentChap ? widget.here : null,
                  onPick: widget.onPick,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ChapterListTile extends StatefulWidget {
  final Chapter chapter;
  final bool currentChap;

  /// Whether the row has the chapter's download state and button.
  final bool download;

  final ReaderPlace? here;

  const ChapterListTile({
    super.key,
    required this.chapter,
    required this.currentChap,
    this.download = false,
    this.here,
    this.onPick,
  });

  final ValueChanged<Chapter>? onPick;

  @override
  State<ChapterListTile> createState() => _ChapterListTileState();
}

class _ChapterListTileState extends State<ChapterListTile> {
  late final chapter = widget.chapter;
  late bool isBookmarked = chapter.isBookmarked!;

  /// How far one got: in the open chapter the page read, else in an
  /// unfinished one, or null.
  String? _progress(BuildContext context) {
    final l10n = context.l10n;
    if (widget.here case final here?) return l10n.page_of(here.page, here.of);
    final saved = chapter.lastPageRead ?? '';
    if (chapter.isRead! || saved.isEmpty || saved == '1') return null;
    final kind = chapter.manga.value!.itemType;
    if (kind == ItemType.anime) {
      return historyProgress(kind, chapter, l10n);
    }
    if (kind != ItemType.manga) {
      return l10n.page(
        '${((double.tryParse(saved) ?? 0) * 100).toStringAsFixed(0)}%',
      );
    }
    final page = int.tryParse(saved), count = chapter.pageCount;
    return page != null && count != null && count >= page
        ? l10n.page_of(page, count)
        : l10n.page(saved);
  }

  void _open() {
    if (widget.currentChap) return;
    Navigator.pop(context);
    if (widget.onPick case final pick?) return pick(chapter);
    ReaderChapterNavigation.markNavigatingToChapter();
    pushReplacementMangaReaderView(context: context, chapter: chapter);
  }

  Widget _bookmark(ShioriColors c) => IconButton(
    tooltip: isBookmarked
        ? context.l10n.remove_bookmark
        : context.l10n.bookmark,
    onPressed: () {
      setState(() => isBookmarked = !isBookmarked);
      chapter.isBookmarked = isBookmarked;
      chapterRepository.setBookmarked(chapter.id!, isBookmarked);
    },
    icon: Icon(
      Symbols.bookmark_rounded,
      fill: isBookmarked ? 1 : 0,
      color: isBookmarked ? c.accentInk : c.fgMuted,
    ),
  );

  /// A bar, the name and under it the place, date and group, then bookmark
  /// and download; the open chapter is filled over the whole width.
  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final isRead = chapter.isRead!;
    if (isPictured(chapter.manga.value!)) {
      return Consumer(builder: (context, ref, _) => _episode(context, ref));
    }
    final current = widget.currentChap;
    final manga = chapter.manga.value!;
    return Semantics(
      selected: current,
      child: Material(
        color: current ? c.chosen : Colors.transparent,
        child: InkWell(
          onTap: _open,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ShioriSpace.s16,
              2,
              ShioriSpace.s4,
              2,
            ),
            child: Row(
              children: [
                Container(
                  width: 3,
                  height: 36,
                  margin: const EdgeInsetsDirectional.only(
                    end: ShioriSpace.s12,
                  ),
                  decoration: BoxDecoration(
                    color: isRead ? c.hairline : c.accent,
                    borderRadius: BorderRadius.circular(ShioriShape.badge),
                  ),
                ),
                Expanded(
                  child: Consumer(
                    builder: (context, ref, _) {
                      // Named as in the series' own list: by its title, or
                      // by its number when the series is set to.
                      final name = chapterDisplayName(
                        chapter,
                        manga,
                        context.l10n,
                        byNumber: ref.watch(
                          chapterNumberDisplayProvider.select(
                            (ids) => ids.contains(manga.id),
                          ),
                        ),
                        web: ref.episodeDetail(manga, chapter),
                      );
                      final released = (manga.isLocalArchive ?? false)
                          ? null
                          : ref.released(manga, chapter);
                      final about = [
                        ?_progress(context),
                        if (released != null)
                          dateFormat('$released', ref: ref, context: context),
                        if (chapter.scanlator?.isNotEmpty ?? false)
                          chapter.scanlator!,
                      ].join(' · ');
                      return Padding(
                        // Lost in the height of the buttons beside one line,
                        // room of its own for a name of two.
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              name,
                              style: tokens.text.row.copyWith(
                                fontWeight: current
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: isRead && !current ? c.fgMuted : c.fg,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                            ),
                            if (about.isNotEmpty)
                              Text(
                                about,
                                style: tokens.caption,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 2,
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: ShioriSpace.s8),
                _bookmark(c),
                if (widget.download) ?chapterDownloadButton?.call(chapter),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bar, picture, name, number, date and time left, bookmark and download;
  /// the one that plays is filled over the whole width.
  Widget _episode(BuildContext context, WidgetRef ref) {
    final tokens = context.shiori;
    final c = tokens.color;
    final l10n = context.l10n;
    final manga = chapter.manga.value!;
    final isRead = chapter.isRead!;
    final playing = widget.currentChap;
    final web = ref.episodeDetail(manga, chapter);
    final said = ref.watch(
      chapterFactsProvider(manga.id!)
          .select((facts) => facts.bangumi[chapter.id]?.name),
    );
    final byNumber = ref.watch(
      chapterNumberDisplayProvider.select((ids) => ids.contains(manga.id)),
    );
    final (_, number) = ChapterRecognition().seasonAndNumberOf(
      manga.name ?? '',
      chapter,
    );
    final numbered = number == null || number < 0
        ? null
        : numberedChapter(manga, number, l10n);
    final name = byNumber && numbered != null
        ? null
        : isBareEpisodeName(manga.name ?? '', chapter.name ?? '')
        ? web?.web.titleFor(l10n.localeName) ??
              bangumiEpisodeName(
                manga.name ?? '',
                chapter,
                web,
                said,
                l10n.localeName,
              )
        : chapter.name;
    final first = name ?? numbered ?? nameOfChapter(chapter, manga, l10n);
    final released = (manga.isLocalArchive ?? false)
        ? null
        : ref.released(manga, chapter);
    final about = [
      if (released != null) dateFormat('$released', ref: ref, context: context),
      // "8 min left" goes to the next line whole.
      if (!isRead)
        ?historyProgress(
          ItemType.anime,
          chapter,
          l10n,
        )?.replaceAll(' ', '\u00a0'),
      if (chapter.scanlator?.isNotEmpty ?? false) chapter.scanlator!,
    ].join(' · ');
    final at = int.tryParse(chapter.lastPageRead ?? '') ?? 0;
    final length = int.tryParse(chapter.duration ?? '') ?? 0;
    final blurred =
        !isRead && !playing && ref.watch(blurUnwatchedPicturesStateProvider);
    return Semantics(
      selected: playing,
      value: isRead ? l10n.watched_count : l10n.unwatched,
      child: Material(
        color: playing ? c.chosen : Colors.transparent,
        child: InkWell(
          onTap: _open,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ShioriSpace.s16,
              ShioriSpace.s8,
              ShioriSpace.s4,
              ShioriSpace.s8,
            ),
            child: LayoutBuilder(
              builder: (context, box) {
                // Smaller on a narrow phone, to leave the words their room.
                final width = math.min(96.0, box.maxWidth * 0.25);
                final height = width * 9 / 16;
                return Row(
                  children: [
                    Container(
                      width: 3,
                      height: height,
                      margin: const EdgeInsetsDirectional.only(
                        end: ShioriSpace.s8,
                      ),
                      decoration: BoxDecoration(
                        color: isRead ? c.hairline : c.accent,
                        borderRadius: BorderRadius.circular(ShioriShape.pill),
                      ),
                    ),
                    _EpisodePicture(
                      url: episodePicture(chapter, manga, web).url,
                      number: number == null || number < 0
                          ? null
                          : '$number'.replaceFirst(RegExp(r'\.0$'), ''),
                      width: width,
                      height: height,
                      blurred: blurred,
                      dimmed: isRead && !playing,
                      playing: playing,
                      progress: !isRead && at > 0 && length > at
                          ? at / length
                          : null,
                    ),
                    const SizedBox(width: ShioriSpace.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            first,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.text.row.copyWith(
                              color: isRead && !playing ? c.fgMuted : c.fg,
                              fontWeight: playing
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                          if (name != null && numbered != null)
                            Text(numbered, style: tokens.caption),
                          if (about.isNotEmpty)
                            Text(
                              about,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.caption,
                            ),
                        ],
                      ),
                    ),
                    _bookmark(c),
                    if (widget.download) ?chapterDownloadButton?.call(chapter),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Whether a title's list shows its chapters as episodes with pictures: a
/// video's, not an audiobook's.
bool isPictured(Manga manga) =>
    manga.itemType == ItemType.anime && !isAudioTitle(manga);

/// An episode's picture, a quiet place with its number where there is none.
class _EpisodePicture extends StatelessWidget {
  const _EpisodePicture({
    required this.url,
    required this.number,
    required this.width,
    required this.height,
    required this.blurred,
    required this.dimmed,
    required this.playing,
    required this.progress,
  });

  final String? url;
  final String? number;
  final double width, height;
  final bool blurred, dimmed, playing;

  /// How much of it was watched, where that is part of it.
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final none = Center(
      child: Text(
        number ?? '',
        maxLines: 1,
        style: tokens.text.section.copyWith(color: c.fgMuted),
      ),
    );
    Widget picture = url == null
        ? none
        : Image(
            image: coverProvider(toImgUrl(url!)),
            fit: BoxFit.cover,
            excludeFromSemantics: true,
            errorBuilder: (_, _, _) => none,
          );
    if (blurred && url != null) {
      picture = ImageFiltered(
        // Without the clamp the edges fade into the row.
        imageFilter: ImageFilter.blur(
          sigmaX: 8,
          sigmaY: 8,
          tileMode: TileMode.clamp,
        ),
        child: picture,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(ShioriShape.cover),
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: c.ink2),
            picture,
            if (dimmed) ColoredBox(color: c.ink1.withValues(alpha: 0.5)),
            if (playing)
              const Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: ShioriScrim.underText,
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(ShioriSpace.s4),
                    child: Icon(
                      Symbols.equalizer_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            if (progress case final progress?)
              Positioned(
                left: ShioriSpace.s4,
                right: ShioriSpace.s4,
                bottom: ShioriSpace.s4,
                child: ShioriProgressBar(value: progress, height: 3),
              ),
          ],
        ),
      ),
    );
  }
}
