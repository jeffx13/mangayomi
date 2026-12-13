import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Brightness;

import 'package:flutter/painting.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

// shiori-file: the page's themes and highlight colors, which the reader
// picks from and the page paints with

/// The highlight colors, as the page draws them (reader.js).
const highlightColors = {
  'yellow': Color(0xFFFFD60A),
  'green': Color(0xFF30D158),
  'blue': Color(0xFF64B5FF),
  'pink': Color(0xFFFF6FAE),
  'purple': Color(0xFFBF8CFF),
};

/// A color scheme for the book reader's page.
class BookTheme {
  const BookTheme(this.id, this.bg, this.fg, this.link, {this.dark = false});
  final String id;
  final Color bg;
  final Color fg;
  final Color link;
  final bool dark;

  /// The text color faded for the running head and status line, only as far
  /// as it stays readable on [bg] (a 4.5:1 contrast).
  Color get faint {
    double contrast(Color c) {
      final a = c.computeLuminance(), b = bg.computeLuminance();
      return (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);
    }

    for (var alpha = 0.55; alpha < 1; alpha += 0.05) {
      final c = Color.alphaBlend(fg.withValues(alpha: alpha), bg);
      if (contrast(c) >= 4.5) return c;
    }
    return fg;
  }
}

const bookThemes = [
  BookTheme('white', Color(0xFFFFFFFF), Color(0xFF1C1C1E), Color(0xFF1A64C8)),
  BookTheme('paper', Color(0xFFF8F1E3), Color(0xFF4F321C), Color(0xFF8A5A2B)),
  BookTheme('calm', Color(0xFFF1E5C9), Color(0xFF3B3026), Color(0xFF7A4E1D)),
  BookTheme('focus', Color(0xFFFFFCF0), Color(0xFF262626), Color(0xFF2B5D9E)),
  BookTheme(
    'quiet',
    Color(0xFF4A4A4D),
    Color(0xFFE8E8E8),
    Color(0xFF9CCAFF),
    dark: true,
  ),
  BookTheme(
    'night',
    Color(0xFF000000),
    Color(0xFFD0D0D0),
    Color(0xFF64B5FF),
    dark: true,
  ),
];

/// A font: [css] is what the page sets; `original` keeps the book's own.
class BookFont {
  const BookFont(this.label, this.css);
  final String label;
  final String css;

  /// The first font family, to show the font's name in its own face.
  String? get family => css == 'original'
      ? null
      : css.split(',').first.replaceAll('"', '').trim();
}

/// The book's own fonts, then the system's reading fonts, then the bundled
/// ones.
final List<BookFont> bookFonts = [
  const BookFont('Original', 'original'),
  if (Platform.isIOS || Platform.isMacOS) ...const [
    BookFont('New York', 'ui-serif, "New York", Georgia, serif'),
    BookFont('Georgia', 'Georgia, serif'),
    BookFont('Palatino', 'Palatino, "Palatino Linotype", serif'),
    BookFont('Charter', 'Charter, "Bitstream Charter", serif'),
    BookFont('Iowan Old Style', '"Iowan Old Style", serif'),
    BookFont('San Francisco', 'system-ui, -apple-system, sans-serif'),
    BookFont('Avenir Next', '"Avenir Next", Avenir, sans-serif'),
    BookFont('Helvetica Neue', '"Helvetica Neue", Helvetica, sans-serif'),
  ] else if (Platform.isWindows) ...const [
    BookFont('Georgia', 'Georgia, serif'),
    BookFont('Cambria', 'Cambria, serif'),
    BookFont('Palatino Linotype', '"Palatino Linotype", Palatino, serif'),
    BookFont('Segoe UI', '"Segoe UI", system-ui, sans-serif'),
  ] else ...const [
    BookFont('Noto Serif', '"Noto Serif", serif'),
    BookFont('Roboto', 'Roboto, system-ui, sans-serif'),
  ],
  const BookFont('Literata', '"Literata", serif'),
  const BookFont('Lexend', '"Lexend", sans-serif'),
  const BookFont(
    'Atkinson Hyperlegible',
    '"Atkinson Hyperlegible", sans-serif',
  ),
  const BookFont('OpenDyslexic', '"OpenDyslexic", sans-serif'),
];

/// The book reader's layout and display options, stored on this device only.
class BookReaderOptions {
  BookReaderOptions();

