// The words a looked-up English word is a form of, on canned answers: what
// the card shows under the word's own senses, and under which heading.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/inflections.dart';

/// The base words of a canned dictionary, each with its parts of speech.
const bases = {
  'walk': 'v n', 'perceive': 'v', 'trudge': 'v n', 'sidle': 'v', //
  'glint': 'v n', 'scud': 'v', 'stop': 'v n', 'hope': 'v n', 'hop': 'v n',
  'ad': 'n', 'add': 'v', 'pass': 'v n', 'miss': 'v n', 'purr': 'v n',
  'buzz': 'v n', 'stuff': 'n v', 'spackle': 'n v', 'barrel': 'n v',
  'travel': 'v n', 'cancel': 'v', 'marvel': 'v n', 'quarrel': 'n v',
  'panic': 'n v', 'carry': 'v', 'agree': 'v', 'dye': 'n v', 'die': 'v n',
  'lie': 'v n', 'lye': 'n', 'sing': 'v', 'singe': 'v n', 'interest': 'n v',
  'tire': 'v n', 'excite': 'v', 'crook': 'n v', 'charm': 'n v', 'wick': 'n v',
  'meet': 'v n', 'build': 'v n', 'ceil': 'v', 'size': 'n v', 'shoe': 'n v',
  'toe': 'n v', 'to': 'prep', 'headache': 'n', 'new': 'adj', 'glass': 'n v',
  'leaf': 'n v', 'leave': 'v n', 'wolf': 'n v', 'mouse': 'n v', 'child': 'n',
  'say': 'v n', 'sit': 'v', 'find': 'v', 'see': 'v', 'take': 'v n',
  'good': 'adj n', 'well': 'adv n', 'happy': 'adj', 'corn': 'n v',
  'take off': 'v', 'ice cream': 'n',
};

/// Each word, what the dictionary says of it (its parts, or a definition that
/// points at another word, apart by ";") and what the card shows.
const words = [
  ('walked', '', 'walk p: v'),
  ('perceived', '', 'perceive p: v'),
  ('trudged', '', 'trudge p: v'),
  ('sidled', '', 'sidle p: v'),
  ('glinting', 'adj', 'adj | glint i: v'),
  ('scudding', '', 'scud i: v'),
  ('stopped', '', 'stop p: v'),
  ('hoped', '', 'hope p: v'),
  ('hopped', '', 'hop p: v'),
  ('added', 'adj', 'adj | add p: v'),
  ('passed', '', 'pass p: v'),
  ('missed', '', 'miss p: v'),
  ('purred', '', 'purr p: v'),
  ('buzzed', '', 'buzz p: v'),
  ('stuffed', 'adj', 'adj | stuff p: v'),
  ('spackled', '', 'spackle p: v'),
  ('spackling', 'n', 'n | spackle i: v'),
  ('barreled', 'adj', 'adj | barrel p: v'),
  ('barrelled', 'past simple and past participle of barrel', 'barrel pd: v'),
  ('barrelling', '', 'barrel i: v'),
  ('travelled', '', 'travel p: v'),
  ('cancelling', '', 'cancel i: v'),
  ('marvelled', '', 'marvel p: v'),
  ('quarrelling', '', 'quarrel i: v'),
  ('panicked', '', 'panic p: v'),
  ('carried', '', 'carry p: v'),
  ('agreed', '', 'agree p: v'),
  ('dyed', '', 'dye p: v'),
  ('dying', 'adj', 'adj | die i: v'),
  ('lying', '', 'lie i: v'),
  ('singing', 'n', 'n | sing i: v'),
  ('singeing', '', 'singe i: v'),
  ('interesting', 'adj', 'adj | interest i: v'),
  ('tired', 'adj', 'adj | tire p: v'),
  ('excited', 'adj', 'adj | excite p: v'),
  ('crooked', 'adj', 'adj | crook p: v'),
  ('charming', 'adj', 'adj | charm i: v'),
  ('wicked', 'adj', 'adj | wick p: v'),
  ('meeting', 'n', 'n | meet i: v'),
  ('building', 'n', 'n | build i: v'),
  ('ceiling', 'n', 'n'),
  ('sizes', '', 'size s3: n v'),
  ('shoes', '', 'shoe s3: n v'),
  ('toes', '', 'toe s3: n v'),
  ('headaches', '', 'headache s: n'),
  ('news', 'n', 'n'),
  ('glasses', 'n;plural of glass', 'n | glass s: n'),
  ('leaves', '', 'leaf s: n | leave 3: v'),
  ('wolves', '', 'wolf s: n'),
  ('mice', '', 'mouse s: n'),
  ('children', '', 'child s: n'),
  ('said', 'the past tense and past participle of say1;adj', 'adj | say pd: v'),
  ('sat', 'past simple and past participle of sit;n', 'n | sit pd: v'),
  ('found', 'v', 'v | find pd: v'),
  ('saw', 'n', 'n | see p: v'),
  ('lay', 'v;adj', 'v adj | lie p: v'),
  ('took', 'past simple of take', 'take p: v'),
  ('better', 'adj;adv', 'adj adv | good r: adj | well r: adv'),
  ('happier', '', 'happy r: adj'),
  ('corner', 'n;v', 'n v'),
  ('took off', '', 'take off p: v'),
  ('ice creams', '', 'ice cream s: n'),
];

