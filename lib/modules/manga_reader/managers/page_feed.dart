import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/utils/page_recovery.dart';
import 'package:mangayomi/modules/manga_reader/utils/reading_kind.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/http/custom_extended_image_provider.dart';
import 'package:mangayomi/services/http/page_load_error.dart';
import 'package:mangayomi/services/reader/tall_image_slices.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/utils/chapter_gaps.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// Feeds the reader its pages: brings the next ones' files, loads the chapter
/// after, renews failed ones and cuts wide and tall ones.
class PageFeed {
  PageFeed(
    this.at, {
    required this.rebuild,
    required this.onCut,
    required this.onLongStrip,
  }) : _openedChapter = at.chapter.id;

  final ReaderPosition at;

  final void Function(VoidCallback change) rebuild;

  /// Told that the page at an index was cut in parts, so the one being read
  /// can be kept in view.
  final void Function(int index, int parts) onCut;

  /// Told that the shapes of the pages say the title is a long strip.
  final VoidCallback onLongStrip;

  final int? _openedChapter;
  final _tallPages = TallPages();

  bool get _mounted => at.context.mounted;

  int get preloadAmount => at.ref.read(pagePreloadAmountStateProvider);

  late final recovery = PageRecovery(
    pages: () => at.pages,
    listPages: (chapter) async {
      await ChapterCache().expire(chapter);
      final provider = getChapterPagesProvider(chapter: chapter);
      at.ref.invalidate(provider);
      return at.ref.read(provider.future);
    },
    onRenewed: () async {
      if (!_mounted) return;
      rebuild(() {});
      // A page loads again through the widgets built with its new link.
      await WidgetsBinding.instance.endOfFrame;
      if (_mounted) unawaited(prefetch());
    },
  );

  /// Whether the pages end with the page that says nothing follows.
  bool atTitleEnd = false;

  bool _loadingNext = false;

  /// The chapter whose next one did not load. It is asked for again as the
  /// transition page comes on screen, not at every page turned.
  int? _nextFailedAfter;

  /// Whether the page on show is a transition page.
  final transitionOnShow = ValueNotifier(false);

  void transitionShown(bool shown) {
    if (shown == transitionOnShow.value) return;
    transitionOnShow.value = shown;
    if (shown) loadNext(again: true);
  }

  // Not for a local archive with pages to go: unpacking a whole volume can wait.
  void preloadAtOpen() {
    if ((at.chapter.archivePath ?? '').isNotEmpty &&
        at.pages.length > preloadAmount) {
      return;
    }
    loadNext();
  }

  /// Appends the next chapter's pages, unless that is under way.
  Future<void> loadNext({bool again = false}) async {
    if (_loadingNext || atTitleEnd || !_mounted) return;
    final chapter = at.chapter;
    if (_nextFailedAfter == chapter.id && !again) return;
    _loadingNext = true;
    Chapter? next;
    try {
      if (!at.controller.hasNextChapter) {
        _endTitle(chapter);
        return;
      }
      next = at.controller.getNextChapter();
      if (at.loaded.isChapterLoaded(next)) return;
      final data = await at.ref.read(
        getChapterPagesProvider(chapter: next).future,
      );
      if (!_mounted) return;
      if (data.uChapDataPreload.isEmpty) {
        _endWithoutNext(chapter, next);
      } else {
        // Chapter numbers nobody has lie between the two.
        final manga = at.controller.getManga();
        final skips = missingNumbersBetween(
          manga.name ?? '',
          chapter,
          next,
          manga.chapters,
        ).isNotEmpty;
        if (await at.loaded.preloadNextChapter(data, chapter, toSay: skips) &&
            _mounted) {
          rebuild(() {});
        }
      }
    } catch (e, st) {
      _record(e, st);
      if (next != null) _endWithoutNext(chapter, next);
    } finally {
      _loadingNext = false;
    }
  }

  void _endTitle(Chapter chapter) {
    try {
      if (at.pages.isEmpty || (at.pages.last.isLastChapter ?? false)) return;
      if (at.loaded.addLastChapterTransition(chapter)) {
        rebuild(() => atTitleEnd = true);
      }
    } catch (e, st) {
      _record(e, st);
    }
  }

  void _endWithoutNext(Chapter chapter, Chapter next) {
    _nextFailedAfter = chapter.id;
    if (_mounted && at.loaded.addNextChapterTransition(chapter, next)) {
      rebuild(() {});
    }
  }

  void _record(Object error, StackTrace stack) => recordError(
    error,
    stack: stack,
    source: 'reader_prefetch',
    level: LogLevel.warning,
  );

  int _round = 0;
  Timer? _later;

  /// Brings the next pages to disk, in reading order; a page decodes once built.
  Future<void> prefetch() async {
    final round = ++_round;
    final pages = at.pages;
    if (pages.isEmpty) return;
    final start = at.readIndex.clamp(0, pages.length - 1);
    final last = (start + preloadAmount).clamp(0, pages.length - 1);
    final first = (start - 2).clamp(0, pages.length - 1);

    final queue = [
      for (var i = start; i <= last; i++) i,
      for (var i = start - 1; i >= first; i--) i,
    ];

    Future<void> worker() async {
      while (queue.isNotEmpty) {
        if (round != _round || !_mounted) return;
        final i = queue.removeAt(0);
        if (i < at.pages.length) await fetch(at.pages[i]);
      }
    }

    await Future.wait([worker(), worker(), worker()]);
  }

