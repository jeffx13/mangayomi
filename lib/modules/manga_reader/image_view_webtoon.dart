import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/manga_reader/widgets/chapter_line.dart';
import 'package:mangayomi/modules/manga_reader/widgets/double_page_view.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_ground_box.dart';
import 'package:mangayomi/modules/settings/reader/reader_screen.dart'
    show getBackgroundColor;
import 'package:mangayomi/modules/manga_reader/image_view_vertical.dart';
import 'package:mangayomi/modules/manga_reader/widgets/strip_zoom.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga_reader/widgets/place_keeping_list_view.dart';
import 'package:mangayomi/modules/manga_reader/widgets/transition_view.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/manga_reader/utils/reader_page_index_math.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// The pages as one strip, read by scrolling.
class ImageViewWebtoon extends ConsumerStatefulWidget {
  final List<UChapDataPreload> pages;
  final ListController listController;
  final ScrollController scrollController;
  final Axis scrollDirection;
  final double minCacheExtent;
  final int initialScrollIndex;
  final ScrollPhysics physics;
  final Function(UChapDataPreload data) onLongPressData;
  final BackgroundColor backgroundColor;
  final bool isDoublePageMode;
  final bool isHorizontalContinuous;
  final ReaderMode readerMode;
  final int webtoonSidePadding;
  final bool showPageGaps;
  final bool reverse;
  final bool zoomOutDisabled;
  final bool doubleTapZoomEnabled;

  /// Told the size of a page in pixels, from its file or once it is decoded;
  /// true when the page was cut in parts and is gone.
  final bool Function(UChapDataPreload page, double width, double height)
  onPageSize;
  final VoidCallback onPageImageLoaded;

  /// A page of a spread loaded wider than tall.
  final VoidCallback onWidePageLoaded;

  /// The strip was scrolled by dragging the zoomed page past its edge.
  final VoidCallback onUserScroll;

  const ImageViewWebtoon({
    super.key,
    required this.pages,
    required this.listController,
    required this.scrollController,
    required this.scrollDirection,
    required this.minCacheExtent,
    required this.initialScrollIndex,
    required this.physics,
    required this.onLongPressData,
    required this.backgroundColor,
    required this.isDoublePageMode,
    required this.isHorizontalContinuous,
    required this.readerMode,
    this.webtoonSidePadding = 0,
    this.showPageGaps = true,
    this.reverse = false,
    this.zoomOutDisabled = false,
    this.doubleTapZoomEnabled = true,
    required this.onPageSize,
    required this.onPageImageLoaded,
    required this.onWidePageLoaded,
    required this.onUserScroll,
    this.zoomHandle,
  });

  final StripZoomHandle? zoomHandle;

  @override
  ConsumerState<ImageViewWebtoon> createState() => _ImageViewWebtoonState();
}

