import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';

void main() {
  test('a word is known by itself or as the base of a saved one', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await HttpOverrides.runZoned(
      () => Isar.initializeIsarCore(download: true),
      createHttpClient: (context) => HttpClient(context: context),
    );
    final directory = Directory.systemTemp.createTempSync('vocabulary');
    isar = await Isar.open([VocabularyWordSchema], directory: directory.path);
    addTearDown(() async {
      await isar.close(deleteFromDisk: true);
      directory.deleteSync(recursive: true);
    });
    final words = VocabularyRepository();
    await words.save(
      VocabularyWord(word: 'Ran', base: 'run', sentence: 'He ran.'),
    );
    expect(
      [
        for (final w in ['ran', 'run', 'runs']) words.has(w),
      ],
      [true, true, false],
    );
  });
}
