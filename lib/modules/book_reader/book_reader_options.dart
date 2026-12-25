import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Brightness;

import 'package:collection/collection.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';
import 'package:mangayomi/modules/read_aloud/speech_rules.dart';
import 'package:mangayomi/modules/read_aloud/voices.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/providers/theme_mode_state_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

/// Stored on this device only.
class BookReaderOptions {
  BookReaderOptions();

  String theme = 'auto'; // a [bookThemes] id, auto or custom
  String lightTheme = 'white'; // what auto is while the app is light
  String darkTheme = 'night'; // and while it is dark
  bool? appDark; // as set by hand; null: as the device is. Not stored here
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
  int autoScrollWpm = 200; // words a minute while the page moves by itself
  bool showPage = true;
  bool showPagesLeft = true;
  bool showPercent = true;
  bool showTimeLeft = true;
  String statusShows =
      'chapter'; // tapped through: chapter, book, pages, percent
  bool translateParagraphs = false; // a translation under each paragraph
  String translateTo = ''; // a language code; empty: the device's
  String translateSecond =
      ''; // for text already in that one; empty: the device's
  List<String> recentTranslateTo = []; // the last few chosen
  /// Dictionaries the order doesn't name follow it; switched off as "group:id".
  Map<String, List<String>> dictionaryOrder = {};
  List<String> dictionariesOff = [];
  String translator = 'google'; // google, apple, deepl, azure or ai
  String accent = 'uk'; // the pronunciation shown and played: uk or us
  String lookupSide =
      'dictionary'; // the side a long press opens: the last used
  String azureRegion = ''; // the Azure Translator resource's region
  String aiUrl = ''; // an OpenAI-compatible API's base URL
  String aiModel = ''; // the model it runs
  /// Empty: whatever is set up. aiModel is "custom"'s model.
  String askService = '';
  Map<String, String> askModels = {};
  // What came of asking models with the keys of this device (TriedModels).
  Map<String, Map<String, Map<String, Object?>>> askTried = {};
  String askSort = 'both'; // the model list's order (AskSort)
  int askPatience = 10; // seconds a model has to answer a check
  String askComputerUrl = '';
  bool askInBook = false; // answers in the book's language, not the app's
  Map<String, bool> askInBookFor = {}; // as switched on the card, by language
  List<String> askTold = []; // services the card has said what they get
  bool askAtOnce = true; // what the words mean, as Ask AI opens
  bool askDeviceStandIn = true; // its model, when the service doesn't answer
  bool askLong = false; // longer answers
  // The questions' order (askOffers), those off, and keyless services added.
  List<String> askQuestions = [];
  List<String> askQuestionsOff = [];
  List<String> askAdded = [];
  bool instantLookup = true; // a long-pressed word opens its card at once
  String lookupEdge = 'auto'; // the card's edge: auto, top or bottom
  String highlightColor = 'yellow'; // a new highlight's: the last chosen
  bool highlightUnderline = false;
  // Anki cards go by AnkiMobile's link on iOS, AnkiConnect elsewhere.
  String ankiDeck = 'Default';
  String ankiNoteType = 'Basic';
  String ankiFront = 'Front';
  String ankiBack = 'Back';
  String ankiProfile = ''; // AnkiMobile's; empty: the open one
  /// By [voiceKey]; a language without one gets the best voice installed.
  Map<String, Voice> voices = {};
  List<SpeechRule> speechRules = []; // read-aloud's pronunciation rules

