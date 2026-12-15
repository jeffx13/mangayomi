import 'dart:collection';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';

/// The manga reader's pages: the chapter it opened on, then the ones read
/// into, each after a transition page.
class ChapterPreloadManager {
  /// The list of preloaded chapter data
  final List<UChapDataPreload> _pages = [];

  /// The chapters whose pages are in [_pages], in its order.
  final List<String> _chapterIds = [];

  bool _isPreloadingNext = false;

  /// Gets the list of pages (read-only)
  List<UChapDataPreload> get pages => UnmodifiableListView(_pages);

  /// Gets the current number of pages
  int get pageCount => _pages.length;

  /// Returns `true` if pages from [chapter] are already in memory.
  bool isChapterLoaded(Chapter? chapter) {
    final id = _getChapterIdentifier(chapter);
    return id != null && _chapterIds.contains(id);
  }

  /// Initializes the manager with the first chapter's pages.
  void initialize(List<UChapDataPreload> initialPages) {
    _pages.clear();
    _chapterIds.clear();

    _pages.addAll(initialPages);

    // Track the initial chapter
    if (initialPages.isNotEmpty) {
      final chapterId = _getChapterIdentifier(initialPages.first.chapter);
      if (chapterId != null) _chapterIds.add(chapterId);
    }

    if (kDebugMode) {
      debugPrint(
        '[ChapterPreload] Initialized with ${initialPages.length} pages',
      );
    }
  }

  /// Adds a transition page between chapters.
  UChapDataPreload createTransitionPage({
    required Chapter currentChapter,
    required Chapter? nextChapter,
    required String mangaName,
    bool isLastChapter = false,
  }) {
    return UChapDataPreload.transition(
      currentChapter: currentChapter,
      nextChapter: nextChapter,
      mangaName: mangaName,
      pageIndex: _pages.length,
      isLastChapter: isLastChapter,
    );
  }

  // ── Next-chapter preloading (append) ──

  /// Ends the pages with the way on to [next], whose own pages did not load:
  /// its button opens that chapter, where they can be tried again. False when
  /// it is there already.
  bool addNextChapterTransition(Chapter currentChapter, Chapter next) {
    if (_pages.isEmpty || _pages.last.isTransitionPage) return false;
    _pages.add(
      createTransitionPage(
        currentChapter: currentChapter,
        nextChapter: next,
        mangaName: currentChapter.manga.value?.name ?? '',
      ),
    );
    return true;
  }

  /// Preloads the next chapter's pages by appending them.
  ///
  /// Returns true if preloading was successful, false otherwise.
  Future<bool> preloadNextChapter(
    GetChapterPagesModel chapterData,
    Chapter currentChapter,
  ) async {
    if (_isPreloadingNext) {
      if (kDebugMode) {
        debugPrint('[ChapterPreload] Already preloading next, skipping');
      }
      return false;
    }

    _isPreloadingNext = true;

    try {
      if (chapterData.uChapDataPreload.isEmpty) {
        if (kDebugMode) {
          debugPrint('[ChapterPreload] No pages in next chapter data');
        }
        return false;
      }

      final firstPage = chapterData.uChapDataPreload.first;
      if (firstPage.chapter == null) {
        if (kDebugMode) {
          debugPrint('[ChapterPreload] No chapter in first page');
        }
        return false;
      }

      final chapterId = _getChapterIdentifier(firstPage.chapter);
      if (chapterId != null && _chapterIds.contains(chapterId)) {
        if (kDebugMode) {
          debugPrint(
            '[ChapterPreload] Next chapter already loaded: $chapterId',
          );
        }
        return false;
      }

      addNextChapterTransition(currentChapter, firstPage.chapter!);

      // Update page indices for new pages
      final startIndex = _pages.length;
      final newPages = chapterData.uChapDataPreload.asMap().entries.map((
        entry,
      ) {
        return entry.value..pageIndex = startIndex + entry.key;
      }).toList();

      _pages.addAll(newPages);
      if (chapterId != null) _chapterIds.add(chapterId);

      if (kDebugMode) {
        debugPrint(
          '[ChapterPreload] Appended ${newPages.length} pages from next chapter',
        );
        debugPrint(
          '[ChapterPreload] Total pages: ${_pages.length}, Chapters: ${_chapterIds.length}',
        );
      }

      return true;
    } finally {
      _isPreloadingNext = false;
    }
  }

