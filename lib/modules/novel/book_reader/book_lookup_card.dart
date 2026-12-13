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
import 'package:mangayomi/modules/novel/book_reader/dictionary.dart';
import 'package:mangayomi/modules/novel/book_reader/offline_dictionary.dart';
import 'package:mangayomi/modules/novel/book_reader/translations.dart';
import 'package:mangayomi/modules/novel/book_reader/wiktionary.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shiori/shiori.dart';

/// Apple's dictionary, translation, on-device model and audio, on iOS
/// (`AppDelegate.swift`).
const _lookup = MethodChannel('com.kodjodevf.mangayomi.lookup');

Future<T?> lookupChannel<T>(String method, [Object? args]) async {
  if (!Platform.isIOS) return null;
  try {
    return await _lookup.invokeMethod<T>(method, args);
  } on MissingPluginException {
    return null;
  }
}

/// What the page asked to look up, and where it was selected.
class BookLookup {
  BookLookup.fromPage(
    Map<String, dynamic> m, {
    required Manga manga,
    required Chapter row,
  }) : text = '${m['text'] ?? ''}',
       lang = '${m['lang'] ?? ''}',
       sentence = '${m['context'] ?? ''}',
       lower = m['lower'] == true,
       top = (m['top'] as num?)?.toDouble(),
       bottom = (m['bottom'] as num?)?.toDouble(),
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

  /// The selection's top and bottom on the screen, in logical pixels.
  final double? top, bottom;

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

/// Whether Look up should open Apple's dictionary instead of the card: iOS
/// Dictionary is chosen first and has [lookup]'s word. Opening it is the
/// caller's, which knows whether the lookup is still current.
Future<bool> appleDictionaryFirst(WidgetRef ref, BookLookup lookup) async {
  if (!Platform.isIOS ||
      ref.read(bookReaderOptionsProvider).dictionary != 'apple' ||
      !lookupIsShort(lookup.text)) {
    return false;
  }
  return await lookupChannel<bool>('hasDefinition', lookup.term) == true;
}

final _cjk = RegExp(
  r'[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}\p{Script=Hangul}]',
  unicode: true,
);

/// Whether [text] is short enough for a dictionary: three words at most,
/// or eight characters of Chinese, Japanese or Korean, which have no spaces.
bool lookupIsShort(String text) {
  final t = text.trim();
  if (_cjk.hasMatch(t)) return t.runes.length <= 8;
  return t.length <= 60 && t.split(RegExp(r'\s+')).length <= 3;
}

/// A translated passage: Apple's on-device translation, with [status]
/// saying why there is no [text] (download, unsupported, same, error), or
/// Google's.
typedef TextTranslation = ({
  String? text,
  String? reading,
  String source,
  String? status,
});

final _passages = <String, Future<TextTranslation>>{};

/// Translates [text] into [target]: on iOS with Apple's on-device
/// translation, which keeps the book's text on the phone; elsewhere with
/// Google. Answers are cached; failures are retried next time.
Future<TextTranslation> translateText(String text, String lang, String target) {
  final key = '$target|$lang|$text';
  return _passages[key] ??=
      () async {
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
            // Google takes the text in the address: keep it well under its limit,
            // which Chinese reaches at a few hundred characters.
            var cut = text.length > 1500 ? text.substring(0, 1500) : text;
            while (Uri.encodeQueryComponent(cut).length > 6000) {
              cut = cut.substring(0, cut.length * 3 ~/ 4);
            }
            final g = await googleTranslate(cut, target);
            final same = baseLanguage(g.source) == baseLanguage(target);
            return (
              text: same ? null : g.text,
              reading: g.reading,
              source: g.source,
              status: same ? 'same' : null,
            );
          }()
          .whenComplete(() => trimCache(_passages))
          .then(
            (t) {
              if (t.status == 'error') _passages.remove(key);
              return t;
            },
            onError: (Object e) {
              _passages.remove(key);
              throw e;
            },
          );
}

/// [word]'s entry, with the offline dictionary when it is downloaded.
Future<WordEntry?> lookUpEntry(String word, String lang, String target) async =>
    lookUpWord(
      word,
      lang,
      target,
      offline: await OfflineDictionaryFiles.instance.dictionary,
    );

final _meanings = <String, Future<String?>>{};

/// What [word] means in [sentence], in a few words of [target], from
/// Apple's on-device model (iOS 26 with Apple Intelligence); null where
/// it isn't available.
Future<String?> meaningHere(String word, String sentence, String target) {
  if (!Platform.isIOS || sentence.isEmpty) return Future.value();
  final key = '$target|$word|$sentence';
  return _meanings[key] ??=
      lookupChannel<String>('explain', {
            'word': word,
            'sentence': sentence,
            'target': target,
          })
          .then(
            (s) => s?.trim().isEmpty ?? true ? null : s!.trim(),
            onError: (_) => null,
          )
          .whenComplete(() => trimCache(_meanings));
}

/// Starts looking up a short selection while the menu shows, so Look up
/// opens with the answer ready.
void prefetchLookup(
  String text,
  String sentence,
  String lang,
  BookReaderOptions o,
) {
  final term = lookupTerm(text);
  if (term.isEmpty || !lookupIsShort(term)) return;
  final target = translateTarget(o);
  void ignore(Object _) {}
  unawaited(lookUpEntry(term, lang, target).then((_) {}, onError: ignore));
  if (sentence.isNotEmpty) {
    unawaited(
      translateText(sentence, lang, target).then((_) {}, onError: ignore),
    );
  }
}

/// The card's answer for a word: the entry, and which of its senses the
/// sentence uses.
typedef _View = ({WordEntry? entry, int? match});

/// The lookup card: docked at the bottom or the top of a page that stays
/// live, as tall as its content up to 40% of the screen. For a word it
/// shows each sense in the target language with a one-line English
/// definition, the sense the sentence uses first, and the sentence
/// translated; for a longer selection, its translation. Swipe it away from
/// anywhere on it, or tap X; drag its header up or tap More for more.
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
  late String _term;
  Future<WordEntry?> _entry = Future.value();
  late Future<_View> _view;
  Future<TextTranslation>? _sentence;
  Future<TextTranslation>? _passage;
  Future<String?> _here = Future.value();
  Future<bool?> _apple = Future.value();

