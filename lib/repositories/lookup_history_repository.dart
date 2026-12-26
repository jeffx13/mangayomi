import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/looked_up_word.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/log/logger.dart';

class LookupHistoryRepository {
  /// The newest first, [limit] of them.
  Stream<List<LookedUpWord>> watch(int limit) =>
      isar.lookedUpWords.where().sortByAtDesc().limit(limit).live();

  /// Puts [word] first, keeping the meaning it has until a new one is told.
  /// Nothing is kept while incognito.
  Future<void> looked(String word, String lang, {String meaning = ''}) =>
      _write(() {
        if (settingsRepository.current.incognitoMode == true) return;
        final old = isar.lookedUpWords
            .where()
            .wordEqualTo(word)
            .findFirstSync();
        isar.writeTxnSync(
          () => isar.lookedUpWords.putSync(
            LookedUpWord(
              id: old?.id ?? Isar.autoIncrement,
              word: word,
              lang: lang,
              meaning: meaning.isEmpty ? old?.meaning ?? '' : meaning,
              at: DateTime.now().millisecondsSinceEpoch,
            ),
          ),
        );
      });

  /// Removes what was looked up until [until]; with [id], that word alone.
  Future<void> remove({required int until, int? id}) => _write(() {
    isar.writeTxnSync(() {
      final old = isar.lookedUpWords.filter().atLessThan(until, include: true);
      id == null ? old.deleteAllSync() : old.idEqualTo(id).deleteAllSync();
    });
  });

  /// A history that can't be kept is no reason to fail a lookup.
  Future<void> _write(void Function() write) => dbWriteQueue.run(() {
    try {
      write();
    } catch (e) {
      AppLogger.log('[lookup] history: $e');
    }
  });
}

/// Replaced in widget tests, which run without a database.
LookupHistoryRepository lookupHistoryRepository = LookupHistoryRepository();
