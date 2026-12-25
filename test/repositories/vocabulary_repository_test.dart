import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';

import '../support/test_db.dart';

void main() {
  late Isar db;
  final words = VocabularyRepository();

  setUp(() async => db = await openTestDb());

  test('a word is known by itself or as the base of a saved one', () async {
    await words.save(
      VocabularyWord(
        word: 'Ran',
        base: 'run',
        sentence: 'He ran.',
        createdAt: 1,
      ),
    );
    await words.save(
      VocabularyWord(word: 'run', sentence: 'Run!', createdAt: 2),
    );
    expect(
      [
        for (final w in ['ran', 'run', 'runs']) words.newest(w)?.sentence,
      ],
      ['He ran.', 'Run!', null],
    );
  });

  test('a word put back is as it was, and sync never heard of it', () async {
    db.writeTxnSync(
      () => db.syncPreferences.putSync(
        SyncPreference(syncId: 1, server: SyncPreference.thisDeviceHost),
      ),
    );
    final word = VocabularyWord(word: 'ran', note: 'kept');
    await words.save(word);
    await words.delete([word]);
    expect(changedPartRepository.getAll(), isNotEmpty);

    await words.restore(word);
    expect(words.getAll().single.id, word.id);
    expect(words.getAll().single.note, 'kept');
    expect(changedPartRepository.getAll(), isEmpty);
  });
}
