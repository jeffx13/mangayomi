// Saved words as Anki cards: the word, and the sentence it was found in
// with the word in bold, on the front; its reading, meaning and book on the
// back. Pure Dart except for sending, so the cards are checked in VM tests.
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/novel/book_reader/dictionary.dart'
    show findWord;

/// Where cards go: the reader's Anki settings.
typedef AnkiTarget = ({
  String deck,
  String noteType,
  String front,
  String back,
  String profile,
});

const _html = HtmlEscape(
  HtmlEscapeMode(escapeLtGt: true, escapeQuot: true, escapeApos: true),
);

String ankiFront(VocabularyWord w) {
  final word = _html.convert(w.word);
  final sentence = w.sentence.trim();
  if (sentence.isEmpty || sentence == w.word) return word;
  // The word as the sentence has it: "Cyclers" for "cyclers".
  final marked = switch (findWord(sentence, w.word)) {
    null => _html.convert(sentence),
    (final from, final to) =>
      '${_html.convert(sentence.substring(0, from))}'
          '<b>${_html.convert(sentence.substring(from, to))}</b>'
          '${_html.convert(sentence.substring(to))}',
  };
  return '$word<br><br>$marked';
}

String ankiBack(VocabularyWord w) => [
  if (w.reading case final r? when r.isNotEmpty) _html.convert(r),
  if (w.meaning.isNotEmpty) _html.convert(w.meaning).replaceAll('\n', '<br>'),
  if (w.bookTitle.isNotEmpty) '<i>${_html.convert(w.bookTitle)}</i>',
].join('<br><br>');

/// [words] as a text file Anki imports (2.1.54+ headers). The GUID column
/// makes importing again update the cards rather than add them twice.
String ankiExport(List<VocabularyWord> words, AnkiTarget t) {
  String cell(String s) => s.replaceAll(RegExp(r'[\t\r\n]+'), ' ');
  return [
    '#separator:Tab',
    '#html:true',
    '#notetype:${cell(t.noteType)}',
    '#deck:${cell(t.deck)}',
    '#tags:mangayomi',
    '#columns:${cell(t.front)}\t${cell(t.back)}\tGUID',
    '#guid column:3',
    for (final w in words)
      [
        cell(ankiFront(w)),
        cell(ankiBack(w)),
        'mangayomi-${w.clientId ?? w.id}',
      ].join('\t'),
    '',
  ].join('\n');
}

/// AnkiMobile's add-note link for [w], which returns to this app afterwards.
/// Spaces must be `%20`, so the query is encoded by hand.
Uri ankiMobileLink(VocabularyWord w, AnkiTarget t) {
  final query = {
    'type': t.noteType,
    'deck': t.deck,
    'fld${t.front}': ankiFront(w),
    'fld${t.back}': ankiBack(w),
    'tags': 'mangayomi',
    if (t.profile.isNotEmpty) 'profile': t.profile,
    'x-success': 'mangayomi://anki',
  };
  return Uri.parse(
    'anki://x-callback-url/addnote?${[for (final MapEntry(:key, :value) in query.entries) '${Uri.encodeComponent(key)}=${Uri.encodeComponent(value)}'].join('&')}',
  );
}

/// Anki desktop isn't running, or doesn't have AnkiConnect.
class AnkiUnreachable implements Exception {
  const AnkiUnreachable();
}

/// AnkiConnect rejected the card: a duplicate, or a missing deck or note
/// type.
class AnkiRefused implements Exception {
  const AnkiRefused(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Adds [w] through AnkiConnect (API version 6), which listens on
/// 127.0.0.1:8765 while Anki runs.
Future<void> addThroughAnkiConnect(VocabularyWord w, AnkiTarget t) async {
  final http.Response response;
  try {
    response = await http
        .post(
          Uri.parse('http://127.0.0.1:8765'),
          body: jsonEncode({
            'action': 'addNote',
            'version': 6,
            'params': {
              'note': {
                'deckName': t.deck,
                'modelName': t.noteType,
                'fields': {t.front: ankiFront(w), t.back: ankiBack(w)},
                'tags': ['mangayomi'],
                'options': {'allowDuplicate': false, 'duplicateScope': 'deck'},
              },
            },
          }),
        )
        .timeout(const Duration(seconds: 5));
  } catch (_) {
    throw const AnkiUnreachable();
  }
  final Object? json;
  try {
    json = jsonDecode(response.body);
  } on FormatException {
    throw const AnkiUnreachable();
  }
  if (json is Map && json['error'] != null) {
    throw AnkiRefused('${json['error']}');
  }
}
