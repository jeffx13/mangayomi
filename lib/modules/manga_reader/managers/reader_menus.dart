import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/manga_reader/managers/chapter_switch.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_counter.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_feed.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_chrome.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_layout.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/manga_reader/managers/screen_hold.dart';
import 'package:mangayomi/modules/manga_reader/widgets/page_grid.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_auto_scroll_sheet.dart';
import 'package:mangayomi/modules/manga_reader/widgets/reader_settings_modal.dart';
import 'package:mangayomi/modules/reader_common/widgets/btn_chapter_list_dialog.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_app_bar.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/manga_reader/managers/page_reload.dart';
import 'package:mangayomi/modules/manga_reader/widgets/image_actions_dialog.dart';
import 'package:mangayomi/modules/manga_reader/words/page_words.dart';
import 'package:mangayomi/services/reader/u_chap_data_preload.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:shiori/shiori.dart';

/// What the reader's buttons open and do beside turning pages.
class ReaderMenus {
  ReaderMenus(
    this.at, {
    required this.chrome,
    required this.screen,
    required this.feed,
    required this.counter,
    required this.chapters,
    required this.layout,
    required this.words,
    required this.rebuild,
  });

  final ReaderPosition at;
  final ReaderChrome chrome;
  final ReaderScreenHold screen;
  final PageFeed feed;
  final PageCounter counter;
  final ReaderChapterSwitch chapters;
  final ReaderLayout layout;
  final PageWords words;

  final void Function(VoidCallback change) rebuild;

  void bookmark() => rebuild(chapters.toggleBookmark);

  /// What can be done with one page.
  void pageMenu(UChapDataPreload page) => ImageActionsDialog.show(
    context: at.context,
    data: page,
    manga: at.controller.getManga(),
    translating: PageWords.translating,
    onTranslate: words.toggleTranslate,
    onLoadAgain: () => unawaited(loadAgain(page)),
  );

  /// Throws out what is kept of [page] and fetches it anew.
  Future<void> loadAgain(UChapDataPreload page) async {
    try {
      await loadPageAgain(at.ref, page);
    } catch (error, stack) {
      recordError(error, stack: stack, source: 'reader_load_again');
      if (at.context.mounted) {
        botToast(
          at.context.l10n.reader_load_again_failed,
          tone: ShioriToastTone.error,
        );
      }
      return;
    }
    if (!at.context.mounted) return;
    words.forget(page);
    rebuild(() {
      // A new key for every entry of this picture, halves and slices too.
      for (final entry in at.pages) {
        if (!entry.isTransitionPage &&
            entry.chapter?.id == page.chapter?.id &&
            entry.index == page.index) {
          entry
            ..loads += 1
            ..decodedImage?.dispose()
            ..decodedImage = null
            ..resolvedFilePath = null
            ..failure = null;
        }
      }
    });
  }

  void pages() {
    final numbers = <int>{};
    final all = [
      for (final page in at.pages)
        if (!page.isTransitionPage &&
            page.chapter?.id == at.chapter.id &&
            page.index != null &&
            numbers.add(page.index!))
          page,
    ];
    // Both pages of a spread are on screen.
    final second = at.pages[at.math.lastActualIndexOnSpread(at.readIndex)];
    showPageGrid(
      at.context,
      pages: all,
      shown: {
        counter.number.value,
        if (second.chapter?.id == at.chapter.id) ?second.index,
      },
      rtl: at.mode.value.isRTL,
      strip: at.mode.value.isContinuous,
      fetch: feed.fetch,
      onPick: (number) {
        if (at.context.mounted) counter.jumpTo(number);
      },
    );
  }

  Future<void> chapterList() async {
    await showChapterListPanel(
      at.context,
      title: at.context.l10n.chapters,
      chapter: at.chapter,
      here: (page: counter.number.value + 1, of: at.urlModel.pageUrls.length),
    );
    if (at.context.mounted) rebuild(chapters.look);
  }

  void autoScroll() => showReaderAutoScrollSheet(
    at.context,
    autoScrollPage: layout.autoScrollPage,
    autoScroll: layout.autoScroll,
    pageOffset: layout.scrollSpeed,
    onSave: layout.saveAutoScroll,
    onAutoPageScroll: layout.onAutoScroll,
  );

  void settings() => ReaderSettingsModal.show(
    context: at.context,
    mode: at.mode,
    autoScroll: layout.autoScroll,
    autoScrollPage: layout.autoScrollPage,
    pageOffset: layout.scrollSpeed,
    onAutoPageScroll: layout.onAutoScroll,
    manga: at.controller.getManga(),
    onAllSettings: () async {
      await screen.openOver(() => at.context.push('/readerMode'));
      // Which chapters are skipped is set there.
      if (at.context.mounted) rebuild(chapters.look);
    },
    onReaderModeChanged: (mode) => layout.setMode(mode, fromUser: true),
    onSetDefaultMode: layout.setDefaultMode,
    onUseDefaultMode: layout.useDefaultMode,
    onAutoScrollSave: layout.saveAutoScroll,
  );

  void webView() {
    final data = buildWebViewData(at.chapter);
    if (data != null) {
      screen.openOver(() => at.context.push('/mangawebview', extra: data));
    }
  }

  void lock() {
    readerLock.lock(at.context);
    chrome.clear();
    screen.barsChanged();
  }
}
