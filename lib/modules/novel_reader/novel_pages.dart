import 'dart:math' as math;

import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/novel_reader/novel_place.dart';
import 'package:mangayomi/modules/novel_reader/utils/hidden_layout.dart';
import 'package:mangayomi/modules/novel_reader/utils/novel_paginator.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_html_content.dart';
import 'package:mangayomi/modules/novel_reader/widgets/novel_text_look.dart';
import 'package:mangayomi/modules/read_aloud/speech_html.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// The chapter cut into pages, or spreads of two, and the one shown.
class NovelPages {
  NovelPages(this._place);

  final NovelPlace _place;

  final controller = PageController();

  int current = 0;

  /// While the page slider is dragged, pages crossed are not progress.
  bool _scrubbing = false;

  void scrub(bool on) {
    _scrubbing = on;
    if (!on) _place.keepOffset();
  }

  void turned(int index) {
    current = index;
    _place.turned(
      _progress(pagination!, _pageMode ?? PageMode.onePage),
      scrubbing: _scrubbing,
    );
  }

  NovelPaginationResult? pagination;

  Object? _made;

  /// The modes as of the last build.
  PageMode? _pageMode;
  ReaderMode? _readerMode;

  bool _closed = false;

  bool get isDouble => _pageMode == PageMode.doublePage;

  /// How far into the chapter the page shown is, in [mode].
  double _progress(NovelPaginationResult pages, PageMode mode) =>
      mode == PageMode.doublePage
      ? pages.progressForSpread(current)
      : pages.progressForPage(current);

  /// Takes the page shown as the place, before it is saved.
  void settlePlace(ReaderMode mode) {
    final pages = pagination;
    if (mode.isContinuous || pages == null || pages.pageCount == 0) return;
    _place.at(_progress(pages, _pageMode ?? PageMode.onePage));
  }

  /// The paragraph at the top of the page shown.
  int get blockShown =>
      pagination!.blockAtPage(isDouble ? current * 2 : current);

  /// Turns with the voice to the page of [block], one page or two at a time.
  void follow(int block) {
    final page = pagination?.blockToPageMap[block];
    if (page == null ||
        (_readerMode?.isContinuous ?? true) ||
        !controller.hasClients) {
      return;
    }
    final target = isDouble ? page ~/ 2 : page;
    if (target == current) return;
    current = target;
    controller.animateToPage(
      target,
      duration: ShioriMotion.enter,
      curve: Curves.easeInOut,
    );
  }

  /// Turns a page on, or back; false at the end that way.
  bool step(bool next) {
    if (!controller.hasClients) return true;
    final p = controller.position;
    if (next ? p.extentAfter == 0 : p.extentBefore == 0) return false;
    final turn = next ? controller.nextPage : controller.previousPage;
    turn(duration: ShioriMotion.standard, curve: Curves.easeOut);
    return true;
  }

  /// To be called with each build: keeps the place from scrolling to pages and
  /// back, or from one page to two.
  void sync({
    required PageMode pageMode,
    required ReaderMode readerMode,
    required ValueNotifier<bool> autoScroll,
    required VoidCallback stopAutoScroll,
    required VoidCallback startAutoScroll,
  }) {
    final wasPageMode = _pageMode ?? pageMode;
    final wasReaderMode = _readerMode ?? readerMode;
    // Set from the first build: saving the position and turning pages for the
    // voice read it.
    _pageMode = pageMode;
    _readerMode = readerMode;
    if (wasPageMode == pageMode && wasReaderMode == readerMode) return;
    final pages = pagination;
    // Pages left behind for scrolling no longer say where reading is.
    final paged =
        pages != null && pages.pageCount > 0 && !wasReaderMode.isContinuous;
    final progress = paged ? _progress(pages, wasPageMode) : _place.fraction;
    if (!readerMode.isContinuous) {
      autoScroll.value = false;
      stopAutoScroll();
      pagination = null;
      _afterFrame(() {
        final made = pagination;
        if (made == null || !controller.hasClients) return;
        current = isDouble
            ? made.spreadForProgress(progress)
            : made.pageForProgress(progress);
        controller.jumpToPage(current);
      });
    } else {
      _afterFrame(() {
        final scroll = _place.scrollController;
        if (!scroll.hasClients) return;
        scroll.jumpTo(progress * _place.textScrollExtent);
        if (autoScroll.value) startAutoScroll();
      });
    }
  }

  void _afterFrame(VoidCallback then) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_closed) then();
    });
  }

  /// The HTML with every block numbered as read aloud counts them, so a page
  /// knows its paragraphs and marking one does not paginate again.
  String? _numberedSource;
  String? _numbered;
  String _numberedHtml(String html) {
    if (_numberedSource != html) {
      _numberedSource = html;
      _numbered = highlightHtml(html, -1).$1;
    }
    return _numbered!;
  }

  /// The height a picture gets on a page of [size]: some text stands with it.
  double pictureHeight(Size size, NovelTextLook look) =>
      math.max(100, (size.height - look.padding * 2) * 0.6);

  /// [html] as pages of [size] in [look]: cut again only when one of them
  /// changed, and opened at the saved place the first time.
  NovelPaginationResult layout(
    BuildContext context,
    String html,
    Size size,
    NovelTextLook look,
  ) {
    final numbered = _numberedHtml(html);
    final textScaler = MediaQuery.textScalerOf(context);
    final of = (
      numbered,
      size,
      look.fontSize,
      look.lineHeight,
      look.padding,
      look.fontFamily,
      look.removeExtraSpacing,
      look.textAlign,
      textScaler,
    );
    if (pagination == null || _made != of) {
      final keep = pagination != null && _place.restoreScheduled
          ? blockShown
          : null;
      final hidden = HiddenLayout(context, width: size.width);
      final picture = pictureHeight(size, look);
      pagination = NovelPaginator.paginate(
        htmlContent: numbered,
        pageWidth: size.width,
        pageHeight: size.height,
        fontSize: look.fontSize.toDouble(),
        lineHeight: look.lineHeight,
        padding: look.padding.toDouble(),
        fontFamily: look.fontFamily,
        removeExtraSpacing: look.removeExtraSpacing,
        textAlign: look.textAlign,
        textScaler: textScaler,
        layOut: (html) =>
            hidden.heightOf(
              NovelHtmlContent(
                htmlData: '<div id="readerViewContent">$html</div>',
                look: look,
                marked: false,
                epubBook: null,
                pictureHeight: picture,
                drawsPictures: false,
              ),
            ) -
            look.padding * 2,
      );
      hidden.dispose();
      _made = of;
      // The bar is built before the pages are cut.
      _afterFrame(() => _place.rebuild.add(_place.offset));
      if (keep != null) {
        final page = pagination!.pageForBlock(keep);
        final target = isDouble ? page ~/ 2 : page;
        if (target != current) {
          current = target;
          _afterFrame(() {
            if (controller.hasClients) controller.jumpToPage(target);
          });
        }
      }
    }
    if (!_place.restoreScheduled) {
      _place.restoreScheduled = true;
      final progress = _place.savedProgress;
      final target = isDouble
          ? pagination!.spreadForProgress(progress)
          : pagination!.pageForProgress(progress);
      current = target;
      _afterFrame(() {
        if (!controller.hasClients) return;
        controller.jumpToPage(target);
        _place.scrolled = true;
      });
    }
    return pagination!;
  }

  void dispose() {
    _closed = true;
    controller.dispose();
  }
}