  /// Brings [page]'s file to the disk cache and notes its path.
  Future<void> fetch(UChapDataPreload page) async {
    if (!_mounted || page.isTransitionPage || !recovery.mayFetch(page)) return;
    final url = page.pageUrl?.url;
    try {
      page.resolvedFilePath ??= await page.getLocalFilePath;
      await _measure(page);

      final provider = page.getImageProvider(at.ref, true);
      if (provider is CustomExtendedNetworkImageProvider) {
        final cached = page.resolvedFilePath;
        if (cached != null) {
          final file = File(cached);
          if (await file.exists()) {
            // Already on disk: only keep it fresh for the cache's LRU.
            unawaited(file.setLastModified(DateTime.now()).catchError((_) {}));
            // Fetched since its view gave up on it.
            if (page.failure != null) page.loadAgain();
            return;
          }
          page.resolvedFilePath = null;
        }
        await provider.getNetworkImageData();
        page.resolvedFilePath ??= await page.getLocalFilePath;
        if (page.failure != null) page.loadAgain();
        await _measure(page);
      }
    } catch (error) {
      // The page's own view says what went wrong.
      if (_mounted) {
        unawaited(recovery.recover(page, PageLoadError.from(error), url));
      }
    }
  }

  /// Reads the size from the header of the page's file, which tells the shapes
  /// of pages not yet shown.
  Future<void> _measure(UChapDataPreload page) async {
    final path = page.resolvedFilePath;
    if (path == null || !_mounted || !_wantsShapes) return;
    try {
      final buffer = await ui.ImmutableBuffer.fromFilePath(path);
      final header = await ui.ImageDescriptor.encoded(buffer);
      if (_mounted) {
        _noteShape(page, header.width.toDouble(), header.height.toDouble());
      }
      header.dispose();
      buffer.dispose();
    } catch (_) {
      // A file that is not there or no picture: the page's view says so.
    }
  }

  void evictAndPrefetch() {
    at.loaded.evictOldChapters(at.chapter);
    unawaited(prefetch());
  }

  void evictAndPrefetchSoon() {
    _later?.cancel();
    _later = Timer(const Duration(milliseconds: 250), () {
      if (_mounted) evictAndPrefetch();
    });
  }

  /// Whether what the pages are is still to be told from their shapes.
  bool get _wantsShapes => !isLongStrip(at.controller.getManga());

  void _noteShape(UChapDataPreload page, double width, double height) {
    final number = page.index;
    if (number == null || page.chapter?.id != _openedChapter) return;
    if (!_wantsShapes || !_tallPages.add(number, width, height)) return;
    at.controller.noteLongStrip();
    onLongStrip();
  }

  /// The parts [page] is cut into, in reading order; empty while it stays whole.
  List<Rect> _cutsOf(UChapDataPreload page) {
    final size = page.imageSize;
    if (size == null || page.animated || at.isDoublePage) return const [];
    if (at.ref.read(splitWidePagesStateProvider) &&
        size.width > size.height * 1.2) {
      final left = Offset.zero & Size(size.width / 2, size.height);
      final right = left.shift(Offset(left.width, 0));
      return at.mode.value.isRTL ^ at.ref.read(dualPageInvertStateProvider)
          ? [right, left]
          : [left, right];
    }
    // Finding the borders to crop reads the whole image, which slicing is
    // there to avoid.
    if (at.mode.value.isVerticalContinuous &&
        !at.ref.read(cropBordersStateProvider)) {
      return tallImageSlices(size.width, size.height);
    }
    return const [];
  }

  /// Told the size of [page] in pixels, cuts it in parts when the settings ask
  /// for it; true when it did, and the page is gone.
  bool cutPageOfSize(UChapDataPreload page, double width, double height) {
    if (page.srcRect != null) return false;
    _noteShape(page, width, height);
    page
      ..imageSize = Size(width, height)
      ..loadedWidth = width
      ..loadedHeight = height;
    final cuts = _cutsOf(page);
    if (cuts.isEmpty) return false;
    final index = at.pages.indexOf(page);
    if (index < 0) return true;
    rebuild(() {
      at.loaded.cutPage(index, cuts);
      onCut(index, cuts.length);
    });
    return true;
  }

  /// Cuts the pages anew; where the page read is now, null when none is cut.
  int? recut({bool sizesChanged = false}) {
    bool anyCut() => at.pages.any((page) => page.srcRect != null);
    final page = at.page;
    final wereCut = anyCut();
    at.loaded.joinCutPages();
    if (sizesChanged) at.loaded.forgetDecodedPages();
    // From the end: a cut moves the pages after it.
    for (var i = at.pages.length - 1; i >= 0; i--) {
      at.loaded.cutPage(i, _cutsOf(at.pages[i]));
    }
    if (page == null || !(wereCut || anyCut())) return null;
    final found = at.pages.indexWhere(
      (p) =>
          p.isTransitionPage == page.isTransitionPage &&
          p.chapter?.id == page.chapter?.id &&
          p.index == page.index,
    );
    return found < 0 ? null : found;
  }

  void dispose() {
    _later?.cancel();
    transitionOnShow.dispose();
  }
}
