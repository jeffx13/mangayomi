import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_contents_panel.dart';
import 'package:mangayomi/modules/book_reader/book_marks_tab.dart';
import 'package:mangayomi/modules/book_reader/book_options_sheet.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/book_reading.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/services/screen_brightness.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:shiori/shiori.dart';

/// Before the book is there, only the ways out of it.
List<ShioriBarAction> bookBarActions(
  BuildContext context,
  BookReading reading, {
  required VoidCallback onDetails,
}) {
  final BookReading(:book, :ref, :auto, :page) = reading;
  final l10n = context.l10n;
  final translating = ref
      .read(bookReaderOptionsProvider)
      .forBook(book.lookKey)
      .translateParagraphs;
  final bookmarked = reading.keeper.at?['bookmark'] != null;
  ShioriBarAction action(
    String id,
    IconData icon,
    String label,
    VoidCallback onPressed, {
    String? tooltip,
    bool? on,
  }) => ShioriBarAction(
    id: id,
    icon: Icon(icon),
    label: label,
    tooltip: tooltip,
    on: on,
    onPressed: onPressed,
  );
  void open(BookPanelTab tab) => reading.openContents(tab);
  return [
    if (reading.load.ready) ...[
      action(
        'contents',
        Symbols.format_list_bulleted_rounded,
        l10n.book_contents,
        () => open(BookPanelTab.contents),
      ),
      action('text', Symbols.match_case_rounded, l10n.text, () {
        reading.chrome.hide();
        showBookOptions(
          context,
          book: book.lookKey,
          web: book.web,
          info: book.info,
        );
      }, tooltip: l10n.book_look),
      action(
        'search',
        Symbols.search_rounded,
        l10n.search,
        () => open(BookPanelTab.search),
      ),
      if (NovelTtsService.instance.isSupported)
        action('listen', Symbols.graphic_eq_rounded, l10n.bar_listen, () {
          reading.chrome.hide();
          unawaited(reading.voice.readAloud());
        }, tooltip: l10n.book_read_aloud),
      // Pages laid out fixed have no room under a paragraph.
      if (book.info?.fixed != true)
        action(
          'translate',
          Symbols.translate_rounded,
          l10n.book_bilingual,
          reading.translator.toggle,
          tooltip: l10n.book_translate_paragraphs,
          on: translating,
        ),
      action('lock', Symbols.lock_open_rounded, l10n.lock, reading.lock),
      action(
        'highlights',
        Symbols.ink_highlighter_rounded,
        l10n.book_highlights,
        () => reading.openContents(
          BookPanelTab.marks,
          marks: BookMarks.highlights,
        ),
      ),
      action(
        'autoScroll',
        Symbols.swipe_up_rounded,
        l10n.bar_scroll,
        () => auto.on ? auto.stop() : reading.startAuto(),
        tooltip: l10n.auto_scroll,
        on: auto.on,
      ),
      if (readerOrientationSupported)
        action(
          'rotate',
          Symbols.screen_rotation_rounded,
          l10n.bar_rotate,
          () => unawaited(pickReaderOrientation(context, ref)),
          tooltip: l10n.reader_orientation,
        ),
      if (ScreenBrightness.isSupported)
        action(
          'brightness',
          Symbols.brightness_6_rounded,
          l10n.brightness,
          () => unawaited(showReaderBrightness(context)),
          tooltip: l10n.screen_brightness,
        ),
      action(
        'bookmark',
        Symbols.bookmark_rounded,
        l10n.bookmark,
        () => unawaited(page.call('toggleBookmark')),
        on: bookmarked,
      ),
      action(
        'pictures',
        Symbols.image_rounded,
        l10n.book_pictures,
        () => open(BookPanelTab.pictures),
      ),
      if (reading.story.on)
        action('story', Symbols.auto_stories_rounded, l10n.bar_story, () {
          reading.chrome.hide();
          reading.story.showStory();
        }, tooltip: l10n.story_so_far),
    ],
    if (book.web)
      action(
        'webView',
        Symbols.public_rounded,
        l10n.bar_web,
        () => unawaited(reading.openWebView()),
        tooltip: l10n.webview,
      )
    else
      action('details', Symbols.info_rounded, l10n.details, onDetails),
    if (isDesktop)
      action(
        'fullscreen',
        Symbols.fullscreen_rounded,
        l10n.fullscreen,
        () => unawaited(setFullScreen()),
      ),
  ];
}
