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
}) => showReaderPanel(
  context,
  title: title,
  child: ChapterListWidget(chapter: chapter),
);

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
  const ChapterListWidget({super.key, required this.chapter});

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
            padding:
                const EdgeInsets.all(ShioriSpace.s12) +
                EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
            sliver: SuperSliverList.builder(
              listController: _listController,
              itemCount: chapterList.length,
              itemBuilder: (context, index) {
                final chapter = chapterList[index];
                final currentChap =
                    currentChapIndex >= 0 &&
                    chapter == chapterList[currentChapIndex];
                return Padding(
                  padding: const EdgeInsets.only(bottom: ShioriSpace.s8),
                  child: ChapterListTile(
                    chapter: chapter,
                    currentChap: currentChap,
                    download: canDownload,
                  ),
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

  const ChapterListTile({
    super.key,
    required this.chapter,
    required this.currentChap,
    this.download = false,
  });

  @override
  State<ChapterListTile> createState() => _ChapterListTileState();
}

class _ChapterListTileState extends State<ChapterListTile> {
  late final chapter = widget.chapter;
  late bool isBookmarked = chapter.isBookmarked!;

  /// How far one got in an unfinished chapter, or null.
  String? _progress(BuildContext context) {
    final saved = chapter.lastPageRead ?? '';
    if (chapter.isRead! || saved.isEmpty || saved == '1') return null;
    final kind = chapter.manga.value!.itemType;
    if (kind == ItemType.anime) {
      return historyProgress(kind, chapter, context.l10n);
    }
    return context.l10n.page(
      kind == ItemType.manga
          ? saved
          : '${((double.tryParse(saved) ?? 0) * 100).toStringAsFixed(0)}%',
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final isRead = chapter.isRead!;
    final meta = tokens.caption;
    return AnimatedContainer(
      duration: ShioriMotion.of(context, ShioriMotion.standard),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: widget.currentChap
            ? c.accent.withValues(alpha: Alphas.accentTint)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(ShioriShape.card),
        border: widget.currentChap
            ? Border.all(color: c.accent, width: 1.5)
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(ShioriShape.card),
          onTap: () async {
            if (!widget.currentChap) {
              Navigator.pop(context);
              ReaderChapterNavigation.markNavigatingToChapter();
              pushReplacementMangaReaderView(
                context: context,
                chapter: chapter,
              );
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s16,
              vertical: ShioriSpace.s12,
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isRead ? c.hairline : c.accent,
                    borderRadius: BorderRadius.circular(ShioriShape.badge),
                  ),
                ),
                const SizedBox(width: ShioriSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Named as in the series' own list: by its title, or
                      // by its number when the series is set to.
                      Consumer(
                        builder: (context, ref, _) {
                          final manga = chapter.manga.value!;
                          return Text(
                            chapterDisplayName(
                              chapter,
                              manga,
                              context.l10n,
                              byNumber: ref.watch(
                                chapterNumberDisplayProvider.select(
                                  (ids) => ids.contains(manga.id),
                                ),
                              ),
                              web: ref.episodeDetail(manga, chapter),
                            ),
                            style: tokens.text.row.copyWith(
                              fontWeight: widget.currentChap
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: isRead ? c.fgMuted : c.fg,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          );
                        },
                      ),
                      const SizedBox(height: ShioriSpace.s4),
                      // Who made it goes under the date where the row has no
                      // room for both: large text, a narrow panel.
                      Wrap(
                        runSpacing: ShioriSpace.s4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (!(chapter.manga.value!.isLocalArchive ?? false))
                            Consumer(
                              builder: (context, ref, child) {
                                final released = ref.released(
                                  chapter.manga.value!,
                                  chapter,
                                );
                                final dateText = released == null
                                    ? ""
                                    : dateFormat(
                                        '$released',
                                        ref: ref,
                                        context: context,
                                      );
                                return dateText.isNotEmpty
                                    ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Symbols.access_time_rounded,
                                            fill: 1,
                                            size: 12,
                                            color: c.fgMuted,
                                          ),
                                          const SizedBox(width: ShioriSpace.s4),
                                          Text(dateText, style: meta),
                                          if (chapter.scanlator?.isNotEmpty ??
                                              false)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: ShioriSpace.s8,
                                                  ),
                                              child: Text('·', style: meta),
                                            ),
                                        ],
                                      )
                                    : const SizedBox.shrink();
                              },
                            ),
                          if (chapter.scanlator != null &&
                              chapter.scanlator!.isNotEmpty)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Symbols.group_rounded,
                                  fill: 1,
                                  size: 12,
                                  color: c.fgMuted,
                                ),
                                const SizedBox(width: ShioriSpace.s4),
                                Flexible(
                                  child: Text(
                                    chapter.scanlator!,
                                    style: meta,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      if (_progress(context) case final progress?)
                        Padding(
                          padding: const EdgeInsets.only(top: ShioriSpace.s4),
                          child: Row(
                            children: [
                              Icon(
                                Symbols.bookmark_rounded,
                                fill: 1,
                                size: 12,
                                color: c.accentInk,
                              ),
                              const SizedBox(width: ShioriSpace.s4),
                              Text(progress, style: meta.copyWith(color: c.fg)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: ShioriSpace.s12),
                if (widget.download) ?chapterDownloadButton?.call(chapter),
                IconButton(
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
