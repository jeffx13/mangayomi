import 'package:isar_community/isar.dart';

part 'looked_up_word.g.dart';

/// A word looked up lately. This device's own.
@collection
@Name('LookedUpWord')
class LookedUpWord {
  Id? id;

  @Index(caseSensitive: false)
  String word;

  /// The book's language tag.
  String lang;

  /// Its first meaning, empty until a dictionary has said.
  String meaning;

  @Index()
  int at;

  LookedUpWord({
    this.id = Isar.autoIncrement,
    required this.word,
    this.lang = '',
    this.meaning = '',
    this.at = 0,
  });
}
