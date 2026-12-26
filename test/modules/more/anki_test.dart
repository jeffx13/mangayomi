import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/anki.dart';
import 'package:mangayomi/modules/more/vocabulary/anki_media.dart';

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
    ], (_) => target).split('\n');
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

  test('words of decks of their own name them in a column', () {
    final lines = ankiExport(
      [word(), word()..clientId = 7],
      (w) => (
        deck: w.clientId == 7 ? 'Other' : target.deck,
        noteType: target.noteType,
        front: target.front,
        back: target.back,
        profile: '',
      ),
    ).split('\n');
    expect(lines, contains('#deck column:4'));
    expect(lines.where((l) => l.startsWith('#deck:')), isEmpty);
    expect(lines[lines.length - 2], endsWith('\tOther'));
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

    (asked, result) = await send(word()..ankiNote = 5, [
      ([<String, Object>{}], null),
      (null, null),
    ]);
    expect(asked, ['notesInfo', 'updateNoteFields']);
    expect(result, (note: 5, updated: true));

    // Deleted in Anki since: added again.
    (asked, result) = await send(word()..ankiNote = 5, [
      ([<String, Object>{}], null),
      (null, 'note was not found: 5'),
      (6, null),
    ]);
    expect(asked, ['notesInfo', 'updateNoteFields', 'addNote']);
    expect(result, (note: 6, updated: false));
  });

  test('a card added before is taken over, never another word\'s', () async {
    var (asked, result) = await send(word(), [
      (null, duplicate),
      ([9], null),
      ([<String, Object>{}], null),
      (null, null),
    ]);
    expect(asked, ['addNote', 'findNotes', 'notesInfo', 'updateNoteFields']);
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

  final media = (
    sound: (bytes: Uint8List.fromList([1, 2]), ext: 'mp3'),
    picture: Uint8List.fromList([3]),
  );

  test('a link carries sound and picture inside the back field', () {
    final link = ankiMobileLink(word(), target, media: media);
    final back = link.queryParameters['fldBack']!;
    expect(back, startsWith(ankiBack(word())));
    expect(back, contains('<img src="data:image/jpeg;base64,Aw==">'));
    expect(back, contains('src="data:audio/mpeg;base64,AQI="'));
  });

  test('an update keeps the sound and picture it has none of', () async {
    late String back;
    await http.runWithClient(
      () => sendThroughAnkiConnect(word()..ankiNote = 5, target),
      () => MockClient((request) async {
        final body = jsonDecode(request.body) as Map;
        if (body['action'] == 'updateNoteFields') {
          back = body['params']['note']['fields']['Back'] as String;
        }
        return http.Response(
          jsonEncode({
            'result': body['action'] == 'notesInfo'
                ? [
                    {
                      'fields': {
                        'Back': {'value': 'old<img src="a.jpg">[sound:a.mp3]'},
                      },
                    },
                  ]
                : null,
            'error': null,
          }),
          200,
        );
      }),
    );
    expect(back, startsWith(ankiBack(word())));
    expect(back, contains('<img src="a.jpg">'));
    expect(back, contains('[sound:a.mp3]'));
  });

  test(
    'AnkiConnect gets sound and picture as files of the back field',
    () async {
      late Map note;
      await http.runWithClient(
        () => sendThroughAnkiConnect(word(), target, media: media),
        () => MockClient((request) async {
          note = (jsonDecode(request.body) as Map)['params']['note'] as Map;
          return http.Response(jsonEncode({'result': 1, 'error': null}), 200);
        }),
      );
      expect(note['audio'][0]['data'], 'AQI=');
      expect(note['picture'][0]['data'], 'Aw==');
      expect(note['picture'][0]['fields'], ['Back']);
    },
  );

  test('a card picture is made small', () {
    final large = img.encodePng(img.Image(width: 1280, height: 640));
    final small = img.decodeJpg(cardPicture(large)!)!;
    expect((small.width, small.height), (640, 320));
    expect(cardPicture(Uint8List.fromList([1, 2, 3])), isNull);
  });

  test('the word list search finds the base form and the sentence', () {
    final w = word()..base = 'walk';
    expect(vocabularyWordMatches(w, 'walk'), isTrue);
    expect(vocabularyWordMatches(w, 'old'), isTrue);
    expect(vocabularyWordMatches(w, 'harbor'), isFalse);
    expect(vocabularyWordMatches(w, ''), isTrue);
    // A Chinese word by its pinyin, without tones.
    expect(vocabularyWordMatches(VocabularyWord(word: '投靠'), 'toukao'), isTrue);
  });
}
