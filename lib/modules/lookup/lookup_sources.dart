// Where the lookup card's answers come from: the dictionary and translator
// chosen in Settings, what stands in when a dictionary can't be reached or
// hasn't a Chinese word, the reader's own keys, and Apple's dictionaries,
// translation and on-device model on iOS (AppDelegate.swift).
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/chinese_dictionaries.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/offline_dictionary.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/web_dictionaries.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart';
import 'package:mangayomi/services/secure_storage.dart';

/// Apple's dictionary, translation, on-device model and audio, on iOS.
const _lookup = MethodChannel('com.kodjodevf.mangayomi.lookup');

/// Whether Apple's side is there: iOS, or a test that plays it.
bool get onIOS => defaultTargetPlatform == TargetPlatform.iOS;

Future<T?> lookupChannel<T>(String method, [Object? args]) async {
  if (!onIOS) return null;
  try {
    return await _lookup.invokeMethod<T>(method, args);
  } on MissingPluginException {
    return null;
  }
}

/// The dictionaries that give senses in Chinese with their English.
const bilingualDictionaries = ['youdao', 'bing', 'cambridge-zh', 'offline'];

/// The dictionaries in English only.
const englishDictionaries = [
  'cambridge',
  'oxford',
  'longman',
  'google',
  'vocabulary',
  'apple',
];

/// The dictionaries for Chinese words, in the order they stand in for one that
/// hasn't the word.
const chineseDictionaries = [
  'guifan',
  'moedict',
  'hanying',
  'cedict',
  'apple',
  'baike',
  'wiktionary',
];

/// Those of them that come in one answer of Youdao's.
const _youdaos = {'guifan', 'hanying', 'baike'};

const translators = ['google', 'apple', 'deepl', 'azure', 'ai'];

const _notOffered = {'oxford'};

/// MoeDict needs iOS to turn words into traditional characters.
const _onlyOnIOS = {'apple', 'moedict'};

/// Whether [id] (a dictionary or translator) works on this device.
bool availableHere(String id) =>
    !_notOffered.contains(id) && (!_onlyOnIOS.contains(id) || onIOS);

/// Strips the punctuation around [text].
String lookupTerm(String text) => text.trim().replaceAll(
  RegExp(r'^[^\p{L}\p{M}\p{N}]+|[^\p{L}\p{M}\p{N}]+$', unicode: true),
  '',
);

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

// ---------------------------------------------------------------------------
// Keys
// ---------------------------------------------------------------------------

/// The reader's API keys, in the system's secure storage on this device:
/// never in the reader's options, which backups carry.
abstract final class LookupKeys {
  static const deepl = 'book_lookup_deepl_key';
  static const azure = 'book_lookup_azure_key';
  static const ai = 'book_lookup_ai_key';

  static final _values = <String, String>{};
  static var _loaded = false;

  /// Reads them once; a device without secure storage has none.
  static Future<void> load() async {
    if (_loaded) return;
    var ok = true;
    await Future.wait([
      for (final k in const [deepl, azure, ai])
        deviceOnlySecureStorage
            .read(key: k)
            .then(
              (v) => _values[k] ??= v ?? '',
              onError: (Object _) {
                ok = false;
                return '';
              },
            ),
    ]);
    _loaded = ok;
    // Keys saved before they were device-only take the new accessibility.
    if (ok) {
      for (final k in const [deepl, azure, ai]) {
        if (get(k).isNotEmpty) await _store(k, get(k));
      }
    }
  }

