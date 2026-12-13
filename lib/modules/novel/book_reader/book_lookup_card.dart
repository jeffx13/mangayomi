import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/novel/book_reader/book_lookup_settings.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/translations.dart';
import 'package:mangayomi/modules/novel/book_reader/wiktionary.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shiori/shiori.dart';

/// Apple's dictionary, readings and translation, on iOS (`AppDelegate.swift`).
const _lookup = MethodChannel('com.kodjodevf.mangayomi.lookup');

Future<T?> lookupChannel<T>(String method, [Object? args]) async {
  if (!Platform.isIOS) return null;
  try {
    return await _lookup.invokeMethod<T>(method, args);
  } on MissingPluginException {
    return null;
  }
}

enum LookupSide { meaning, translation }

/// What the page asked to look up, and where it was selected.
class BookLookup {
  BookLookup.fromPage(
    Map<String, dynamic> m, {
    required Manga manga,
    required Chapter row,
    required this.side,
  }) : text = '${m['text'] ?? ''}',
       lang = '${m['lang'] ?? ''}',
       sentence = '${m['context'] ?? ''}',
       lower = m['lower'] == true,
       book = (
         title: manga.name ?? '',
         source: manga.source,
         link: manga.link,
         chapterUrl: row.url,
         cfi: m['cfi'] as String?,
       );

  final String text;

  /// The book's language tag.
  final String lang;
  final String sentence;

  /// Whether the selection is in the lower half of the screen, which puts
  /// the card at the top.
  final bool lower;

  /// The side to show; null keeps the card's current side.
  final LookupSide? side;

  /// Where a saved word was found.
  final ({
    String title,
    String? source,
    String? link,
    String? chapterUrl,
    String? cfi,
  })
  book;

  /// The selection without the punctuation around it.
  String get term => lookupTerm(text);
}

/// Strips the punctuation around [text].
String lookupTerm(String text) => text.trim().replaceAll(
  RegExp(r'^[^\p{L}\p{N}]+|[^\p{L}\p{N}]+$', unicode: true),
  '',
);

/// For Define when iOS Dictionary is chosen first: opens Apple's dictionary
/// instead of the card when it has the word. Returns whether it opened.
Future<bool> appleDictionaryFirst(WidgetRef ref, BookLookup lookup) async {
  if (!Platform.isIOS ||
      ref.read(bookReaderOptionsProvider).dictionary != 'apple') {
    return false;
  }
  if (await lookupChannel<bool>('hasDefinition', lookup.term) != true) {
    return false;
  }
  await lookupChannel<void>('showDefinition', lookup.term);
  return true;
}

// ---------------------------------------------------------------------------
// The card
// ---------------------------------------------------------------------------

/// Whether [text] is short enough for a dictionary: three words at most.
bool lookupIsShort(String text) =>
    text.length <= 60 && text.trim().split(RegExp(r'\s+')).length <= 3;

/// A translated passage: Apple's on-device translation, with [status]
/// saying why there is no [text] (download, unsupported, same, error), or
/// Google's.
typedef TextTranslation = ({
  String? text,
  String? reading,
  String source,
  String? status,
});

/// Translates [text] into [target]: on iOS with Apple's on-device
/// translation, which keeps the book's text on the phone; elsewhere with
/// Google.
Future<TextTranslation> translateText(
  String text,
  String lang,
  String target,
) async {
  if (Platform.isIOS) {
    final r =
        await lookupChannel<Map<Object?, Object?>>('translate', {
          'text': text,
          'lang': lang,
          'target': target,
        }) ??
        const {};
    final translated = r['text'] as String?;
    return (
      text: translated,
      reading: null,
      source: '${r['source'] ?? lang}',
      status: translated == null ? '${r['status'] ?? 'error'}' : null,
    );
  }
  final g = await googleTranslate(
    text.length > 1500 ? text.substring(0, 1500) : text,
    target,
  );
  final same = baseLanguage(g.source) == baseLanguage(target);
  return (
    text: same ? null : g.text,
    reading: g.reading,
    source: g.source,
    status: same ? 'same' : null,
  );
}