  /// The word's sound under it: Youdao's IPA, or Apple's pinyin or kana for
  /// Chinese and Japanese.
  Future<String?> _sound = Future.value();

  /// A sense the sentence or Apple's model points at after the card is up:
  /// marked where it is, not moved.
  int? _lateMatch;

  /// Counts lookups, so a late answer or a save touches only its own.
  int _gen = 0;
  VocabularyWord? _saved;
  bool _saving = false;
  bool _expanded = false;

  /// The card's offset toward its edge: dragging moves it every frame
  /// without a rebuild.
  late final _offset = AnimationController.unbounded(vsync: this);
  bool _top = false;

  /// Set when a lookup arrives: the next build picks its edge.
  bool _place = true;
  bool _shown = false;
  bool _closing = false;
  double _hidden = 0;
  double _drag = 0;

  @override
  void initState() {
    super.initState();
    _start(widget.lookup.term);
  }

  @override
  void didUpdateWidget(BookLookupCard old) {
    super.didUpdateWidget(old);
    // Only a new message from the page resets the card.
    final l = widget.lookup, was = old.lookup;
    if (identical(l, was)) return;
    if (_closing) {
      _closing = false;
      _offset.stop();
      unawaited(_slide(0));
    }
    if (l.text != was.text ||
        l.sentence != was.sentence ||
        l.book.cfi != was.book.cfi) {
      _start(l.term);
    }
    _place = true;
  }

  @override
  void dispose() {
    _offset.dispose();
    super.dispose();
  }

  String get _target => translateTarget(ref.read(bookReaderOptionsProvider));

