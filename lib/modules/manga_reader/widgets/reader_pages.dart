import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/managers/chapter_switch.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_arrivals.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_feed.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_turner.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_layout.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_views.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_zoom.dart';
import 'package:mangayomi/modules/manga_reader/widgets/pull_past_start.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_page_content.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_page_states.dart';
import 'package:mangayomi/modules/manga_reader/words/page_words.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The pages themselves, under everything else, joined to the reader's parts.
class ReaderPages extends StatelessWidget {
  const ReaderPages({
    super.key,
    required this.at,
    required this.views,
    required this.zoom,
    required this.feed,
    required this.layout,
    required this.turner,
    required this.chapters,
    required this.arrivals,
    required this.openedChapter,
    required this.pageMode,
    required this.backgroundColor,
    required this.words,
    required this.onHold,
  });

  final PageWords words;

  /// A page was held, or clicked with the other button.
  final void Function(UChapDataPreload page) onHold;

  final ReaderPosition at;
  final ReaderViews views;
  final ReaderZoom zoom;
  final PageFeed feed;
  final ReaderLayout layout;
  final PageTurner turner;
  final ReaderChapterSwitch chapters;
  final PageArrivals arrivals;
  final Chapter openedChapter;
  final PageMode pageMode;
  final BackgroundColor backgroundColor;

  @override
  Widget build(BuildContext context) {
    final mode = at.mode.value;
    return Listener(
      // Where a held page was held.
      onPointerDown: words.pointerDown,
      // A wheel turns the page in the paged modes, on desktop; the continuous
      // ones scroll with it already.
      onPointerSignal: mode.isContinuous
          ? (_) => views.navigated()
          : isDesktop
          ? turner.onPointerSignal
          : null,
      child: PullPastStart(
        // Scrolling a strip back to its start is done in long strokes, the
        // last one often too many.
        distance: mode.isVerticalContinuous ? 200 : 72,
        onPulled: chapters.turnBack,
        child: ReaderPageRecovery(
          recover: feed.recovery.recover,
          retry: (page) => feed.recovery.retry(page, at.readIndex),
          reload: chapters.isLocal
              ? null
              : (page) => chapters.reload(page, feed.recovery.reload),
          child: ReaderPageContent(
            pages: at.pages,
            chapter: openedChapter,
            readerMode: mode,
            pageMode: pageMode,
            backgroundColor: backgroundColor,
            pagePreloadAmount: feed.preloadAmount,
            initialScrollIndex: at.currentIndex,
            currentPageViewIndex: at.shownIndex,
            isCurrentPageZoomed: zoom.isZoomed,
            listController: views.list,
            continuousScrollController: views.strip,
            extendedController: views.pager,
            pageControllerFor: zoom.pageController,
            onPageSize: feed.cutPageOfSize,
            onPageImageLoaded: views.pageLoaded,
            onWidePageLoaded: layout.widePageLoaded,
            onUserScroll: views.navigated,
            zoomHandle: zoom.strip,
            onDoublePageZoomChanged: (index, zoomed) {
              if (index == at.currentIndex) zoom.update();
            },
            onDoublePageControllerChanged: zoom.spreadController,
            onPageChanged: arrivals.turned,
            onHold: onHold,
          ),
        ),
      ),
    );
  }
}
