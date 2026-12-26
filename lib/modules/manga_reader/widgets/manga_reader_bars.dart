import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/bar_buttons.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/managers/chapter_switch.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_counter.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_chrome.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_layout.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_menus.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/widgets/image_actions_dialog.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bar_actions.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bars.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_bottom_bar.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_top_bar.dart';
import 'package:mangayomi/modules/manga_reader/widgets/go_to_page_sheet.dart';
import 'package:mangayomi/modules/manga_reader/words/page_words.dart';
import 'package:mangayomi/modules/reader_common/open_title_page.dart';
import 'package:mangayomi/providers/bar_buttons_provider.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/utils/system_ui.dart';

/// The glass bars over the manga reader's page, with every button it has.
class MangaReaderBars extends ConsumerWidget {
  const MangaReaderBars({
    super.key,
    required this.at,
    required this.chrome,
    required this.counter,
    required this.chapters,
    required this.layout,
    required this.menus,
    required this.chapterTitle,
    required this.pageMode,
  });

  final ReaderPosition at;
  final ReaderChrome chrome;
  final PageCounter counter;
  final ReaderChapterSwitch chapters;
  final ReaderLayout layout;
  final ReaderMenus menus;
  final String chapterTitle;
  final PageMode pageMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The reader's own, which has the app's colors also over a dark page.
    final reader = at.context;
    final manga = at.controller.getManga();
    final totalPages = at.controller.getCachedPageLength(at.urlModel.pageUrls);
    void onPage(void Function(UChapDataPreload) use) {
      final page = at.page;
      if (page != null) use(page);
    }

    final actions = mangaBarActions(
      reader,
      ref,
      manga: manga,
      mode: at.mode.value,
      currentMode: at.mode,
      doublePage: pageMode == PageMode.doublePage,
      autoScrolling: layout.autoScrollPage.value,
      bookmarked: chapters.isBookmarked,
      hasPages: totalPages > 0,
      translating: PageWords.translating,
      calls: MangaBarCalls(
        chapters: menus.chapterList,
        pages: menus.pages,
        modePicked: (mode) => layout.setMode(mode, fromUser: true),
        setDefaultMode: layout.setDefaultMode,
        useDefaultMode: layout.useDefaultMode,
        pageMode: layout.toggleDoublePage,
        autoScroll: menus.autoScroll,
        lock: menus.lock,
        settings: menus.settings,
        bookmark: menus.bookmark,
        savePage: () =>
            onPage((page) => ImageActionsDialog.save(reader, page, manga)),
        sharePage: () =>
            onPage((page) => ImageActionsDialog.share(reader, page, manga)),
        translate: menus.words.toggleTranslate,
        webView: chapters.isLocal ? null : menus.webView,
      ),
    );
    final buttons = ref.watch(barButtonsProvider(BarOf.manga));
    final (:previous, :next) = chapters.beside;
    return ReaderBars(
      shown: chrome.barsShown,
      turned: at.shownIndex,
      page: at.pageUnderBars,
      top: (context, opacity) => ReaderTopBar(
        opacity: opacity,
        title: at.controller.getMangaName(),
        chapterTitle: chapterTitle,
        onBack: () => Navigator.pop(context),
        onTitle: () {
          restoreSystemUI();
          openTitlePage(reader, manga.id!);
        },
        isBookmarked: chapters.isBookmarked,
        onBookmark: menus.bookmark,
        menu: mangaBarMenu(
          reader,
          actions: actions,
          buttons: buttons,
          pageOptions: () => onPage(menus.pageMenu),
          refresh: chapters.isLocal ? null : chapters.refresh,
        ),
      ),
      bottom: (context, opacity) => ReaderBottomBar(
        opacity: opacity,
        hasPreviousChapter: previous != null,
        hasNextChapter: next != null,
        onPreviousChapter: () => chapters.open(next: false),
        onNextChapter: () => chapters.open(next: true),
        onSliderChanged: counter.drag,
        onSliderChangeEnd: counter.release,
        currentPageListenable: counter.number,
        totalPages: totalPages,
        currentIndexLabel: at.pageLabel,
        onPageNumber: () => unawaited(
          askForPage(
            reader,
            count: at.urlModel.pageUrls.length,
            onPage: counter.jumpTo,
          ),
        ),
        isReverseHorizontal: at.mode.value.isRTL,
        actions: actions,
      ),
    );
  }
}