  /// Adds a "last chapter" transition page.
  bool addLastChapterTransition(Chapter chapter) {
    // Check if already added
    if (_pages.isNotEmpty && (_pages.last.isLastChapter ?? false)) {
      return false;
    }

    final transitionPage = createTransitionPage(
      currentChapter: chapter,
      nextChapter: null,
      mangaName: chapter.manga.value?.name ?? '',
      isLastChapter: true,
    );

    _pages.add(transitionPage);

    if (kDebugMode) {
      debugPrint('[ChapterPreload] Added last chapter transition');
    }

    return true;
  }

  /// Gets a unique identifier for a chapter.
  String? _getChapterIdentifier(Chapter? chapter) {
    if (chapter == null) return null;

    final url = chapter.url?.trim() ?? '';
    final archivePath = chapter.archivePath?.trim() ?? '';

    if (url.isNotEmpty) return 'url:$url';
    if (archivePath.isNotEmpty) return 'archive:$archivePath';

    return 'id:${chapter.id}';
  }

  /// Lets go of the decoded pictures of every chapter but [currentChapter]
  /// and the ones beside it. Their pages stay, and decode again when shown.
  void evictOldChapters(Chapter currentChapter) {
    final current = _chapterIds.indexOf(
      _getChapterIdentifier(currentChapter) ?? '',
    );
    if (current < 0 || _chapterIds.length < 3) return;
    final kept = {
      for (var i = current - 1; i <= current + 1; i++)
        if (i >= 0 && i < _chapterIds.length) _chapterIds[i],
    };
    for (final page in _pages) {
      if (page.isTransitionPage ||
          kept.contains(_getChapterIdentifier(page.chapter))) {
        continue;
      }
      _release(page);
      page.resolvedFilePath = null;
    }
  }

  void _release(UChapDataPreload page) {
    page.decodedImage?.dispose();
    page.decodedImage = null;
  }

  /// Puts the parts [cuts] of the page at [index] in its place: the halves of
  /// a wide page, the slices of a tall one.
  void cutPage(int index, List<Rect> cuts) {
    if (index < 0 || index >= _pages.length || cuts.isEmpty) return;
    final page = _pages[index];
    _release(page);
    _pages.replaceRange(index, index + 1, [
      for (final cut in cuts) page.recut(cut, cut.size),
    ]);
    _renumber();
  }

  /// Puts every page cut in parts back together.
  void joinCutPages() {
    final joined = <UChapDataPreload>[];
    for (var i = 0; i < _pages.length; i++) {
      final page = _pages[i];
      var rect = page.srcRect;
      if (rect == null) {
        joined.add(page);
        continue;
      }
      _release(page);
      while (i + 1 < _pages.length &&
          _pages[i + 1].srcRect != null &&
          _pages[i + 1].index == page.index &&
          _pages[i + 1].chapter?.id == page.chapter?.id) {
        _release(_pages[++i]);
        rect = rect!.expandToInclude(_pages[i].srcRect!);
      }
      joined.add(page.recut(null, rect!.size));
    }
    if (joined.length == _pages.length) return;
    _pages
      ..clear()
      ..addAll(joined);
    _renumber();
  }

  void _renumber() {
    for (final (i, page) in _pages.indexed) {
      page.pageIndex = i;
    }
  }

  /// Drops the decoded pixels and the sizes of every page, as when a setting
  /// changes how pages are decoded. Pages on screen decode again.
  void forgetDecodedPages() {
    for (final page in _pages) {
      if (page.isTransitionPage) continue;
      _release(page);
      page
        ..loadedWidth = null
        ..loadedHeight = null
        ..imageSize = null;
    }
  }

  /// Disposes of all resources.
  Future<void> dispose() async {
    // Clear pages
    for (final page in _pages) {
      page.decodedImage?.dispose();
      page.decodedImage = null;
      page.resolvedFilePath = null;
    }
    _pages.clear();
    _chapterIds.clear();

    if (kDebugMode) {
      debugPrint('[ChapterPreload] Disposed');
    }
  }
}
