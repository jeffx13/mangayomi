import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/book_lookup.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/how_common.dart';
import 'package:mangayomi/modules/lookup/own_dictionaries.dart';
import 'package:mangayomi/modules/lookup/saved_word.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/lookup_translate.dart';
import 'package:mangayomi/modules/lookup/translate_language.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/repositories/lookup_history_repository.dart';
import 'package:material_ui/material_ui.dart';

/// What the card is about: the selection, or a word looked up from the card.
class LookupSubject {
  LookupSubject({
    required this.term,
    required this.text,
    required this.sentence,
    required this.sentenceAt,
    required this.lang,
    required this.fromBook,
  });

  final String term;

  /// As the page sent it: a passage keeps its punctuation.
  final String text;

  /// Empty for a word looked up from the card.
  final String sentence;

  /// Where the term starts in the sentence, when known.
  final int? sentenceAt;
  final String lang;

  /// The book's own text, which can be saved, unlike a word tapped in the card.
  final bool fromBook;

  late final bool short = lookupIsShort(term);

  /// The term's own language, which a book's label may not be.
  late final String language = isEnglish(lang, term)
      ? 'en'
      : isChinese(lang, term) && bookLanguage(lang) != 'zh'
      ? 'zh'
      : lang;
}

/// Each asked for when first needed.
class LookupEntries {
  LookupEntries(this.s, this.o, {LookupEntries? was})
    : lookup = WordLookup(s.term, s.lang, o, was: was?.lookup);

  final LookupSubject s;
  final BookReaderOptions o;
  final WordLookup lookup;

  /// Null when no dictionary has the word.
  late final Future<WordEntry?> best = s.short
      ? lookup.best.then((a) => a?.entry)
      : Future.value();

  late final Future<PhraseEntry?> phrase = s.short && s.sentence.isNotEmpty
      ? phraseEntry(s.term, s.sentence, s.lang, o, place: s.sentenceAt)
      : Future.value();
}

/// Each asked for when first needed.
class LookupTranslations {
  LookupTranslations(
    this.s,
    this.o, {
    required this.translator,
    required this.onSecond,
  }) : target = translateTarget(o);

  final LookupSubject s;
  final BookReaderOptions o;
  final String translator;

  /// Turns to the second language when the text is already in the first, which
  /// [onSecond] hears of.
  String target;
  final VoidCallback onSecond;

  final _left = Completer<void>();

  /// A save waits for its word's translation, which then goes on.
  bool kept = false;

  /// Ends what a model is still asked: the card is done with it.
  void leave() {
    if (!kept && !_left.isCompleted) _left.complete();
  }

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
      lang: s.lang,
      target: target,
      o: o,
      sentence: sentence,
      word: word,
      focus: focus,
      focusAt: focusAt,
      stop: _left.future,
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

  late final Future<Translated> word = _translate(
    s.short ? s.term : s.text,
    sentence: s.short ? s.sentence : '',
    word: s.short,
  );

  /// Asked for when first read; a model's comes with its word.
  Future<Translated>? get sentence {
    if (!s.short || s.sentence.isEmpty) return null;
    return _sentence ??=
        (translator == 'ai'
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
              : _translate(s.sentence, focus: s.term, focusAt: s.sentenceAt))
          ..ignore();
  }

  Future<Translated>? _sentence;
  bool get sentenceAsked => _sentence != null;

  Future<String?>? _here;

  /// A model's translation carries it; else null until [explain] asks, as that
  /// may spend the reader's key.
  Future<String?>? get here =>
      translator == 'ai' ? _here ??= (_meaningThere(o)..ignore()) : _here;

  void explain(BookReaderOptions now) {
    _here = _meaningThere(now)..ignore();
  }

  Future<String?> _meaningThere(BookReaderOptions by) =>
      s.short && s.sentence.isNotEmpty
      ? meaningHere(s.term, s.sentence, s.lang, target, by, stop: _left.future)
      : Future.value();

  late Future<bool> explainable = _explainable(o);

  Future<bool> _explainable(BookReaderOptions by) =>
      translator != 'ai' && s.short && s.sentence.isNotEmpty
      ? canExplain(by)
      : Future.value(false);

  /// A service or a key changed who can be asked.
  void answererChanged(BookReaderOptions now) =>
      explainable = _explainable(now);
}

/// What of the settings the card answers by.
typedef CardSettings = ({
  String dictionaries,
  String translation,
  String accent,
  String service,
  String ranks,
});

// Lists, so compared by what they hold.
CardSettings cardSettings(BookReaderOptions o) {
  final service = [
    askServiceId(o),
    o.askModels,
    o.askComputerUrl,
    o.aiUrl,
    o.aiModel,
  ].join(' ');
  return (
    dictionaries: '${o.dictionaryOrder} ${o.dictionariesOff}',
    translation: [
      o.translator,
      translateTarget(o),
      o.translateSecond,
      o.azureRegion,
      if (o.translator == 'ai') service,
    ].join(' '),
    accent: o.accent,
    service: service,
    ranks: '${o.ranksOff}',
  );
}