class _ImageViewWebtoonState extends ConsumerState<ImageViewWebtoon> {
  @override
  void initState() {
    super.initState();
    if (widget.initialScrollIndex > 0) {
      void jump([int attempt = 0]) {
        if (!mounted) return;
        if (widget.listController.isAttached &&
            widget.scrollController.hasClients) {
          // Keep restoration index-based, like ScrollablePositionedList. The
          // controller accounts for reverse/RTL and estimated item extents.
          widget.listController.jumpToItem(
            index: widget.initialScrollIndex,
            scrollController: widget.scrollController,
            alignment: 0.0,
          );
          if (attempt < 5) {
            final range = widget.listController.visibleRange;
            if (range == null ||
                widget.initialScrollIndex < range.$1 ||
                widget.initialScrollIndex > range.$2) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                jump(attempt + 1);
              });
            }
          }
        } else if (attempt < 5) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            jump(attempt + 1);
          });
        }
      }

      WidgetsBinding.instance.addPostFrameCallback((_) => jump());
    }
  }

  @override
  Widget build(BuildContext context) {
    final singleFirst = ref.watch(doublePageSingleFirstPageStateProvider);
    final dualPageRotateToFit = ref.watch(dualPageRotateToFitStateProvider);
    final dualPageRotateToFitInvert = ref.watch(
      dualPageRotateToFitInvertStateProvider,
    );
    final spreads = widget.isDoublePageMode
        ? ReaderPageIndexMath.buildSpreads(
            widget.pages,
            singleFirst: singleFirst,
          )
        : null;
    final itemCount = spreads?.length ?? widget.pages.length;
    String keyOf(int index) {
      if (spreads == null) return widget.pages[index].widgetKey;
      final DoublePageSpread(:firstIndex, :secondIndex) = spreads[index];
      return [
        widget.pages[firstIndex].widgetKey,
        if (secondIndex != null) widget.pages[secondIndex].widgetKey,
      ].join('+');
    }

    late final places = {for (var i = 0; i < itemCount; i++) keyOf(i): i};

    return StripZoom(
      scrollController: widget.scrollController,
      scrollDirection: widget.scrollDirection,
      reverse: widget.reverse,
      zoomOutDisabled: widget.zoomOutDisabled,
      doubleTapZoomEnabled: widget.doubleTapZoomEnabled,
      onUserScroll: widget.onUserScroll,
      handle: widget.zoomHandle,
      child: PlaceKeepingListView.builder(
        scrollDirection: widget.scrollDirection,
        reverse: widget.reverse,
        cacheExtent: widget.minCacheExtent,
        itemCount: itemCount,
        physics: widget.physics,
        controller: widget.scrollController,
        listController: widget.listController,
        extentEstimation: _estimateExtent,
        findChildIndexCallback: (key) =>
            places[(key as ValueKey<String>).value],
        itemBuilder: (context, index) => KeyedSubtree(
          key: ValueKey(keyOf(index)),
          child: _withGap(
            last:
                index == itemCount - 1 ||
                (spreads == null && _slicedFromNext(index)),
            child: _withChapterLine(
              spreads == null ? index : spreads[index].firstIndex,
              spreads == null
                  ? _buildSinglePageItem(
                      context,
                      index,
                      dualPageRotateToFit,
                      dualPageRotateToFitInvert,
                    )
                  : _buildDoublePageItem(spreads[index]),
            ),
          ),
        ),
      ),
    );
  }

  double _estimateExtent(int? index, double crossAxisExtent) {
    if (index != null && index >= 0 && index < widget.pages.length) {
      final page = widget.pages[index];
      if (page.loadedWidth != null &&
          page.loadedHeight != null &&
          page.loadedWidth! > 0) {
        if (widget.isHorizontalContinuous) {
          return crossAxisExtent * (page.loadedWidth! / page.loadedHeight!);
        } else {
          return crossAxisExtent * (page.loadedHeight! / page.loadedWidth!);
        }
      }
    }

    double? sampleAspect;
    for (final p in widget.pages) {
      if (p.loadedWidth != null &&
          p.loadedHeight != null &&
          p.loadedWidth! > 0) {
        sampleAspect = p.loadedHeight! / p.loadedWidth!;
        break;
      }
    }

    if (widget.isHorizontalContinuous) {
      return crossAxisExtent *
          (sampleAspect != null ? (1.0 / sampleAspect) : 0.7);
    } else {
      if (sampleAspect != null) {
        return crossAxisExtent * sampleAspect;
      }
      return widget.readerMode == ReaderMode.webtoon
          ? crossAxisExtent * 2.5
          : crossAxisExtent * 1.4;
    }
  }

  /// Whether the entry at [index] and the next are slices of one picture.
  bool _slicedFromNext(int index) {
    final page = widget.pages[index], next = widget.pages[index + 1];
    // The halves of a wide page are two pages: they differ in their left edge.
    return page.srcRect != null &&
        next.srcRect?.left == page.srcRect!.left &&
        next.chapter?.id == page.chapter?.id &&
        next.index == page.index;
  }

  /// Whether the strip runs on into another chapter with the page at [at].
  bool _opensChapter(int at) {
    final page = widget.pages[at];
    final before = at > 0 ? widget.pages[at - 1] : null;
    return !page.isTransitionPage &&
        before != null &&
        !before.isTransitionPage &&
        before.chapter?.id != page.chapter?.id;
  }

  bool get _groundIsThePages =>
      widget.backgroundColor == BackgroundColor.automatic;

  double get _sidePadding => widget.isHorizontalContinuous
      ? 0
      : MediaQuery.sizeOf(context).width * widget.webtoonSidePadding / 100;

  /// [child], the entry of the page at [at], after the chapter's line where
  /// the strip runs on into another chapter there.
  Widget _withChapterLine(int at, Widget child) {
    if (!_opensChapter(at)) return child;
    final page = widget.pages[at];
    final sideways = widget.isHorizontalContinuous;
    final line = Padding(
      padding: EdgeInsets.symmetric(horizontal: _sidePadding),
      child: ValueListenableBuilder(
        valueListenable: page.ground,
        builder: (context, ground, _) {
          final own = _groundIsThePages
              ? (sideways ? ground?.color : ground?.top)
              : null;
          return ChapterLine(
            chapter: page.chapter!,
            background: own == null
                ? getBackgroundColor(widget.backgroundColor)
                : Color(own),
            asPage: own != null,
            sideways: sideways,
          );
        },
      ),
    );
    return Flex(
      direction: widget.scrollDirection,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      textDirection: sideways && widget.reverse
          ? TextDirection.rtl
          : TextDirection.ltr,
      children: [line, child],
    );
  }

  /// [child] with the gap that sets pages apart, where the mode has one.
  Widget _withGap({required bool last, required Widget child}) {
    if (last ||
        !widget.showPageGaps ||
        widget.readerMode == ReaderMode.webtoon) {
      return child;
    }
    return Padding(
      padding: widget.isHorizontalContinuous
          ? const EdgeInsets.only(right: ShioriSpace.s8)
          : const EdgeInsets.only(bottom: ShioriSpace.s8),
      child: child,
    );
  }

  Widget _buildSinglePageItem(
    BuildContext context,
    int at,
    bool dualPageRotateToFit,
    bool dualPageRotateToFitInvert,
  ) {
    final currentPage = widget.pages[at];
    if (currentPage.isTransitionPage) {
      return TransitionView(data: currentPage, inStrip: true);
    }

    int rotation = 0;
    if (dualPageRotateToFit &&
        currentPage.loadedWidth != null &&
        currentPage.loadedHeight != null &&
        currentPage.loadedWidth! > currentPage.loadedHeight!) {
      rotation = dualPageRotateToFitInvert ? 270 : 90;
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _sidePadding),
      child: ImageViewVertical(
        data: currentPage,
        onLongPressData: widget.onLongPressData,
        isHorizontal: widget.isHorizontalContinuous,
        rotation: rotation,
        onImageLoaded: (width, height) {
          widget.onPageSize(currentPage, width, height);
          widget.onPageImageLoaded();
          if (_groundIsThePages && _opensChapter(at)) {
            unawaited(
              askForGround(
                currentPage,
                cropBorders: ref.read(cropBordersStateProvider),
              ),
            );
          }
        },
        onImageSize: (width, height) =>
            widget.onPageSize(currentPage, width, height),
      ),
    );
  }

  Widget _buildDoublePageItem(DoublePageSpread spread) {
    final second = spread.secondIndex;
    return DoublePageView.vertical(
      pages: [
        widget.pages[spread.firstIndex],
        if (second != null) widget.pages[second] else null,
      ],
      backgroundColor: widget.backgroundColor,
      onLongPressData: widget.onLongPressData,
      onWidePageLoaded: widget.onWidePageLoaded,
    );
  }
}
