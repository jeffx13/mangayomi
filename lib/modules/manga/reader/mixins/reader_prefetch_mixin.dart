import 'dart:async';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/manga/reader/mixins/reader_memory_management.dart';
import 'package:mangayomi/modules/manga/reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/services/reader/tall_image_slices.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// Handles background chapter preloading, ordered image prefetching, and the
/// cutting of wide and tall pages for the manga reader.
mixin ReaderPrefetchMixin<T extends ConsumerStatefulWidget>
    on ConsumerState<T>, ReaderMemoryManagement {
  bool isNextChapterPreloading = false;
  int _prefetchSessionId = 0;
  bool isLastPageTransition = false;
  Timer? evictionAndPrefetchDebounce;

  int get pagePreloadAmount => ref.read(pagePreloadAmountStateProvider);

  Chapter get activeChapterForPrefetch;
  ReaderController get activeReaderControllerForPrefetch;

  /// The place in [pages] of the page read.
  int get readIndexForPrefetch;
  bool get isReverseHorizontalForPrefetch;
  bool get isDoublePageActiveForPrefetch;
  bool get isVerticalStripForPrefetch;

  /// Called once the page at [index] was cut in [parts], so the one being
  /// read can be kept in view.
  void onPageCut(int index, int parts);

  void disposePrefetchMixin() {
    evictionAndPrefetchDebounce?.cancel();
  }

  void addLastPageTransition(Chapter chap) {
    if (isLastPageTransition) return;
    try {
      if (!mounted || pageCount == 0) return;
      if (pages.last.isLastChapter ?? false) return;

      final added = addLastChapterTransition(chap);
      if (added && mounted) {
        setState(() {
          isLastPageTransition = true;
        });
      }
    } catch (e, st) {
      recordError(
        e,
        stack: st,
        source: 'reader_prefetch',
        level: LogLevel.warning,
      );
    }
  }

  /// Proactively starts loading adjacent chapters at reader init. Not for a
  /// local archive with pages to go: the next one, often a whole volume, is
  /// unpacked near the end of this one.
  void proactivePreload() {
    if ((activeChapterForPrefetch.archivePath ?? '').isNotEmpty &&
        pages.length > pagePreloadAmount) {
      return;
    }
    triggerNextChapterPreload();
  }

  /// The chapter whose next one did not load. It is asked for again as the
  /// transition page comes on screen, not at every page turned.
  int? _nextFailedAfter;
  bool _transitionShown = false;

  /// Told whether the page on show is a transition page.
  void transitionShown(bool shown) {
    if (shown == _transitionShown) return;
    _transitionShown = shown;
    if (shown) triggerNextChapterPreload(again: true);
  }

  /// Fires off next-chapter page fetching if not already in progress.
  Future<void> triggerNextChapterPreload({bool again = false}) async {
    if (isNextChapterPreloading || isLastPageTransition || !mounted) return;
    final chapter = activeChapterForPrefetch;
    if (_nextFailedAfter == chapter.id && !again) return;
    isNextChapterPreloading = true;
    Chapter? next;
    try {
      if (!activeReaderControllerForPrefetch.hasNextChapter) {
        addLastPageTransition(chapter);
        return;
      }
      next = activeReaderControllerForPrefetch.getNextChapter();
      if (isChapterLoaded(next)) return;
      final data = await ref.read(
        getChapterPagesProvider(chapter: next).future,
      );
      if (!mounted) return;
      if (data.uChapDataPreload.isEmpty) {
        _endWithoutNext(chapter, next);
      } else if (await preloadNextChapter(data, chapter) && mounted) {
        setState(() {});
      }
    } catch (e, st) {
      recordError(
        e,
        stack: st,
        source: 'reader_prefetch',
        level: LogLevel.warning,
      );
      if (next != null) _endWithoutNext(chapter, next);
    } finally {
      isNextChapterPreloading = false;
    }
  }

  void _endWithoutNext(Chapter chapter, Chapter next) {
    _nextFailedAfter = chapter.id;
    if (mounted && preloadManager.addNextChapterTransition(chapter, next)) {
      setState(() {});
    }
  }

  /// Brings the next pages' files to the disk cache, in reading order, and
  /// notes each page's file path.
  ///
  /// Nothing is decoded here: a page decodes once its widget is built, which
  /// the paged view does for the page on either side of the one read.
  Future<void> prefetchPagesInOrder() async {
    final sessionId = ++_prefetchSessionId;
    if (pages.isEmpty) return;
    final startIdx = readIndexForPrefetch.clamp(0, pages.length - 1);

    final preloadAmount = ref.read(pagePreloadAmountStateProvider);
    final forwardLimit = (startIdx + preloadAmount).clamp(0, pages.length - 1);
    final backwardLimit = (startIdx - 2).clamp(0, pages.length - 1);

    final indices = [
      for (var i = startIdx; i <= forwardLimit; i++) i,
      for (var i = startIdx - 1; i >= backwardLimit; i--) i,
    ];

    final queue = List<int>.from(indices);

    Future<void> worker() async {
      while (queue.isNotEmpty) {
        if (sessionId != _prefetchSessionId || !mounted) return;
        final i = queue.removeAt(0);
        if (i >= pages.length) continue;
        final page = pages[i];
        if (page.isTransitionPage) continue;
        try {
          if (page.resolvedFilePath == null) {
            final path = await page.getLocalFilePath;
            if (path != null) {
              page.resolvedFilePath = path;
            }
          }

          final provider = page.getImageProvider(ref, true);
          if (provider is CustomExtendedNetworkImageProvider) {
            final cached = page.resolvedFilePath;
            if (cached != null) {
              final file = File(cached);
              if (await file.exists()) {
                // Already on disk: only keep it fresh for the cache's LRU.
                unawaited(
                  file.setLastModified(DateTime.now()).catchError((_) {}),
                );
                continue;
              }
              page.resolvedFilePath = null;
            }
            await provider.getNetworkImageData();
            if (page.resolvedFilePath == null) {
              final path = await page.getLocalFilePath;
              if (path != null) {
                page.resolvedFilePath = path;
              }
            }
          }
        } catch (_) {}
      }
    }

    await Future.wait([worker(), worker(), worker()]);
  }

  void handleEvictionsAndPrefetch() {
    preloadManager.evictOldChapters(activeChapterForPrefetch);
    unawaited(prefetchPagesInOrder());
  }

  void scheduleEvictionsAndPrefetch() {
    evictionAndPrefetchDebounce?.cancel();
    evictionAndPrefetchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      handleEvictionsAndPrefetch();
    });
  }

  /// How [page] is cut: a wide one in its two halves, in reading order, a
  /// very tall one of a strip in slices ([tallImageSlices]). Empty when it
  /// stays whole, or its size is not known yet.
  List<Rect> _cutsOf(UChapDataPreload page) {
    final size = page.imageSize;
    if (size == null || isDoublePageActiveForPrefetch) return const [];
    if (ref.read(splitWidePagesStateProvider) &&
        size.width > size.height * 1.2) {
      final left = Offset.zero & Size(size.width / 2, size.height);
      final right = left.shift(Offset(left.width, 0));
      return isReverseHorizontalForPrefetch ^
              ref.read(dualPageInvertStateProvider)
          ? [right, left]
          : [left, right];
    }
    // Finding the borders to crop reads the whole image, which slicing is
    // there to avoid.
    if (isVerticalStripForPrefetch &&
        ref.read(splitTallImagesStateProvider) &&
        !ref.read(cropBordersStateProvider)) {
      return tallImageSlices(size.width, size.height);
    }
    return const [];
  }

  /// Told the size of [page] in pixels, cuts it in parts when the settings
  /// ask for it; true when it did, and the page is gone.
  bool cutPageOfSize(UChapDataPreload page, double width, double height) {
    if (page.srcRect != null) return false;
    page
      ..imageSize = Size(width, height)
      ..loadedWidth = width
      ..loadedHeight = height;
    final cuts = _cutsOf(page);
    if (cuts.isEmpty) return false;
    final index = pages.indexOf(page);
    if (index < 0) return true;
    setState(() {
      preloadManager.cutPage(index, cuts);
      onPageCut(index, cuts.length);
    });
    return true;
  }

  /// Cuts the pages anew once what they are cut by has changed, and returns
  /// where the page at [read] is now; null when no page is cut, before or
  /// after. With [sizesChanged] their sizes wait for them to decode again.
  int? recutPages(int read, {bool sizesChanged = false}) {
    bool anyCut() => pages.any((page) => page.srcRect != null);
    final page = read < pages.length ? pages[read] : null;
    final wereCut = anyCut();
    preloadManager.joinCutPages();
    if (sizesChanged) preloadManager.forgetDecodedPages();
    // From the end: a cut moves the pages after it.
    for (var i = pages.length - 1; i >= 0; i--) {
      preloadManager.cutPage(i, _cutsOf(pages[i]));
    }
    if (page == null || !(wereCut || anyCut())) return null;
    final at = pages.indexWhere(
      (p) =>
          p.isTransitionPage == page.isTransitionPage &&
          p.chapter?.id == page.chapter?.id &&
          p.index == page.index,
    );
    return at < 0 ? null : at;
  }
}