  /// Characters a minute, learned as pages are read.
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
      ..autoScrollWpm = v('autoScrollWpm', o.autoScrollWpm)
      ..showPage = v('showPage', o.showPage)
      ..showPagesLeft = v('showPagesLeft', o.showPagesLeft)
      ..showPercent = v('showPercent', o.showPercent)
      ..showTimeLeft = v('showTimeLeft', o.showTimeLeft)
      ..statusShows = v('statusShows', o.statusShows)
      ..translateParagraphs = v('translateParagraphs', o.translateParagraphs)
      ..translateTo = v('translateTo', o.translateTo)
      ..translateSecond = v('translateSecond', o.translateSecond)
      ..recentTranslateTo = [
        ...?(j['recentTranslateTo'] as List?)?.whereType<String>(),
      ]
      ..dictionaryOrder = _dictionaryOrder(j['dictionaryOrder'])
      ..dictionariesOff = [
        ...?(j['dictionariesOff'] as List?)?.whereType<String>(),
      ]
      ..translator = v('translator', o.translator)
      ..accent = v('accent', o.accent)
      ..lookupSide = v('lookupSide', o.lookupSide)
      ..azureRegion = v('azureRegion', o.azureRegion)
      ..aiUrl = v('aiUrl', o.aiUrl)
      ..aiModel = v('aiModel', o.aiModel)
      ..askService = v('askService', o.askService)
      ..askModels = {
        if (j['askModels'] case final Map models)
          for (final MapEntry(:key, :value) in models.entries)
            if (value is String) '$key': value,
      }
      ..askTried = {
        if (j['askTried'] case final Map accounts)
          for (final MapEntry(:key, :value) in accounts.entries)
            if (value is Map)
              '$key': {
                for (final MapEntry(:key, :value) in value.entries)
                  if (value is Map) '$key': {...value.cast<String, Object?>()},
              },
      }
      ..askSort = v('askSort', o.askSort)
      ..askPatience = v('askPatience', o.askPatience)
      ..askComputerUrl = v('askComputerUrl', o.askComputerUrl)
      ..askInBook = v('askInBook', o.askInBook)
      ..askInBookFor = {
        if (j['askInBookFor'] case final Map languages)
          for (final MapEntry(:key, :value) in languages.entries)
            if (value is bool) '$key': value,
      }
      ..askTold = [...?(j['askTold'] as List?)?.whereType<String>()]
      ..askAtOnce = v('askAtOnce', o.askAtOnce)
      ..askDeviceStandIn = v('askDeviceStandIn', o.askDeviceStandIn)
      ..askLong = v('askLong', o.askLong)
      ..askQuestions = [...?(j['askQuestions'] as List?)?.whereType<String>()]
      ..askQuestionsOff = [
        ...?(j['askQuestionsOff'] as List?)?.whereType<String>(),
      ]
      ..askAdded = [...?(j['askAdded'] as List?)?.whereType<String>()]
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

  static Map<String, List<String>> _dictionaryOrder(Object? saved) => {
    if (saved is Map)
      for (final MapEntry(:key, :value) in saved.entries)
        if (value is List) '$key': [...value.whereType<String>()],
  };

  static Voice _voice(Map v) => {
    for (final MapEntry(:key, :value) in v.entries)
      if (value is String) '$key': value,
  };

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
    'autoScrollWpm': autoScrollWpm,
    'showPage': showPage,
    'showPagesLeft': showPagesLeft,
    'showPercent': showPercent,
    'showTimeLeft': showTimeLeft,
    'statusShows': statusShows,
    'translateParagraphs': translateParagraphs,
    'translateTo': translateTo,
    'translateSecond': translateSecond,
    'recentTranslateTo': recentTranslateTo,
    'dictionaryOrder': dictionaryOrder,
    'dictionariesOff': dictionariesOff,
    'translator': translator,
    'accent': accent,
    'lookupSide': lookupSide,
    'azureRegion': azureRegion,
    'aiUrl': aiUrl,
    'aiModel': aiModel,
    'askService': askService,
    'askModels': askModels,
    'askTried': askTried,
    'askSort': askSort,
    'askPatience': askPatience,
    'askComputerUrl': askComputerUrl,
    'askInBook': askInBook,
    'askInBookFor': askInBookFor,
    'askTold': askTold,
    'askAtOnce': askAtOnce,
    'askDeviceStandIn': askDeviceStandIn,
    'askLong': askLong,
    'askQuestions': askQuestions,
    'askQuestionsOff': askQuestionsOff,
    'askAdded': askAdded,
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

  BookReaderOptions copy() =>
      BookReaderOptions.fromJson(toJson())..appDark = appDark;

  BookTheme get colors => colorsOf(theme);