/// Translates the word in [text] into [target] with Google's dictionary,
/// with readings for Chinese and Japanese candidates on iOS.
Future<MachineTranslation> translateWord(String text, String target) async {
  final g = await googleTranslate(text, target, dictionary: true);
  final script = baseLanguage(target);
  if (!Platform.isIOS || (script != 'zh' && script != 'ja')) return g;
  Future<Candidate> read(Candidate c) async => (
    term: c.term,
    back: c.back,
    reading:
        c.reading ??
        await lookupChannel<String>('readings', {
          'text': c.term,
          'lang': target,
        }),
  );
  return (
    text: g.text,
    reading: g.reading,
    source: g.source,
    base: g.base,
    parts: [
      for (final p in g.parts)
        (
          part: p.part,
          gloss: p.gloss,
          terms: await Future.wait(p.terms.map(read)),
        ),
    ],
  );
}

/// Starts looking up a short selection while the menu shows, so Define,
/// and Translate if it was the last side used, open with the answer ready.
void prefetchLookup(String text, String lang, BookReaderOptions o) {
  final term = lookupTerm(text);
  if (term.isEmpty || !lookupIsShort(term)) return;
  void ignore(Object _) {}
  unawaited(define(term, lang).then((_) {}, onError: ignore));
  if (o.lookupSide == 'translation') {
    unawaited(
      googleTranslate(
        term,
        translateTarget(o),
        dictionary: true,
      ).then((_) {}, onError: ignore),
    );
  }
}

/// The lookup card: docked at the bottom or the top (where the reader put
/// it, or away from the looked-up words), over a page that stays live.
/// Swipe it away from anywhere on it, or tap X; drag its header to expand.
/// Its two sides are meaning and translation; swiping sideways moves
/// between the word's entries.
class BookLookupCard extends ConsumerStatefulWidget {
  const BookLookupCard({
    super.key,
    required this.lookup,
    required this.colors,
    required this.onClose,
  });

  final BookLookup lookup;
  final BookTheme colors;
  final VoidCallback onClose;

  @override
  ConsumerState<BookLookupCard> createState() => _BookLookupCardState();
}