  bool get _short => lookupIsShort(_term);

  void _start(String term) {
    final l = widget.lookup, target = _target, gen = ++_gen;
    _term = term;
    _expanded = false;
    _lateMatch = null;
    final short = lookupIsShort(term);
    final sentence = l.sentence.isEmpty || lookupTerm(l.sentence) == term
        ? null
        : l.sentence;
    _sentence = short && sentence != null
        ? translateText(sentence, l.lang, target)
        : null;
    _passage = short ? null : translateText(l.text, l.lang, target);
    _entry = short ? lookUpEntry(term, l.lang, target) : Future.value();
    _here = short && sentence != null
        ? meaningHere(term, sentence, target)
        : Future.value();
    _apple = short
        ? lookupChannel<bool>('hasDefinition', term)
        : Future.value(false);
    _sound = short
        ? _entry
              .then((e) => e?.phonetic, onError: (Object _) => null)
              .then(
                (ipa) async => ipa != null
                    ? '/$ipa/'
                    : await lookupChannel<String>('readings', {
                        'text': term,
                        'lang': l.lang,
                      }).then((r) => r, onError: (Object _) => null),
              )
        : Future.value();
    _saved = vocabularyRepository.find(term, l.sentence);
    final sentenceFuture = _sentence;
    final hereFuture = _here;
    // Wait briefly for the sentence, so its sense can come first without
    // the list reordering under the reader's eyes.
    final view = _view = _entry.then((e) async {
      if (e == null) return (entry: null, match: null);
      final t = await sentenceFuture
          ?.timeout(const Duration(milliseconds: 1500))
          .then((t) => t.text, onError: (Object _) => null);
      return (entry: e, match: t == null ? null : senseInContext(e.senses, t));
    });
    // Answers that come later only mark their sense.
    void mark(String? text) async {
      final v = await view.then<_View?>((v) => v, onError: (Object _) => null);
      final entry = v?.entry;
      if (text == null || entry == null || v?.match != null) return;
      final m = senseInContext(entry.senses, text);
      if (m != null && mounted && gen == _gen && _lateMatch == null) {
        setState(() => _lateMatch = m);
      }
    }

    sentenceFuture?.then((t) => mark(t.text), onError: (Object _) {});
    hereFuture.then(mark, onError: (Object _) {});
  }

  /// Which edge the card takes for [l]: the one chosen (or the half away
  /// from the words), unless the card would cover the words there and not
  /// at the other edge.
  bool _edgeFor(BookLookup l, Size size, EdgeInsets pad) {
    final top = switch (ref.read(bookReaderOptionsProvider).lookupEdge) {
      'top' => true,
      'bottom' => false,
      _ => l.lower,
    };
    final from = l.top, to = l.bottom;
    if (from == null || to == null) return top;
    bool covers(bool atTop) => atTop
        ? from < size.height * 0.4 + pad.top
        : to > size.height * 0.6 - pad.bottom;
    return covers(top) && !covers(!top) ? !top : top;
  }

  // -------------------------------------------------------------------------
  // Actions
  // -------------------------------------------------------------------------

  Future<void> _toggleSave() async {
    if (_saving) return;
    final l10n = context.l10n;
    final saved = _saved;
    if (saved != null) {
      setState(() => _saved = null);
      _saving = true;
      try {
        await vocabularyRepository.delete([saved]);
      } finally {
        _saving = false;
      }
      botToast(l10n.book_lookup_removed, second: 2);
      return;
    }
    final (term, l, view, passage, sound, gen) = (
      _term,
      widget.lookup,
      _view,
      _passage,
      _sound,
      _gen,
    );
    final draft = VocabularyWord(
      word: term,
      lang: l.lang,
      meaning: '',
      sentence: l.sentence,
      bookTitle: l.book.title,
      source: l.book.source,
      link: l.book.link,
      chapterUrl: l.book.chapterUrl,
      cfi: l.book.cfi,
    );
    // Show it saved at once; the meaning follows when it is known.
    setState(() => _saved = draft);
    _saving = true;
    try {
      final v = await view
          .timeout(const Duration(seconds: 6))
          .then<_View?>((v) => v, onError: (Object _) => null);
      final entry = v?.entry;
      if (entry != null) {
        draft
          ..base = entry.base
          ..reading = entry.phonetic ?? await sound
          ..meaning = vocabularyMeaning(
            entry,
            v?.match ?? (gen == _gen ? _lateMatch : null),
          );
      } else if (passage != null) {
        draft.meaning =
            (await passage
                .timeout(const Duration(seconds: 6))
                .then((t) => t.text, onError: (Object _) => null)) ??
            '';
      }
      await vocabularyRepository.save(draft);
    } finally {
      _saving = false;
    }
    botToast(l10n.book_lookup_saved, second: 2);
  }

