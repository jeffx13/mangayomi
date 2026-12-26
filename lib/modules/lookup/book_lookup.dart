import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:mangayomi/modules/lookup/lookup_translate.dart';
import 'package:mangayomi/modules/lookup/word_lookup.dart';
import 'package:mangayomi/repositories/lookup_history_repository.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// The title and chapter a word was found in, and its place there.
typedef FoundIn = ({
  String title,
  String? source,
  String? link,
  String? chapterUrl,
  String? archivePath,
  String? cfi,
});

class BookLookup {
  /// A word in [chapter] at [place], a CFI or what word_place.dart makes.
  BookLookup({
    required this.text,
    required Manga manga,
    required Chapter chapter,
    String? place,
    this.lang = '',
    this.sentence = '',
    this.sentenceAt,
    this.words = const [],
    this.lower = false,
    this.ask = false,
    this.top,
    this.bottom,
    this.paragraph = '',
    this.picture,
  }) : author = manga.author ?? '',
       book = (
         title: manga.name ?? '',
         source: manga.source,
         link: manga.link,
         chapterUrl: chapter.url,
         archivePath: chapter.archivePath,
         cfi: place,
       );

  /// A word typed in, which no title or sentence goes with.
  BookLookup.typed(this.text)
    : lang = _langOf(text),
      sentence = '',
      sentenceAt = null,
      words = const [],
      lower = false,
      ask = false,
      top = null,
      bottom = null,
      paragraph = '',
      picture = null,
      author = '',
      book = (
        title: '',
        source: null,
        link: null,
        chapterUrl: null,
        archivePath: null,
        cfi: null,
      );

  /// Kana and Hangul name their language; other letters don't.
  static String _langOf(String text) =>
      RegExp(
        r'[\p{Script=Hiragana}\p{Script=Katakana}]',
        unicode: true,
      ).hasMatch(text)
      ? 'ja'
      : RegExp(r'\p{Script=Hangul}', unicode: true).hasMatch(text)
      ? 'ko'
      : '';

  /// What a book's page says of the selection.
  BookLookup.fromPage(
    Map<String, dynamic> m, {
    required Manga manga,
    required Chapter row,
  }) : this(
         text: '${m['text'] ?? ''}',
         manga: manga,
         chapter: row,
         place: m['cfi'] as String?,
         lang: '${m['lang'] ?? ''}',
         sentence: '${m['context'] ?? ''}',
         sentenceAt: (m['contextAt'] as num?)?.toInt(),
         words: [...?(m['words'] as List?)?.whereType<String>()],
         lower: m['lower'] == true,
         ask: m['ask'] == true,
         top: (m['top'] as num?)?.toDouble(),
         bottom: (m['bottom'] as num?)?.toDouble(),
         paragraph: '${m['paragraph'] ?? ''}',
       );

  final String text;

  final String lang;
  final String sentence;

  /// Where [text] starts in [sentence], when the page said.
  final int? sentenceAt;

  /// The words in [text], where no spaces say.
  final List<String> words;

  /// The selection is in the lower half of the screen: the card opens at the
  /// top.
  final bool lower;

  /// Opens on Ask AI.
  final bool ask;

  /// The selection's top and bottom on the screen, in logical pixels.
  final double? top, bottom;

  /// Told to Ask AI with the sentence and the title.
  final String paragraph, author;

  final FoundIn book;

  /// What is seen where the word was found, a manga's panel or a video's
  /// picture, for its Anki card; null for text alone.
  final Future<Uint8List?> Function()? picture;

  /// [text] without the punctuation around it.
  String get term => lookupTerm(text);

  int? get termAt => termPlace(text, sentenceAt);
}

/// iOS Dictionary is first, iOS won't let the card show its entries, and it has
/// the word. Opening its view is the caller's.
Future<bool> appleDictionaryFirst(WidgetRef ref, BookLookup lookup) async {
  final o = ref.read(bookReaderOptionsProvider);
  final group = dictionaryGroup(lookup.lang, lookup.term);
  final on = dictionariesOn(o, group);
  if (!isIOS ||
      on.firstOrNull != 'apple' ||
      // For other languages Wiktionary stands in within the card.
      (group == 'other' || group == 'ja') && on.length > 1 ||
      !lookupIsShort(lookup.text) ||
      await appleDefinitionsInCard()) {
    return false;
  }
  if (await lookupChannel<bool>('hasDefinition', lookup.term) != true) {
    return false;
  }
  // Apple's view takes the card's place, so the word is kept here.
  unawaited(lookupHistoryRepository.looked(lookup.term, lookup.lang));
  return true;
}

/// While the menu shows, so that Look up opens with the answer ready.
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
  // The first dictionary alone: the others once the card needs them.
  if (dictionaryFor(o, lang, term) case final first?) {
    unawaited(
      askDictionary(first, term, lang, o).then((_) {}, onError: ignore),
    );
  }
  // Only a free translator asks ahead, sparing a keyed one's quota; the sense a
  // sentence uses is marked for English alone.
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
