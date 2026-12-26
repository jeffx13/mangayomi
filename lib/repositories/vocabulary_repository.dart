import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/utils/client_id.dart';

class VocabularyRepository {
  Stream<List<VocabularyWord>> watchAll() =>
      isar.vocabularyWords.where().sortByCreatedAtDesc().live();

  List<VocabularyWord> getAll() => isar.vocabularyWords.where().findAllSync();

  List<VocabularyWord> getChangedSince(int since) => isar.vocabularyWords
      .where()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  VocabularyWord? byId(int id) => isar.vocabularyWords.getSync(id);

  VocabularyWord? getByClientId(int clientId) =>
      isar.vocabularyWords.where().clientIdEqualTo(clientId).findFirstSync();

  /// Saving the same word in the same sentence updates the entry.
  VocabularyWord? find(String word, String sentence) => isar.vocabularyWords
      .filter()
      .wordEqualTo(word)
      .sentenceEqualTo(sentence)
      .findFirstSync();

  /// The newest saved entry of [word], as it is or as another's base form.
  VocabularyWord? newest(String word) => isar.vocabularyWords
      .filter()
      .wordEqualTo(word, caseSensitive: false)
      .or()
      .baseEqualTo(word, caseSensitive: false)
      .sortByCreatedAtDesc()
      .findFirstSync();

  Future<void> save(VocabularyWord word) => dbWriteQueue.run(() {
    final now = DateTime.now().millisecondsSinceEpoch;
    word
      ..clientId ??= generateClientId()
      ..updatedAt = now;
    if (word.createdAt == 0) word.createdAt = now;
    isar.writeTxnSync(() => isar.vocabularyWords.putSync(word));
  });

  Future<void> delete(List<VocabularyWord> words) => dbWriteQueue.run(() {
    isar.writeTxnSync(() {
      for (final word in words) {
        isar.vocabularyWords.deleteSync(word.id!);
        changedPartRepository.recordRemoval(
          ActionType.removeWord,
          word.id,
          word.clientId,
        );
      }
    });
  });

  /// Words saved in the title that was [from] lead to [to] from now on, inside
  /// a transaction already opened: [now] has what stands for each of its
  /// [chapters] by id.
  void followTitleSync(
    ({String? source, String? link}) from,
    Manga to,
    List<Chapter> chapters,
    Map<int?, Chapter> now,
  ) {
    if ((from.link ?? '').isEmpty) return;
    final words = isar.vocabularyWords
        .filter()
        .sourceEqualTo(from.source)
        .linkEqualTo(from.link)
        .findAllSync();
    for (final word in words) {
      final alike = chapters.where((c) => (c.url ?? '') == word.chapterUrl);
      final chapter =
          now[(alike
                      .where((c) => c.archivePath == word.archivePath)
                      .firstOrNull ??
                  alike.firstOrNull)
              ?.id];
      if (chapter != null) {
        word
          ..chapterUrl = chapter.url
          ..archivePath = chapter.archivePath;
      }
      word
        ..source = to.source
        ..link = to.link
        ..updatedAt = DateTime.now().millisecondsSinceEpoch;
    }
    isar.vocabularyWords.putAllSync(words);
  }

  // For sync, inside a transaction it already opened.
  void putSync(VocabularyWord word) => isar.vocabularyWords.putSync(word);
  void deleteSync(int id) => isar.vocabularyWords.deleteSync(id);

  /// Takes back its removal too, so sync never hears of it.
  Future<void> restore(VocabularyWord word) => dbWriteQueue.run(() {
    word.updatedAt = DateTime.now().millisecondsSinceEpoch;
    isar.writeTxnSync(() {
      isar.vocabularyWords.putSync(word);
      changedPartRepository.withdraw(ActionType.removeWord, word.id);
    });
  });
}

/// Replaced in widget tests, which run without a database.
VocabularyRepository vocabularyRepository = VocabularyRepository();
