// Which dictionaries and translators there are, which are on and in what order.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/ask_answerers.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_keys.dart';
import 'package:mangayomi/modules/lookup/own_dictionaries.dart';
import 'package:mangayomi/modules/lookup/translations.dart';
import 'package:mangayomi/modules/lookup/wiktionary.dart' show bookLanguage;
import 'package:mangayomi/utils/platform_utils.dart';

/// Apple's side is Lookup.swift.
const _lookup = MethodChannel('com.kodjodevf.mangayomi.lookup');

Future<T?> lookupChannel<T>(String method, [Object? args]) async {
  if (!isIOS) return null;
  try {
    return await _lookup.invokeMethod<T>(method, args);
  } on MissingPluginException {
    return null;
  }
}

/// Senses in Chinese with their English.
const bilingualDictionaries = ['youdao', 'bing', 'cambridge-zh', 'offline'];

const englishDictionaries = [
  'cambridge',
  'oxford',
  'longman',
  'google',
  'vocabulary',
  'apple',
];

const chineseDictionaries = [
  'guifan',
  'moedict',
  'hanying',
  'cedict',
  'apple',
  'baike',
  'wiktionary',
];

/// In the order they come in until the reader's.
const dictionaryGroups = {
  'en': [...bilingualDictionaries, ...englishDictionaries],
  'zh': chineseDictionaries,
  'ja': ['apple', 'wiktionary'],
  'other': ['apple', 'wiktionary'],
};

const translators = ['google', 'apple', 'deepl', 'azure', 'ai'];

const _notOffered = {'oxford'};

/// MoeDict needs iOS to turn words into traditional characters.
const _onlyOnIOS = {'apple', 'moedict'};

/// A dictionary or a translator.
bool availableHere(String id) => isOwnDictionary(id)
    ? ownDictionaries.byId(id) != null
    : !_notOffered.contains(id) && (!_onlyOnIOS.contains(id) || isIOS);

/// [text] without the punctuation around it.
String lookupTerm(String text) => text.trim().replaceAll(
  RegExp(r'^[^\p{L}\p{M}\p{N}]+|[^\p{L}\p{M}\p{N}]+$', unicode: true),
  '',
);

/// Three words at most, or eight characters of CJK, which has no spaces.
bool lookupIsShort(String text) {
  final t = text.trim();
  if (hasCjk(t)) return t.runes.length <= 8;
  return t.length <= 60 && t.split(RegExp(r'\s+')).length <= 3;
}

/// A keyed translator needs its key, a model a service set up.
bool translatorReady(String by, BookReaderOptions o) => switch (by) {
  'apple' => isIOS,
  'deepl' => LookupKeys.get(LookupKeys.deepl).isNotEmpty,
  'azure' => LookupKeys.get(LookupKeys.azure).isNotEmpty,
  'ai' => askConfig(o)?.ready ?? false,
  _ => true,
};

/// Google, or another that is ready when Google is the one that failed.
String? fallbackTranslator(String failed, BookReaderOptions o) {
  for (final by in translators) {
    if (by != failed && translatorReady(by, o)) return by;
  }
  return null;
}

String dictionaryGroup(String lang, String word) => isEnglish(lang, word)
    ? 'en'
    : isChinese(lang, word)
    ? 'zh'
    : isJapanese(lang, word)
    ? 'ja'
    : 'other';

final _kana = RegExp(
  r'[\p{Script=Hiragana}\p{Script=Katakana}]',
  unicode: true,
);

/// Kana says so; Chinese characters alone only in a Japanese book.
bool isJapanese(String lang, String word) =>
    _kana.hasMatch(word) || bookLanguage(lang) == 'ja' && hasCjk(word);

/// Those that work here, in the reader's order.
List<String> dictionaryList(BookReaderOptions o, String group) {
  final all = [
    ...dictionaryGroups[group]!,
    for (final d in ownDictionaries.all)
      if (d.group == group) d.id,
  ];
  final chosen = {...?o.dictionaryOrder[group]?.where(all.contains)};
  return [
    ...chosen,
    ...all.where((id) => !chosen.contains(id)),
  ].where(availableHere).toList();
}

bool dictionaryOn(BookReaderOptions o, String group, String id) =>
    !o.dictionariesOff.contains('$group:$id');

/// The first answers, the others stand in. One that only says how common words
/// are has no entries to give.
List<String> dictionariesOn(BookReaderOptions o, String group) => [
  for (final id in dictionaryList(o, group))
    if (dictionaryOn(o, group, id) && ownDictionaries.byId(id)?.terms != false)
      id,
];

/// Null when all of its group's are off.
String? dictionaryFor(BookReaderOptions o, String lang, String word) =>
    dictionariesOn(o, dictionaryGroup(lang, word)).firstOrNull;

/// [at] is where [text] starts in its sentence.
int? termPlace(String text, int? at) =>
    at == null ? null : at + math.max(0, text.indexOf(lookupTerm(text)));
