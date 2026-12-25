import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/title/widgets/chapter_list_head.dart';
import 'package:mangayomi/modules/title/widgets/chapter_selection_bar.dart';
import 'package:mangayomi/modules/title/widgets/chapter_selection_reset_scope.dart';
import 'package:mangayomi/modules/widgets/chapter_range_chips.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/detail_overflow_actions.dart';
import 'package:mangayomi/modules/title/providers/isar_providers.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/tv/tv_anime_detail_view.dart';
import 'package:mangayomi/modules/title/widgets/chapter_filter_sort_bottom_sheet.dart';
import 'package:mangayomi/modules/title/widgets/detail_app_bar.dart';
import 'package:mangayomi/modules/title/widgets/detail_banner.dart';
import 'package:mangayomi/modules/title/widgets/local_missing_banner.dart';
import 'package:mangayomi/modules/title/widgets/manga_info_header.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/modules/title/widgets/chapter_list_tile_widget.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/modules/widgets/error_state.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/show_info_provider.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/riverpod.dart';
import 'package:super_sliver_list/super_sliver_list.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';

class MangaDetailView extends ConsumerStatefulWidget {
  final Widget titleDescription;
  final Widget action;

  final Widget? instead;
  final Manga? manga;
  final bool sourceExist;
  final Function(bool) checkForUpdate;
  final ItemType itemType;

  const MangaDetailView({
    super.key,
    required this.titleDescription,
    required this.action,
    this.instead,
    required this.sourceExist,
    required this.manga,
    required this.checkForUpdate,
    required this.itemType,
  });

  @override
  ConsumerState<MangaDetailView> createState() => _MangaDetailViewState();
}

class _MangaDetailViewState extends ConsumerState<MangaDetailView> {
  List<Chapter>? _linksFrom;

  @override
  void initState() {
    super.initState();
    _history = historyRepository
        .watchLazyByMangaId(widget.manga!.id!)
        .listen((_) => _followReading());
    // iCloud Drive may keep an unread book off the device: opening fetches it.
    final manga = widget.manga!;
    if (manga.source == 'local' &&
        manga.link != null &&
        chapterRepository.countByMangaId(manga.id) == 0) {
      unawaited(ref.read(downloadLocalTitleProvider(manga.link!).future));
    }
    // Only a title's own page asks the web about its show.
    if (manga.itemType == ItemType.anime) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          unawaited(ref.read(showInfoProvider(manga.id!).notifier).refresh());
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final covered = !(ModalRoute.isCurrentOf(context) ?? true);
    if (covered && !_covered) _readWhenCovered = _lastRead();
    _covered = covered;
    _followReading();
  }

  @override
  void dispose() {
    _history.cancel();
    _scroll.dispose();
    _listController.dispose();
    super.dispose();
  }

  final offetProvider = StateProvider(() => 0.0);

  /// Assumed until laid out.
  static const _itemExtent = 56.0;

  late final _scroll = ScrollController()..addListener(_reportOffset);

  void _reportOffset() =>
      ref.read(offetProvider.notifier).state = _scroll.offset;

  late final StreamSubscription<void> _history;
  bool _covered = false;

  /// What had been read last when a page (a reader) covered this one.
  (int?, String?)? _readWhenCovered;

  (int?, String?) _lastRead() {
    final history = historyRepository.findByMangaId(widget.manga!.id!);
    return (history?.chapterId, history?.date);
  }