  String theme = 'auto'; // a [bookThemes] id, auto or custom
  int customBg = 0xFF292832;
  int customFg = 0xFFCCCCCC;
  String font = 'original';
  int fontSize = 100; // percent of the book's
  double lineHeight = 0; // 0: the book's
  int margin = 6; // percent of the width, each side
  int maxWidth = 680; // px of a line; 0: no limit
  bool justify = true;
  bool hyphenate = true;
  double letterSpacing = 0; // em
  double wordSpacing = 0; // em
  String paragraphs = 'book'; // book, indent, spaced
  bool bold = false;
  bool publisherStyles = true;
  String bookView = 'paged'; // paged or scrolled, for book files
  String webView = 'scrolled'; // the same, for web novels
  bool stopAtChapterEnds = false;
  String pageTurn = 'slide'; // slide, curl, fade, none
  String taps = 'margins'; // margins, forward, none
  String spread = 'auto'; // auto, off
  bool horizontal = false; // lay vertical books out across
  bool lineGuide = false;
  bool showPage = true;
  bool showPagesLeft = true;
  bool showPercent = true;
  bool showTimeLeft = true;
  String statusShows =
      'chapter'; // tapped through: chapter, book, pages, percent
  String translateTo = ''; // a language code; empty: the device's
  List<String> recentTranslateTo = []; // the last few chosen
  String dictionary = 'youdao'; // an id in lookup_sources.dart
  String translator = 'google'; // google, apple, deepl, azure or ai
  String accent = 'uk'; // the pronunciation shown and played: uk or us
  String lookupSide =
      'dictionary'; // the side a long press opens: the last used
  String azureRegion = ''; // the Azure Translator resource's region
  String aiUrl = ''; // an OpenAI-compatible API's base URL
  String aiModel = ''; // the model it runs
  bool instantLookup = true; // a long-pressed word opens its card at once
  String lookupEdge = 'auto'; // the card's edge: auto, top or bottom
  String highlightColor = 'yellow'; // a new highlight's: the last chosen
  bool highlightUnderline = false;
  // Anki cards from saved words: AnkiMobile's add-note link on iOS,
  // AnkiConnect elsewhere.
  String ankiDeck = 'Default';
  String ankiNoteType = 'Basic';
  String ankiFront = 'Front';
  String ankiBack = 'Back';
  String ankiProfile = ''; // AnkiMobile's; empty: the open one
  String voice =
      ''; // read-aloud's, as JSON name and locale; empty: the system's

  /// Reading pace in characters per minute, learned as pages are read.
  double pace = 0;

  factory BookReaderOptions.fromJson(Map<String, dynamic> j) {
    final o = BookReaderOptions();
    T v<T>(String k, T d) => j[k] is T ? j[k] as T : d;
    double n(String k, double d) => (j[k] as num?)?.toDouble() ?? d;
    return o
      ..theme = v('theme', o.theme)
      ..customBg = v('customBg', o.customBg)
      ..customFg = v('customFg', o.customFg)
      ..font = v('font', o.font)
      ..fontSize = v('fontSize', o.fontSize)
      ..lineHeight = n('lineHeight', o.lineHeight)
      ..margin = v('margin', o.margin)
      ..maxWidth = v('maxWidth', o.maxWidth)
      ..justify = v('justify', o.justify)
      ..hyphenate = v('hyphenate', o.hyphenate)
      ..letterSpacing = n('letterSpacing', o.letterSpacing)
      ..wordSpacing = n('wordSpacing', o.wordSpacing)
      ..paragraphs = v('paragraphs', o.paragraphs)
      ..bold = v('bold', o.bold)
      ..publisherStyles = v('publisherStyles', o.publisherStyles)
      ..bookView = v('bookView', o.bookView)
      ..webView = v('webView', o.webView)
      ..stopAtChapterEnds = v('stopAtChapterEnds', o.stopAtChapterEnds)
      ..pageTurn = v('pageTurn', o.pageTurn)
      ..taps = v('taps', o.taps)
      ..spread = v('spread', o.spread)
      ..horizontal = v('horizontal', o.horizontal)
      ..lineGuide = v('lineGuide', o.lineGuide)
      ..showPage = v('showPage', o.showPage)
      ..showPagesLeft = v('showPagesLeft', o.showPagesLeft)
      ..showPercent = v('showPercent', o.showPercent)
      ..showTimeLeft = v('showTimeLeft', o.showTimeLeft)
      ..statusShows = v('statusShows', o.statusShows)
      ..translateTo = v('translateTo', o.translateTo)
      ..recentTranslateTo = [
        ...?(j['recentTranslateTo'] as List?)?.whereType<String>(),
      ]
      ..dictionary = switch (v('dictionary', o.dictionary)) {
        // The card before 0.9.109 ("Card"), Youdao's since.
        'wiktionary' => 'youdao',
        final d => d,
      }
      ..translator = v('translator', o.translator)
      ..accent = v('accent', o.accent)
      ..lookupSide = v('lookupSide', o.lookupSide)
      ..azureRegion = v('azureRegion', o.azureRegion)
      ..aiUrl = v('aiUrl', o.aiUrl)
      ..aiModel = v('aiModel', o.aiModel)
      ..instantLookup = v('instantLookup', o.instantLookup)
      ..lookupEdge = v('lookupEdge', o.lookupEdge)
      ..highlightColor = v('highlightColor', o.highlightColor)
      ..highlightUnderline = v('highlightUnderline', o.highlightUnderline)
      ..ankiDeck = v('ankiDeck', o.ankiDeck)
      ..ankiNoteType = v('ankiNoteType', o.ankiNoteType)
      ..ankiFront = v('ankiFront', o.ankiFront)
      ..ankiBack = v('ankiBack', o.ankiBack)
      ..ankiProfile = v('ankiProfile', o.ankiProfile)
      ..voice = v('voice', o.voice)
      ..pace = n('pace', o.pace);
  }

