import 'dart:async';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/downloads/download_ahead.dart';
import 'package:mangayomi/modules/manga_reader/managers/place_keeper.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/providers/manga_reader_provider.dart';
import 'package:mangayomi/modules/manga_reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/modules/reader_common/missing_chapters_warning.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';

/// The chapters around the one read: read on into, opened in its place, or
/// added to the title while it is open.
class ReaderChapterSwitch {
  ReaderChapterSwitch(this.at, this.place);

  final ReaderPosition at;
  final PlaceKeeper place;

  bool get isLocal => at.chapter.manga.value!.isLocalArchive ?? false;

  /// The chapters before and after, kept for the bars, which are built often.
  late var beside = at.controller.readNeighbours();

  late bool isBookmarked = at.controller.getChapterBookmarked();

  /// Asks anew: the chapter list bookmarks chapters and can change which are
  /// next to this one.
  void look() {
    isBookmarked = at.controller.getChapterBookmarked();
    beside = at.controller.readNeighbours();
  }

  void toggleBookmark() => isBookmarked = at.controller.toggleBookmark();

  /// Counts the chapter of the page read, true when it is another one now.
  /// [number] is the page the one left stood at.
  bool follow({required int number}) {
    // A page between two chapters comes with none of its own pages to count.
    final page = at.page!;
    if (page.isTransitionPage) return false;
    final next = page.chapter!;
    if (at.controller.chapter.id == next.id) return false;

    final previous = at.controller;
    int placeOf(int? chapterId) =>
        at.pages.indexWhere((page) => page.chapter?.id == chapterId);
    // Gone on from, the chapter is over, even where its last page never came.
    final over = placeOf(previous.chapter.id) < placeOf(next.id);
    final pageUrls = at.urlModel.pageUrls;
    previous.setPageIndex(
      over ? previous.getCachedPageLength(pageUrls) - 1 : number,
      true,
      pageUrls,
      whole: over || at.showsWholePages,
    );
    at.controller = at.ref.read(
      readerControllerProvider(chapter: next).notifier,
    );
    at.chapter = next;
    at.urlModel = page.chapterUrlModel ?? at.urlModel;
    look();
    place.writeHistory();
    downloadAhead(at.ref, next);
    // The reader closes only the last controller: this releases every chapter
    // crossed while reading on.
    previous.keepAliveLink?.close();
    return true;
  }

  StreamSubscription<void>? _watch;
  late (int, int?) _count;

  /// Calls [changed] when a library update adds or takes chapters.
  void watch(void Function() changed) {
    final id = at.controller.getManga().id!;
    _count = chapterRepository.sizeOf(id);
    _watch = chapterRepository.watchNamesByMangaId(id).listen((_) {
      final now = chapterRepository.sizeOf(id);
      if (!at.context.mounted || now == _count) return;
      _count = now;
      at.controller.getManga().chapters.loadSync();
      changed();
    });
  }

  /// Opens the chapter after or before this one in the reader's place; none
  /// past either end of the title.
  Future<void> open({required bool next}) async {
    final controller = at.controller;
    final around = controller.readNeighbours();
    final chapter = next ? around.next : around.previous;
    if (chapter == null) return;
    if (next &&
        !await confirmSkippingMissingChapters(
          at.context,
          controller,
          chapter,
        )) {
      return;
    }
    if (at.context.mounted) _replaceWith(chapter);
  }

  bool _turnedBack = false;

  /// Opens the chapter before at its end, from the first page of this one.
  void turnBack() {
    if (_turnedBack || beside.previous == null) return;
    _turnedBack = true;
    ReaderChapterNavigation.openInstantly(at: 1);
    unawaited(open(next: false));
  }

  /// Asks the source for this chapter's pages again, or [target]'s, and opens
  /// it anew where it was.
  Future<void> refresh([Chapter? target]) async {
    final chapter = target ?? at.chapter;
    place.savePage();
    // First, as the reader built anew reads the list.
    await ChapterCache().expire(chapter);
    if (!at.context.mounted) return;
    at.ref.invalidate(getChapterPagesProvider(chapter: chapter));
    if (chapter.id case final id?) at.ref.invalidate(mangaReaderProvider(id));
    final atEnd = at.controller.onlyEndShown && chapter.id == at.chapter.id;
    _replaceWith(chapter, atEnd: atEnd);
  }

  /// Loads [page] again, else its whole chapter.
  Future<void> reload(
    UChapDataPreload page,
    Future<bool> Function(UChapDataPreload) recover,
  ) async {
    if (await recover(page) || !at.context.mounted) return;
    await refresh(page.chapter);
  }

  void _replaceWith(Chapter chapter, {bool atEnd = false}) {
    ReaderChapterNavigation.markNavigatingToChapter();
    if (atEnd) ReaderChapterNavigation.openInstantly(at: 1);
    try {
      pushReplacementMangaReaderView(context: at.context, chapter: chapter);
    } catch (_) {
      // dispose() never runs to reset the flag then.
      ReaderChapterNavigation.reset();
      rethrow;
    }
  }

  void dispose() => unawaited(_watch?.cancel());
}