  static Future<bool> _store(String key, String value) async {
    try {
      await deviceOnlySecureStorage.delete(key: key);
      if (value.isNotEmpty) {
        await deviceOnlySecureStorage.write(key: key, value: value);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  static String get(String key) => _values[key] ?? '';

  /// Stores [value]; false when the keychain refused it (kept for this
  /// session).
  static Future<bool> set(String key, String value) async {
    final v = value.trim();
    _values[key] = v;
    return _store(key, v);
  }
}

/// Whether [by] can translate: a keyed translator needs its key, a model
/// its address and name.
bool translatorReady(String by, BookReaderOptions o) => switch (by) {
  'apple' => onIOS,
  'deepl' => LookupKeys.get(LookupKeys.deepl).isNotEmpty,
  'azure' => LookupKeys.get(LookupKeys.azure).isNotEmpty,
  'ai' => o.aiUrl.trim().isNotEmpty && o.aiModel.trim().isNotEmpty,
  _ => true,
};

/// The translator to offer when [failed] gives no translation: Google, or
/// another that is ready when Google is the one that failed.
String? fallbackTranslator(String failed, BookReaderOptions o) {
  for (final by in translators) {
    if (by != failed && translatorReady(by, o)) return by;
  }
  return null;
}

// ---------------------------------------------------------------------------
// Dictionaries
// ---------------------------------------------------------------------------

/// The dictionary to offer when [failed] gives no entry.
String? fallbackDictionary(String failed) =>
    failed == 'youdao' ? null : 'youdao';

/// The dictionary chosen for [word] in a book in [lang]: one for English and
/// one for Chinese. Null for another language, whose words the iOS
/// dictionaries and Wiktionary answer for.
String? dictionaryFor(BookReaderOptions o, String lang, String word) =>
    isEnglish(lang, word)
    ? o.dictionary
    : isChinese(lang, word)
    ? o.dictionaryZh
    : null;

/// The offline dictionary is chosen but isn't on this device.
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

/// The words an inflected [word] may come from: the offline dictionary's
/// bases, then guesses.
Future<List<String>> _basesOf(String word) async {
  final d = await OfflineDictionaryFiles.english.dictionary;
  return baseCandidates(word, (w) => _offline(d, w)?.base);
}

final _apple = <String, Future<WordEntry?>>{};

/// [word]'s entries in the dictionaries turned on on this iPhone that are
/// written in [language], the word's, or in the reader's.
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

/// Whether iOS lets the app show its dictionaries' entries in the card;
/// where it doesn't, Apple's own view shows them.
Future<bool> appleDefinitionsInCard() async =>
    _appleInline ??= await lookupChannel<bool>('canDefine') == true;

/// [word]'s entry for a book in [lang] from [dictionary] (the chosen one by
/// default). When it can't be reached, the offline dictionary answers if it
/// is downloaded, then the iOS dictionaries. A Chinese word: the first of
/// [chineseDictionaries] that has it. One in another language: the iOS
/// dictionaries, then Wiktionary. A possessive the dictionary has no entry
/// for shows its word's, marked as possessive.
Future<WordEntry?> lookUpEntry(
  String word,
  String lang,
  BookReaderOptions o, {
  String? dictionary,
}) async {
  final w = straightApostrophe(word);
  final entry = await _entry(w, lang, o, dictionary);
  final stem = possessiveStem(w);
  if (entry != null || stem == null || !isEnglish(lang, w)) return entry;
  final base = await _entry(stem, lang, o, dictionary);
  return base?.copyWith(
    word: word,
    base: base.base ?? stem,
    form: 'o${base.form}',
  );
}

Future<WordEntry?> _entry(
  String word,
  String lang,
  BookReaderOptions o,
  String? dictionary,
) async {
  final chosen = dictionary ?? dictionaryFor(o, lang, word);
  if (chosen == null) return _otherLanguage(word, bookLanguage(lang), o);
  if (!isEnglish(lang, word)) return _chinese(word, lang, o, chosen);
  final offline = await OfflineDictionaryFiles.english.dictionary;
  if (chosen == 'offline') {
    if (offline == null) throw OfflineMissing(OfflineDictionaryFiles.english);
    return _offline(offline, word);
  }
  return withFallbacks(
    chosen,
    () => switch (chosen) {
      'youdao' => youdao(word).timeout(const Duration(seconds: 8)),
      'apple' => appleEntry(word, 'en', o),
      _ => webEntry(
        chosen,
        word,
        basesOf: _basesOf,
      ).timeout(const Duration(seconds: 20)),
    },
    [
      if (offline != null) () => _offline(offline, word),
      if (chosen != 'apple' && onIOS) () => appleEntry(word, 'en', o),
    ],
  );
}

/// [text] in traditional or simplified characters, where iOS can tell.
Future<String> _inScript(String text, {required bool traditional}) async =>
    await lookupChannel<String>('script', {
      'text': text,
      'to': traditional ? 'Hant' : 'Hans',
    }) ??
    text;

/// A Chinese [word]'s entry in [chosen], or in the first of the others that
/// has it; on this device first when [chosen] can't be reached.
Future<WordEntry?> _chinese(
  String word,
  String lang,
  BookReaderOptions o,
  String chosen,
) async {
  Future<WordEntry?> entryIn(String id) => switch (id) {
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

  (Object, StackTrace)? failure;
  try {
    final entry = await entryIn(chosen);
    if (entry != null) return entry;
  } on OfflineMissing {
    rethrow;
  } catch (e, st) {
    failure = (e, st);
  }
  Future<WordEntry?> tried(String id) =>
      entryIn(id).then((e) => e, onError: (Object _) => null);
  final others = [
    for (final id in {
      if (failure != null) ...['cedict', 'apple'],
      ...chineseDictionaries,
    })
      if (id != chosen && availableHere(id))
        if (failure == null || !_youdaos.containsAll([id, chosen])) id,
  ];
  // On a bad connection each takes its time to fail, so all are asked at once.
  final asked = {
    if (failure != null)
      for (final id in others) id: tried(id),
  };
  for (final id in others) {
    final entry = await (asked[id] ?? tried(id));
    if (entry == null) continue;
    return failure == null ? entry : entry.copyWith(instead: chosen);
  }
  if (failure case (final e, final st)) Error.throwWithStackTrace(e, st);
  return null;
}

Future<WordEntry?> _otherLanguage(
  String word,
  String language,
  BookReaderOptions o,
) async {
  if (onIOS) {
    final apple = await appleEntry(
      word,
      language,
      o,
    ).then<WordEntry?>((e) => e, onError: (Object _) => null);
    if (apple != null) return apple;
  }
  return _wiktionary(word, language);
}

/// [word]'s senses in Wiktionary: in [language] when it has any; those of
/// Japanese, say, for Chinese characters would mislead.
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

/// A phrasal verb the word starts in its sentence, with its entry.
typedef PhraseEntry = ({String phrase, WordEntry entry});

/// The phrasal verb [word] starts in [sentence] ("took off" for "took"),
/// when the dictionary has it; [place] is where the word is picked there.
Future<PhraseEntry?> phraseEntry(
  String word,
  String sentence,
  String lang,
  BookReaderOptions o, {
  int? place,
}) async {
  if (!isEnglish(lang, word)) return null;
  for (final phrase in phrasesAt(sentence, word, place: place)) {
    final entry = await lookUpEntry(
      phrase,
      lang,
      o,
    ).then<WordEntry?>((e) => e, onError: (Object _) => null);
    // A fallback dictionary's guess is no reason to offer it.
    if (entry != null && entry.senses.isNotEmpty && entry.instead == null) {
      return (phrase: phrase, entry: entry);
    }
  }
  return null;
}

// ---------------------------------------------------------------------------
// Translators
// ---------------------------------------------------------------------------

/// [text] translated by Apple on the device, from the book's [lang].
Future<Translated> appleTranslate(
  String text,
  String lang,
  String target,
) async {
  if (!onIOS) throw const TranslateFailure('apple', 'unsupported');
  final r =
      await lookupChannel<Map<Object?, Object?>>('translate', {
        'text': text,
        'lang': bookLanguage(lang),
        'target': target,
      }).timeout(const Duration(seconds: 25)) ??
      const {};
  final translated = '${r['text'] ?? ''}'.trim();
  final source = '${r['source'] ?? ''}';
  if (translated.isNotEmpty) {
    return Translated(text: translated, by: 'apple', source: source);
  }
  final status = '${r['status'] ?? 'error'}';
  throw TranslateFailure(
    'apple',
    status == 'unknown' ? 'error' : status,
    detail: '${r['message'] ?? ''}',
    source: source,
  );
}

final _translations = <String, Future<Translated>>{};

/// [text] translated from the book's [lang] into [target] by [by]: a word
/// with its [sentence] (DeepL takes it as context, a model translates it
/// too), or a passage. [focus] is the word inside a sentence, which Azure
/// aligns, at [focusAt] when it is there more than once. Only answers are
/// cached, so a retry asks again; that the text is in [target] already is one.
Future<Translated> translateWith(
  String by,
  String text, {
  required String lang,
  required String target,
  required BookReaderOptions o,
  String sentence = '',
  bool word = false,
  String focus = '',
  int? focusAt,
}) {
  final key = [
    by,
    target,
    lang,
    word,
    sentence,
    focus,
    focusAt,
    // The model, address and region answer differently.
    if (by == 'ai') ...[o.aiUrl, o.aiModel],
    if (by == 'azure') o.azureRegion,
    text,
  ].join('\u0001');
  return _translations[key] ??=
      () async {
        await LookupKeys.load();
        bool same(String language) =>
            language.isNotEmpty &&
            baseLanguage(language) == baseLanguage(target);
        var source = sourceLanguage(lang, text);
        if (same(source) && by != 'apple') {
          // A word is taken to be in the book's language. A passage may quote
          // another, which all but a model say.
          if (word || by == 'ai') {
            throw TranslateFailure(by, 'same', source: source);
          }
          source = '';
        }
        final t = await switch (by) {
          'apple' => appleTranslate(text, lang, target),
          'deepl' => deepl(
            text,
            target,
            key: LookupKeys.get(LookupKeys.deepl),
            source: source,
            context: word ? sentence : '',
          ),
          'azure' => azure(
            text,
            target,
            key: LookupKeys.get(LookupKeys.azure),
            region: o.azureRegion,
            source: source,
            word: word,
            at: focus.isEmpty ? null : findWord(text, focus, place: focusAt),
          ),
          'ai' => ai(
            text,
            target,
            url: o.aiUrl,
            model: o.aiModel,
            key: LookupKeys.get(LookupKeys.ai),
            sentence: word ? sentence : '',
          ),
          _ => google(text, target, source: source, word: word),
        };
        // Apple tells simplified from traditional Chinese, and says so itself;
        // a model leaves such a passage as it is.
        final unchanged = by == 'ai' && !word && t.text == text.trim();
        if (unchanged || by != 'apple' && same(t.source)) {
          throw TranslateFailure(by, 'same', source: t.source);
        }
        return t;
      }().whenComplete(() => trimCache(_translations)).catchError((Object e) {
        final failure = failureOf(by, e);
        if (failure.kind != 'same') _translations.remove(key);
        throw failure;
      });
}

final _meanings = <String, Future<String?>>{};

/// What [word] means in [sentence], in a few words of [target]: from the
/// reader's AI model when one is set, else Apple's on-device model (iOS
/// 26 with Apple Intelligence); null where neither is.
Future<String?> meaningHere(
  String word,
  String sentence,
  String lang,
  String target,
  BookReaderOptions o,
) {
  if (sentence.isEmpty) return Future.value();
  if (translatorReady('ai', o)) {
    return translateWith(
      'ai',
      word,
      lang: lang,
      target: target,
      o: o,
      sentence: sentence,
      word: true,
    ).then((t) => t.here, onError: (Object _) => null);
  }
  if (!onIOS) return Future.value();
  final key = '$target|$lang|$word|$sentence';
  return _meanings[key] ??=
      lookupChannel<String>('explain', {
            'word': word,
            'sentence': sentence,
            'target': target,
            'lang': bookLanguage(lang),
          })
          .timeout(const Duration(seconds: 20))
          .then(
            (s) => s?.trim().isEmpty ?? true ? null : s!.trim(),
            onError: (Object _) => null,
          )
          .whenComplete(() => trimCache(_meanings));
}

/// Where [text]'s term starts in its sentence, given where [text] does.
int? termPlace(String text, int? at) =>
    at == null ? null : at + math.max(0, text.indexOf(lookupTerm(text)));

/// Starts looking up a short selection while the menu shows, so Look up
/// opens with the answer ready; [at] is where it starts in its sentence.
void prefetchLookup(
  String text,
  String sentence,
  String lang,
  BookReaderOptions o,
  String target, {
  int? at,
}) {
  final term = lookupTerm(text);
  if (term.isEmpty || !lookupIsShort(term)) return;
  void ignore(Object _) {}
  unawaited(lookUpEntry(term, lang, o).then((_) {}, onError: ignore));
  // Only a free translator asks ahead: a keyed one's quota or bill is not
  // spent on a selection made to copy or highlight, and the model's request
  // (the word with its sentence) is not this one. The dictionary side marks
  // the sense a sentence uses for English alone.
  if (sentence.isNotEmpty &&
      (o.lookupSide == 'translate' || isEnglish(lang, term)) &&
      !const {'deepl', 'azure', 'ai'}.contains(o.translator) &&
      translatorReady(o.translator, o)) {
    unawaited(
      translateWith(
        o.translator,
        sentence,
        lang: lang,
        target: target,
        o: o,
        focus: term,
        focusAt: termPlace(text, at),
      ).then((_) {}, onError: ignore),
    );
  }
}
