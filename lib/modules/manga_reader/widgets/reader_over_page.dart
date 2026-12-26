import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/reader_common/other_places.dart';
import 'package:mangayomi/modules/reader_common/widgets/other_place_offer.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_counter.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_chrome.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_layout.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/widgets/chapter_line.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_indicator.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_back_chip.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bottom_bar.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_slider_preview_overlay.dart';
import 'package:mangayomi/modules/reader_common/widgets/auto_scroll_button.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/modules/settings/reader/reader_screen.dart'
    show getReaderModeName;
import 'package:shiori/shiori.dart';

/// What lies above the bars: the slider's preview, the page number, the hint,
/// the way back, the auto-scroll button and the padlock.
class ReaderOverPage extends StatelessWidget {
  const ReaderOverPage({
    super.key,
    required this.at,
    required this.chrome,
    required this.counter,
    required this.layout,
    required this.betweenChapters,
    required this.chapterTitle,
    required this.fullScreen,
    required this.onUnlock,
  });

  final ReaderPosition at;
  final ReaderChrome chrome;
  final PageCounter counter;
  final ReaderLayout layout;

  /// Whether the page between two chapters is on show.
  final ValueNotifier<bool> betweenChapters;
  final String chapterTitle;
  final bool fullScreen;
  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final mode = at.mode.value;
    final totalPages = at.controller.getCachedPageLength(at.urlModel.pageUrls);
    return Stack(
      children: [
        SafeArea(
          top: false,
          bottom: false,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ReaderSliderPreviewOverlay(
                sliderPreviewIndex: counter.dragged,
                isUiVisible: chrome.barsShown,
                pages: at.pages,
                totalPages: totalPages,
                isReverseHorizontal: mode.isRTL,
                actualIndexOfChapterPage: at.indexOfPage,
                currentIndexLabel: at.pageLabel,
              ),
              RepaintBoundary(
                child: PageIndicator(
                  isUiVisible: chrome.barsShown,
                  betweenChapters: betweenChapters,
                  currentPageListenable: counter.number,
                  totalPages: totalPages,
                  formatCurrentIndex: at.pageLabel,
                ),
              ),
              // The reading mode as a chapter opens; its own name when turned into.
              Positioned(
                top:
                    ShioriSpace.s16 +
                    (fullScreen ? MediaQuery.paddingOf(context).top : 0),
                left: 0,
                right: 0,
                child: ReaderHint(
                  mode: chrome.namingChapter || at.atEnd
                      ? null
                      : getReaderModeName(mode, context),
                  chapter: chapterTitle,
                  shown: chrome.hintShown && !chrome.barsShown,
                ),
              ),
              Positioned.fill(
                key: const ValueKey('otherPlace'),
                child: ListenableBuilder(
                  listenable: Listenable.merge([
                    counter.number,
                    counter.wayBack,
                    readerLock.locked,
                  ]),
                  // Kept while locked, as a tap on it would get past the lock.
                  builder: (context, _) => Visibility(
                    visible: !readerLock.locked.value,
                    maintainState: true,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        // Above the way back while there is one.
                        padding: EdgeInsets.only(
                          bottom:
                              (chrome.barsShown
                                  ? ReaderBottomBar.heightAbove(context)
                                  : MediaQuery.viewPaddingOf(context).bottom +
                                        ShioriSpace.s48) +
                              (counter.wayBack.value == null
                                  ? 0
                                  : ShioriSpace.s48 + ShioriSpace.s8),
                        ),
                        child: OtherPlaceOffer(
                          mangaId: at.chapter.mangaId,
                          chapterId: at.chapter.id,
                          here: counter.number.value,
                          offer: (place) => mangaPlaceOffer(
                            context,
                            place,
                            chapterId: at.chapter.id,
                            shown: counter.number.value,
                            jumpTo: counter.jumpTo,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              ReaderWayBack(
                wayBack: counter.wayBack,
                dragged: counter.dragged,
                barsShown: chrome.barsShown,
                onBack: counter.goTo,
              ),
              ReaderAutoScrollButton(
                isContinuousMode: mode.isVerticalContinuous,
                isUiVisible: chrome.barsShown || readerLock.locked.value,
                autoScrollPage: layout.autoScrollPage,
                autoScroll: layout.autoScroll,
                onToggle: () {
                  layout.autoScroll.value = !layout.autoScroll.value;
                },
              ),
            ],
          ),
        ),
        ReaderPadlock(onUnlock: onUnlock),
      ],
    );
  }
}