  Future<void> _speak() async {
    final term = _term;
    // Not over read aloud.
    if (NovelTtsService.instance.state != TtsState.stopped) return;
    final entry = await _entry.then((e) => e, onError: (Object _) => null);
    // Youdao's recording when Youdao answered, so it is reachable.
    if (entry?.source == 'youdao' &&
        await lookupChannel<bool>('play', pronunciation(term).toString()) ==
            true) {
      return;
    }
    await NovelTtsService.instance.speakWord(term, widget.lookup.lang);
  }

  /// Moves the card to the other edge, where the next cards open too.
  void _flip() {
    final top = !_top;
    ref
        .read(bookReaderOptionsProvider.notifier)
        .set((o) => o.lookupEdge = top ? 'top' : 'bottom');
    setState(() => _top = top);
    _offset.value = _hidden;
    unawaited(_slide(0));
  }

  Duration get _motion => ShioriMotion.of(context, ShioriMotion.standard);

  TickerFuture _slide(double to, {Curve curve = Curves.easeOutCubic}) =>
      _offset.animateTo(to, duration: _motion, curve: curve);

  /// Slides the card off its edge, then closes it, unless a new lookup
  /// arrives first.
  void _dismiss() {
    if (_closing) return;
    _closing = true;
    _slide(_hidden, curve: Curves.easeInCubic).then((_) {
      if (_closing && mounted) widget.onClose();
    });
  }

  /// A drag of [dy] on the header: toward the card's edge it collapses an
  /// expanded card, then moves it toward closing; away from the edge it
  /// expands it.
  void _onDrag(double dy) {
    final toward = _top ? -dy : dy;
    if (toward > 0 && _expanded && _offset.value == 0) {
      _drag += toward;
      if (_drag > 24) setState(() => _expanded = false);
      return;
    }
    if (toward > 0 || _offset.value > 0) {
      _offset.value = (_offset.value + toward).clamp(0.0, _hidden);
      return;
    }
    _drag -= toward;
    if (!_expanded && _drag > 24) setState(() => _expanded = true);
  }

  /// The end of a drag, at [velocity] toward the card's edge.
  void _onDragEnd(double velocity) {
    _drag = 0;
    if (velocity > 700 || _offset.value > 72) return _dismiss();
    if (velocity < -700 && !_expanded) setState(() => _expanded = true);
    unawaited(_slide(0));
  }

