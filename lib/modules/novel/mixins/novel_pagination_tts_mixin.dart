import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/novel/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/modules/novel/utils/novel_paginator.dart';
import 'package:mangayomi/modules/novel/utils/novel_progress.dart';
import 'package:mangayomi/modules/novel/widgets/novel_html_content.dart';
import 'package:mangayomi/src/rust/api/epub.dart';
import 'package:shiori/shiori.dart';

/// Encapsulates discrete-page/double-page spread pagination caching,
/// mode-transition progress preservation, and Text-to-Speech (TTS)
/// synchronization for the Novel Reader.
mixin NovelPaginationAndTtsMixin<T extends ConsumerStatefulWidget>
    on ConsumerState<T> {
  // ── Host State Contract ───────────────────────────────────────────────────
  Chapter get chapter;
  EpubNovel? get epubBook;
  Map<String, String>? get imageHeaders;
  NovelReaderController get readerController;
  ScrollController get scrollController;
  StreamController<double> get rebuildDetail;
  double get offset;
  set offset(double value);
  double get maxOffset;
  set maxOffset(double value);
  bool get scrolled;
  set scrolled(bool value);
  bool get scrollRestoreScheduled;
  set scrollRestoreScheduled(bool value);

  /// Where the section opens when reached by reading straight on.
  double? get openAt;

  /// The height of the page after a continuous chapter's text, which doesn't
  /// count toward how far it's read.
  double endPageExtent = 0;

  /// How far the text itself scrolls, without the page after it.
  double get textScrollExtent => scrollController.hasClients
      ? math.max(0, scrollController.position.maxScrollExtent - endPageExtent)
      : 0;

  // ── Pagination State ──────────────────────────────────────────────────────
  PageMode? lastEffectivePageMode;
  ReaderMode? lastReaderMode;
  late final PageController spreadController = PageController();
  int currentSpreadIndex = 0;

  /// While the page slider is dragged, pages crossed are not progress.
  bool pageScrubbing = false;
  NovelPaginationResult? cachedPagination;
  String? _cachedPaginationHtml;
  double? _cachedPaginationWidth;
  double? _cachedPaginationHeight;
  int? _cachedPaginationFontSize;
  double? _cachedPaginationLineHeight;
  int? _cachedPaginationPadding;
  String? _cachedPaginationFontFamily;
  bool? _cachedPaginationRemoveExtraSpacing;
  TextAlign? _cachedPaginationTextAlign;

  // ── TTS State ─────────────────────────────────────────────────────────────
  bool get ttsSupported => !Platform.isLinux;
  bool showTts = false;
  String? currentHtmlContent;

  /// How long the current chapter takes to read, worked out once when its
  /// text arrives, for the time left beside the progress slider.
  double? chapterMinutes;
  final ValueNotifier<({int paragraph, int wordStart, int wordEnd})>
  ttsProgress = ValueNotifier((paragraph: -1, wordStart: -1, wordEnd: -1));
  StreamSubscription<int>? _ttsIndexSub;
  StreamSubscription<TtsState>? _ttsStateSub;
  StreamSubscription<TtsWordProgress>? _ttsWordSub;

  /// False while the voice reads a different chapter, which it moved on to in
  /// the background: its paragraphs aren't this chapter's.
  bool get readingAloudHere => true;

  void initTtsSubscriptions() {
    _ttsIndexSub = NovelTtsService.instance.paragraphIndexStream.listen((i) {
      if (!readingAloudHere) return;
      ttsProgress.value = (paragraph: i, wordStart: -1, wordEnd: -1);
      scrollToTtsParagraph(i);
      // Pages turn with the voice, one page or two at a time.
      final page = cachedPagination?.blockToPageMap[i];
      if (page != null &&
          !(lastReaderMode?.isContinuous ?? true) &&
          spreadController.hasClients) {
        final target = lastEffectivePageMode == PageMode.doublePage
            ? page ~/ 2
            : page;
        if (target != currentSpreadIndex) {
          currentSpreadIndex = target;
          spreadController.animateToPage(
            target,
            duration: ShioriMotion.enter,
            curve: Curves.easeInOut,
          );
        }
      }
    });
    _ttsStateSub = NovelTtsService.instance.stateStream.listen((s) {
      if (s == TtsState.stopped) {
        ttsProgress.value = (paragraph: -1, wordStart: -1, wordEnd: -1);
      }
    });
    _ttsWordSub = NovelTtsService.instance.wordProgressStream.listen((wp) {
      if (!readingAloudHere) return;
      ttsProgress.value = (
        paragraph: wp.paragraphIndex,
        wordStart: wp.startOffset,
        wordEnd: wp.endOffset,
      );
    });
  }

  /// Where the chapter was left, as a fraction of it.
  double get savedProgress => openAt ?? savedFraction(chapter.lastPageRead);

  void updatePaginatedOffsetBeforeDispose(ReaderMode readerMode) {
    if (!readerMode.isContinuous &&
        cachedPagination != null &&
        cachedPagination!.pageCount > 0) {
      final progress = lastEffectivePageMode == PageMode.doublePage
          ? cachedPagination!.progressForSpread(currentSpreadIndex)
          : cachedPagination!.progressForPage(currentSpreadIndex);
      offset = progress * (maxOffset > 0 ? maxOffset : 100);
      maxOffset = (maxOffset > 0 ? maxOffset : 100);
    }
  }

  /// [stopSpeech] is false when a chapter read to its end hands the voice to
  /// the next chapter's reader.
  void disposePaginationAndTts({bool stopSpeech = true}) {
    spreadController.dispose();
    _ttsIndexSub?.cancel();
    _ttsStateSub?.cancel();
    _ttsWordSub?.cancel();
    ttsProgress.dispose();
    if (stopSpeech) NovelTtsService.instance.stop();
  }

  /// The paragraph to start reading aloud from: the one at the top of the
  /// page shown, or as far into the chapter as it's scrolled.
  int paragraphOnScreen(ReaderMode readerMode) {
    final pagination = cachedPagination;
    if (!readerMode.isContinuous && pagination != null) {
      return pagination.blockAtPage(
        lastEffectivePageMode == PageMode.doublePage
            ? currentSpreadIndex * 2
            : currentSpreadIndex,
      );
    }
    if (maxOffset <= 0) return 0;
    return paragraphAtFraction(
      NovelTtsService.instance.extractParagraphs(currentHtmlContent ?? ''),
      offset / maxOffset,
    );
  }

  void scrollToTtsParagraph(int index) {
    if (!scrollController.hasClients) return;
    final maxScroll = textScrollExtent;
    final targetOffset =
        paragraphStartFraction(NovelTtsService.instance.paragraphs, index) *
        maxScroll;
    scrollController.animateTo(
      targetOffset.clamp(0.0, maxScroll),
      duration: ShioriMotion.enter,
      curve: Curves.easeInOut,
    );
  }

  void syncPaginationModeTransition({
    required PageMode effectivePageMode,
    required ReaderMode readerMode,
    required ValueNotifier<bool> autoScroll,
    required VoidCallback stopAutoScroll,
    required VoidCallback startAutoScroll,
  }) {
    final prevEffectiveMode = lastEffectivePageMode ?? effectivePageMode;
    final prevReaderMode = lastReaderMode ?? readerMode;
    if (prevEffectiveMode != effectivePageMode ||
        prevReaderMode != readerMode) {
      if (!readerMode.isContinuous) {
        autoScroll.value = false;
        stopAutoScroll();
        final double progress;
        if (prevReaderMode.isContinuous) {
          progress = maxOffset > 0 ? (offset / maxOffset).clamp(0.0, 1.0) : 0.0;
        } else if (cachedPagination != null &&
            cachedPagination!.pageCount > 0) {
          progress = prevEffectiveMode == PageMode.doublePage
              ? cachedPagination!.progressForSpread(currentSpreadIndex)
              : cachedPagination!.progressForPage(currentSpreadIndex);
        } else {
          progress = maxOffset > 0 ? (offset / maxOffset).clamp(0.0, 1.0) : 0.0;
        }
        cachedPagination = null;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (cachedPagination != null && spreadController.hasClients) {
            final targetSpread = effectivePageMode == PageMode.doublePage
                ? cachedPagination!.spreadForProgress(progress)
                : cachedPagination!.pageForProgress(progress);
            currentSpreadIndex = targetSpread;
            spreadController.jumpToPage(targetSpread);
          }
        });
      } else {
        final progress =
            cachedPagination != null && cachedPagination!.pageCount > 0
            ? (prevEffectiveMode == PageMode.doublePage
                  ? cachedPagination!.progressForSpread(currentSpreadIndex)
                  : cachedPagination!.progressForPage(currentSpreadIndex))
            : (maxOffset > 0 ? (offset / maxOffset).clamp(0.0, 1.0) : 0.0);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (scrollController.hasClients) {
            final targetOffset = progress * textScrollExtent;
            scrollController.jumpTo(targetOffset);
            if (autoScroll.value) {
              startAutoScroll();
            }
          }
        });
      }
    }
    // Set from the first build: saving the position and turning pages for the
    // voice read it, and used single pages where it was a double page.
    lastEffectivePageMode = effectivePageMode;
    lastReaderMode = readerMode;
  }

  /// The chapter's HTML with every block numbered as read-aloud counts them,
  /// which pages are cut from, so a page knows its paragraphs and
  /// highlighting one doesn't re-paginate.
  String? _numberedSource;
  String? _numbered;
  String _numberedHtml(String html) {
    if (_numberedSource != html) {
      _numberedSource = html;
      _numbered = NovelTtsService.instance.highlightHtml(html, -1).$1;
    }
    return _numbered!;
  }

  /// [htmlData] without read-aloud highlighting, which pages get as they are
  /// built; [endPage] after the last page leads to the next chapter, or is
  /// omitted when the book reads straight on.
  Widget buildPaginatedSpreadView({
    required PageMode effectivePageMode,
    required String htmlData,
    required Widget? endPage,
    required int fontSize,
    required double lineHeight,
    required int padding,
    required String? fontFamily,
    required bool removeExtraSpacing,
    required TextAlign textAlignEnum,
    required Color parsedTextColor,
    required Color parsedBackgroundColor,
    required ({int paragraph, int wordStart, int wordEnd}) tts,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDouble = effectivePageMode == PageMode.doublePage;
        final singlePageWidth = isDouble
            ? (constraints.maxWidth - 1.0) / 2
            : constraints.maxWidth;
        final pageHeight = constraints.maxHeight;

        final numberedHtml = _numberedHtml(htmlData);
        if (cachedPagination == null ||
            _cachedPaginationWidth != singlePageWidth ||
            _cachedPaginationHeight != pageHeight ||
            _cachedPaginationFontSize != fontSize ||
            _cachedPaginationLineHeight != lineHeight ||
            _cachedPaginationPadding != padding ||
            _cachedPaginationHtml != numberedHtml ||
            _cachedPaginationFontFamily != fontFamily ||
            _cachedPaginationRemoveExtraSpacing != removeExtraSpacing ||
            _cachedPaginationTextAlign != textAlignEnum) {
          // A new size or font re-paginates; keep the paragraph at the top of
          // the current page in view.
          final previous = cachedPagination;
          final keepBlock = previous != null && scrollRestoreScheduled
              ? previous.blockAtPage(
                  isDouble ? currentSpreadIndex * 2 : currentSpreadIndex,
                )
              : null;
          cachedPagination = NovelPaginator.paginate(
            htmlContent: numberedHtml,
            pageWidth: singlePageWidth,
            pageHeight: pageHeight,
            fontSize: fontSize.toDouble(),
            lineHeight: lineHeight,
            padding: padding.toDouble(),
            fontFamily: fontFamily,
            removeExtraSpacing: removeExtraSpacing,
            textAlign: textAlignEnum,
          );
          _cachedPaginationWidth = singlePageWidth;
          _cachedPaginationHeight = pageHeight;
          _cachedPaginationFontSize = fontSize;
          _cachedPaginationLineHeight = lineHeight;
          _cachedPaginationPadding = padding;
          _cachedPaginationHtml = numberedHtml;
          _cachedPaginationFontFamily = fontFamily;
          _cachedPaginationRemoveExtraSpacing = removeExtraSpacing;
          _cachedPaginationTextAlign = textAlignEnum;
          if (keepBlock != null) {
            final page = cachedPagination!.pageForBlock(keepBlock);
            final target = isDouble ? page ~/ 2 : page;
            if (target != currentSpreadIndex) {
              currentSpreadIndex = target;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && spreadController.hasClients) {
                  spreadController.jumpToPage(target);
                }
              });
            }
          }
        }

        if (!scrollRestoreScheduled) {
          scrollRestoreScheduled = true;
          final progress = savedProgress;
          final targetIndex = isDouble
              ? cachedPagination!.spreadForProgress(progress)
              : cachedPagination!.pageForProgress(progress);
          currentSpreadIndex = targetIndex;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (spreadController.hasClients) {
              spreadController.jumpToPage(targetIndex);
              scrolled = true;
            }
          });
        }

        final pagination = cachedPagination!;
        final totalCount = isDouble
            ? pagination.spreadCount
            : pagination.pageCount;
        String withTts(String page) => showTts && tts.paragraph >= 0
            ? NovelTtsService.instance.highlightNumberedHtml(
                page,
                tts.paragraph,
                wordStart: tts.wordStart,
                wordEnd: tts.wordEnd,
              )
            : page;

        return Container(
          color: parsedBackgroundColor,
          child: PageView.builder(
            controller: spreadController,
            itemCount: totalCount + (endPage == null ? 0 : 1),
            onPageChanged: (index) {
              // The end page counts as the last page.
              final int pageIndex = index.clamp(0, math.max(0, totalCount - 1));
              currentSpreadIndex = pageIndex;
              final progress = isDouble
                  ? pagination.progressForSpread(pageIndex)
                  : pagination.progressForPage(pageIndex);
              offset = progress * (maxOffset > 0 ? maxOffset : 100);
              maxOffset = (maxOffset > 0 ? maxOffset : 100);
              if (!pageScrubbing) {
                readerController.setChapterOffset(offset, maxOffset, true);
              }
              rebuildDetail.add(offset);
            },
            itemBuilder: (context, index) {
              if (index >= totalCount) return endPage!;
              if (isDouble) {
                final leftHtml = withTts(pagination.leftPageForSpread(index));
                final rightHtml = switch (pagination.rightPageForSpread(
                  index,
                )) {
                  final html? => withTts(html),
                  null => null,
                };

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ClipRect(
                        child: SingleChildScrollView(
                          physics: const NeverScrollableScrollPhysics(),
                          child: NovelHtmlContent(
                            htmlData: leftHtml,
                            fontFamily: fontFamily,
                            fontSize: fontSize,
                            lineHeight: lineHeight,
                            padding: padding,
                            textAlign: textAlignEnum,
                            removeExtraSpacing: removeExtraSpacing,
                            textColor: parsedTextColor,
                            backgroundColor: parsedBackgroundColor,
                            showTts: showTts,
                            tts: tts,
                            epubBook: epubBook,
                            imageHeaders: imageHeaders,
                          ),
                        ),
                      ),
                    ),
                    VerticalDivider(
                      width: 1,
                      thickness: 0.5,
                      color: context.shiori.color.hairline,
                    ),
                    Expanded(
                      child: rightHtml != null
                          ? ClipRect(
                              child: SingleChildScrollView(
                                physics: const NeverScrollableScrollPhysics(),
                                child: NovelHtmlContent(
                                  htmlData: rightHtml,
                                  fontFamily: fontFamily,
                                  fontSize: fontSize,
                                  lineHeight: lineHeight,
                                  padding: padding,
                                  textAlign: textAlignEnum,
                                  removeExtraSpacing: removeExtraSpacing,
                                  textColor: parsedTextColor,
                                  backgroundColor: parsedBackgroundColor,
                                  showTts: showTts,
                                  tts: tts,
                                  epubBook: epubBook,
                                  imageHeaders: imageHeaders,
                                ),
                              ),
                            )
                          : Container(color: parsedBackgroundColor),
                    ),
                  ],
                );
              } else {
                final pageHtml = withTts(pagination.pageForIndex(index));
                return ClipRect(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: NovelHtmlContent(
                      htmlData: pageHtml,
                      fontFamily: fontFamily,
                      fontSize: fontSize,
                      lineHeight: lineHeight,
                      padding: padding,
                      textAlign: textAlignEnum,
                      removeExtraSpacing: removeExtraSpacing,
                      textColor: parsedTextColor,
                      backgroundColor: parsedBackgroundColor,
                      showTts: showTts,
                      tts: tts,
                      epubBook: epubBook,
                      imageHeaders: imageHeaders,
                    ),
                  ),
                );
              }
            },
          ),
        );
      },
    );
  }
}