  Map<String, dynamic> toJson() => {
    'theme': theme,
    'customBg': customBg,
    'customFg': customFg,
    'font': font,
    'fontSize': fontSize,
    'lineHeight': lineHeight,
    'margin': margin,
    'maxWidth': maxWidth,
    'justify': justify,
    'hyphenate': hyphenate,
    'letterSpacing': letterSpacing,
    'wordSpacing': wordSpacing,
    'paragraphs': paragraphs,
    'bold': bold,
    'publisherStyles': publisherStyles,
    'bookView': bookView,
    'webView': webView,
    'stopAtChapterEnds': stopAtChapterEnds,
    'pageTurn': pageTurn,
    'taps': taps,
    'spread': spread,
    'horizontal': horizontal,
    'lineGuide': lineGuide,
    'showPage': showPage,
    'showPagesLeft': showPagesLeft,
    'showPercent': showPercent,
    'showTimeLeft': showTimeLeft,
    'statusShows': statusShows,
    'translateTo': translateTo,
    'recentTranslateTo': recentTranslateTo,
    'dictionary': dictionary,
    'translator': translator,
    'accent': accent,
    'lookupSide': lookupSide,
    'azureRegion': azureRegion,
    'aiUrl': aiUrl,
    'aiModel': aiModel,
    'instantLookup': instantLookup,
    'lookupEdge': lookupEdge,
    'highlightColor': highlightColor,
    'highlightUnderline': highlightUnderline,
    'ankiDeck': ankiDeck,
    'ankiNoteType': ankiNoteType,
    'ankiFront': ankiFront,
    'ankiBack': ankiBack,
    'ankiProfile': ankiProfile,
    'voice': voice,
    'pace': pace,
  };

  BookReaderOptions copy() => BookReaderOptions.fromJson(toJson());

  /// The colors in use: [theme], with Auto following the system.
  BookTheme get colors {
    if (theme == 'custom') {
      final bg = Color(customBg);
      return BookTheme(
        'custom',
        bg,
        Color(customFg),
        bg.computeLuminance() < 0.4
            ? const Color(0xFF64B5FF)
            : const Color(0xFF1A64C8),
        dark: bg.computeLuminance() < 0.4,
      );
    }
    final id = theme == 'auto'
        ? (SchedulerBinding.instance.platformDispatcher.platformBrightness ==
                  Brightness.dark
              ? 'night'
              : 'white')
        : theme;
    return bookThemes.firstWhere(
      (t) => t.id == id,
      orElse: () => bookThemes.first,
    );
  }

  String view(bool web) => web ? webView : bookView;