  /// A list overscrolled toward the card's edge moves the card, so it can be
  /// swiped away from anywhere; ignored while the card slides in.
  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical || _offset.isAnimating) return false;
    if (n is OverscrollNotification && n.dragDetails != null) {
      final toward = _top ? n.overscroll : -n.overscroll;
      if (toward > 0) {
        _offset.value = (_offset.value + toward).clamp(0.0, _hidden);
      }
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
    final scheme =
        ColorScheme.fromSeed(
          seedColor: c.link,
          brightness: c.dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          surface: Color.lerp(c.bg, c.fg, c.dark ? 0.1 : 0.05),
          onSurface: c.fg,
          onSurfaceVariant: c.fg.withValues(alpha: 0.68),
          primary: c.link,
        );
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.viewPaddingOf(context);
    var slideIn = false;
    if (_place) {
      _place = false;
      final top = _edgeFor(widget.lookup, size, pad);
      slideIn = !_shown || top != _top;
      _top = top;
      _shown = true;
    }
    final edge = _top ? pad.top : pad.bottom;
    // As much of the screen as the reader sees, the inset under it included.
    final max = size.height * (_expanded ? 0.85 : 0.4);
    _hidden = size.height * 0.85 + edge + 24;
    if (slideIn) {
      // Start off screen and slide in.
      _offset.value = _hidden;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_slide(0));
      });
    }
    return Positioned(
      left: 0,
      right: 0,
      top: _top ? 0 : null,
      bottom: _top ? null : 0,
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
                offset: Offset(0, _top ? -_offset.value : _offset.value),
                child: child,
              ),
              // Below the Theme, so everything reads the card's colors.
              child: RepaintBoundary(
                child: Builder(builder: (context) => _card(context, max, edge)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, double max, double edge) {
    final scheme = Theme.of(context).colorScheme;
    const radius = Radius.circular(20); // shiori: the card's corners
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: _top
            ? const BorderRadius.vertical(bottom: radius)
            : const BorderRadius.vertical(top: radius),
        boxShadow: const [BoxShadow(blurRadius: 10, color: ShioriScrim.shadow)],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: max),
          child: AnimatedSize(
            duration: _motion,
            curve: Curves.easeOutCubic,
            alignment: _top ? Alignment.topCenter : Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(
                top: _top ? edge : 0,
                bottom: _top ? 0 : edge,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!_top) _grabber(context),
                  _header(context),
                  Flexible(
                    child: _short
                        ? _word(context)
                        : _scroll(_passageView(context)),
                  ),
                  if (_top) _grabber(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The handle on the card's inner edge, which drags it like the header.
  Widget _grabber(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onVerticalDragUpdate: (d) => _onDrag(d.delta.dy),
    onVerticalDragEnd: (d) {
      final v = d.velocity.pixelsPerSecond.dy;
      _onDragEnd(_top ? -v : v);
    },
    child: SizedBox(
      height: 16,
      child: Center(
        child: Container(
          width: 36,
          height: 4,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.onSurfaceVariant
                .withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(ShioriShape.pill),
          ),
        ),
      ),
    ),
  );

  /// The word, its pronunciation and the card's buttons, which drag the
  /// card too.
  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tts = NovelTtsService.instance;
    Widget button(
      IconData icon,
      String tip,
      VoidCallback? onPressed, {
      Color? color,
    }) => IconButton(
      tooltip: tip,
      iconSize: 22,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      icon: Icon(icon, color: color),
      onPressed: onPressed,
    );
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragUpdate: (d) => _onDrag(d.delta.dy),
      onVerticalDragEnd: (d) {
        final v = d.velocity.pixelsPerSecond.dy;
        _onDragEnd(_top ? -v : v);
      },
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(20, _top ? 6 : 0, 6, 0),
        child: Row(
          children: [
            Expanded(
              child: FutureBuilder<String?>(
                future: _sound,
                builder: (context, r) {
                  final sound = r.data;
                  return Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: _term,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (sound != null && sound.isNotEmpty)
                          TextSpan(
                            text: '  $sound',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    maxLines: _short ? 2 : 1,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
            ),
            if (_short && (tts.isSupported || Platform.isIOS))
              button(Icons.volume_up_outlined, l10n.book_lookup_speak, _speak),
            button(
              _saved == null
                  ? Icons.bookmark_add_outlined
                  : Icons.bookmark_added,
              _saved == null ? l10n.book_lookup_save : l10n.book_lookup_remove,
              _toggleSave,
              color: _saved == null ? null : scheme.primary,
            ),
            button(
              Icons.swap_vert,
              _top ? l10n.book_lookup_to_bottom : l10n.book_lookup_to_top,
              _flip,
            ),
            button(
              Icons.close,
              MaterialLocalizations.of(context).closeButtonTooltip,
              _dismiss,
            ),
          ],
        ),
      ),
    );
  }

  /// Grey bars the size of a short answer, so the card doesn't jump.
  Widget _skeleton(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant
        .withValues(alpha: 0.12);
    Widget bar(double width) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: width,
        child: Container(
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(ShioriShape.pill),
          ),
        ),
      ),
    );
    return Column(children: [bar(0.55), bar(0.85), bar(0.7)]);
  }

  // -------------------------------------------------------------------------
  // A word
  // -------------------------------------------------------------------------

  /// What the card shows under its header, scrolled when it is taller than
  /// the card; a pull past either end drags the card. Its foot fades: over
  /// empty padding when it all fits, over the text when there is more.
  Widget _scroll(Widget child) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (r) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [Colors.black, Colors.black, Colors.transparent],
      stops: [0, r.height > 24 ? 1 - 12 / r.height : 0.5, 1],
    ).createShader(Offset.zero & r.size),
    child: NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: SingleChildScrollView(
        primary: false,
        physics: _physics,
        padding: const EdgeInsetsDirectional.fromSTEB(20, 2, 16, 12),
        child: child,
      ),
    ),
  );

  Widget _word(BuildContext context) {
    return FutureBuilder<_View>(
      future: _view,
      builder: (context, r) {
        if (r.connectionState != ConnectionState.done) {
          return _scroll(_skeleton(context));
        }
        if (r.hasError) return _scroll(_unreachable(context));
        final entry = r.data!.entry;
        if (entry == null) return _scroll(_noEntry(context));
        final match = r.data!.match, mark = match ?? _lateMatch;
        final rows = _rowsOf(entry.senses, match);
        // Until More: two senses when the sentence's translation follows,
        // so it stays in view in 40% of the screen, else three; a sense
        // marked later shows too.
        final limit = widget.lookup.sentence.trim().isEmpty ? 3 : 2;
        final shown = [
          for (final (n, row) in rows.indexed)
            if (_expanded || n < limit || row.contains(mark)) (n, row),
        ];
        final more =
            shown.length < rows.length ||
            entry.senses.any((s) => s.example != null) ||
            entry.english.join().length > 80;
        // The footer stays in view, so More is always at hand.
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: _scroll(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ?_formNote(context, entry),
                    ..._senses(context, entry.senses, shown, rows.length, mark),
                    if (entry.english.isNotEmpty)
                      _english(context, entry.english),
                    _sentenceBlock(context),
                    _hereLine(context),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 16, 8),
              child: _footer(context, entry, more: more),
            ),
          ],
        );
      },
    );
  }

  /// "plural of coach": what the word is a form of.
  Widget? _formNote(BuildContext context, WordEntry entry) {
    final base = entry.base;
    if (base == null) return null;
    final l10n = context.l10n;
    final kinds = [
      for (final c in entry.form.split('').toSet())
        switch (c) {
          's' => l10n.book_form_plural,
          'p' => l10n.book_form_past,
          'd' => l10n.book_form_past_participle,
          'i' => l10n.book_form_ing,
          '3' => l10n.book_form_third,
          'r' => l10n.book_form_comparative,
          't' => l10n.book_form_superlative,
          _ => null,
        },
    ].nonNulls.toList();
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        kinds.isEmpty
            ? l10n.book_form_of_unknown(base)
            : l10n.book_form_of(kinds.join(' · '), base),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  /// The senses as rows of their indexes: each with an English definition
  /// on its own row, Chinese-only ones of a part of speech together. The
  /// row with [first] comes first.
  static List<List<int>> _rowsOf(List<DictSense> senses, int? first) {
    final rows = <List<int>>[];
    for (final (i, s) in senses.indexed) {
      final last = rows.lastOrNull;
      if (last != null &&
          s.definition.isEmpty &&
          senses[last.last].definition.isEmpty &&
          senses[last.last].part == s.part) {
        last.add(i);
      } else {
        rows.add([i]);
      }
    }
    if (first != null) {
      final at = rows.indexWhere((r) => r.contains(first));
      if (at > 0) rows.insert(0, rows.removeAt(at));
    }
    return rows;
  }

  /// The [rows] of [senses], each with its number among [total] rows; the
  /// row with [mark] gets a check instead.
  List<Widget> _senses(
    BuildContext context,
    List<DictSense> senses,
    List<(int, List<int>)> rows,
    int total,
    int? mark,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final faint = scheme.onSurfaceVariant;
    final partStyle = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.primary,
      fontWeight: FontWeight.w600,
    );
    return [
      for (final (n, row) in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: total > 1 || row.contains(mark) ? 22 : 0,
                child: row.contains(mark)
                    ? Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Icon(
                          Icons.check,
                          size: 16,
                          color: scheme.primary,
                          semanticLabel: context.l10n.book_lookup_in_sentence,
                        ),
                      )
                    : Text(
                        '${n + 1}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: faint,
                        ),
                      ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          if (senses[row.first].part.isNotEmpty)
                            TextSpan(
                              text: '${senses[row.first].part} ',
                              style: partStyle,
                            ),
                          for (final (k, i) in row.indexed) ...[
                            if (k > 0) const TextSpan(text: '；'),
                            TextSpan(
                              text: senses[i].meaning,
                              style: i == mark && row.length > 1
                                  ? TextStyle(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w600,
                                    )
                                  : null,
                            ),
                          ],
                        ],
                      ),
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (senses[row.first].definition case final d
                        when d.isNotEmpty)
                      Text(
                        d,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: faint,
                        ),
                      ),
                    if (_expanded)
                      if (senses[row.first].example case final ex?)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            [ex, ?senses[row.first].exampleMeaning].join('\n'),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: faint,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
    ];
  }

  Widget _english(BuildContext context, List<String> english) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        english.join('  ·  '),
        maxLines: _expanded ? null : 2,
        overflow: _expanded ? null : TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  /// The sentence, translated: it shows which sense the word has there.
  Widget _sentenceBlock(BuildContext context) {
    final sentence = _sentence;
    if (sentence == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final faint = theme.colorScheme.onSurfaceVariant;
    return FutureBuilder<TextTranslation>(
      future: sentence,
      builder: (context, r) {
        final t = r.data;
        // Mention a language download; other failures are not shown.
        if (t != null && t.status == 'download') return _status(context, t);
        final text = t?.text;
        if (text == null) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.only(top: 2, bottom: 6),
          padding: const EdgeInsetsDirectional.only(start: 10),
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: faint.withValues(alpha: 0.35), width: 2),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.book_lookup_in_sentence,
                style: theme.textTheme.labelSmall?.copyWith(color: faint),
              ),
              SelectableText(text, style: theme.textTheme.bodyMedium),
            ],
          ),
        );
      },
    );
  }

  /// Apple's on-device model's reading of the word in its sentence.
  Widget _hereLine(BuildContext context) => FutureBuilder<String?>(
    future: _here,
    builder: (context, r) {
      final text = r.data;
      if (text == null) return const SizedBox.shrink();
      final theme = Theme.of(context);
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 2, end: 6),
              child: Icon(
                Icons.auto_awesome,
                size: 15,
                color: theme.colorScheme.primary,
                semanticLabel: context.l10n.book_lookup_apple_model,
              ),
            ),
            Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          ],
        ),
      );
    },
  );

  /// Apple's dictionary, the target language, where the answer came from
  /// and, when there is [more] to see, More.
  Widget _footer(BuildContext context, WordEntry? entry, {bool more = false}) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final faint = theme.colorScheme.onSurfaceVariant;
    final small = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(44, 36),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 2,
        children: [
          _appleButton(context, small),
          TextButton(
            style: small,
            onPressed: _pickLanguage,
            child: Text('→ ${languageName(_target)}'),
          ),
          if (entry != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(switch (entry.source) {
                'youdao' => l10n.book_lookup_source_youdao,
                'offline' => l10n.book_offline_dictionary,
                _ => 'Google',
              }, style: theme.textTheme.labelSmall?.copyWith(color: faint)),
            ),
          if (more || _expanded)
            TextButton(
              style: small,
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(
                _expanded ? l10n.book_lookup_less : l10n.book_lookup_more,
              ),
            ),
        ],
      ),
    );
  }

  Widget _appleButton(BuildContext context, ButtonStyle style) =>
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

  Future<void> _pickLanguage() async {
    final source = await _entry
        .then((_) => widget.lookup.lang, onError: (Object _) => '')
        .timeout(
          const Duration(milliseconds: 300),
          onTimeout: () => widget.lookup.lang,
        );
    if (!mounted) return;
    await pickTranslateLanguage(context, ref, source: source);
    if (mounted) setState(() => _start(_term));
  }

  Widget _noEntry(BuildContext context) {
    final l10n = context.l10n;
    final parts = partsToLookUp(_term);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.book_lookup_no_entry(_term)),
        if (parts.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(l10n.book_lookup_try_part),
          const SizedBox(height: 4),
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
        const SizedBox(height: 6),
        _sentenceBlock(context),
        _footer(context, null),
      ],
    );
  }

  /// No connection and no offline dictionary: say so, keep the card.
  Widget _unreachable(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.book_lookup_failed),
        Wrap(
          children: [
            TextButton(
              onPressed: () => setState(() => _start(_term)),
              child: Text(l10n.retry),
            ),
            _appleButton(context, TextButton.styleFrom()),
          ],
        ),
        _sentenceBlock(context),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // A longer selection
  // -------------------------------------------------------------------------

  Widget _passageView(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final text = widget.lookup.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FutureBuilder<TextTranslation>(
          future: _passage,
          builder: (context, r) {
            if (r.connectionState != ConnectionState.done) {
              return _skeleton(context);
            }
            final t = r.data;
            if (t == null) return _failed(context);
            if (t.text case final translated?) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(translated, style: theme.textTheme.bodyLarge),
                  if (t.reading case final reading?)
                    Text(
                      reading,
                      style: TextStyle(color: theme.colorScheme.primary),
                    ),
                ],
              );
            }
            return _status(context, t);
          },
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: _pickLanguage,
              child: Text('→ ${languageName(_target)}'),
            ),
            if (Platform.isIOS)
              TextButton.icon(
                icon: const Icon(Icons.translate, size: 18),
                label: Text(l10n.book_lookup_translate_ios),
                onPressed: () => lookupChannel<void>('showTranslation', text),
              )
            else
              TextButton.icon(
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(l10n.book_lookup_google_translate),
                onPressed: () => launchUrl(
                  Uri.https('translate.google.com', '/', {
                    'sl': 'auto',
                    'tl': googleLanguage(_target),
                    'op': 'translate',
                    'text': text,
                  }),
                  mode: LaunchMode.externalApplication,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _failed(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.book_lookup_translate_failed),
        TextButton(
          onPressed: () => setState(() => _start(_term)),
          child: Text(l10n.retry),
        ),
      ],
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
                _passages.clear();
                setState(() => _start(_term));
              }
            },
          ),
        ],
      ),
      'unsupported' => Text(l10n.book_lookup_unsupported),
      'same' => Text(l10n.book_lookup_same(languageName(target))),
      _ => _failed(context),
    };
  }
}

/// What the word list keeps for [entry]: the sense the sentence used, with
/// its English definition, or else the first three senses. The first line
/// is what the list shows.
String vocabularyMeaning(WordEntry entry, int? match) {
  final picked = match != null && match < entry.senses.length
      ? [entry.senses[match]]
      : entry.senses.take(3).toList();
  return [
    for (final s in picked) '${s.part} ${s.meaning}'.trim(),
    if (picked.length == 1 && picked.first.definition.isNotEmpty)
      picked.first.definition,
  ].join('\n');
}
