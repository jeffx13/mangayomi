import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/eval/model/m_bridge.dart' show botToast;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/lookup/book_lookup_settings.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_dictionary_view.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/lookup_translation_view.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:shiori/shiori.dart';
import 'package:url_launcher/url_launcher.dart';

/// What the page asked to look up, and where it was selected.
class BookLookup {
  BookLookup.fromPage(
    Map<String, dynamic> m, {
    required Manga manga,
    required Chapter row,
  }) : text = '${m['text'] ?? ''}',
       lang = '${m['lang'] ?? ''}',
       sentence = '${m['context'] ?? ''}',
       sentenceAt = (m['contextAt'] as num?)?.toInt(),
       words = [...?(m['words'] as List?)?.whereType<String>()],
       lower = m['lower'] == true,
       top = (m['top'] as num?)?.toDouble(),
       bottom = (m['bottom'] as num?)?.toDouble(),
       book = (
         title: manga.name ?? '',
         source: manga.source,
         link: manga.link,
         chapterUrl: row.url,
         archivePath: row.archivePath,
         cfi: m['cfi'] as String?,
       );

  final String text;

  /// The book's language tag.
  final String lang;
  final String sentence;

  /// Where [text] starts in [sentence], when the page said.
  final int? sentenceAt;

  /// The words in [text], where no spaces say.
  final List<String> words;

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
    String? archivePath,
    String? cfi,
  })
  book;

  /// The selection without the punctuation around it.
  String get term => lookupTerm(text);

  /// Where [term] starts in [sentence].
  int? get termAt => termPlace(text, sentenceAt);
}

/// Whether Look up must open Apple's own dictionary view: iOS Dictionary is
/// chosen, iOS won't let the card show its entries, and it has the word.
/// Opening it is the caller's, which knows whether the lookup is current.
Future<bool> appleDictionaryFirst(WidgetRef ref, BookLookup lookup) async {
  final o = ref.read(bookReaderOptionsProvider);
  if (!onIOS ||
      dictionaryFor(o, lookup.lang, lookup.term) != 'apple' ||
      !lookupIsShort(lookup.text) ||
      await appleDefinitionsInCard()) {
    return false;
  }
  return await lookupChannel<bool>('hasDefinition', lookup.term) == true;
}

/// What the card shows for one term, each asked for when first needed: the
/// dictionary's entry, the phrasal verb it starts, its translation and its
/// sentence's.
class _Answers {
  _Answers({
    required this.term,
    required this.text,
    required this.sentence,
    required this.sentenceAt,
    required this.lang,
    required this.target,
    required this.o,
    required this.translator,
    required this.dictionary,
    required this.onSecond,
  });

  final String term;

  /// The selection as the page sent it: a passage keeps its punctuation.
  final String text;

  /// Its sentence; empty for a word looked up from the card.
  final String sentence;

  /// Where the term starts in the sentence, when known.
  final int? sentenceAt;
  final String lang;

  /// The language translated into: the second one, once the text turns out to
  /// be in the first already, which [onSecond] hears of.
  String target;
  final VoidCallback onSecond;
  final BookReaderOptions o;
  final String translator;

  /// The dictionary asked: the chosen one, or the one tried instead; null for
  /// a word in a language without a choice.
  final String? dictionary;

  late final bool short = lookupIsShort(term);

  /// The term's own language, which a book's label may not be.
  late final String language = isEnglish(lang, term)
      ? 'en'
      : isChinese(lang, term) && bookLanguage(lang) != 'zh'
      ? 'zh'
      : lang;

  late final Future<WordEntry?> entry = short
      ? lookUpEntry(term, lang, o, dictionary: dictionary)
      : Future.value();

  late final Future<PhraseEntry?> phrase = short && sentence.isNotEmpty
      ? phraseEntry(term, sentence, lang, o, place: sentenceAt)
      : Future.value();

  Future<Translated> _translate(
    String text, {
    String sentence = '',
    bool word = false,
    String focus = '',
    int? focusAt,
  }) {
    final asked = target;
    Future<Translated> into(String target) => translateWith(
      translator,
      text,
      lang: lang,
      target: target,
      o: o,
      sentence: sentence,
      word: word,
      focus: focus,
      focusAt: focusAt,
    );
    return into(asked).catchError(
      (Object _) {
        target = secondTarget(o)!;
        onSecond();
        return into(target);
      },
      test: (e) =>
          e is TranslateFailure &&
          e.kind == 'same' &&
          asked == translateTarget(o) &&
          secondTarget(o) != null,
    );
  }