  /// The options the page applies; see `defaults` in assets/reader/reader.js.
  Map<String, dynamic> forPage({required bool web}) {
    final c = colors;
    String hex(Color x) =>
        '#${(x.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    return {
      'theme': {
        'bg': hex(c.bg),
        'fg': hex(c.fg),
        'link': hex(c.link),
        'dark': c.dark,
      },
      'font': font,
      'fontSize': fontSize,
      'lineHeight': lineHeight,
      'margin': margin,
      'maxWidth': maxWidth,
      'justify': justify,
      'hyphenate': hyphenate,
      'letterSpacing': letterSpacing,
      'wordSpacing': wordSpacing,
      'paragraphs': paragraphs,
      'bold': bold,
      'publisherStyles': publisherStyles,
      'view': view(web),
      'continuous': !stopAtChapterEnds,
      'pageTurn': pageTurn,
      'taps': taps,
      'spread': spread,
      'horizontal': horizontal,
      'lineGuide': lineGuide,
      'instantLookup': instantLookup,
      'highlightColor': highlightColor,
      'highlightUnderline': highlightUnderline,
    };
  }

  /// Options carried over from the old reader where they differ from its
  /// defaults.
  factory BookReaderOptions.fromNovelSettings(Settings s) {
    final o = BookReaderOptions();
    final size = s.novelFontSize ?? 14;
    if (size != 14) o.fontSize = (size / 14 * 100).round().clamp(50, 300);
    final bg = s.novelReaderTheme ?? '#292832';
    final fg = s.novelReaderTextColor ?? '#CCCCCC';
    if (bg.toUpperCase() != '#292832' || fg.toUpperCase() != '#CCCCCC') {
      final b = int.tryParse(bg.replaceFirst('#', ''), radix: 16);
      final f = int.tryParse(fg.replaceFirst('#', ''), radix: 16);
      if (b != null && f != null) {
        o
          ..theme = 'custom'
          ..customBg = 0xFF000000 | (b & 0xFFFFFF)
          ..customFg = 0xFF000000 | (f & 0xFFFFFF);
      }
    }
    final line = s.novelReaderLineHeight ?? 1.5;
    if (line != 1.5) o.lineHeight = line;
    final padding = s.novelReaderPadding ?? 16;
    if (padding != 16) o.margin = (padding / 3.9).round().clamp(0, 20);
    o.justify = s.novelTextAlign != NovelTextAlign.left;
    o.font = switch (s.novelFontFamily) {
      'OpenDyslexic' => '"OpenDyslexic", sans-serif',
      'Lexend' => '"Lexend", sans-serif',
      'AtkinsonHyperlegible' => '"Atkinson Hyperlegible", sans-serif',
      _ => o.font,
    };
    return o;
  }
}

final bookReaderOptionsProvider =
    NotifierProvider<BookReaderOptionsNotifier, BookReaderOptions>(
      BookReaderOptionsNotifier.new,
    );

class BookReaderOptionsNotifier extends Notifier<BookReaderOptions> {
  @override
  BookReaderOptions build() {
    final saved = settingsRepository.current.bookReaderOptions;
    if (saved != null) {
      try {
        return BookReaderOptions.fromJson(
          jsonDecode(saved) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
    return BookReaderOptions.fromNovelSettings(settingsRepository.current);
  }

  void set(void Function(BookReaderOptions o) change) {
    final next = state.copy();
    change(next);
    _save(next);
  }

  /// Restores the defaults, keeping each kind's view, the lookup and Anki
  /// settings, the learned pace and custom colors. Returns the options it
  /// replaced, for [restore].
  BookReaderOptions reset() {
    final before = state;
    final keep = state.toJson();
    _save(
      BookReaderOptions.fromJson({
        ...BookReaderOptions().toJson(),
        for (final k in const [
          'bookView',
          'webView',
          'translateTo',
          'recentTranslateTo',
          'dictionary',
          'translator',
          'accent',
          'lookupSide',
          'azureRegion',
          'aiUrl',
          'aiModel',
          'instantLookup',
          'lookupEdge',
          'highlightColor',
          'highlightUnderline',
          'ankiDeck',
          'ankiNoteType',
          'ankiFront',
          'ankiBack',
          'ankiProfile',
          'voice',
          'pace',
          'customBg',
          'customFg',
        ])
          k: keep[k],
      }),
    );
    return before;
  }

  /// Puts back the options [reset] replaced.
  void restore(BookReaderOptions before) => _save(before.copy());

  /// Saves the options without a new state: the reading pace is updated in
  /// place as pages turn.
  void persist() => _write(state);

  void _save(BookReaderOptions next) {
    state = next;
    _write(next);
  }

  // Device-local: saving must not make these settings win a sync.
  void _write(BookReaderOptions o) => settingsRepository.updateLocalState(
    (s) => s.bookReaderOptions = jsonEncode(o.toJson()),
  );
}
