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

  /// The title's source and link, the chapter's url and file (a local book's)
  /// and the position in it, which Go to place opens.
  String? source;
  String? link;
  String? chapterUrl;
  String? archivePath;
  String? cfi;

  @Index()
  int createdAt;

  @Index()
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
    this.archivePath,
    this.cfi,
    this.createdAt = 0,
    this.updatedAt = 0,
  });

  /// For backups; the database id is not carried.
  factory VocabularyWord.fromJson(Map<String, dynamic> json) => VocabularyWord(
    clientId: json['clientId'],
    word: json['word'] as String,
    base: json['base'],
    lang: json['lang'] ?? '',
    reading: json['reading'],
    meaning: json['meaning'] ?? '',
    sentence: json['sentence'] ?? '',
    bookTitle: json['bookTitle'] ?? '',
    source: json['source'],
    link: json['link'],
    chapterUrl: json['chapterUrl'],
    archivePath: json['archivePath'],
    cfi: json['cfi'],
    createdAt: json['createdAt'] ?? 0,
    updatedAt: json['updatedAt'] ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'clientId': clientId,
    'word': word,
    'base': base,
    'lang': lang,
    'reading': reading,
    'meaning': meaning,
    'sentence': sentence,
    'bookTitle': bookTitle,
    'source': source,
    'link': link,
    'chapterUrl': chapterUrl,
    'archivePath': archivePath,
    'cfi': cfi,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}

/// Whether [query] (already lower-cased) is in the word, its base form,
/// reading, meaning or sentence.
bool vocabularyWordMatches(VocabularyWord w, String query) =>
    query.isEmpty ||
    [
      w.word,
      w.base,
      w.reading,
      w.meaning,
      w.sentence,
    ].any((field) => (field ?? '').toLowerCase().contains(query));
