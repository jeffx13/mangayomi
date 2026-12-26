import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/book_reader/book_curl.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/book_reader/open_book.dart';
import 'package:mangayomi/modules/book_reader/own_fonts.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

const bookPageEdge = 30.0;

/// The page script decides the same (appCurl in state.js).
bool drawsCurl(BuildContext context, BookReaderOptions o, OpenBook book) =>
    appCurl &&
    o.pageTurn == 'curl' &&
    o.view(book.web) != 'scrolled' &&
    book.info?.fixed != true &&
    !ShioriMotion.reducedOf(context);

/// The options as the page takes them (defaults in state.js).
Map<String, dynamic> bookPageOptions(
  BuildContext context,
  BookReaderOptions o,
  OpenBook book, {
  required Map<String, Object>? translation,
  required bool locked,
  required double panels,
  required Source? outdated,
  required int hardWords,
}) {
  // Safe areas without the keyboard, which only ever covers a sheet.
  final pad = MediaQuery.viewPaddingOf(context);
  final l10n = context.l10n;
  return {
    ...o.forPage(web: book.web),
    'font': OwnFonts.present(o.font),
    'fontZh': OwnFonts.present(o.fontZh),
    'translate': translation,
    'gloss': hardWords,
    'nativeCurl': drawsCurl(context, o, book),
    'locked': locked,
    'reducedMotion': ShioriMotion.reducedOf(context),
    // Scaled by the system text size.
    'fontSize': (o.fontSize * MediaQuery.textScalerOf(context).scale(16) / 16)
        .round(),
    'insets': {
      'top': pad.top + bookPageEdge,
      'bottom': pad.bottom + bookPageEdge + panels,
      'left': pad.left,
      'right': pad.right,
    },
    'labels': {
      'copy': l10n.book_copy,
      'lookup': l10n.book_lookup,
      'translate': l10n.book_translate,
      'ask': l10n.ask_ai,
      'highlight': l10n.book_highlight,
      'note': l10n.book_note,
      'delete': l10n.delete,
      'goToNote': l10n.book_go_to_note,
      'retry': l10n.retry,
      'update': ?switch (outdated) {
        final source? => l10n.update_named(source.name ?? ''),
        null => null,
      },
      'slow': l10n.book_chapter_slow,
      'close': l10n.close,
      'underline': l10n.book_underline,
      if (NovelTtsService.instance.isSupported)
        'readAloud': l10n.book_read_aloud,
      'colors': {
        'yellow': l10n.book_color_yellow,
        'green': l10n.book_color_green,
        'blue': l10n.book_color_blue,
        'pink': l10n.book_color_pink,
        'purple': l10n.book_color_purple,
      },
    },
  };
}
