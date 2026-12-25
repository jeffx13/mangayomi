import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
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

  test('the back has the meaning and the note on lines, then the book', () {
    expect(
      ankiBack(
        word()
          ..reading = 'wɔːkt'
          ..note = 'Past of <walk>.\nNot "waked".',
      ),
      'wɔːkt<br><br>Verb: to move on the feet<br>Noun: a trip on foot'
      '<br><br>Past of &lt;walk&gt;.<br>Not &quot;waked&quot;.'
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
      '#tags:tabiyomi',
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
    // It comes back saying which card arrived.
    final back = Uri.parse(Uri.parse(link).queryParameters['x-success']!)
        .queryParameters;
    expect(back, {'word': '${word().id}', 'card': ankiCard(word())});
  });

  test('to send: never sent, and changed since where Anki can update', () {
    final sent = word()..ankiSent = ankiCard(word());
    final changed = word()
      ..createdAt = 2
      ..ankiSent = ankiCard(word())
      ..note = 'new';
    final never = word()..createdAt = 1;
    expect(ankiUnsent([changed, sent, never], update: true), [never, changed]);
    expect(ankiUnsent([changed, sent, never], update: false), [never]);
  });

  /// The searches the last [send] made.
  final queries = <String>[];

  /// Sends [w] to an Anki that answers each action with [answers], in turn;
  /// returns the actions asked.
  Future<(List<String>, ({int note, bool updated}))> send(
    VocabularyWord w,
    List<(Object?, String?)> answers, {
    Set<int> taken = const {},
  }) async {
    final asked = <String>[];
    queries.clear();
    final result = await http.runWithClient(
      () => sendThroughAnkiConnect(w, target, taken: taken),
      () => MockClient((request) async {
        final body = jsonDecode(request.body) as Map;
        asked.add('${body['action']}');
        if (body['params'] case {'query': final String q}) queries.add(q);
        final (result, error) = answers[asked.length - 1];
        return http.Response(
          jsonEncode({'result': result, 'error': error}),
          200,
        );
      }),
    );
    return (asked, result);
  }

  const duplicate = 'cannot create note because it is a duplicate';

  test('AnkiConnect adds a new card and updates the one it has', () async {
    var (asked, result) = await send(word(), [(5, null)]);
    expect(asked, ['addNote']);
    expect(result, (note: 5, updated: false));

    (asked, result) = await send(word()..ankiNote = 5, [(null, null)]);
    expect(asked, ['updateNoteFields']);
    expect(result, (note: 5, updated: true));

    // Deleted in Anki since: added again.
    (asked, result) = await send(word()..ankiNote = 5, [
      (null, 'note was not found: 5'),
      (6, null),
    ]);
    expect(asked, ['updateNoteFields', 'addNote']);
    expect(result, (note: 6, updated: false));
  });

  test('a card added before is taken over, never another word\'s', () async {
    var (asked, result) = await send(word(), [
      (null, duplicate),
      ([9], null),
      (null, null),
    ]);
    expect(asked, ['addNote', 'findNotes', 'updateNoteFields']);
    expect(result, (note: 9, updated: true));

    // Only a card the app made: the reader's own may have the same front.
    expect(queries.single, contains('(tag:tabiyomi or tag:mangayomi)'));

    (asked, result) = await send(
      word(),
      [
        (null, duplicate),
        ([9], null),
        (10, null),
      ],
      taken: {9},
    );
    expect(asked, ['addNote', 'findNotes', 'addNote']);
    expect(result, (note: 10, updated: false));
  });

  test('the word list search finds the base form and the sentence', () {
    final w = word()..base = 'walk';
    expect(vocabularyWordMatches(w, 'walk'), isTrue);
    expect(vocabularyWordMatches(w, 'old'), isTrue);
    expect(vocabularyWordMatches(w, 'harbor'), isFalse);
    expect(vocabularyWordMatches(w, ''), isTrue);
  });
}