  /// The word with its translations, or the passage, translated.
  late final Future<Translated> word = _translate(
    short ? term : text,
    sentence: short ? sentence : '',
    word: short,
  );

  /// The sentence translated: a model's comes with its word.
  late final Future<Translated>? sentenceT =
      (!short || sentence.isEmpty
            ? null
            : translator == 'ai'
            ? word.then(
                (t) => Translated(
                  text:
                      t.sentence ??
                      (throw const TranslateFailure(
                        'ai',
                        'error',
                        detail: 'empty',
                      )),
                  by: 'ai',
                  word: t.word,
                ),
              )
            : _translate(sentence, focus: term, focusAt: sentenceAt))
        ?..ignore();

  late final Future<String?> here = short && sentence.isNotEmpty
      ? meaningHere(term, sentence, lang, target, o)
      : Future.value();
}

/// The lookup card: docked at the bottom or the top of a page that stays
/// live, as tall as its content up to 40% of the screen. Its dictionary
/// side shows the word's entry from the dictionary chosen; its translation
/// side the selection, its sentence and what it means there, from the
/// translator chosen; a switch in its header flips between them. It follows
/// a finger from anywhere on it: away from its edge for more, back for less,
/// and off its edge to close, as X does.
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
  late _Answers _a;
  late Future<WordEntry?> _view;

  /// The word's sound under it: the dictionary's IPA, or Apple's pinyin or
  /// kana for Chinese and Japanese.
  Future<String?> _sound = Future.value();

  /// A sense the sentence's translation points at after the card is up:
  /// checked where it is, not moved.
  int? _lateMatch;

  /// Counts lookups, so a late answer or a save touches only its own.
  int _gen = 0;
  VocabularyWord? _saved;

  /// Whether the word, or its base form, is saved from another sentence.
  bool _known = false;

  // Saves waiting for their meaning; a tap on a saved word drops its own.
  final _pending = <VocabularyWord>{};
  bool _expanded = false;
  String _side = 'dictionary';

  /// Whether the word is the book's (the selection, a phrase or a part of
  /// it), which can be saved, rather than one tapped in the card.
  bool _fromBook = true;

  /// The words looked up before this one in the card, for Back.
  final _back = <({String term, bool fromBook, String side})>[];

  /// The translator and dictionary this card tried instead of the chosen
  /// ones.
  String? _translator, _dictionary;

  /// The card's offset toward its edge: dragging moves it every frame
  /// without a rebuild.
  late final _offset = AnimationController.unbounded(vsync: this);

  /// How tall the card may be while it is [_moving], with a finger or after
  /// one: between [_rest], the height it expands from, and [_most].
  late final _room = AnimationController.unbounded(vsync: this);
  bool _moving = false;
  double _rest = 0, _most = 0;

  /// Whether a finger has it.
  bool _held = false;
  final _body = GlobalKey();
  late final _text = _CardText(this);
  bool _top = false;

  /// Set when a lookup arrives: the next build picks its edge.
  bool _place = true;
  bool _shown = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _side = _o.lookupSide;
    _start(widget.lookup.term);
    // A source or language changed in Settings, or picked in the card.
    ref.listenManual(
      bookReaderOptionsProvider.select(
        (o) => (
          o.dictionary,
          o.dictionaryZh,
          o.translator,
          translateTarget(o),
          o.translateSecond,
          o.accent,
          o.aiUrl,
          o.aiModel,
          o.azureRegion,
        ),
      ),
      (_, _) {
        if (!mounted) return;
        setState(() {
          _translator = _dictionary = null;
          _start(_a.term, fromBook: _fromBook);
        });
      },
    );
    // The keys say which translators can stand in.
    LookupKeys.load().then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(BookLookupCard old) {
    super.didUpdateWidget(old);
    // Only a new message from the page resets the card.
    final l = widget.lookup, was = old.lookup;
    if (identical(l, was)) return;
    if (_closing) {
      _closing = false;
      unawaited(_glide(_offset, 0));
    }
    if (l.text != was.text ||
        l.sentence != was.sentence ||
        l.book.cfi != was.book.cfi) {
      _back.clear();
      _translator = _dictionary = null;
      _side = _o.lookupSide;
      _start(l.term);
    }
    _place = true;
  }

  @override
  void dispose() {
    _offset.dispose();
    _room.dispose();
    _text.dispose();
    super.dispose();
  }

  BookReaderOptions get _o => ref.read(bookReaderOptionsProvider);

  void _start(String term, {bool fromBook = true}) {
    final l = widget.lookup;
    final o = _o;
    final gen = ++_gen;
    _expanded = _moving = false;
    _room.stop();
    _lateMatch = null;
    _fromBook = fromBook;
    final sentence =
        !fromBook || l.sentence.isEmpty || lookupTerm(l.sentence) == term
        ? ''
        : l.sentence;
    // A word tapped in the card's own text is English, or plainly Chinese.
    final lang = fromBook ? l.lang : 'en';
    final a = _a = _Answers(
      term: term,
      text: fromBook && term == l.term ? l.text : term,
      sentence: sentence,
      sentenceAt: fromBook && term == l.term ? l.termAt : null,
      lang: lang,
      target: translateTarget(o),
      o: o,
      translator: _translator ?? o.translator,
      dictionary: _dictionary ?? dictionaryFor(o, lang, term),
      onSecond: () {
        if (mounted && gen == _gen) setState(() {});
      },
    );
    if (!a.short) _side = 'translate';
    final us = o.accent == 'us';
    _sound = a.short
        ? a.entry.then<WordEntry?>((e) => e, onError: (Object _) => null).then((
            e,
          ) async {
            if (e != null && e.reading.isNotEmpty) return e.reading;
            if (e?.phonetic(us: us) case final ipa?) return '/$ipa/';
            return lookupChannel<String>('readings', {
              'text': term,
              'lang': lang,
            }).then((r) => r, onError: (Object _) => null);
          })
        : Future.value();
    _saved = fromBook ? vocabularyRepository.find(term, l.sentence) : null;
    _known = false;
    if (fromBook && _saved == null) unawaited(_findKnown());
    // The sentence's translation marks the sense it uses once it arrives.
    // Only a free translator is asked for it here: a keyed one's quota is
    // not spent until the translation side opens.
    final sentenceT =
        bilingualDictionaries.contains(a.dictionary) &&
            !const {'deepl', 'azure', 'ai'}.contains(a.translator)
        ? a.sentenceT
        : null;
    final view = _view = a.entry;
    if (_saved case final saved? when saved.meaning.isEmpty) {
      unawaited(_fillMeaning(saved, a, view, _sound, gen));
    }
    sentenceT?.then((t) async {
      final entry = await view.then<WordEntry?>(
        (e) => e,
        onError: (Object _) => null,
      );
      if (entry == null || !entry.bilingual) return;
      final m = senseInContext(entry.senses, t.text);
      if (m != null && mounted && gen == _gen && _lateMatch == null) {
        setState(() => _lateMatch = m);
      }
    }, onError: (Object _) {});
  }

  /// Looks for the word, then for its base form, among the saved ones.
  Future<void> _findKnown() async {
    final (a, gen) = (_a, _gen);
    if (!a.short || (_known = vocabularyRepository.has(a.term))) return;
    final entry = await a.entry.then<WordEntry?>(
      (e) => e,
      onError: (Object _) => null,
    );
    final base = entry?.base;
    if (base == null || !mounted || gen != _gen) return;
    if (vocabularyRepository.has(base)) setState(() => _known = true);
  }

  /// Which edge the card takes for [l]: the one chosen (or the half away
  /// from the words), unless the card would cover the words there and not
  /// at the other edge.
  bool _edgeFor(BookLookup l, Size size, EdgeInsets pad) {
    final top = switch (_o.lookupEdge) {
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

  /// Looks [word] up in this card; Back returns to what it shows now.
  void _open(String word, {required bool fromBook}) {
    final term = lookupTerm(word);
    if (term.isEmpty || term.toLowerCase() == _a.term.toLowerCase()) return;
    _back.add((term: _a.term, fromBook: _fromBook, side: _side));
    setState(() {
      _side = 'dictionary';
      _start(term, fromBook: fromBook);
    });
  }

  void _goBack() {
    if (_back.isEmpty) return;
    final last = _back.removeLast();
    setState(() {
      _side = last.side;
      _start(last.term, fromBook: last.fromBook);
    });
  }

  void _retry() {
    if (mounted) setState(() => _start(_a.term, fromBook: _fromBook));
  }

  void _setSide(String side) {
    if (side == _side) return;
    setState(() => _side = side);
    ref
        .read(bookReaderOptionsProvider.notifier)
        .set((o) => o.lookupSide = side);
  }

  /// What [draft] means: the dictionary's senses, or else the word's
  /// translation; null when neither answers. Sets the draft's base and
  /// reading from the entry.
  Future<String?> _meaningOf(
    VocabularyWord draft,
    _Answers a,
    Future<WordEntry?> view,
    Future<String?> sound,
    int gen,
  ) async {
    final us = _o.accent == 'us';
    Future<String?> meaning() async {
      if (!a.short) return a.word.then((t) => t.text);
      // A dictionary that is down or slow leaves the translation.
      final entry = await view
          .timeout(const Duration(seconds: 10))
          .then<WordEntry?>((e) => e, onError: (Object _) => null);
      if (entry != null && entry.senses.isNotEmpty) {
        draft
          ..base = entry.base
          ..reading = entry.phonetic(us: us) ?? await sound;
        return vocabularyMeaning(entry, gen == _gen ? _lateMatch : null);
      }
      if (entry != null && entry.sections.isNotEmpty) {
        return appleMeaning(entry);
      }
      if (entry?.blurb case final blurb?) return blurb;
      // No entry: the word's translation, as for a name.
      return a.word.then((t) => t.text);
    }

    final text = await meaning()
        .timeout(const Duration(seconds: 20))
        .then<String?>((m) => m, onError: (Object _) => null);
    return text == null || text.trim().isEmpty ? null : text.trim();
  }

  /// Fills in a saved word's empty meaning once an answer comes.
  Future<void> _fillMeaning(
    VocabularyWord word,
    _Answers a,
    Future<WordEntry?> view,
    Future<String?> sound,
    int gen,
  ) async {
    final text = await _meaningOf(word, a, view, sound, gen);
    // Not a word removed meanwhile.
    if (text == null ||
        word.meaning.isNotEmpty ||
        vocabularyRepository.find(word.word, word.sentence) == null) {
      return;
    }
    word.meaning = text;
    try {
      await vocabularyRepository.save(word);
    } catch (_) {
      word.meaning = '';
    }
  }

  Future<void> _toggleSave() async {
    final l10n = context.l10n;
    final saved = _saved;
    if (saved != null) {
      setState(() => _saved = null);
      if (_pending.remove(saved)) return;
      await vocabularyRepository.delete([saved]);
      if (mounted && _saved == null) setState(() => unawaited(_findKnown()));
      botToast(l10n.book_lookup_removed, second: 2);
      return;
    }
    final (a, l, view, sound, gen) = (_a, widget.lookup, _view, _sound, _gen);
    final draft = VocabularyWord(
      word: a.term,
      lang: a.language,
      meaning: '',
      sentence: l.sentence,
      bookTitle: l.book.title,
      source: l.book.source,
      link: l.book.link,
      chapterUrl: l.book.chapterUrl,
      archivePath: l.book.archivePath,
      cfi: l.book.cfi,
    );
    // Show it saved at once; it is kept once its meaning is known.
    setState(() => _saved = draft);
    _pending.add(draft);
    var empty = false;
    try {
      final text = await _meaningOf(draft, a, view, sound, gen);
      if (!_pending.remove(draft)) return;
      // The sentence and the place are worth keeping without a meaning.
      empty = text == null;
      draft.meaning = text ?? '';
      await vocabularyRepository.save(draft);
    } catch (_) {
      if (mounted && identical(_saved, draft)) setState(() => _saved = null);
      botToast(l10n.book_lookup_not_saved, second: 3);
      return;
    } finally {
      _pending.remove(draft);
    }
    botToast(
      empty ? l10n.book_lookup_saved_empty : l10n.book_lookup_saved,
      second: 2,
    );
  }

  Future<void> _speak() async {
    final a = _a;
    final voice = NovelTtsService.instance;
    // Not over read aloud.
    if (voice.state == TtsState.playing) return;
    final entry = await a.entry
        .then<WordEntry?>((e) => e, onError: (Object _) => null)
        .timeout(const Duration(seconds: 3), onTimeout: () => null);
    // The dictionary's recording in the accent chosen, else the voice.
    final url = entry?.audio(us: _o.accent == 'us');
    await voice.speakWord(
      a.term,
      a.language,
      recording: url == null
          ? null
          : () async => await lookupChannel<bool>('play', url) == true,
    );
  }

  /// Searches the word on Google, in the browser.
  Future<void> _google() => launchUrl(
    Uri.https('www.google.com', '/search', {'q': _a.term}),
    mode: LaunchMode.externalApplication,
  );

  /// Moves this card to the other edge; the next card opens where Settings
  /// says.
  void _flip() {
    setState(() => _top = !_top);
    _offset.value = _height + _shadow;
    unawaited(_glide(_offset, 0));
  }

  Future<void> _pickLanguage({bool second = false}) => pickTranslateLanguage(
    context,
    ref,
    source: bookLanguage(widget.lookup.lang),
    second: second,
  );

  Duration get _motion => ShioriMotion.of(context, ShioriMotion.standard);

  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 420,
    damping: 41, // just enough not to swing past
  );

  /// What the card's shadow takes beyond its height.
  static const _shadow = 24.0;

  /// Springs [what] to [to], going on from [velocity].
  TickerFuture _glide(
    AnimationController what,
    double to, {
    double velocity = 0,
    Tolerance tolerance = const Tolerance(distance: 0.5, velocity: 10),
  }) {
    if (_motion == Duration.zero) {
      what.value = to;
      return TickerFuture.complete();
    }
    return what.animateWith(
      SpringSimulation(
        _spring,
        what.value,
        to,
        velocity,
        snapToEnd: true,
        tolerance: tolerance,
      ),
    );
  }

  /// Slides the card off its edge, then closes it, unless a finger catches it
  /// or a new lookup arrives first.
  void _dismiss([double velocity = 0]) {
    if (_closing) return;
    _closing = true;
    _glide(
      _offset,
      _height + _shadow,
      velocity: velocity,
      tolerance: const Tolerance(distance: _shadow, velocity: double.infinity),
    ).then((_) {
      if (_closing && mounted) widget.onClose();
    });
  }

  /// The card's height, as it was last laid out.
  double get _height => _body.currentContext?.size?.height ?? 0;

  /// Its height with all of its text, as far as there is room.
  double get _full => math.min(
    _most,
    _height + (_text.hasClients ? _text.position.maxScrollExtent : 0),
  );

  /// Has the card's height follow [_room], from what it is now.
  void _take() {
    if (_moving) return;
    _room.value = _height;
    if (!_expanded) _rest = _height;
    setState(() => _moving = true);
  }

  /// Moves the card with a finger that went [dy] on: away from its edge it
  /// grows and shows more; toward it, it shrinks to what it was, unless
  /// [slide], then slides off.
  void _follow(double dy, {bool slide = false}) {
    _take();
    _held = true;
    _closing = false;
    var toward = _top ? -dy : dy;
    if (toward < 0) {
      final back = math.min(_offset.value, -toward);
      _offset.value -= back;
      toward += back;
      if (toward == 0) return;
      if (_expanded) {
        _room.value = math.min(_room.value - toward, _full);
      } else {
        // How tall it can get is known once the rest of its text is laid out.
        _room.value -= toward;
        setState(() => _expanded = true);
      }
    } else {
      final less = slide
          ? 0.0
          : math.min(toward, math.max(0.0, _room.value - _rest));
      _room.value -= less;
      _offset.value = math.min(
        _offset.value + toward - less,
        _height + _shadow,
      );
    }
  }

  /// The finger let go, at [velocity] toward the card's edge.
  void _release(double velocity) {
    if (!_held) return;
    _held = false;
    if (_offset.value > 72 || velocity > 700 && _room.value <= _rest + 1) {
      return _dismiss(velocity);
    }
    _settle(velocity: velocity);
  }

  /// Brings the card to rest with all its text, or as it was, as [open]
  /// says; else at the nearer of them to where [velocity] was taking it.
  void _settle({bool? open, double velocity = 0}) {
    _take();
    if (open ?? false) setState(() => _expanded = true);
    // Once the text is laid out, so its height is known.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || _held || !_moving) return;
        final left = _room.value - _offset.value - velocity * 0.3;
        if (open == null && left < _rest / 2) return _dismiss(velocity);
        final opens = open ?? (_expanded && left > (_rest + _full) / 2);
        if (!opens && _text.hasClients && _text.offset > 0) {
          _motion == Duration.zero
              ? _text.jumpTo(0)
              : unawaited(
                  _text.animateTo(
                    0,
                    duration: _motion,
                    curve: Curves.easeOutCubic,
                  ),
                );
        }
        unawaited(_glide(_offset, 0, velocity: velocity));
        _glide(_room, opens ? _full : _rest, velocity: -velocity).then((_) {
          if (!mounted) return;
          setState(() {
            _expanded = opens;
            _moving = false;
          });
        });
      })
      ..ensureVisualUpdate();
  }

  /// Whether the card, not its [text], moves with a finger on the text that
  /// went [dy] on: past the text's end, and to grow a card at the bottom
  /// before its text scrolls.
  bool _pull(double dy, ScrollMetrics text) {
    final up = dy < 0;
    final takes =
        _offset.value > 0 ||
        (up != _top
            ? (!_top || text.extentBefore == 0) &&
                  (!_expanded || _height < _full - 0.5)
            : (up ? text.extentAfter : text.extentBefore) == 0);
    if (takes) _follow(dy, slide: _top);
    return takes;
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
          onSurfaceVariant: c.fg.withValues(alpha: 0.75),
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
    // As much of the screen as the reader sees, the inset under it
    // included; in landscape, enough for a sense or two.
    _most = size.height * 0.85;
    final max = _expanded
        ? _most
        : math.max(size.height * 0.4, math.min(260.0, _most));
    if (slideIn) {
      // Start off screen and slide in.
      _offset.value = max + _shadow;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_glide(_offset, 0));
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
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragUpdate: (d) => _follow(d.delta.dy),
          onVerticalDragEnd: (d) {
            final v = d.velocity.pixelsPerSecond.dy;
            _release(_top ? -v : v);
          },
          child: AnimatedBuilder(
            animation: _room,
            builder: (context, child) => ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: _moving ? math.max(_room.value, _rest) : max,
              ),
              child: child,
            ),
            child: AnimatedSize(
              duration: _motion,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: Padding(
                key: _body,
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
                      child: _side == 'translate' || !_a.short
                          ? _translationSide(context)
                          : _dictionarySide(context),
                    ),
                    if (_top) _grabber(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The dictionary asked, or the first of those for a language without a
  /// choice.
  String get _asked => _a.dictionary ?? (onIOS ? 'apple' : 'wiktionary');

  Widget _dictionarySide(BuildContext context) {
    final o = _o;
    final l = widget.lookup;
    final english = isEnglish(_a.lang, _a.term);
    return LookupDictionaryView(
      term: _a.term,
      parts: {
        if (_a.term == l.term) ...l.words.where((w) => w != l.term),
        ...partsToLookUp(_a.term),
      }.take(10).toList(),
      view: _view,
      lateMatch: _lateMatch,
      phrase: _a.phrase,
      translation: () => _a.word,
      dictionary: _asked,
      askedAll: !english,
      fallback: english ? fallbackDictionary(_asked) : null,
      dictionaryName: (id) => dictionaryLabel(context, id),
      translatorName: translatorLabel(context, _a.translator, o),
      expanded: _expanded,
      withSentence: _a.sentence.isNotEmpty,
      scroll: _scroll,
      footer: ({bool more = false, String? source}) =>
          _footer(context, more: more, source: source),
      onLookUp: _open,
      onRetry: _retry,
      onTry: (id) => setState(() {
        _dictionary = id;
        _start(_a.term, fromBook: _fromBook);
      }),
    );
  }

  Widget _translationSide(BuildContext context) {
    final o = _o;
    return LookupTranslationView(
      text: _a.text,
      short: _a.short,
      sentenceText: _a.sentence,
      word: _a.word,
      sentence: _a.sentenceT,
      here: _a.here,
      translator: _a.translator,
      translatorName: (id) => translatorLabel(context, id, o),
      fallback: fallbackTranslator(_a.translator, o),
      target: _a.target,
      expanded: _expanded,
      scroll: _scroll,
      footer: ({bool more = false}) => _footer(context, more: more),
      onRetry: _retry,
      onSecond: () => _pickLanguage(second: true),
      onTry: (by) => setState(() {
        _translator = by;
        _start(_a.term, fromBook: _fromBook);
      }),
    );
  }

  /// The handle on the card's inner edge; a tap shows more or less.
  Widget _grabber(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: _expanded ? l10n.book_lookup_less : l10n.book_lookup_more,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _settle(open: !_expanded),
        child: SizedBox(
          height: 24,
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
      ),
    );
  }

  Widget _iconButton(
    IconData icon,
    String tip,
    VoidCallback? onPressed, {
    Color? color,
    bool? selected,
  }) => IconButton(
    tooltip: tip,
    iconSize: 22,
    padding: EdgeInsets.zero,
    isSelected: selected,
    constraints: BoxConstraints.tightFor(
      width: context.shiori.density.minTarget,
      height: context.shiori.density.minTarget,
    ),
    icon: Icon(icon, color: color, fill: selected == true ? 1 : 0),
    onPressed: onPressed,
  );

  /// The word with its pronunciation under it, and the card's buttons.
  Widget _header(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tts = NovelTtsService.instance;
    final short = _a.short;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        _back.isEmpty ? 20 : 4,
        _top ? 6 : 0,
        6,
        0,
      ),
      child: Row(
        children: [
          if (_back.isNotEmpty)
            _iconButton(
              Symbols.arrow_back_rounded,
              l10n.book_lookup_back,
              _goBack,
            ),
          Expanded(
            child: FutureBuilder<String?>(
              future: _sound,
              builder: (context, r) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  LayoutBuilder(
                    builder: (context, box) {
                      final title = short
                          ? _a.term
                          : l10n.book_lookup_translation;
                      return Text(
                        title,
                        maxLines: short ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: _fitWords(
                          context,
                          title,
                          theme.textTheme.titleLarge!.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          box.maxWidth,
                        ),
                      );
                    },
                  ),
                  if (r.data case final sound?
                      when sound.isNotEmpty &&
                          // Not the word's before this one.
                          r.connectionState == ConnectionState.done)
                    Text(
                      sound,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  if (_known && _saved == null)
                    Text(
                      l10n.book_lookup_known,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (short && (tts.isSupported || onIOS))
            _iconButton(
              Symbols.volume_up_rounded,
              l10n.book_lookup_speak,
              _speak,
            ),
          // Words go in the word list, not passages.
          if (_fromBook && short)
            _iconButton(
              _saved == null
                  ? Symbols.bookmark_add_rounded
                  : Symbols.bookmark_added_rounded,
              _saved == null ? l10n.book_lookup_save : l10n.book_lookup_remove,
              _toggleSave,
              color: _saved == null ? null : scheme.primary,
              selected: _saved != null,
            ),
          if (short) _sideSwitch(context),
          _iconButton(
            Symbols.close_rounded,
            MaterialLocalizations.of(context).closeButtonTooltip,
            _dismiss,
          ),
        ],
      ),
    );
  }

  /// The dictionary and translation sides, as two segments.
  Widget _sideSwitch(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final target = context.shiori.density.minTarget;
    return Stack(
      alignment: Alignment.center,
      children: [
        // The pill hugs the 36 dp segments; each segment's tap area is a
        // full target.
        Padding(
          padding: EdgeInsets.symmetric(
            vertical: math.max(0, (target - 38) / 2),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ShioriShape.pill),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: SizedBox(width: target * 2 - 4, height: 38),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (side, icon, tip) in [
              ('dictionary', Symbols.menu_book_rounded, l10n.book_dictionary),
              (
                'translate',
                Symbols.translate_rounded,
                l10n.book_lookup_translation,
              ),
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
                    child: SizedBox.square(
                      dimension: target,
                      child: Center(
                        child: AnimatedContainer(
                          duration: ShioriMotion.of(context, ShioriMotion.fast),
                          width: target - 6,
                          height: 36,
                          decoration: BoxDecoration(
                            color: side == _side
                                ? scheme.primaryContainer
                                : null,
                            borderRadius: BorderRadius.circular(
                              ShioriShape.pill,
                            ),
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
                ),
              ),
          ],
        ),
      ],
    );
  }

  /// What the card shows under its header, scrolled when it is taller than
  /// the card ([_pull]). Its foot fades over the padding under the text.
  Widget _scroll(Widget child) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (r) => LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: const [Colors.black, Colors.black, Colors.transparent],
      stops: [0, r.height > 24 ? 1 - 10 / r.height : 0.5, 1],
    ).createShader(Offset.zero & r.size),
    child: SingleChildScrollView(
      controller: _text,
      physics: _physics,
      padding: const EdgeInsetsDirectional.fromSTEB(20, 2, 16, 12),
      child: child,
    ),
  );

  /// Where the answer comes from, [source] when a dictionary has given it (a
  /// tap picks another, which sticks), then a search on Google, or the language
  /// translated into, More, and the card's other edge.
  Widget _footer(BuildContext context, {bool more = false, String? source}) {
    final l10n = context.l10n;
    final o = _o;
    final dictionary = _side == 'dictionary' && _a.short;
    final small = TextButton.styleFrom(
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: Size.square(context.shiori.density.minTarget),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 6, 2),
      child: Row(
        children: [
          Expanded(
            // The source's name takes the room it needs; the button after it
            // keeps at least what shows its sign and a word.
            child: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: math.max(0, box.maxWidth - 84),
                    ),
                    child: TextButton(
                      style: small,
                      onPressed: dictionary && _a.dictionary == null
                          ? null
                          : () => dictionary
                                ? pickDictionary(
                                    context,
                                    ref,
                                    chinese: !isEnglish(_a.lang, _a.term),
                                  )
                                : pickTranslator(context, ref),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              dictionary
                                  ? dictionaryLabel(
                                      context,
                                      source ?? _asked,
                                      short: true,
                                    )
                                  : translatorLabel(context, _a.translator, o),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (!dictionary || _a.dictionary != null)
                            const Icon(
                              Symbols.arrow_drop_down_rounded,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  ),
                  Flexible(
                    child: dictionary
                        ? Tooltip(
                            message: l10n.book_lookup_google,
                            child: TextButton.icon(
                              style: small,
                              icon: const Icon(
                                Symbols.search_rounded,
                                size: 18,
                              ),
                              label: const Text(
                                'Google',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onPressed: _google,
                            ),
                          )
                        : TextButton(
                            style: small,
                            // The language it shows, the first or the second.
                            onPressed: () => _pickLanguage(
                              second: _a.target != translateTarget(o),
                            ),
                            child: Text(
                              '→ ${languageName(_a.target)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          if (more || _expanded)
            TextButton(
              style: small,
              onPressed: () => _settle(open: !_expanded),
              child: Text(
                _expanded ? l10n.book_lookup_less : l10n.book_lookup_more,
              ),
            ),
          _iconButton(
            Symbols.swap_vert_rounded,
            _top ? l10n.book_lookup_to_bottom : l10n.book_lookup_to_top,
            _flip,
          ),
        ],
      ),
    );
  }
}

/// The card's text, whose drags the card takes where [_BookLookupCardState._pull]
/// says.
class _CardText extends ScrollController {
  _CardText(this.card);
  final _BookLookupCardState card;

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _CardTextPosition(
    card,
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _CardTextPosition extends ScrollPositionWithSingleContext {
  _CardTextPosition(
    this.card, {
    required super.physics,
    required super.context,
    super.oldPosition,
  });
  final _BookLookupCardState card;

  /// Whether this drag last moved the card.
  bool _pulled = false;

  @override
  void applyUserOffset(double delta) {
    _pulled = card._pull(delta, this);
    if (!_pulled) super.applyUserOffset(delta);
  }

  @override
  void goBallistic(double velocity) {
    // The finger's speed, the other way.
    final speed = _pulled ? velocity : 0.0;
    if (activity is DragScrollActivity) {
      card._release(card._top ? speed : -speed);
    }
    super.goBallistic(_pulled ? 0 : velocity);
    _pulled = false;
  }
}

/// [style] made smaller, down to three fifths, until the longest word of
/// [text] fits [width], so no word breaks across lines; Chinese, Japanese and
/// Korean have no words.
TextStyle _fitWords(
  BuildContext context,
  String text,
  TextStyle style,
  double width,
) {
  if (hasCjk(text) || !width.isFinite) return style;
  final scaler = MediaQuery.textScalerOf(context);
  final direction = Directionality.of(context);
  var widest = 0.0;
  for (final word in text.split(RegExp(r'\s+'))) {
    final p = TextPainter(
      text: TextSpan(text: word, style: style),
      textScaler: scaler,
      textDirection: direction,
    )..layout();
    widest = math.max(widest, p.width);
    p.dispose();
  }
  return widest <= width
      ? style
      : style.copyWith(
          fontSize: style.fontSize! * math.max(0.6, width / widest),
        );
}

/// What the word list keeps for [entry]: the sense the sentence used, with
/// its English definition, or else the first three senses. The first line
/// is what the list shows.
String vocabularyMeaning(WordEntry entry, int? match) {
  final picked = match != null && match < entry.senses.length
      ? [entry.senses[match]]
      : entry.senses.take(3).toList();
  return [
    for (final s in picked)
      '${s.part} ${s.meaning.isNotEmpty ? s.meaning : s.definition}'.trim(),
    if (picked.length == 1 &&
        picked.first.meaning.isNotEmpty &&
        picked.first.definition.isNotEmpty)
      picked.first.definition,
  ].join('\n');
}

/// What the word list keeps from an iOS dictionary's entry: the start of
/// the first one's text.
String appleMeaning(WordEntry entry) {
  final text = squeeze(entry.sections.first.runs.map((r) => r.text).join());
  return text.length > 300 ? '${text.substring(0, 300)}…' : text;
}
