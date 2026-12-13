import 'package:isar_community/isar.dart';
part 'vocabulary_word.g.dart';

/// A word saved from the book reader's lookup card, for the Vocabulary
/// screen and Anki. Its book is kept by name and link, so the word outlives
/// the book it came from; synced as `words`.
@collection
@Name('VocabularyWord')
class VocabularyWord {
  Id? id;

  @Index()
  int? clientId;

  String word;

  /// The base form of the word: walk for walked.
  String? base;

  /// The book's language tag.
  String lang;

  /// Pinyin or kana, when the word has a reading.
  String? reading;

  /// Its first meanings, or the translation when it was saved from that.
  String meaning;

  /// The sentence it was found in.
  String sentence;

  String bookTitle;

  /// The title's source and link, the chapter's url and the position in it,
  /// which Go to place opens.
  String? source;
  String? link;
  String? chapterUrl;
  String? cfi;

  @Index()
  int createdAt;

  int? updatedAt;

  VocabularyWord({
    this.id = Isar.autoIncrement,
    this.clientId,
    required this.word,
    this.base,
    this.lang = '',
    this.reading,
    this.meaning = '',
    this.sentence = '',
    this.bookTitle = '',
    this.source,
    this.link,
    this.chapterUrl,
    this.cfi,
    this.createdAt = 0,
    this.updatedAt = 0,
  });
}
