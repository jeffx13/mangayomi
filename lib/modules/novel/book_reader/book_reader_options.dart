import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Brightness;

import 'package:flutter/painting.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/novel/tts/speech_rules.dart';
import 'package:mangayomi/modules/novel/tts/voices.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/downloaded_file.dart';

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
    for (var alpha = 0.55; alpha < 1; alpha += 0.05) {
      final c = Color.alphaBlend(fg.withValues(alpha: alpha), bg);
      if (contrastRatio(c, bg) >= 4.5) return c;
    }
    return fg;
  }
}

/// The WCAG contrast ratio of two colors.
double contrastRatio(Color x, Color y) {
  final a = x.computeLuminance(), b = y.computeLuminance();
  return (a > b ? a + 0.05 : b + 0.05) / (a > b ? b + 0.05 : a + 0.05);
}

/// The link color of a custom theme: the better of a light and a dark blue
/// on [bg], or [fg] when neither reads.
Color customLinkColor(Color bg, Color fg) {
  const light = Color(0xFF64B5FF), dark = Color(0xFF1A64C8);
  final best = contrastRatio(light, bg) >= contrastRatio(dark, bg)
      ? light
      : dark;
  return contrastRatio(best, bg) >= 4.5 ? best : fg;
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

/// A typeface for Chinese books, which the [bookFonts] have no characters of.
class ChineseFont {
  const ChineseFont(this.id, this.label, [this.file]);

  /// The page's name for it (chineseFaces in assets/reader/reader.js).
  final String id;
  final String label;

  /// Downloaded when the font is first picked; null for one that is there.
  final DownloadedFile? file;
}

/// The book's own, the system's, then Noto Serif SC and LXGW WenKai Lite (both
/// OFL 1.1) from their makers, since an iPhone has no such typefaces.
final chineseFonts = [
  const ChineseFont('original', 'Original'),
  const ChineseFont('heiti', '黑体'),
  ChineseFont(
    'song',
    '宋体',
    DownloadedFile(
      'fonts/NotoSerifSC-Regular.otf',
      'https://raw.githubusercontent.com/notofonts/noto-cjk/Serif2.003/Serif/SubsetOTF/SC/NotoSerifSC-Regular.otf',
      11625800,
    ),
  ),
  ChineseFont(
    'kai',
    '楷体',
    DownloadedFile(
      'fonts/LXGWWenKaiLite-Regular.ttf',
      'https://github.com/lxgw/LxgwWenKai-Lite/releases/download/v1.530/LXGWWenKaiLite-Regular.ttf',
      13949472,
    ),
  ),
];

/// The book reader's layout and display options, stored on this device only.
class BookReaderOptions {
  BookReaderOptions();

  String theme = 'auto'; // a [bookThemes] id, auto or custom
  String lightTheme = 'white'; // what auto is while the system is light
  String darkTheme = 'night'; // and while it is dark
  int customBg = 0xFF292832;
  int customFg = 0xFFCCCCCC;
  String font = 'original';
  String fontZh = 'original'; // a [chineseFonts] id, for Chinese books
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
  String translateSecond =
      ''; // for text already in that one; empty: the device's
  List<String> recentTranslateTo = []; // the last few chosen
  String dictionary = 'youdao'; // an id in lookup_sources.dart
  String dictionaryZh = 'guifan'; // the one for Chinese words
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
  // Read aloud's voice for each language, by [voiceKey]; a language without
  // one is read in the best voice installed.
  Map<String, Voice> voices = {};
  List<SpeechRule> speechRules = []; // read-aloud's pronunciation rules

  /// Reading pace in characters per minute, learned as pages are read.
  double pace = 0;

  factory BookReaderOptions.fromJson(Map<String, dynamic> j) {
    final o = BookReaderOptions();
    T v<T>(String k, T d) => j[k] is T ? j[k] as T : d;
    double n(String k, double d) => j[k] is num ? (j[k] as num).toDouble() : d;
    return o
      ..theme = v('theme', o.theme)
      ..lightTheme = v('lightTheme', o.lightTheme)
      ..darkTheme = v('darkTheme', o.darkTheme)
      ..customBg = v('customBg', o.customBg)
      ..customFg = v('customFg', o.customFg)
      ..font = v('font', o.font)
      ..fontZh = v('fontZh', o.fontZh)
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
      ..translateSecond = v('translateSecond', o.translateSecond)
      ..recentTranslateTo = [
        ...?(j['recentTranslateTo'] as List?)?.whereType<String>(),
      ]
      ..dictionary = switch (v('dictionary', o.dictionary)) {
        // Dictionaries the card doesn't offer (Oxford answers 403).
        'wiktionary' || 'oxford' => 'youdao',
        final d => d,
      }
      ..dictionaryZh = v('dictionaryZh', o.dictionaryZh)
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
      ..voices = {
        ..._oldVoice(j['voice']),
        if (j['voices'] case final Map voices)
          for (final MapEntry(:key, :value) in voices.entries)
            if (value is Map) '$key': _voice(value),
      }
      ..speechRules = [
        if (j['speechRules'] case final List rules)
          for (final r in rules)
            if (r is Map<String, dynamic>) SpeechRule.fromJson(r),
      ]
      ..pace = n('pace', o.pace);
  }

  static Voice _voice(Map v) => {
    for (final MapEntry(:key, :value) in v.entries)
      if (value is String) '$key': value,
  };

  /// The one voice for every language that was kept before, as JSON.
  static Map<String, Voice> _oldVoice(Object? json) {
    try {
      final v = _voice(jsonDecode(json as String) as Map);
      return {voiceKey(v['locale']!): v};
    } catch (_) {
      return const {};
    }
  }

  Map<String, dynamic> toJson() => {
    'theme': theme,
    'lightTheme': lightTheme,
    'darkTheme': darkTheme,
    'customBg': customBg,
    'customFg': customFg,
    'font': font,
    'fontZh': fontZh,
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
    'translateSecond': translateSecond,
    'recentTranslateTo': recentTranslateTo,
    'dictionary': dictionary,
    'dictionaryZh': dictionaryZh,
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
    'voices': voices,
    'speechRules': [for (final r in speechRules) r.toJson()],
    'pace': pace,
  };

  BookReaderOptions copy() => BookReaderOptions.fromJson(toJson());

  /// The colors in use: [theme], with Auto following the system.
  BookTheme get colors => colorsOf(theme);

  /// The colors theme [id] would have with these options.
  BookTheme colorsOf(String id) {
    if (id == 'auto') {
      final dark =
          SchedulerBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
      return colorsOf(dark ? darkTheme : lightTheme);
    }
    if (id == 'custom') {
      final bg = Color(customBg);
      return BookTheme(
        'custom',
        bg,
        Color(customFg),
        customLinkColor(bg, Color(customFg)),
        dark: bg.computeLuminance() < 0.4,
      );
    }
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
      'fontZh': fontZh,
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
      'lookupEdge': lookupEdge,
      'highlightColor': highlightColor,
      'highlightUnderline': highlightUnderline,
    };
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
    return BookReaderOptions();
  }

  Timer? _writeTimer;

  /// Applies [change] at once and writes it once the changes pause, so a
  /// dragged slider is not a write per tick; [persist] writes it sooner.
  void set(void Function(BookReaderOptions o) change) {
    final next = state.copy();
    change(next);
    state = next;
    _writeTimer?.cancel();
    _writeTimer = Timer(const Duration(milliseconds: 400), persist);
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
          'translateSecond',
          'recentTranslateTo',
          'dictionary',
          'dictionaryZh',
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
          'voices',
          'speechRules',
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
  void persist() {
    _writeTimer?.cancel();
    _write(state);
  }

  void _save(BookReaderOptions next) {
    state = next;
    persist();
  }

  // Device-local: saving must not make these settings win a sync.
  void _write(BookReaderOptions o) => settingsRepository.update(
    (s) => s.bookReaderOptions = jsonEncode(o.toJson()),
  );
}
