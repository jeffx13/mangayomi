import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/image_view_paged.dart';
import 'package:mangayomi/modules/manga_reader/image_view_webtoon.dart';
import 'package:mangayomi/modules/manga_reader/subsampling_scale_image_view/subsampling_scale_image_view.dart'
    as ssiv;
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga_reader/utils/reader_page_index_math.dart';
import 'package:mangayomi/modules/manga_reader/utils/webtoon_scroll_physics.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_ground_box.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_page_states.dart';
import 'package:mangayomi/modules/manga_reader/widgets/double_page_view.dart';
import 'package:mangayomi/modules/manga_reader/widgets/image_actions_dialog.dart';
import 'package:mangayomi/modules/manga_reader/widgets/transition_view.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/settings/reader/reader_screen.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:photo_view/photo_view.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// The pages: a strip or a PageView, as [readerMode] and [pageMode] say.
class ReaderPageContent extends ConsumerWidget {
  final List<UChapDataPreload> pages;
  final Chapter chapter;
  final ReaderMode readerMode;
  final PageMode pageMode;
  final BackgroundColor backgroundColor;
  final int pagePreloadAmount;

  // Read once, as the strip is built.
  final int initialScrollIndex;

  // Listened to: a turned page does not rebuild this widget.
  final ValueListenable<int?> currentPageViewIndex;

  final bool isCurrentPageZoomed;

  final ListController listController;
  final ScrollController continuousScrollController;
  final PageController extendedController;

  // The caller keeps them, so their listeners outlive rebuilds.
  final ssiv.SubsamplingScaleImageViewController Function(int index)
  pageControllerFor;

  /// Told the size of a page in pixels, from its file or once it is decoded;
  /// true when the page was cut in parts and is gone.
  final bool Function(UChapDataPreload page, double width, double height)
  onPageSize;
  final VoidCallback onPageImageLoaded;

  /// A page of a spread loaded wider than tall: it stands alone, and the
  /// pages after it pair anew.
  final VoidCallback onWidePageLoaded;

  /// The strip was scrolled by dragging the zoomed page past its edge.
  final VoidCallback onUserScroll;

  final void Function(int index, bool zoomed) onDoublePageZoomChanged;
  final void Function(int index, PhotoViewController controller, bool attached)
  onDoublePageControllerChanged;
  final ValueChanged<int> onPageChanged;

