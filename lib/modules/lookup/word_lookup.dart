import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/chinese_dictionaries.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/youdao.dart';
import 'package:mangayomi/modules/lookup/offline_reader.dart';
import 'package:mangayomi/modules/lookup/inflections.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/offline_dictionary.dart';
import 'package:mangayomi/modules/lookup/own_dictionaries.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/web_dictionaries.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';

/// These come in one answer of Youdao's.
const _youdaos = {'guifan', 'hanying', 'baike'};

/// These need no connection.
const _onDevice = {'offline', 'cedict', 'apple'};

/// Chosen, but not on this device.
class OfflineMissing implements Exception {
  const OfflineMissing(this.files);
  final OfflineDictionaryFiles files;
}

/// iOS didn't let the app read its dictionaries' entries.
class AppleDictionaryUnavailable implements Exception {
  const AppleDictionaryUnavailable();
}

WordEntry? _offline(OfflineDictionary? d, String word) {
  try {
    return d?.lookup(word);
  } on FileSystemException {
    // Deleted or replaced in Settings meanwhile.
    return null;
  }
}

Future<WordEntry?> _offlineChinese(String word) async {
  final files = OfflineDictionaryFiles.chinese;
  final d = await files.dictionary;
  if (d == null) throw OfflineMissing(files);
  try {
    return d.lookupChinese(word);
  } on FileSystemException {
    return null;
  }
}

/// A phrase by its first word too.
List<FormOf> _offlineBases(OfflineDictionary? d, String word) {
  final at = word.indexOf(' ');
  final first = at < 0 ? null : _offline(d, word.substring(0, at));
  return [
    if (_offline(d, word) case final e? when e.base != null)
      (base: e.base!.toLowerCase(), form: e.form),
    if (first?.base case final base?)
      (base: '${base.toLowerCase()}${word.substring(at)}', form: first!.form),
  ];
}

final _apple = <String, Future<WordEntry?>>{};

/// From the iPhone's dictionaries written in [language] or in the reader's.
Future<WordEntry?> appleEntry(
  String word,
  String language,
  BookReaderOptions o,
) async => appleEntryIn(await _appleEntries(word), {
  language,
  o.translateTo.isEmpty
      ? PlatformDispatcher.instance.locale.languageCode
      : baseLanguage(o.translateTo),
});

Future<WordEntry?> _appleEntries(String word) => _apple[word] ??=
    () async {
      final r = await lookupChannel<List<Object?>>(
        'definitions',
        word,
      ).timeout(const Duration(seconds: 10));
      if (r == null) throw const AppleDictionaryUnavailable();
      return appleEntryOf(word, r);
    }().whenComplete(() => trimCache(_apple, 50)).catchError((Object e) {
      _apple.remove(word);
      throw e;
    });

bool? _appleInline;

/// Where it doesn't, Apple's own view shows them.
Future<bool> appleDefinitionsInCard() async =>
    _appleInline ??= await lookupChannel<bool>('canDefine') == true;

/// English ones add the base words' senses; a possessive without an entry shows
/// its word's.
Future<WordEntry?> askDictionary(
  String id,
  String word,
  String lang,
  BookReaderOptions o,
) async {
  final w = straightApostrophe(word);
  final entry = await _ask(id, w, lang, o);
  final stem = possessiveStem(w);
  if (entry != null && !entry.isEmpty || stem == null || !isEnglish(lang, w)) {
    return entry;
  }
  final base = await _ask(id, stem, lang, o);
  if (base == null || base.isEmpty) return entry;
  return base.copyWith(
    word: word,
    base: base.base ?? stem,
    form: 'o${base.form}',
    // One line says both: "possessive · plural of child".
    senses: [for (final s in base.senses) s.ofWord(null)],
  );
}

