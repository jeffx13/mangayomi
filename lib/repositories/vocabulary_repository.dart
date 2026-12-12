import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/utils/client_id.dart';

/// The words saved from the book reader, newest first.
class VocabularyRepository {
  Stream<List<VocabularyWord>> watchAll() => isar.vocabularyWords
      .where()
      .sortByCreatedAtDesc()
      .watch(fireImmediately: true);

  List<VocabularyWord> getAll() => isar.vocabularyWords.where().findAllSync();

  List<VocabularyWord> getChangedSince(int since) => isar.vocabularyWords
      .filter()
      .updatedAtGreaterThan(since, include: true)
      .findAllSync();

  VocabularyWord? getByClientId(int clientId) =>
      isar.vocabularyWords.filter().clientIdEqualTo(clientId).findFirstSync();

  /// The saved word that is [word] met in [sentence], if any: saving it
  /// again changes that one.
  VocabularyWord? find(String word, String sentence) => isar.vocabularyWords
      .filter()
      .wordEqualTo(word)
      .sentenceEqualTo(sentence)
      .findFirstSync();

  /// Stores [word], new or changed, stamped for sync.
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
        changedPartRepository.recordIfSyncOn(
          ActionType.removeWord,
          word.id,
          '{}',
          false,
          clientId: word.clientId,
        );
      }
    });
  });

  // For sync, inside a transaction it opened.
  void putSync(VocabularyWord word) => isar.vocabularyWords.putSync(word);
  void deleteSync(int id) => isar.vocabularyWords.deleteSync(id);
}

final vocabularyRepository = VocabularyRepository();
