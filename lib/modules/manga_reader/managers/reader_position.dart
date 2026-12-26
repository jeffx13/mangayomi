import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/managers/chapter_preload_manager.dart';
import 'package:mangayomi/modules/manga_reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/modules/manga_reader/utils/reader_page_index_math.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/reader/page_ground.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:shiori/shiori.dart';

/// Where the reader is. Nothing of it that reads a provider works once the
/// reader is disposed.
class ReaderPosition {
  ReaderPosition({
    required this.ref,
    required this.context,
    required this.chapter,
    required this.urlModel,
    required this.atEnd,
    this.visit,
  }) {
    // Before anything reads an index: a double-page one counts over the pages.
    loaded.initialize(urlModel.uChapDataPreload);
    controller.onlyEndShown = atEnd;
    controller.visiting = visit != null;
  }

  final WidgetRef ref;
  final BuildContext context;

  /// Whether the chapter opened at its last page.
  final bool atEnd;

  /// A page opened to be looked at, a saved word's, while the reading place
  /// stays where it was.
  final int? visit;

  final loaded = ChapterPreloadManager();
  List<UChapDataPreload> get pages => loaded.pages;

  Chapter chapter;
  GetChapterPagesModel urlModel;
  late ReaderController controller = ref.read(
    readerControllerProvider(chapter: chapter).notifier,
  );

  late final mode = ValueNotifier(controller.getReaderMode());

  /// The title's own page mode, which Double page auto goes over.
  late PageMode configuredPageMode = controller.getPageMode();
  Orientation? orientation;

  /// The page mode picked with the reader's button while Double page auto is
  /// on: it holds until the reader closes, across chapter switches.
  static PageMode? pickedWhileAuto;

  PageMode get pageMode {
    if (!ref.read(doublePageAutoStateProvider)) return configuredPageMode;
    if (pickedWhileAuto case final picked?) return picked;
    // Looked up without depending on it: also asked before the first build.
    final turned =
        orientation ??
        context.getInheritedWidgetOfExactType<MediaQuery>()?.data.orientation;
    return switch (turned) {
      Orientation.landscape => PageMode.doublePage,
      Orientation.portrait => PageMode.onePage,
      null => configuredPageMode,
    };
  }

  /// A strip read sideways has no spreads.
  bool get isDoublePage =>
      pageMode == PageMode.doublePage && !mode.value.isHorizontalContinuous;

  ReaderPageIndexMath get math => ReaderPageIndexMath(
    isDoublePageActive: isDoublePage,
    singleFirst: ref.read(doublePageSingleFirstPageStateProvider),
    pages: pages,
  );

  /// The place in [pages] the chapter opens on. The saved one can point past
  /// the end when the source now serves fewer pages.
  late final int openedAt = _within(
    atEnd
        ? urlModel.uChapDataPreload.length
        : visit ?? controller.getPageIndex(),
  );

  /// Where reading was left, when [visit] opened another page.
  late final int readingPlace = _within(controller.getPageIndex());

  int _within(int page) =>
      min(page, max(0, urlModel.uChapDataPreload.length - 1));

  /// In [pages], the first of its spread: [currentIndex] counts spreads, whose
  /// pairing changes under it.
  late int readIndex = openedAt;

  /// The page or spread on show, as the view counts them.
  late int currentIndex = math.actualToPageViewIndex(openedAt);
  late final shownIndex = ValueNotifier<int?>(currentIndex);

  /// Notes the page or spread at [index] of the view as the one on show.
  void show(int index) {
    currentIndex = index;
    shownIndex.value = index;
    readIndex = math.pageViewToActualIndex(index);
  }

  UChapDataPreload? get page =>
      readIndex < pages.length ? pages[readIndex] : null;

  /// Whether a page on show is there to its end. A strip may have only its
  /// beginning on screen.
  bool get showsWholePages => !mode.value.isContinuous;

  /// The number in its chapter of the last page on show: of both pages of a
  /// spread, the second.
  int? get lastPageShown =>
      pages[math.lastActualIndexOnSpread(readIndex)].index;

  /// Where page [number] of the chapter read sits in [pages], or -1 if it is
  /// not loaded.
  int indexOfPage(int number) => pages.indexWhere(
    (p) =>
        !p.isTransitionPage && p.chapter?.id == chapter.id && p.index == number,
  );

  /// [index] is the page within the chapter, as the slider holds it.
  String pageLabel(int index) => math.chapterPageLabel(index, chapter.id);

  /// The colors of the page the bars lie over, where they are known.
  ValueListenable<PageGround?>? pageUnderBars() {
    final shown = page;
    return shown == null || shown.isTransitionPage ? null : shown.ground;
  }

  /// The page's ground is the reader's in the paged modes where it is taken
  /// from the page; the page between two chapters has its own.
  ValueListenable<PageGround?>? ground() {
    final shown = page;
    if (ref.read(backgroundColorStateProvider) != BackgroundColor.automatic ||
        mode.value.isContinuous ||
        shown == null) {
      return null;
    }
    if (!shown.isTransitionPage) return shown.ground;
    final own = context.shiori.color.ink0.toARGB32();
    return AlwaysStoppedAnimation((color: own, top: own, bottom: own));
  }

  /// From here on the chapter keeps its place again, if it was opened at its
  /// end: [last], the last page on show, has more of it after.
  void noteEndLeft(int last) {
    if (!controller.onlyEndShown || last + 1 >= pages.length) return;
    final after = pages[last + 1];
    if (!after.isTransitionPage && after.chapter?.id == chapter.id) {
      controller.onlyEndShown = false;
    }
  }

  void dispose() {
    shownIndex.dispose();
    mode.dispose();
  }
}