  /// The page stays at its top; further down it follows to what was read if
  /// that is off screen. A reader saves late.
  void _followReading() {
    final before = _readWhenCovered;
    if (before == null || _covered || _lastRead() == before) return;
    _readWhenCovered = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _showRead());
  }

  void _showRead() {
    if (!mounted || !_listController.isAttached) return;
    final visible = _listController.visibleRange;
    if (visible == null || visible.$1 < 1) return;
    final manga = widget.manga!;
    final incognito = ref.read(incognitoModeStateProvider);
    final read = resumeChapterFor(manga, incognito: incognito);
    if (read == null) return;
    manga.chapters.loadSync();
    final chapters = manga.getSortedFilteredChapters();
    bool onScreen(int at) => at + 1 >= visible.$1 && at + 1 <= visible.$2;
    final readAt = chapters.indexWhere((c) => c.id == read.id);
    if (readAt >= 0 && onScreen(readAt)) return;
    final target = openingChapterFor(manga, incognito: incognito) ?? read;
    final at = chapters.indexWhere((c) => c.id == target.id);
    // A filter may have taken what was read off the list (Unread).
    if (at < 0 || readAt < 0 && onScreen(at)) return;
    _listController.jumpToItem(
      // The chapter before it stays in sight above.
      index: max(at, 1),
      scrollController: _scroll,
      alignment: 0,
    );
  }

  List<Chapter> _shown = const [];

  /// New chapters above keep the row at the top where it is.
  void _keepPlace(List<Chapter> chapters) {
    if (!_listController.isAttached || chapters.length <= _shown.length) return;
    // The header is item 0: while it is in sight, rows arrive under it.
    final top = _listController.visibleRange?.$1 ?? 0;
    if (top < 1 || top > _shown.length) return;
    final at = chapters.indexWhere((c) => c.id == _shown[top - 1].id);
    if (at < top) return;
    // How much of that row is above the screen.
    var above = _scroll.offset;
    for (var i = 0; i < top; i++) {
      above -= _listController.extentForIndex(i).$1;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_listController.isAttached) return;
      _listController.jumpToItem(
        index: at + 1,
        scrollController: _scroll,
        alignment: 0,
      );
      _scroll.jumpTo(_scroll.offset + above);
    });
  }

  /// Scrolls far without laying out everything in between.
  final _listController = ListController();

  void _jumpTo(List<Chapter> chapters, Chapter chapter) {
    final index = chapters.indexWhere((c) => c.id == chapter.id);
    if (index >= 0) _scrollTo(index, alignment: 0.3);
  }

  void _scrollTo(int index, {required double alignment}) {
    _listController.animateToItem(
      // The header is the list's first item.
      index: index + 1,
      scrollController: _scroll,
      alignment: alignment,
      duration: (_) => ShioriMotion.of(context, ShioriMotion.enter),
      curve: (_) => ShioriMotion.enterCurve,
    );
  }

  // Read each time: migrating from this page takes a local title to a source.
  bool get isLocalArchive => widget.manga!.isLocalArchive ?? false;

  Future<void> _onDetailOverflow(DetailAction value) =>
      handleDetailOverflowAction(
        value: value,
        context: context,
        ref: ref,
        manga: widget.manga!,
        isLocalArchive: isLocalArchive,
        checkForUpdate: widget.checkForUpdate,
      );

  @override
  Widget build(BuildContext context) {
    if (isTv && widget.itemType == ItemType.anime) {
      return TvAnimeDetailView(manga: widget.manga!);
    }
    // Watched so that the list rebuilds with them.
    ref.watch(scanlatorsFilterStateProvider(widget.manga!));
    ref.watch(sortChapterStateProvider(mangaId: widget.manga!.id!));
    ref.watch(chapterFilterUnreadStateProvider(mangaId: widget.manga!.id!));
    ref.watch(chapterFilterBookmarkedStateProvider(mangaId: widget.manga!.id!));
    ref.watch(chapterFilterDownloadedStateProvider(mangaId: widget.manga!.id!));
    final chapters = ref.watch(
      getChaptersStreamProvider(mangaId: widget.manga!.id!),
    );
    return ChapterSelectionResetScope(
      child: chapters.when(
        data: (fresh) {
          // The links load once: take each fresh list the stream brings.
          if (!identical(fresh, _linksFrom)) {
            _linksFrom = fresh;
            widget.manga!.chapters.loadSync();
          }
          List<Chapter> chapters = widget.manga!.getSortedFilteredChapters();
          return _buildWidget(chapters: chapters);
        },
        error: (Object error, StackTrace stackTrace) {
          return ErrorState(detail: error);
        },
        loading: () {
          return _buildWidget(
            chapters: widget.manga!.getSortedFilteredChapters(),
          );
        },
      ),
    );
  }

  // The container outlives the page, which may be left while this runs.
  Future<void> _download(BuildContext context, List<Chapter> chapters) =>
      queueDownloads(
        ProviderScope.containerOf(context, listen: false),
        chapters,
      );

  Widget _buildWidget({required List<Chapter> chapters}) {
    _keepPlace(chapters);
    _shown = chapters;
    final incognito = ref.watch(incognitoModeStateProvider);
    final blur =
        widget.itemType == ItemType.anime &&
        ref.watch(blurUnwatchedPicturesStateProvider);
    // The episode to watch next is never blurred.
    final next = !blur
        ? null
        : openingChapterFor(
                widget.manga!,
                incognito: incognito,
                unreadOnly: true,
              ) ??
              firstUnreadChapterFor(widget.manga!);
    final ranges = chapterRanges(
      widget.manga!.name ?? '',
      chapters,
      ascending: ref
          .read(sortChapterStateProvider(mangaId: widget.manga!.id!))
          .reverse!,
    );
    Widget head(Widget? instead) => ChapterListHead(
      manga: widget.manga!,
      chapters: chapters,
      isLocalArchive: isLocalArchive,
      sourceExist: widget.sourceExist,
      ranges: ranges,
      // Right above the list they narrow and jump through.
      onRange: (start) => _scrollTo(start, alignment: 0),
      onJumpTo: (chapter) => _jumpTo(chapters, chapter),
      onSort: _showDraggableMenu,
      instead: instead,
    );
    final info = MangaInfoHeader(
      manga: widget.manga!,
      isLocalArchive: isLocalArchive,
      titleDescription: widget.titleDescription,
      action: widget.action,
    );
    // While there is no chapter at all, a load or its failure stands there.
    final instead = widget.manga!.chapters.isEmpty ? widget.instead : null;
    final page = Stack(
      children: [
        DetailBanner(manga: widget.manga!, offsetProvider: offetProvider),
        Scaffold(
          backgroundColor: Colors.transparent,
          extendBodyBehindAppBar: true,
          appBar: DetailAppBar(
            manga: widget.manga!,
            itemType: widget.itemType,
            isLocalArchive: isLocalArchive,
            chapters: chapters,
            offsetProvider: offetProvider,
            onDownload: _download,
            onOverflowAction: _onDetailOverflow,
          ),
          body: SafeArea(
            child: Row(
              children: [
                if (context.isTablet)
                  SizedBox(
                    width: context.width(0.5),
                    height: context.height(1),
                    child: SingleChildScrollView(child: info),
                  ),
                Expanded(
                  child: Scrollbar(
                    interactive: true,
                    // iOS draws its own, thin until it is held.
                    thickness: isIOS ? null : 12,
                    radius: const Radius.circular(ShioriShape.card),
                    controller: _scroll,
                    child: CustomScrollView(
                      controller: _scroll,
                      // A title with few chapters is pulled like any other.
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.only(bottom: 60),
                          sliver: SuperSliverList.builder(
                            listController: _listController,
                            extentEstimation: (_, _) => _itemExtent,
                            itemCount: chapters.length + 1,
                            itemBuilder: (context, index) {
                              int finalIndex = index - 1;
                              if (index == 0) {
                                final top = Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!context.isTablet) info,
                                    head(instead),
                                    if (isLocalArchive)
                                      LocalMissingBanner(manga: widget.manga!),
                                  ],
                                );
                                // The cover flies here only while on screen.
                                return Consumer(
                                  builder: (context, ref, child) => HeroMode(
                                    enabled: ref.watch(
                                      offetProvider.select((v) => v < 100),
                                    ),
                                    child: child!,
                                  ),
                                  child: top,
                                );
                              }
                              return ChapterListTileWidget(
                                chapter: chapters[finalIndex],
                                manga: widget.manga!,
                                allChapters: chapters,
                                sourceExist: widget.sourceExist,
                                spoiler:
                                    blur && chapters[finalIndex].id != next?.id,
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: ChapterSelectionBar(
            manga: widget.manga!,
            itemType: widget.itemType,
            isLocalArchive: isLocalArchive,
            onDownload: _download,
          ),
        ),
      ],
    );
    return scrollsByClock(_scroll, page: page);
  }

  void _showDraggableMenu() {
    showChapterFilterSortBottomSheet(
      context: context,
      manga: widget.manga!,
      itemType: widget.itemType,
    );
  }
}
