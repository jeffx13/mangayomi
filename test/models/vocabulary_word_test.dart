import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/vocabulary_word.dart';

void main() {
  test('a saved word survives the backup JSON', () {
    final word = VocabularyWord(
      clientId: 7,
      word: 'walked',
      base: 'walk',
      lang: 'en',
      reading: null,
      meaning: 'moved on foot',
      dictionary: 'longman',
      note: 'A note.',
      sentence: 'She walked home.',
      bookTitle: 'A Book',
      source: 'local',
      link: '/book',
      chapterUrl: '/book/1',
      archivePath: 'local/book/1.epub',
      cfi: 'epubcfi(/6/4)',
      createdAt: 100,
      updatedAt: 200,
    );

    final json = jsonDecode(jsonEncode(word.toJson())) as Map<String, dynamic>;

    expect(VocabularyWord.fromJson(json).toJson(), word.toJson());
  });
}