/// The answers for one card's word. It tells its listeners of what comes by
/// itself; after a call that changes it, the caller redraws.
class LookupSession extends ChangeNotifier {
  LookupSession(this._ref);

  final WidgetRef _ref;

  late BookLookup lookup;

  late LookupSubject subject;
  late LookupEntries entries;
  late LookupTranslations translations;

  /// Null for the first that answers.
  String? picked;

  /// The order a pick left in Settings, which the card has already seen to.
  String? _ownOrder;

  /// The dictionary's IPA, or Apple's pinyin or kana for Chinese and Japanese.
  Future<String?> sound = Future.value();
  String? written;

  /// The step the word lies within, "Top 3000"; null where unknown.
  int? common;

  /// Set once the sentence's translation points at a sense.
  int? match;

  /// Counts lookups, so a late answer or a save touches only its own.
  int gen = 0;

  /// Tried on this card instead of the chosen one.
  String? _translator;

  bool _gone = false;

  bool get closed => _gone;

  BookReaderOptions get _o => _ref.read(bookReaderOptionsProvider);

  /// Every translation asked for on this card.
  final _asked = <LookupTranslations>[];

  /// The card is closed, or the page has another lookup for it.
  void leave() {
    for (final t in _asked) {
      t.leave();
    }
    _asked.clear();
  }

  @override
  void dispose() {
    _gone = true;
    leave();
    super.dispose();
  }

  void start(String term, {required bool fromBook}) {
    final l = lookup;
    final own = fromBook && term == l.term;
    gen++;
    _waitedOut = 0;
    picked = written = null;
    common = null;
    subject = LookupSubject(
      term: term,
      text: own ? l.text : term,
      sentence:
          !fromBook || l.sentence.isEmpty || lookupTerm(l.sentence) == term
          ? ''
          : l.sentence,
      sentenceAt: own ? l.termAt : null,
      // A word tapped in the card's own text is English, or plainly Chinese.
      lang: fromBook ? l.lang : 'en',
      fromBook: fromBook,
    );
    askTranslator();
    _askDictionaries();
    _tellHowCommon();
    if (subject.short) unawaited(_remember());
  }

  void _tellHowCommon() {
    final asked = gen;
    howCommon(subject.term, subject.lang, _o).then((step) {
      if (_gone || asked != gen || step == common) return;
      common = step;
      notifyListeners();
    });
  }

  /// Kept at once, so closing the card can't lose it; its meaning when a
  /// dictionary tells. Only a free translator is asked for one.
  Future<void> _remember() async {
    final (s, d, t) = (subject, entries, translations);
    final history = lookupHistoryRepository;
    await history.looked(s.term, s.lang);
    try {
      final entry = await d.best;
      var meaning = entry == null
          ? ''
          : entry.senses.isNotEmpty
          ? vocabularyMeaning(entry, null)
          : entry.sections.isNotEmpty
          ? appleMeaning(entry)
          : entry.blurb ?? '';
      if (entry == null &&
          !const {'deepl', 'azure', 'ai'}.contains(t.translator) &&
          !_gone) {
        meaning = (await t.word).text;
      }
      if (meaning.isEmpty) return;
      await history.looked(s.term, s.lang, meaning: meaning.split('\n').first);
    } catch (_) {
      // No meaning to show beside it.
    }
  }

  /// A dictionary was added or removed.
  void dictionariesChanged() {
    picked = null;
    _askDictionaries(again: true);
    _tellHowCommon();
    notifyListeners();
  }

  /// What those asked [again] have said of the word stays.
  void _askDictionaries({bool again = false}) {
    final d = entries = LookupEntries(subject, _o, was: again ? entries : null);
    _hear();
    mark();
    // The one that answers may not be the first, which the pill names till
    // then.
    unawaited(
      d.best.then((_) {
        if (!_gone && identical(d, entries)) notifyListeners();
      }),
    );
  }

  /// Those that couldn't say.
  void retryDictionaries() {
    if (_gone) return;
    _askDictionaries(again: true);
    if (picked case final id?) _keepPick(id);
    notifyListeners();
  }

  /// The one tried on this card, or else the chosen.
  void askTranslator() {
    final asked = gen;
    final o = _o;
    translations = LookupTranslations(
      subject,
      o,
      translator: _translator ?? o.translator,
      onSecond: () {
        if (!_gone && asked == gen) notifyListeners();
      },
    );
    _asked.add(translations);
  }

