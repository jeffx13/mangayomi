import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/anki.dart';

const target = (
  deck: 'Books::Reading',
  noteType: 'Basic',
  front: 'Front',
  back: 'Back',
  profile: '',
);

VocabularyWord word() => VocabularyWord(
  clientId: 42,
  word: 'walked',
  reading: null,
  meaning: 'Verb: to move on the feet\nNoun: a trip on foot',
  sentence: 'She walked to the <old> mill.',
  bookTitle: 'Tom & Jerry',
);

void main() {
  test('the front has the word, and its sentence with the word in bold', () {
    expect(
      ankiFront(word()),
      'walked<br><br>She <b>walked</b> to the &lt;old&gt; mill.',
    );
    // Found on its own, so there's no sentence to repeat.
    expect(ankiFront(word()..sentence = 'walked'), 'walked');
  });

  test('the back has the meaning on lines, then the book', () {
    expect(
      ankiBack(word()..reading = 'wɔːkt'),
      'wɔːkt<br><br>Verb: to move on the feet<br>Noun: a trip on foot'
      '<br><br><i>Tom &amp; Jerry</i>',
    );
  });

  test('the export is one tab-separated note a line, after the headers', () {
    final lines = ankiExport([
      word(),
      word()..clientId = 7,
    ], target).split('\n');
    expect(lines.take(7), [
      '#separator:Tab',
      '#html:true',
      '#notetype:Basic',
      '#deck:Books::Reading',
      '#tags:mangayomi',
      '#columns:Front\tBack\tGUID',
      '#guid column:3',
    ]);
    expect(lines[7].split('\t'), hasLength(3));
    expect(lines[7], endsWith('\tmangayomi-42'));
    expect(lines[8], endsWith('\tmangayomi-7'));
    expect(lines.last, isEmpty); // ends with a newline
  });

  test("AnkiMobile's link encodes spaces as %20 and comes back here", () {
    final link = ankiMobileLink(word(), target).toString();
    expect(link, startsWith('anki://x-callback-url/addnote?type=Basic&'));
    expect(link, contains('deck=Books%3A%3AReading'));
    expect(link, contains('fldFront=walked%3Cbr%3E'));
    expect(link, isNot(contains('+')));
    expect(link, isNot(contains('profile=')));
    expect(link, endsWith('x-success=mangayomi%3A%2F%2Fanki'));
  });

  test('the word list search finds the base form and the sentence', () {
    final w = word()..base = 'walk';
    expect(vocabularyWordMatches(w, 'walk'), isTrue);
    expect(vocabularyWordMatches(w, 'old'), isTrue);
    expect(vocabularyWordMatches(w, 'harbor'), isFalse);
    expect(vocabularyWordMatches(w, ''), isTrue);
  });
}