WordEntry? entry(String word, String said) => said.isEmpty
    ? null
    : WordEntry(
        word: word,
        source: 'canned',
        us: word,
        senses: [
          for (final s in said.split(';'))
            s.contains(' of ')
                ? DictSense('', '', definition: s)
                : DictSense('$s.', '', definition: 'a $word'),
        ],
      );

Future<WordEntry?> base(String word) async =>
    entry(word, bases[word]?.replaceAll(' ', ';') ?? '');

String shown(WordEntry? e) {
  final groups = <String, List<String>>{};
  for (final s in e?.senses ?? const <DictSense>[]) {
    final of = s.of;
    (groups[of == null ? '' : '${of.base} ${of.form}: '] ??= []).add(
      s.part.replaceAll('.', ''),
    );
  }
  return [for (final g in groups.entries) '${g.key}${g.value.join(' ')}']
      .join(' | ');
}

void main() {
  test('each word shows what it is a form of under its own senses', () async {
    final got = <String>[];
    for (final (word, said, _) in words) {
      final e = await withWordForms(word, entry(word, said), fetch: base);
      got.add('$word: ${shown(e)}');
    }
    expect(got, [for (final (word, _, want) in words) '$word: $want']);
  });

  test("the sounds are the word's own, never the base word's", () async {
    final alone = await withWordForms('mice', null, fetch: base);
    expect((alone!.base, alone.form, alone.us), ('mouse', 's', null));
    final own = await withWordForms(
      'barreled',
      entry('barreled', 'adj'),
      fetch: base,
    );
    expect(own!.us, 'barreled');
    // Guessed under the word's own senses, so not saved as a form of it.
    expect(own.base, isNull);
  });

  test('the offline dictionary tells what spelling cannot', () async {
    final e = await withWordForms(
      'brethren',
      null,
      fetch: (w) async => entry(w, w == 'brother' ? 'n' : ''),
      hints: [(base: 'brother', form: 's')],
    );
    expect(shown(e), 'brother s: n');
  });

  test("a phrase's verb needs no part of speech", () async {
    final e = await withWordForms(
      'took off',
      null,
      fetch: (w) async => w == 'take off'
          ? WordEntry(
              word: w,
              source: 'offline',
              senses: const [DictSense('', '', definition: 'to leave')],
            )
          : null,
    );
    expect((e!.base, e.form), ('take off', 'p'));
  });

  test("a base word out of reach leaves the word's own senses", () async {
    Future<WordEntry?> down(String _) => throw const SocketException('down');
    final own = await withWordForms('found', entry('found', 'v'), fetch: down);
    expect(shown(own), 'v');
    final error = await withWordForms(
      'took',
      entry('took', 'past of take'),
      fetch: down,
    ).then<Object?>((_) => null, onError: (Object e) => e);
    expect(error, isA<SocketException>());
  });

  test('a definition that points at a word, in any wording', () {
    for (final (definition, base, form) in [
      ('the present participle of lie1', 'lie', 'i'),
      ('the past tense of lie2', 'lie', 'p'),
      ('past simple and past participle of barrel', 'barrel', 'pd'),
      ('Found is the past tense and past participle of find.', 'find', 'pd'),
      ('the third person singular of go', 'go', '3'),
      ('plural of leaf', 'leaf', 's'),
      ('comparative and superlative of well', 'well', 'rt'),
      ('past of take off', 'take off', 'p'),
    ]) {
      expect(pointerIn(definition), (base: base, form: form));
    }
    for (final meaning in [
      "the past of one's life",
      'the past tense of a verb says what happened',
      'a plural society has many groups',
    ]) {
      expect(pointerIn(meaning), isNull);
    }
  });

  test('spelling is tried three ways at most, likeliest first', () {
    expect([for (final f in guessForms('added')) f.base], ['ad', 'add']);
    expect(
      [for (final f in guessForms('quizzes')) f.base],
      ['quizze', 'quizz', 'quiz'],
    );
    expect(guessForms("king's"), isEmpty);
    expect(guessForms('thing'), isEmpty);
    expect(guessForms('took'), isEmpty);
  });
}
