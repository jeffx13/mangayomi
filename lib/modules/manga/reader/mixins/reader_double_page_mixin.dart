import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga/reader/mixins/reader_memory_management.dart';
import 'package:mangayomi/modules/manga/reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/modules/manga/reader/utils/reader_page_index_math.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';

/// Encapsulates double-page spread index conversions and orientation-aware
/// [PageMode] resolution for the manga reader.
///
/// Reads providers, so none of it can be called during dispose.
mixin ReaderDoublePageMixin<T extends ConsumerStatefulWidget>
    on ConsumerState<T>, ReaderMemoryManagement {
  Chapter get activeChapterForDoublePage;
  ReaderController get activeReaderControllerForDoublePage;
  GetChapterPagesModel get activeChapterUrlModelForDoublePage;
  ReaderMode get cachedReaderMode;
  ReaderMode? get activeReaderMode;
  PageMode get configuredPageMode;
  Orientation? get lastKnownOrientation;
  int? get currentDoublePageViewIndex;

  ReaderPageIndexMath get indexMath => ReaderPageIndexMath(
    isDoublePageActive: isDoublePageActive,
    singleFirst: ref.read(doublePageSingleFirstPageStateProvider),
    pageCount: pages.length,
    pages: pages,
  );

  /// [index] is the page within the current chapter, as held by the bottom
  /// bar slider.
  String currentIndexLabel(int index) => indexMath.chapterPageLabel(
    index,
    activeChapterForDoublePage.id,
    activeReaderControllerForDoublePage.getCachedPageLength(
      activeChapterUrlModelForDoublePage.pageUrls,
    ),
  );

  /// Where page [pageInChapter] of the current chapter sits in [pages], or
  /// -1 if it is not loaded.
  int actualIndexOfChapterPage(int pageInChapter) => pages.indexWhere(
    (p) =>
        !p.isTransitionPage &&
        p.chapter?.id == activeChapterForDoublePage.id &&
        p.index == pageInChapter,
  );

  /// The page mode picked with the reader's button while Double page auto is
  /// on: it holds until the reader closes, across chapter switches, and
  /// doesn't change the setting.
  static PageMode? pickedWhileAuto;

  /// Effective [PageMode] accounting for automatic double-page orientation detection.
  PageMode get effectivePageMode {
    if (!ref.read(doublePageAutoStateProvider)) return configuredPageMode;
    if (pickedWhileAuto case final picked?) return picked;
    // Looked up without depending on it: also asked before the first build.
    final orientation =
        lastKnownOrientation ??
        context.getInheritedWidgetOfExactType<MediaQuery>()?.data.orientation;
    return switch (orientation) {
      Orientation.landscape => PageMode.doublePage,
      Orientation.portrait => PageMode.onePage,
      null => configuredPageMode,
    };
  }

  /// Whether double page mode is active (continuous or paged).
  /// Horizontal continuous mode does NOT use double page layout.
  bool get isDoublePageActive {
    final currentMode = activeReaderMode ?? cachedReaderMode;
    return effectivePageMode == PageMode.doublePage &&
        !currentMode.isHorizontalContinuous;
  }

  /// Converts a page view index (from the PageController) to the actual
  /// index in the [pages] array for double page mode.
  int pageViewToActualIndex(int pageViewIndex) =>
      indexMath.pageViewToActualIndex(pageViewIndex);

  /// Converts an actual [pages] array index to a page view index
  /// for double page mode.
  int actualToPageViewIndex(int actualIndex) =>
      indexMath.actualToPageViewIndex(actualIndex);

  /// Total page count as seen by the page view controller.
  /// In double page mode, each PV page shows 2 actual pages (except PV 0 if singleFirst).
  int get pageViewPageCount => indexMath.pageViewPageCount;
}