  BookTheme colorsOf(String id) {
    if (id == 'auto') {
      final dark =
          appDark ??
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

  /// As `defaults` in assets/reader/state.js takes them.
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

/// What a person set up, which backups and sync carry; the rest is this device's.
const lookupOptionKeys = [
  'translator',
  'translateTo',
  'translateSecond',
  'recentTranslateTo',
  'azureRegion',
  'dictionaryOrder',
  'dictionariesOff',
  'accent',
  'askService',
  'askModels',
  'aiUrl',
  'aiModel',
  'askComputerUrl',
  'askInBook',
  'askInBookFor',
  'askAtOnce',
  'askDeviceStandIn',
  'askLong',
  'askQuestions',
  'askQuestionsOff',
  'askAdded',
  'voices',
  'speechRules',
  'ankiDeck',
  'ankiNoteType',
  'ankiFront',
  'ankiBack',
  'ankiProfile',
];

Map<String, dynamic> _decoded(String? json) {
  try {
    return jsonDecode(json!) as Map<String, dynamic>;
  } catch (_) {
    return {};
  }
}

/// What a newer app set up beyond these keys stays.
String _lookupPart(Map<String, dynamic> all, [String? held]) => jsonEncode({
  ..._decoded(held),
  for (final key in lookupOptionKeys) key: all[key],
});

final _untouched = _lookupPart(BookReaderOptions().toJson());

/// For a backup from before the lookup setup was kept apart; null when none.
String? lookupPartOf(String? bookReaderOptions) {
  if (bookReaderOptions == null) return null;
  final part = _lookupPart(
    BookReaderOptions.fromJson(_decoded(bookReaderOptions)).toJson(),
  );
  return part == _untouched ? null : part;
}

final bookReaderOptionsProvider =
    NotifierProvider<BookReaderOptionsNotifier, BookReaderOptions>(
      BookReaderOptionsNotifier.new,
    );

class BookReaderOptionsNotifier extends Notifier<BookReaderOptions> {
  @override
  BookReaderOptions build() {
    ref.watch(settingsRowProvider);
    final settings = settingsRepository.current;
    return BookReaderOptions.fromJson({
        ..._decoded(settings.bookReaderOptions),
        ..._decoded(settings.lookupOptions),
        ..._unwritten,
      })
      ..appDark = ref.watch(followSystemThemeStateProvider)
          ? null
          : ref.watch(themeModeStateProvider);
  }

  Timer? _writeTimer;

  /// Changed, not yet written: a sync or a restore can replace the settings
  /// first. Values, as a change by index may not fit the list that arrived.
  final _unwritten = <String, dynamic>{};

  /// A dragged slider is not a write per tick.
  void set(void Function(BookReaderOptions o) change) {
    final before = state.toJson();
    final next = state.copy();
    change(next);
    state = next;
    for (final MapEntry(:key, :value) in next.toJson().entries) {
      if (!const DeepCollectionEquality().equals(value, before[key])) {
        _unwritten[key] = value;
      }
    }
    _writeTimer?.cancel();
    _writeTimer = Timer(const Duration(milliseconds: 400), persist);
  }

  BookReaderOptions reset() {
    final before = state;
    final keep = state.toJson();
    _save(
      BookReaderOptions.fromJson({
        ...BookReaderOptions().toJson(),
        for (final k in const [
          ...lookupOptionKeys,
          'bookView',
          'webView',
          'translateParagraphs',
          'lookupSide',
          'askTold',
          'askTried',
          'askSort',
          'askPatience',
          'instantLookup',
          'lookupEdge',
          'highlightColor',
          'highlightUnderline',
          'pace',
          'autoScrollWpm',
          'customBg',
          'customFg',
        ])
          k: keep[k],
      })..appDark = before.appDark,
    );
    return before;
  }

  void restore(BookReaderOptions before) => _save(before.copy());

  /// No new state: the reading pace is updated in place as pages turn.
  void persist() {
    _writeTimer?.cancel();
    _write(state);
    _unwritten.clear();
  }

  void _save(BookReaderOptions next) {
    state = next;
    persist();
  }

  // The page's look is this device's own: saving it must not win a sync.
  void _write(BookReaderOptions o) => settingsRepository.update((s) {
    final all = o.toJson();
    s.bookReaderOptions = jsonEncode(all);
    // A new device's defaults must not erase what another one set up.
    if (s.lookupOptions != null || _lookupPart(all) != _untouched) {
      s.lookupOptions = _lookupPart(all, s.lookupOptions);
    }
  });
}
