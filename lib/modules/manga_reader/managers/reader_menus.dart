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
    required this.rebuild,
  });

  final ReaderPosition at;
  final ReaderChrome chrome;
  final ReaderScreenHold screen;
  final PageFeed feed;
  final PageCounter counter;
  final ReaderChapterSwitch chapters;
  final ReaderLayout layout;

  final void Function(VoidCallback change) rebuild;

  void bookmark() => rebuild(chapters.toggleBookmark);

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