class _BookLookupCardState extends ConsumerState<BookLookupCard>
    with TickerProviderStateMixin {
  late LookupSide _side;
  late String _term;
  Future<Definitions>? _definitions;
  Future<MachineTranslation>? _word;
  Future<List<CandidateGroup>>? _meanings;
  Future<TextTranslation>? _text;
  Future<TextTranslation>? _sentence;
  Future<String?> _reading = Future.value();
  Future<bool?> _apple = Future.value();
  VocabularyWord? _saved;
  final _pages = PageController();
  int _page = 0;

  /// The card's height (without the safe area) and its offset toward its
  /// edge: dragging changes both every frame without a rebuild.
  late final _size = AnimationController.unbounded(vsync: this);
  late final _offset = AnimationController.unbounded(vsync: this);
  bool _top = false;
  double _edge = 0;
  double _min = 0;
  double _max = 0;
  bool _placed = false;

  @override
  void initState() {
    super.initState();
    _side =
        widget.lookup.side ??
        (ref.read(bookReaderOptionsProvider).lookupSide == 'translation'
            ? LookupSide.translation
            : LookupSide.meaning);
    _start(widget.lookup.term);
  }

  @override
  void didUpdateWidget(BookLookupCard old) {
    super.didUpdateWidget(old);
    // Only a new message from the page resets the card; a rebuild keeps the
    // side.
    if (identical(widget.lookup, old.lookup)) return;
    if (widget.lookup.side case final side?) _setSide(side);
    if (widget.lookup.text != old.lookup.text) _start(widget.lookup.term);
  }

  @override
  void dispose() {
    _pages.dispose();
    _size.dispose();
    _offset.dispose();
    super.dispose();
  }

  void _start(String term) {
    final lang = widget.lookup.lang;
    _term = term;
    _definitions = null;
    _word = null;
    _meanings = null;
    _text = null;
    _sentence = null;
    _reading = lookupChannel<String>('readings', {'text': term, 'lang': lang});
    _apple = lookupChannel<bool>('hasDefinition', term);
    _saved = vocabularyRepository.find(term, widget.lookup.sentence);
    _page = 0;
    if (_pages.hasClients) _pages.jumpToPage(0);
  }

  /// Shows [side], and remembers it for the next card.
  void _setSide(LookupSide side) {
    setState(() => _side = side);
    final name = side == LookupSide.translation ? 'translation' : 'meaning';
    if (ref.read(bookReaderOptionsProvider).lookupSide == name) return;
    // After the frame: this can run while the reader is building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(bookReaderOptionsProvider.notifier)
          .set((o) => o.lookupSide = name);
    });
  }

  Future<Definitions> _define() {
    final known = _definitions;
    if (known != null) return known;
    final term = _term;
    return _definitions = define(term, widget.lookup.lang).catchError((
      Object e,
    ) async {
      // Offline: Apple's dictionary needs no connection.
      if (e is! HttpException &&
          mounted &&
          _term == term &&
          _side == LookupSide.meaning &&
          await _apple == true &&
          mounted &&
          _term == term) {
        unawaited(lookupChannel<void>('showDefinition', term));
        widget.onClose();
      }
      throw e;
    });
  }

  String get _target => translateTarget(ref.read(bookReaderOptionsProvider));

  bool get _short => lookupIsShort(widget.lookup.text);

  Future<MachineTranslation> _translateWord() =>
      _word ??= translateWord(_term, _target);

  /// Wiktionary's translations by meaning, for English words only, since its
  /// translation tables are for English entries.
  Future<List<CandidateGroup>> _translateMeanings() => _meanings ??= () async {
    final lang = widget.lookup.lang;
    final english = lang.isEmpty
        ? await _translateWord().then(
            (g) => baseLanguage(g.source) == 'en',
            onError: (Object _) => false,
          )
        : baseLanguage(lang) == 'en';
    if (!english) return const <CandidateGroup>[];
    final base = await _translateWord().then(
      (g) => g.base,
      onError: (Object _) => null,
    );
    return wiktionaryTranslations(_term, _target, base: base);
  }();

  /// The selection translated as a passage: for a long selection, or on iOS
  /// when Google can't be reached.
  Future<TextTranslation> _translateText() => _text ??= translateText(
    _short ? _term : widget.lookup.text,
    widget.lookup.lang,
    _target,
  );

  Future<TextTranslation> _translateSentence() => _sentence ??= translateText(
    widget.lookup.sentence,
    widget.lookup.lang,
    _target,
  );

  /// The source language the translation detected, for the language picker.
  Future<String> _source() async {
    final fromWord = _word?.then((g) => g.source, onError: (Object _) => '');
    final fromText = _text?.then((t) => t.source, onError: (Object _) => '');
    final source = await (fromWord ?? fromText ?? Future.value(''));
    return source.isEmpty ? widget.lookup.lang : source;
  }

  // -------------------------------------------------------------------------
  // Actions
  // -------------------------------------------------------------------------

  /// The save or removal in progress and the word it is for, so a second
  /// tap on the same word waits for it.
  (String, Future<void>)? _saving;

  Future<void> _toggleSave() {
    final saving = _saving;
    if (saving != null && saving.$1 == _term) return saving.$2;
    final future = _saveOrRemove();
    final mine = (_term, future);
    _saving = mine;
    return future.whenComplete(() {
      if (identical(_saving, mine)) _saving = null;
    });
  }

  Future<void> _saveOrRemove() async {
    final l10n = context.l10n;
    final saved = _saved;
    if (saved != null) {
      await vocabularyRepository.delete([saved]);
      if (mounted) setState(() => _saved = null);
      botToast(l10n.book_lookup_removed, second: 2);
      return;
    }
    // Capture these now: another word may be looked up while they wait.
    final (term, l, definitions, word, text, reading) = (
      _term,
      widget.lookup,
      _define(),
      _word,
      _text,
      _reading,
    );
    Future<T?> settle<T>(Future<T>? f) => f == null
        ? Future.value()
        : f
              .timeout(const Duration(seconds: 8))
              .then<T?>((v) => v, onError: (Object _) => null);
    final defs = await settle(definitions);
    final translated = (await settle(word))?.text ?? (await settle(text))?.text;
    final entry = VocabularyWord(
      word: term,
      base: defs?.forms.firstOrNull?.base,
      lang: l.lang,
      reading: await reading,
      meaning: [
        if (defs != null)
          for (final s in defs.senses.take(3))
            '${s.part}: ${s.meanings.take(2).join('; ')}',
        if (translated != null && translated.isNotEmpty) translated,
      ].join('\n'),
      sentence: l.sentence,
      bookTitle: l.book.title,
      source: l.book.source,
      link: l.book.link,
      chapterUrl: l.book.chapterUrl,
      cfi: l.book.cfi,
    );
    await vocabularyRepository.save(entry);
    if (mounted && _term == term) setState(() => _saved = entry);
    botToast(l10n.book_lookup_saved, second: 2);
  }

  void _speak() =>
      unawaited(NovelTtsService.instance.speakWord(_term, widget.lookup.lang));

  /// Moves the card to the other edge, where the next cards open too.
  void _flip() => ref
      .read(bookReaderOptionsProvider.notifier)
      .set((o) => o.lookupEdge = _top ? 'bottom' : 'top');

  Duration get _motion => ShioriMotion.of(context, ShioriMotion.standard);

  TickerFuture _slide(double to, {Curve curve = Curves.easeOutCubic}) =>
      _offset.animateTo(to, duration: _motion, curve: curve);

  /// Slides the card off its edge, then closes it.
  void _dismiss() {
    _slide(
      _size.value + _edge,
      curve: Curves.easeInCubic,
    ).then((_) => widget.onClose());
  }

  /// Handles a drag of [dy] on the header: toward the edge it shrinks the
  /// card, then pushes it off; away from it, it brings the card back, then
  /// makes it taller.
  void _onDrag(double dy) {
    final toward = _top ? -dy : dy;
    if (toward > 0) {
      final room = _size.value - _min;
      final shrink = toward < room ? toward : room;
      _size.value -= shrink;
      _offset.value += toward - shrink;
    } else {
      final back = -toward < _offset.value ? -toward : _offset.value;
      _offset.value -= back;
      _size.value = (_size.value - toward - back).clamp(_min, _max);
    }
  }

  /// Handles the end of a drag, with [velocity] toward the card's edge.
  void _onDragEnd(double velocity) {
    if (velocity > 700 || _offset.value > 72) return _dismiss();
    unawaited(_slide(0));
    if (velocity < -700) {
      unawaited(
        _size.animateTo(_max, duration: _motion, curve: Curves.easeOutCubic),
      );
    }
  }

  /// A list overscrolled toward the card's edge moves the card, so it can be
  /// swiped away from anywhere.
  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical) return false;
    if (n is OverscrollNotification && n.dragDetails != null) {
      final toward = _top ? n.overscroll : -n.overscroll;
      if (toward > 0) _offset.value += toward;
    } else if (n is ScrollEndNotification && _offset.value > 0) {
      final v = n.dragDetails?.velocity.pixelsPerSecond.dy ?? 0;
      _onDragEnd(_top ? -v : v);
    }
    return false;
  }

  static const _physics = AlwaysScrollableScrollPhysics(
    parent: ClampingScrollPhysics(),
  );

  // -------------------------------------------------------------------------
  // Drawing
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final c = widget.colors;
    final base = Theme.of(context);
    final brightness = c.dark ? Brightness.dark : Brightness.light;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.link,
          brightness: brightness,
        ).copyWith(
          surface: Color.lerp(c.bg, c.fg, c.dark ? 0.1 : 0.05),
          onSurface: c.fg,
          onSurfaceVariant: c.fg.withValues(alpha: 0.7),
          primary: c.link,
        );
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.viewPaddingOf(context);
    final edge = ref.watch(
      bookReaderOptionsProvider.select((o) => o.lookupEdge),
    );
    final top = switch (edge) {
      'top' => true,
      'bottom' => false,
      _ => widget.lookup.lower,
    };
    _max = size.height * 0.85;
    _min = _max < 160 ? _max : 160;
    _edge = top ? pad.top : pad.bottom;
    if (!_placed || top != _top) {
      // Start off screen and slide in.
      if (!_placed) {
        _size.value = (size.height * 0.36).clamp(_max < 220 ? _max : 220, _max);
      }
      _offset.value = _size.value + _edge;
      _placed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_slide(0));
      });
    }
    _top = top;
    final radius = const Radius.circular(20); // shiori: the card's corners
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: top
            ? BorderRadius.vertical(bottom: radius)
            : BorderRadius.vertical(top: radius),
        boxShadow: const [BoxShadow(blurRadius: 10, color: ShioriScrim.shadow)],
      ),
      child: Padding(
        padding: EdgeInsets.only(
          top: top ? pad.top : 0,
          bottom: top ? 0 : pad.bottom,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              if (!top) _head(scheme),
              Expanded(
                child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(overscroll: false),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: _onScroll,
                    child: _side == LookupSide.meaning
                        ? _meaning(context)
                        : _translationSide(context),
                  ),
                ),
              ),
              if (top) _head(scheme),
            ],
          ),
        ),
      ),
    );
    return Positioned(
      left: 0,
      right: 0,
      top: top ? 0 : null,
      bottom: top ? null : 0,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Theme(
            data: base.copyWith(
              colorScheme: scheme,
              textTheme: base.textTheme.apply(
                bodyColor: c.fg,
                displayColor: c.fg,
              ),
              iconTheme: IconThemeData(color: scheme.onSurfaceVariant),
            ),
            child: AnimatedBuilder(
              animation: _offset,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, top ? -_offset.value : _offset.value),
                child: child,
              ),
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _size,
                  builder: (context, child) => SizedBox(
                    height: _size.value.clamp(_min, _max) + _edge,
                    child: child,
                  ),
                  child: card,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The grabber and header, which drag the card.
  Widget _head(ColorScheme scheme) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onVerticalDragUpdate: (d) => _onDrag(d.delta.dy),
    onVerticalDragEnd: (d) {
      final v = d.velocity.pixelsPerSecond.dy;
      _onDragEnd(_top ? -v : v);
    },
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_top) _header(context),
        _grabber(scheme),
        if (!_top) _header(context),
      ],
    ),
  );

  Widget _grabber(ColorScheme scheme) {
    final l10n = context.l10n;
    return SizedBox(
      height: 32,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(ShioriShape.pill),
            ),
          ),
          PositionedDirectional(
            end: 4,
            child: IconButton(
              tooltip: _top
                  ? l10n.book_lookup_to_bottom
                  : l10n.book_lookup_to_top,
              iconSize: 18,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 44, height: 32),
              icon: Icon(
                _top ? Icons.vertical_align_bottom : Icons.vertical_align_top,
              ),
              onPressed: _flip,
            ),
          ),
        ],
      ),
    );
  }

  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tts = NovelTtsService.instance;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, _top ? 8 : 0, 8, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _term,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge,
                ),
                FutureBuilder<String?>(
                  future: _reading,
                  builder: (context, r) => r.data?.isNotEmpty == true
                      ? Text(r.data!, style: TextStyle(color: scheme.primary))
                      : const SizedBox.shrink(),
                ),
                FutureBuilder<Definitions>(
                  future: _side == LookupSide.meaning ? _define() : null,
                  builder: (context, r) => r.data?.forms.isNotEmpty == true
                      ? Text(
                          r.data!.forms.map((f) => f.note).join('; '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontStyle: FontStyle.italic,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
          if (tts.isSupported)
            IconButton(
              tooltip: l10n.book_lookup_speak,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.volume_up_outlined),
              onPressed: tts.state == TtsState.stopped ? _speak : null,
            ),
          IconButton(
            tooltip: _saved == null
                ? l10n.book_lookup_save
                : l10n.book_lookup_saved,
            visualDensity: VisualDensity.compact,
            isSelected: _saved != null,
            icon: const Icon(Icons.bookmark_add_outlined),
            selectedIcon: Icon(Icons.bookmark_added, color: scheme.primary),
            onPressed: _toggleSave,
          ),
          _sideToggle(scheme),
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close),
            onPressed: _dismiss,
          ),
        ],
      ),
    );
  }

  /// The toggle between the two sides; each half is a full-size tap target.
  Widget _sideToggle(ColorScheme scheme) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ShioriShape.pill),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (side, icon, tip) in [
              (
                LookupSide.meaning,
                Icons.menu_book_outlined,
                l10n.book_lookup_meaning,
              ),
              (LookupSide.translation, Icons.translate, l10n.book_translate),
            ])
              Semantics(
                button: true,
                selected: side == _side,
                label: tip,
                excludeSemantics: true,
                child: Tooltip(
                  message: tip,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(ShioriShape.pill),
                    onTap: () => _setSide(side),
                    child: AnimatedContainer(
                      duration: ShioriMotion.of(context, ShioriMotion.fast),
                      width: 44,
                      height: 36,
                      decoration: BoxDecoration(
                        color: side == _side ? scheme.primaryContainer : null,
                        borderRadius: BorderRadius.circular(ShioriShape.pill),
                      ),
                      child: Icon(
                        icon,
                        size: 18,
                        color: side == _side
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _spinner() => const Padding(
    padding: EdgeInsets.all(16),
    child: Center(
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      ),
    ),
  );

  Widget _meaning(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<Definitions>(
      future: _define(),
      builder: (context, r) {
        if (r.connectionState != ConnectionState.done) {
          return _list([_spinner()]);
        }
        if (r.hasError) {
          return _message(
            l10n.book_lookup_failed,
            action: TextButton(
              onPressed: () => setState(() => _definitions = null),
              child: Text(l10n.retry),
            ),
          );
        }
        final senses = r.data!.senses;
        if (senses.isEmpty) return _noEntry(context);
        return Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: senses.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => _sense(context, senses[i]),
              ),
            ),
            _meaningFooter(context, senses.length),
          ],
        );
      },
    );
  }

  /// A scrolling list that moves the card when overscrolled.
  Widget _list(List<Widget> children, {EdgeInsets? padding}) => ListView(
    primary: false,
    physics: _physics,
    padding: padding ?? const EdgeInsets.fromLTRB(20, 4, 20, 8),
    children: children,
  );

  Widget _sense(BuildContext context, Sense s) {
    final scheme = Theme.of(context).colorScheme;
    final book = baseLanguage(widget.lookup.lang);
    return _list([
      Text(
        [
          if (s.word != _term) s.word,
          s.part,
          if (s.lang != book) s.language,
        ].where((x) => x.isNotEmpty).join(' · '),
        style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 6),
      for (final (i, m) in s.meanings.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(s.meanings.length == 1 ? m : '${i + 1}. $m'),
        ),
    ]);
  }

  Widget _meaningFooter(BuildContext context, int pages) {
    final scheme = Theme.of(context).colorScheme;
    final small = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 8),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: pages > 6
                ? Text(
                    '${_page + 1} / $pages',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  )
                : Row(
                    children: [
                      if (pages > 1)
                        for (var i = 0; i < pages; i++)
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == _page
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant.withValues(
                                      alpha: 0.3,
                                    ),
                            ),
                          ),
                    ],
                  ),
          ),
          _appleButton(context, style: small),
          TextButton(
            style: small,
            onPressed: () => launchUrl(
              Uri.https(
                'en.wiktionary.org',
                '/wiki/${Uri.encodeComponent(_term)}',
              ),
              mode: LaunchMode.externalApplication,
            ),
            child: const Text('Wiktionary'),
          ),
        ],
      ),
    );
  }

  Widget _appleButton(BuildContext context, {ButtonStyle? style}) =>
      FutureBuilder<bool?>(
        future: _apple,
        builder: (context, has) => has.data == true
            ? TextButton.icon(
                style: style,
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: Text(context.l10n.book_ios_dictionary),
                onPressed: () => lookupChannel<void>('showDefinition', _term),
              )
            : const SizedBox.shrink(),
      );

  Widget _noEntry(BuildContext context) {
    final l10n = context.l10n;
    final parts = partsToLookUp(_term);
    return _list([
      Text(l10n.book_lookup_no_entry(_term)),
      if (parts.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(l10n.book_lookup_try_part),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final p in parts)
              ActionChip(
                label: Text(p),
                onPressed: () => setState(() => _start(p)),
              ),
          ],
        ),
      ],
      Align(alignment: Alignment.centerLeft, child: _appleButton(context)),
    ]);
  }

  Widget _message(String text, {Widget? action}) => _list([
    Text(text),
    if (action != null) Align(alignment: Alignment.centerLeft, child: action),
  ]);

  // -------------------------------------------------------------------------
  // The translation side
  // -------------------------------------------------------------------------

  Widget _translationSide(BuildContext context) {
    final l10n = context.l10n;
    final target = translateTarget(ref.watch(bookReaderOptionsProvider));
    final text = widget.lookup.text;
    final sentence = widget.lookup.sentence;
    final short = _short;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ActionChip(
            avatar: const Icon(Icons.arrow_forward, size: 16),
            label: Text(languageName(target)),
            visualDensity: VisualDensity.compact,
            onPressed: () async {
              // The language detected so far; the picker doesn't wait for it.
              final source = await _source().timeout(
                const Duration(milliseconds: 300),
                onTimeout: () => widget.lookup.lang,
              );
              if (!context.mounted) return;
              await pickTranslateLanguage(context, ref, source: source);
              if (mounted) {
                setState(() {
                  _word = null;
                  _meanings = null;
                  _text = null;
                  _sentence = null;
                });
              }
            },
          ),
        ),
        Expanded(
          child: _list([
            if (short) _wordTranslation(context) else _passage(context, null),
            if (short &&
                sentence.isNotEmpty &&
                lookupTerm(sentence) != _term) ...[
              const SizedBox(height: 12),
              _sentenceTranslation(context),
            ],
            if (short) ...[_meaningGroups(context), _partGroups(context)],
          ], padding: const EdgeInsets.fromLTRB(20, 8, 20, 8)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Platform.isIOS
                    ? Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          icon: const Icon(Icons.translate, size: 18),
                          label: Text(l10n.book_lookup_translate_ios),
                          onPressed: () =>
                              lookupChannel<void>('showTranslation', text),
                        ),
                      )
                    : Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          icon: const Icon(Icons.open_in_new, size: 18),
                          label: const Text('Google Translate'),
                          onPressed: () => launchUrl(
                            Uri.https('translate.google.com', '/', {
                              'sl': 'auto',
                              'tl': googleLanguage(target),
                              'op': 'translate',
                              'text': text,
                            }),
                            mode: LaunchMode.externalApplication,
                          ),
                        ),
                      ),
              ),
              if (short)
                FutureBuilder<List<CandidateGroup>>(
                  future: _translateMeanings(),
                  builder: (context, r) => r.data?.isNotEmpty == true
                      ? TextButton(
                          onPressed: () => launchUrl(
                            Uri.https(
                              'en.wiktionary.org',
                              '/wiki/${Uri.encodeComponent(_term)}',
                            ),
                            mode: LaunchMode.externalApplication,
                          ),
                          child: Text(l10n.book_lookup_wiktionary_credit),
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// A word's translation: Google's, or Apple's on iOS as a fallback.
  Widget _wordTranslation(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<MachineTranslation>(
      future: _translateWord(),
      builder: (context, r) {
        if (r.connectionState != ConnectionState.done) return _spinner();
        final g = r.data;
        if (g == null) {
          // Google unreachable: use Apple's on-device translation.
          if (Platform.isIOS) return _passage(context, _term);
          return _failed(() => setState(() => _word = null));
        }
        if (baseLanguage(g.source) == baseLanguage(_target)) {
          return Text(l10n.book_lookup_same(languageName(_target)));
        }
        return _big(context, g.text, g.reading);
      },
    );
  }

  /// A translation in large type, with its reading.
  Widget _big(BuildContext context, String text, String? reading) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(text, style: theme.textTheme.titleMedium),
        if (reading != null)
          Text(reading, style: TextStyle(color: theme.colorScheme.primary)),
      ],
    );
  }

  Widget _failed(VoidCallback retry) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.book_lookup_translate_failed),
        TextButton(onPressed: retry, child: Text(l10n.retry)),
      ],
    );
  }

  /// A translated passage: the selection, or [word] on iOS without Google.
  Widget _passage(BuildContext context, String? word) {
    return FutureBuilder<TextTranslation>(
      future: word == null
          ? _translateText()
          : (_text ??= translateText(word, widget.lookup.lang, _target)),
      builder: (context, r) {
        if (r.connectionState != ConnectionState.done) return _spinner();
        final t = r.data;
        if (t == null) return _failed(() => setState(() => _text = null));
        if (t.text case final text?) return _big(context, text, t.reading);
        return _status(context, t);
      },
    );
  }

  /// Why Apple returned no translation, and what the reader can do about it.
  Widget _status(BuildContext context, TextTranslation t) {
    final l10n = context.l10n;
    final target = _target;
    final pair = '${languageName(t.source)} → ${languageName(target)}';
    return switch (t.status) {
      'download' => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.book_lookup_needs_download(pair)),
          FilledButton.tonalIcon(
            icon: const Icon(Icons.download, size: 18),
            label: Text(l10n.book_lookup_download),
            onPressed: () async {
              final ready = await lookupChannel<bool>('download', {
                'source': t.source,
                'target': target,
                'title': l10n.book_lookup_downloading(pair),
              });
              if (ready == true && mounted) {
                setState(() {
                  _text = null;
                  _sentence = null;
                });
              }
            },
          ),
        ],
      ),
      'unsupported' => Text(l10n.book_lookup_unsupported),
      'same' => Text(l10n.book_lookup_same(languageName(target))),
      _ => _failed(
        () => setState(() {
          _text = null;
          _sentence = null;
        }),
      ),
    };
  }

  /// The sentence containing the word, translated, which shows the meaning
  /// the word has there.
  Widget _sentenceTranslation(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final faint = theme.colorScheme.onSurfaceVariant;
    return FutureBuilder<TextTranslation>(
      future: _translateSentence(),
      builder: (context, r) {
        final t = r.data;
        final text = t?.text;
        // Mention a language download; other failures are not shown.
        if (t != null && t.status == 'download') return _status(context, t);
        if (text == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.book_lookup_in_sentence,
              style: theme.textTheme.labelMedium?.copyWith(color: faint),
            ),
            const SizedBox(height: 2),
            SelectableText(text),
          ],
        );
      },
    );
  }

  /// Wiktionary's translations, by meaning.
  Widget _meaningGroups(BuildContext context) =>
      FutureBuilder<List<CandidateGroup>>(
        future: _translateMeanings(),
        builder: (context, r) => _groups(
          context,
          r.data ?? const [],
          heading: context.l10n.book_lookup_by_meaning,
        ),
      );

  /// Google's candidates by part of speech, with their back-translations.
  Widget _partGroups(BuildContext context) => FutureBuilder<MachineTranslation>(
    future: _translateWord(),
    builder: (context, r) => _groups(
      context,
      r.data?.parts ?? const [],
      heading: context.l10n.book_lookup_by_part,
    ),
  );

  Widget _groups(
    BuildContext context,
    List<CandidateGroup> groups, {
    required String heading,
  }) {
    if (groups.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final faint = scheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            heading,
            style: theme.textTheme.labelMedium?.copyWith(color: faint),
          ),
          for (final g in groups)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    g.gloss.isEmpty ? g.part : g.gloss,
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        for (final (i, t) in g.terms.take(8).indexed) ...[
                          if (i > 0) const TextSpan(text: '  ·  '),
                          TextSpan(
                            text: t.term,
                            style: theme.textTheme.titleSmall,
                          ),
                          if (t.reading != null)
                            TextSpan(
                              text: ' ${t.reading}',
                              style: TextStyle(color: scheme.primary),
                            ),
                          if (t.back.isNotEmpty)
                            TextSpan(
                              text: ' (${t.back.take(3).join(', ')})',
                              style: TextStyle(color: faint),
                            ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
