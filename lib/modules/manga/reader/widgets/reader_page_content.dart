import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga/reader/image_view_paged.dart';
import 'package:mangayomi/modules/manga/reader/image_view_webtoon.dart';
import 'package:mangayomi/modules/manga/reader/subsampling_scale_image_view/subsampling_scale_image_view.dart'
    as ssiv;
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/modules/manga/reader/utils/reader_page_index_math.dart';
import 'package:mangayomi/modules/manga/reader/utils/webtoon_scroll_physics.dart';
import 'package:mangayomi/modules/manga/reader/widgets/reader_page_states.dart';
import 'package:mangayomi/modules/manga/reader/widgets/double_page_view.dart';
import 'package:mangayomi/modules/manga/reader/widgets/image_actions_dialog.dart';
import 'package:mangayomi/modules/manga/reader/widgets/transition_view_paged.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/more/settings/reader/reader_screen.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:photo_view/photo_view.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

/// The reader's actual page content: the continuous (webtoon) list, or the
/// paged (single/double-page) PageView, depending on [readerMode] and
/// [pageMode]. Everything else in the reader (app bar, bottom bar, gesture
/// overlay, flash overlay...) is layered on top of this by the caller, which
/// also owns all the mutable state this widget only reads or reports back
/// through callbacks.
class ReaderPageContent extends ConsumerWidget {
  final List<UChapDataPreload> pages;
  final Chapter chapter;
  final ReaderMode readerMode;
  final PageMode pageMode;
  final BackgroundColor backgroundColor;
  final int pagePreloadAmount;

  /// Index the continuous list should open on. Read once, at construction:
  /// this is [ImageViewWebtoon.initialScrollIndex], not a live "which page is
  /// visible now" value.
  final int initialScrollIndex;

  /// The page currently shown by the paged PageView, for the single-page
  /// branch's `isVisible` check. Listened to: a turned page does not rebuild
  /// this widget.
  final ValueListenable<int?> currentPageViewIndex;

  final bool isReverseHorizontal;
  final bool isCurrentPageZoomed;

  final ListController listController;
  final ScrollController continuousScrollController;
  final PageController extendedController;
  final Axis scrollDirection;

  /// Looks up (creating if needed) the single-page zoom controller for
  /// [index]. Owned by the caller so the zoom-state listener it attaches
  /// keeps seeing the same instances across rebuilds.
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
    required this.isReverseHorizontal,
    required this.isCurrentPageZoomed,
    required this.listController,
    required this.continuousScrollController,
    required this.extendedController,
    required this.scrollDirection,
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

    if (readerMode.isContinuous) {
      return ImageViewWebtoon(
        pages: pages,
        listController: listController,
        scrollController: continuousScrollController,
        scrollDirection: isHorizontalContinuous
            ? Axis.horizontal
            : Axis.vertical,
        // Keep the *built* (decoded, in-memory) range small and constant;
        // pagePreloadAmount only drives the network prefetch in
        // _prefetchPagesInOrder. Tying this to pagePreloadAmount pinned up to
        // 20 screens of decoded pages at once (OOM on webtoons).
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
        reverse: isReverseHorizontal,
        zoomOutDisabled: ref.watch(webtoonDisableZoomOutStateProvider),
        doubleTapZoomEnabled: ref.watch(
          webtoonDoubleTapZoomEnabledStateProvider,
        ),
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
      tween: ColorTween(
        end: getBackgroundColor(backgroundColor) ?? context.shiori.color.ink0,
      ),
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
              reverse: isReverseHorizontal,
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
                return DoublePageView.paged(
                  key: ValueKey('spread_${index}_${index1}_$index2'),
                  pages: isReverseHorizontal
                      ? pageList.reversed.toList()
                      : pageList,
                  backgroundColor: backgroundColor,
                  scrollDirection: scrollDirection,
                  onZoomChanged: (zoomed) {
                    onDoublePageZoomChanged(index, zoomed);
                  },
                  onControllerChanged: (controller, attached) {
                    onDoublePageControllerChanged(index, controller, attached);
                  },
                  onWidePageLoaded: onWidePageLoaded,
                  onLongPressData: (datas) {
                    ImageActionsDialog.show(
                      context: context,
                      data: datas,
                      manga: chapter.manga.value!,
                    );
                  },
                );
              },
              itemCount: spreads.length,
              onPageChanged: onPageChanged,
            )
          : PageView.builder(
              // Builds the page on either side too. A page decodes once it is
              // built, and the prefetch only brings its file to disk: built
              // only as it slid into view, every page showed its loading
              // ring, prefetched or not.
              allowImplicitScrolling: true,
              controller: extendedController,
              scrollDirection: scrollDirection,
              reverse: isReverseHorizontal,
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
                  ),
                );
              },
              itemCount: pages.length,
              onPageChanged: onPageChanged,
            ),
    );
  }
}

/// A single page in the (non-double-page) paged PageView: a transition page,
/// or a zoomable [ImageViewPaged] with its own loading/error/retry states.
class ReaderPagedItem extends StatelessWidget {
  final UChapDataPreload page;
  final Chapter chapter;
  final PageController pageController;
  final ssiv.SubsamplingScaleImageViewController controller;
  final bool isVisible;
  final BackgroundColor backgroundColor;
  final bool Function(UChapDataPreload page, double width, double height)
  onPageSize;

  const ReaderPagedItem({
    super.key,
    required this.page,
    required this.chapter,
    required this.pageController,
    required this.controller,
    required this.isVisible,
    required this.backgroundColor,
    required this.onPageSize,
  });

  @override
  Widget build(BuildContext context) {
    if (page.isTransitionPage) return TransitionViewPaged(data: page);

    return ImageViewPaged(
      data: page,
      pageController: pageController,
      controller: controller,
      isVisible: isVisible,
      onImageLoaded: (width, height) =>
          onPageSize(page, width.toDouble(), height.toDouble()),
      loadStateChanged: (state) {
        if (state.loadState == ssiv.LoadState.loading) {
          final ImageChunkEvent? loadingProgress = state.loadingProgress;
          final double progress = loadingProgress?.expectedTotalBytes != null
              ? loadingProgress!.cumulativeBytesLoaded /
                    loadingProgress.expectedTotalBytes!
              : 0;
          return Container(
            color:
                getBackgroundColor(backgroundColor) ??
                context.shiori.color.ink0,
            height: context.height(0.8),
            child: ReaderPageLoading(progress: progress),
          );
        }
        if (state.loadState == ssiv.LoadState.completed) {
          return null; // Dessine l'image via SubsamplingScaleImageView
        }
        if (state.loadState == ssiv.LoadState.failed) {
          return Container(
            color:
                getBackgroundColor(backgroundColor) ??
                context.shiori.color.ink0,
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