  const ReaderPageContent({
    super.key,
    required this.pages,
    required this.chapter,
    required this.readerMode,
    required this.pageMode,
    required this.backgroundColor,
    required this.pagePreloadAmount,
    required this.initialScrollIndex,
    required this.currentPageViewIndex,
    required this.isCurrentPageZoomed,
    required this.listController,
    required this.continuousScrollController,
    required this.extendedController,
    required this.pageControllerFor,
    required this.onPageSize,
    required this.onPageImageLoaded,
    required this.onWidePageLoaded,
    required this.onUserScroll,
    required this.onDoublePageZoomChanged,
    required this.onDoublePageControllerChanged,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool isHorizontalContinuous = readerMode.isHorizontalContinuous;
    // Locked, no double tap zooms.
    final locked = readerLock.locked.value;
    // Of the paged modes only the vertical one turns downwards.
    final scrollDirection = readerMode == ReaderMode.vertical
        ? Axis.vertical
        : Axis.horizontal;
    final horizontal = readerMode.isContinuous
        ? isHorizontalContinuous
        : scrollDirection == Axis.horizontal;
    // A horizontal view starts at the side its language is read from: in Arabic
    // it would turn against the mode.
    final reverse =
        readerMode.isRTL !=
        (horizontal && Directionality.of(context) == TextDirection.rtl);

    if (readerMode.isContinuous) {
      return ImageViewWebtoon(
        pages: pages,
        listController: listController,
        scrollController: continuousScrollController,
        scrollDirection: isHorizontalContinuous
            ? Axis.horizontal
            : Axis.vertical,
        // Small and constant: tied to pagePreloadAmount, decoded strips ran out of memory.
        minCacheExtent: isHorizontalContinuous
            ? (pagePreloadAmount.clamp(1, 3) * 1.5) * context.width(1)
            : (pagePreloadAmount.clamp(1, 3) * 1.5) * context.height(1),
        initialScrollIndex: initialScrollIndex,
        physics: const WebtoonScrollPhysics(),
        onLongPressData: (data) => ImageActionsDialog.show(
          context: context,
          data: data,
          manga: chapter.manga.value!,
        ),
        backgroundColor: backgroundColor,
        isDoublePageMode:
            pageMode == PageMode.doublePage && !isHorizontalContinuous,
        isHorizontalContinuous: isHorizontalContinuous,
        readerMode: readerMode,
        webtoonSidePadding: ref.watch(webtoonSidePaddingStateProvider),
        showPageGaps: ref.watch(showPageGapsStateProvider),
        reverse: reverse,
        zoomOutDisabled: ref.watch(webtoonDisableZoomOutStateProvider),
        doubleTapZoomEnabled:
            ref.watch(webtoonDoubleTapZoomEnabledStateProvider) && !locked,
        onPageSize: onPageSize,
        onPageImageLoaded: onPageImageLoaded,
        onWidePageLoaded: onWidePageLoaded,
        onUserScroll: onUserScroll,
      );
    }

    final spreads = pageMode == PageMode.doublePage
        ? ReaderPageIndexMath.buildSpreads(
            pages,
            singleFirst: ref.watch(doublePageSingleFirstPageStateProvider),
          )
        : null;
    return TweenAnimationBuilder<Color?>(
      tween: ColorTween(end: getBackgroundColor(backgroundColor)),
      duration: ShioriMotion.enter,
      builder: (context, animColor, animChild) {
        return Material(
          color: animColor,
          shadowColor: animColor,
          child: animChild,
        );
      },
      child: spreads != null
          ? PageView.builder(
              // Builds the spread on either side too, so it decodes while this
              // one is read, as single pages do below.
              allowImplicitScrolling: true,
              controller: extendedController,
              scrollDirection: scrollDirection,
              reverse: reverse,
              // Zoomed too: the spread keeps the drags that still move it,
              // and one from its edge turns the page.
              physics: const ClampingScrollPhysics(),
              itemBuilder: (context, index) {
                final DoublePageSpread(
                  firstIndex: index1,
                  secondIndex: index2,
                ) = spreads[index];
                final List<UChapDataPreload?> pageList = [
                  pages[index1],
                  if (index2 != null) pages[index2],
                ];
                // The first page read gives the spread its ground.
                return PageGroundBox(
                  key: ValueKey('spread_${index}_${index1}_$index2'),
                  page: pages[index1],
                  child: DoublePageView.paged(
                    pages: readerMode.isRTL
                        ? pageList.reversed.toList()
                        : pageList,
                    backgroundColor: backgroundColor,
                    scrollDirection: scrollDirection,
                    onZoomChanged: (zoomed) {
                      onDoublePageZoomChanged(index, zoomed);
                    },
                    onControllerChanged: (controller, attached) {
                      onDoublePageControllerChanged(
                        index,
                        controller,
                        attached,
                      );
                    },
                    onWidePageLoaded: onWidePageLoaded,
                    doubleTapZoomEnabled: !locked,
                    onLongPressData: (datas) {
                      ImageActionsDialog.show(
                        context: context,
                        data: datas,
                        manga: chapter.manga.value!,
                      );
                    },
                  ),
                );
              },
              itemCount: spreads.length,
              onPageChanged: onPageChanged,
            )
          : PageView.builder(
              // The page on either side too: built only as it slid in, each showed a ring.
              allowImplicitScrolling: true,
              controller: extendedController,
              scrollDirection: scrollDirection,
              reverse: reverse,
              // A zoomed page moves the view itself once a drag leaves its
              // edge, and the view then stops at its ends as it does unzoomed.
              physics: isCurrentPageZoomed
                  ? const NeverScrollableScrollPhysics(
                      parent: ClampingScrollPhysics(),
                    )
                  : const ClampingScrollPhysics(),
              itemBuilder: (BuildContext context, int index) {
                final page = pages[index];
                return ValueListenableBuilder(
                  key: ValueKey('paged-${page.widgetKey}'),
                  valueListenable: currentPageViewIndex,
                  builder: (context, shown, _) => ReaderPagedItem(
                    page: page,
                    chapter: chapter,
                    pageController: extendedController,
                    controller: pageControllerFor(index),
                    isVisible: index == shown,
                    backgroundColor: backgroundColor,
                    onPageSize: onPageSize,
                    doubleTapZoomEnabled: !locked,
                  ),
                );
              },
              itemCount: pages.length,
              onPageChanged: onPageChanged,
            ),
    );
  }
}

/// A page of the single-page PageView.
class ReaderPagedItem extends StatelessWidget {
  final UChapDataPreload page;
  final Chapter chapter;
  final PageController pageController;
  final ssiv.SubsamplingScaleImageViewController controller;
  final bool isVisible;
  final BackgroundColor backgroundColor;
  final bool Function(UChapDataPreload page, double width, double height)
  onPageSize;
  final bool doubleTapZoomEnabled;

  const ReaderPagedItem({
    super.key,
    required this.page,
    required this.chapter,
    required this.pageController,
    required this.controller,
    required this.isVisible,
    required this.backgroundColor,
    required this.onPageSize,
    this.doubleTapZoomEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (page.isTransitionPage) return TransitionView(data: page);

    return PageGroundBox(page: page, child: _image(context));
  }

  Widget _image(BuildContext context) {
    return ImageViewPaged(
      data: page,
      pageController: pageController,
      controller: controller,
      isVisible: isVisible,
      doubleTapZoomEnabled: doubleTapZoomEnabled,
      onImageLoaded: (width, height) =>
          onPageSize(page, width.toDouble(), height.toDouble()),
      loadStateChanged: (state) {
        if (state.loadState == ssiv.LoadState.loading) {
          final ImageChunkEvent? loadingProgress = state.loadingProgress;
          final double progress = loadingProgress?.expectedTotalBytes != null
              ? loadingProgress!.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
              : 0;
          return SizedBox(
            height: context.height(0.8),
            child: ReaderPageLoading(progress: progress),
          );
        }
        if (state.loadState == ssiv.LoadState.completed) {
          return null;
        }
        if (state.loadState == ssiv.LoadState.failed) {
          return SizedBox(
            height: context.height(0.8),
            child: ReaderPageError(page: page, onRetry: state.reLoadImage),
          );
        }
        return const SizedBox.shrink();
      },
      onLongPressData: (datas) => ImageActionsDialog.show(
        context: context,
        data: datas,
        manga: chapter.manga.value!,
      ),
    );
  }
}