Future<WordEntry?> _ask(
  String id,
  String word,
  String lang,
  BookReaderOptions o,
) async {
  final group = dictionaryGroup(lang, word);
  if (isOwnDictionary(id) && group != 'en') {
    final own = ownDictionaries.byId(id)?.group ?? group;
    return ownDictionaries.lookup(id, word, own);
  }
  switch (group) {
    case 'zh':
      return _chinese(id, word, lang, o);
    case 'ja' || 'other':
      final language = group == 'ja' ? 'ja' : bookLanguage(lang);
      return id == 'apple'
          ? appleEntry(word, language, o)
          : _wiktionary(word, language);
  }
  final offline = await OfflineDictionaryFiles.english.dictionary;
  if (id == 'offline' && offline == null) {
    throw OfflineMissing(OfflineDictionaryFiles.english);
  }
  Future<WordEntry?> ask(String w) => switch (id) {
    _ when isOwnDictionary(id) => ownDictionaries.lookup(id, w, 'en'),
    'offline' => Future.value(_offline(offline, w)),
    'youdao' => youdao(w).timeout(const Duration(seconds: 8)),
    'apple' => appleEntry(w, 'en', o),
    _ => webEntry(id, w).timeout(const Duration(seconds: 20)),
  };
  final own = await ask(word);
  // Spelling suggestions alone are no entry to add a base word's senses to.
  final entry = await withWordForms(
    word,
    own == null || own.isEmpty ? null : own,
    fetch: ask,
    hints: _offlineBases(offline, word),
  );
  return entry ?? own;
}

/// Where iOS can tell.
Future<String> _inScript(String text, {required bool traditional}) async =>
    await lookupChannel<String>('script', {
      'text': text,
      'to': traditional ? 'Hant' : 'Hans',
    }) ??
    text;

Future<WordEntry?> _chinese(
  String id,
  String word,
  String lang,
  BookReaderOptions o,
) => switch (id) {
  'apple' => appleEntry(word, 'zh', o),
  'moedict' => moedict(
    word,
    _inScript,
    traditional: RegExp('hant|tw|hk', caseSensitive: false).hasMatch(lang),
  ),
  'wiktionary' => _wiktionary(word, 'zh'),
  'cedict' => _offlineChinese(word),
  _ => youdaoChinese(word).then((entries) => entries[id]),
}.timeout(const Duration(seconds: 8));

/// Only [language]'s when it has any: Japanese senses of Chinese characters
/// would mislead.
Future<WordEntry?> _wiktionary(String word, String language) async {
  final d = await define(word, language);
  final own = d.senses.where((s) => s.lang == language).toList();
  final senses = [
    for (final s in own.isEmpty && !hasCjk(word) ? d.senses : own)
      for (final m in s.meanings.take(3))
        DictSense(shortPart(s.part), '', definition: m),
  ];
  if (senses.isEmpty) return null;
  return WordEntry(
    word: word,
    source: 'wiktionary',
    base: d.forms.firstOrNull?.base,
    senses: senses,
  );
}

/// Its entry, none with its spelling [suggestions], or why it couldn't say.
class DictionaryAnswer {
  const DictionaryAnswer(
    this.id, {
    this.entry,
    this.error,
    this.stack,
    this.suggestions = const [],
  });

  final String id;
  final WordEntry? entry;
  final Object? error;
  final StackTrace? stack;
  final List<String> suggestions;
}

/// The first dictionary on answers; when it can't, the first of the others that
/// can stands in. Else those are asked only by [askRest].
class WordLookup {
  /// [was], the lookup before a change or a retry, keeps what it has heard.
  WordLookup(this.word, this.lang, this.o, {WordLookup? was})
    : ids = dictionariesOn(o, dictionaryGroup(lang, word)) {
    for (final a in was?.answers.values ?? const <DictionaryAnswer>[]) {
      if (a.error != null) continue;
      answers[a.id] = a;
      _asked[a.id] = Future.value(a);
    }
  }

  final String word, lang;
  final BookReaderOptions o;
  final List<String> ids;