  /// Null for the chosen one.
  void tryTranslator(String? by) {
    _translator = by;
    retryTranslation();
  }

  void retryTranslation() {
    _waitedOut = 0;
    askTranslator();
    notifyListeners();
  }

  /// How often a limit was waited out in a row.
  int _waitedOut = 0;

  /// Asks again after a limit has passed; null once that has not helped.
  VoidCallback? get goOnTranslating => _waitedOut > 2
      ? null
      : () {
          if (_gone) return;
          final waited = _waitedOut + 1;
          retryTranslation();
          _waitedOut = waited;
        };

  /// Back to the chosen one with the next lookup.
  void forgetTried() => _translator = null;

  /// How the word sounds, or what language the passage is in.
  String get subtitle {
    final s = subject;
    if (s.short) return written ?? '';
    final language = sourceLanguage(s.lang, s.text);
    return language.isEmpty ? '' : languageName(language);
  }

  /// The dictionary whose answer shows.
  String? get dictionary =>
      picked ?? entries.lookup.found?.id ?? entries.lookup.ids.firstOrNull;

  /// The one on show, which a saved word takes its meaning from.
  Future<WordEntry?> get entryShown => switch (picked) {
    final id? => entries.lookup.ask(id).then((a) => a.entry),
    null => entries.best,
  };

  void pick(String id) {
    if (id == dictionary) return;
    picked = id == entries.lookup.found?.id ? null : id;
    _hear();
    mark();
    _keepPick(id);
    notifyListeners();
  }

  /// The pick goes first for the words to come once it answers. The open list
  /// keeps its order.
  void _keepPick(String id) {
    final group = dictionaryGroup(subject.lang, subject.term);
    entries.lookup.ask(id).then((a) {
      if (a.error != null || _gone || id != dictionary) return;
      _ref.read(bookReaderOptionsProvider.notifier).set((o) {
        o.dictionaryOrder = {
          ...o.dictionaryOrder,
          group: [
            id,
            ...{
              ...?o.dictionaryOrder[group],
              ...dictionaryGroups[group]!,
            }.where((other) => other != id),
          ],
        };
        _ownOrder = cardSettings(o).dictionaries;
      });
    });
  }

  /// From the entry on show, else from the first dictionary's.
  void _hear() {
    final s = subject;
    if (!s.short) {
      sound = Future.value();
      return;
    }
    final (shown, first, us) = (entryShown, entries.best, _o.accent == 'us');
    String? reading(WordEntry? e) => e == null
        ? null
        : e.reading.isNotEmpty
        ? e.reading
        : switch (e.phonetic(us: us)) {
            final ipa? => '/$ipa/',
            null => null,
          };
    final heard = sound = () async {
      return reading(await shown) ??
          reading(await first) ??
          await lookupChannel<String>('readings', {
            'text': s.term,
            'lang': s.lang,
          }).then((r) => r, onError: (Object _) => null);
    }();
    heard.then((text) {
      if (_gone || !identical(heard, sound)) return;
      written = text;
      notifyListeners();
    });
  }

  /// Marks the sense the sentence uses. Only a free translator is asked for it
  /// here: a keyed one's quota is spent by the translation side alone.
  void mark() {
    match = null;
    final (d, on) = (entries, picked);
    final asked = on ?? d.lookup.ids.firstOrNull ?? '';
    if (!bilingualDictionaries.contains(asked) && !isOwnDictionary(asked) ||
        const {'deepl', 'azure', 'ai'}.contains(translations.translator) &&
            !translations.sentenceAsked) {
      return;
    }
    final shown = entryShown;
    translations.sentence?.then((t) async {
      final entry = await shown;
      if (entry == null || !entry.bilingual) return;
      final m = senseInContext(entry.senses, t.text);
      if (m == null || _gone || !identical(d, entries) || on != picked) return;
      match = m;
      notifyListeners();
    }, onError: (Object _) {});
  }

  /// Asks again what hangs on what changed; the card stays as it is.
  void settingsChanged(CardSettings was, CardSettings now) {
    if (now.ranks != was.ranks || now.dictionaries != was.dictionaries) {
      _tellHowCommon();
    }
    if (now.dictionaries != was.dictionaries) {
      if (now.dictionaries != _ownOrder) {
        picked = null;
        _askDictionaries(again: true);
      }
      _ownOrder = null;
    } else if (now.accent != was.accent) {
      _hear();
    }
    if (now.translation != was.translation) {
      _translator = null;
      askTranslator();
    } else if (now.service != was.service) {
      translations.answererChanged(_o);
    }
  }

  /// Asks again what failed for want of a key.
  void keysChanged() {
    if (const {'deepl', 'azure', 'ai'}.contains(translations.translator)) {
      askTranslator();
    } else {
      translations.answererChanged(_o);
    }
  }
}
