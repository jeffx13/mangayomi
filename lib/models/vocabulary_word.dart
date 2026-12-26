import 'package:isar_community/isar.dart';
import 'package:mangayomi/utils/pinyin.dart';

part 'vocabulary_word.g.dart';

/// The book is kept by name and link, so the word outlives it. Synced as
/// `words`.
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

  /// The dictionary (its id) the meaning came from; null for a translation.
  String? dictionary;

  /// What was kept with the word besides, such as an answer of Ask AI.
  String? note;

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

  // Reviewing in the app; a word never answered has none of these.
  /// From when it is up for review again.
  int? due;

  /// Days it is remembered for, and 1 to 10 how hard it is.
  double? stability;
  double? difficulty;
  int? reviewedAt;
  int? firstReviewedAt;
  int? reviews;
  int? lapses;

  /// When the above was last set, by an answer or its Undo: between two
  /// devices the later one stays.
  int? scheduledAt;

  /// The card Anki last got, and its note there where AnkiConnect told it.
  String? ankiSent;
  int? ankiNote;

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
    this.dictionary,
    this.note,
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
    dictionary: json['dictionary'],
    note: json['note'],
    sentence: json['sentence'] ?? '',
    bookTitle: json['bookTitle'] ?? '',
    source: json['source'],
    link: json['link'],
    chapterUrl: json['chapterUrl'],
    archivePath: json['archivePath'],
    cfi: json['cfi'],
    createdAt: json['createdAt'] ?? 0,
    updatedAt: json['updatedAt'] ?? 0,
  )..takeProgress(json, newer: true);

  Map<String, dynamic> toJson() => {
    'clientId': clientId,
    'word': word,
    'base': base,
    'lang': lang,
    'reading': reading,
    'meaning': meaning,
    'dictionary': dictionary,
    'note': note,
    'sentence': sentence,
    'bookTitle': bookTitle,
    'source': source,
    'link': link,
    'chapterUrl': chapterUrl,
    'archivePath': archivePath,
    'cfi': cfi,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
    ...progress,
  };

  /// What reviewing and Anki keep of a word, as backups and sync carry it.
  @ignore
  Map<String, dynamic> get progress => {
    'due': due,
    'stability': stability,
    'difficulty': difficulty,
    'reviewedAt': reviewedAt,
    'firstReviewedAt': firstReviewedAt,
    'reviews': reviews,
    'lapses': lapses,
    'scheduledAt': scheduledAt,
    'ankiSent': ankiSent,
    'ankiNote': ankiNote,
  };

  /// Sets the review schedule to the one of [json], a [progress].
  void setSchedule(Map<String, dynamic> json) {
    int? whole(String key) => (json[key] as num?)?.toInt();
    due = whole('due');
    stability = (json['stability'] as num?)?.toDouble();
    difficulty = (json['difficulty'] as num?)?.toDouble();
    reviewedAt = whole('reviewedAt');
    firstReviewedAt = whole('firstReviewedAt');
    reviews = whole('reviews');
    lapses = whole('lapses');
    scheduledAt = whole('scheduledAt');
  }

  /// Takes the later schedule and Anki mark; older apps send neither. [newer]
  /// says whether its row is the newer one. True when something changed.
  bool takeProgress(Map<String, dynamic> json, {required bool newer}) {
    final before = '$progress';
    if (((json['scheduledAt'] as num?) ?? 0) > (scheduledAt ?? 0)) {
      setSchedule(json);
    }
    final sent = json['ankiSent'] as String?;
    if (sent != null && (newer || ankiSent == null)) ankiSent = sent;
    final note = (json['ankiNote'] as num?)?.toInt();
    if (note != null && (newer || ankiNote == null)) ankiNote = note;
    return '$progress' != before;
  }
}

/// Whether [query] (already lower-cased) is in the word, its base form,
/// reading, meaning, note or sentence, or spells a Chinese word in pinyin.
bool vocabularyWordMatches(VocabularyWord w, String query) =>
    query.isEmpty ||
    isSpelledLike(w.word, query) ||
    isSpelledLike(w.base ?? '', query) ||
    [
      w.word,
      w.base,
      w.reading,
      w.meaning,
      w.note,
      w.sentence,
    ].any((field) => (field ?? '').toLowerCase().contains(query));