  /// [changed] counts them.
  final answers = <String, DictionaryAnswer>{};
  final changed = ValueNotifier(0);
  final _asked = <String, Future<DictionaryAnswer>>{};

  Future<DictionaryAnswer> ask(String id) =>
      _asked[id] ??= askDictionary(id, word, lang, o).then(
        (e) => _heard(
          DictionaryAnswer(
            id,
            entry: e == null || e.isEmpty ? null : e,
            suggestions: e?.suggestions ?? const [],
          ),
        ),
        onError: (Object error, StackTrace stack) =>
            _heard(DictionaryAnswer(id, error: error, stack: stack)),
      );

  DictionaryAnswer _heard(DictionaryAnswer a) {
    answers[a.id] = a;
    changed.value++;
    return a;
  }

  /// The first's, else that of the first stand-in with the word, marked as
  /// such; null when none is on.
  late final Future<DictionaryAnswer?> best = _find().then((a) => found = a);

  DictionaryAnswer? found;

  /// The reader's own for Japanese, where Chinese characters alone may be a
  /// word of it.
  List<String> get _japanese =>
      isChinese(lang, word) && bookLanguage(lang) != 'zh'
      ? dictionariesOn(o, 'ja').where(isOwnDictionary).toList()
      : const [];

  Future<DictionaryAnswer?> _find() async {
    if (ids.isEmpty) return null;
    final first = await ask(ids.first);
    // The offline one, put first, asks to be downloaded.
    if (first.entry != null || first.error is OfflineMissing) return first;
    var others = ids.sublist(1);
    final failure = first.error;
    if (failure != null) {
      // Youdao's three come in one answer, so they fail together.
      if (_youdaos.contains(first.id)) {
        for (final id in others.where(_youdaos.contains)) {
          _asked[id] = Future.value(
            _heard(DictionaryAnswer(id, error: failure, stack: first.stack)),
          );
        }
      }
      bool here(String id) => _onDevice.contains(id) || isOwnDictionary(id);
      others = [...others.where(here), ...others.where((id) => !here(id))];
    }
    // All at once: a name is in none, and the card would wait one after
    // another.
    for (final answer in [for (final id in others) ask(id)]) {
      final a = await answer;
      if (a.entry != null) return _standIn(a);
    }
    for (final id in _japanese) {
      final a = await ask(id);
      if (a.entry == null) continue;
      ids.add(id);
      return _standIn(a);
    }
    return first;
  }

  DictionaryAnswer _standIn(DictionaryAnswer a) =>
      DictionaryAnswer(a.id, entry: a.entry!.copyWith(instead: ids.first));

  /// Two at a time.
  Future<void> askRest() async {
    await best;
    final rest = [
      for (final id in ids)
        if (!_asked.containsKey(id)) id,
    ];
    Future<void> next() async {
      while (rest.isNotEmpty) {
        await ask(rest.removeAt(0));
      }
    }

    await Future.wait([next(), next()]);
  }

  /// In the order of the dictionaries.
  List<String> get suggestions =>
      {for (final id in ids) ...?answers[id]?.suggestions}.take(5).toList();
}

typedef PhraseEntry = ({String phrase, WordEntry entry});

/// The phrasal verb [word] starts ("took off"), when the dictionary has it.
Future<PhraseEntry?> phraseEntry(
  String word,
  String sentence,
  String lang,
  BookReaderOptions o, {
  int? place,
}) async {
  final first = dictionaryFor(o, lang, word);
  if (first == null || !isEnglish(lang, word)) return null;
  // The first dictionary alone: a stand-in's guess is no reason to offer it.
  for (final phrase in phrasesAt(sentence, word, place: place)) {
    final entry = await askDictionary(
      first,
      phrase,
      lang,
      o,
    ).then<WordEntry?>((e) => e, onError: (Object _) => null);
    if (entry != null && entry.senses.isNotEmpty) {
      return (phrase: phrase, entry: entry);
    }
  }
  return null;
}
