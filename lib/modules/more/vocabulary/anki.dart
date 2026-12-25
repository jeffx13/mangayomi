// Sending apart, pure Dart, so the cards are checked in VM tests.
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart' show findWord;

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

String ankiBack(VocabularyWord w) {
  String lines(String text) => _html.convert(text).replaceAll('\n', '<br>');
  return [
    if (w.reading case final r? when r.isNotEmpty) _html.convert(r),
    if (w.meaning.isNotEmpty) lines(w.meaning),
    if (w.note case final note? when note.isNotEmpty) lines(note),
    if (w.bookTitle.isNotEmpty) '<i>${_html.convert(w.bookTitle)}</i>',
  ].join('<br><br>');
}

/// To tell whether the card changed since Anki got it.
String ankiCard(VocabularyWord w) =>
    '${sha1.convert(utf8.encode(jsonEncode([ankiFront(w), ankiBack(w)])))}';

/// Where Anki can [update] a card, also those changed since. Oldest saved
/// first.
List<VocabularyWord> ankiUnsent(
  Iterable<VocabularyWord> words, {
  required bool update,
}) => [
  for (final w in words)
    if (w.ankiSent == null || (update && w.ankiSent != ankiCard(w))) w,
]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

/// The 2.1.54+ headers; the GUID column makes a second import update the cards.
String ankiExport(List<VocabularyWord> words, AnkiTarget t) {
  String cell(String s) => s.replaceAll(RegExp(r'[\t\r\n]+'), ' ');
  return [
    '#separator:Tab',
    '#html:true',
    '#notetype:${cell(t.noteType)}',
    '#deck:${cell(t.deck)}',
    '#tags:tabiyomi',
    '#columns:${cell(t.front)}\t${cell(t.back)}\tGUID',
    '#guid column:3',
    for (final w in words)
      [
        cell(ankiFront(w)),
        cell(ankiBack(w)),
        // The id Mangayomi's export gave it, so an import updates that note.
        'mangayomi-${w.clientId ?? w.id}',
      ].join('\t'),
    '',
  ].join('\n');
}

/// Returns to this app, saying which card arrived and whether the [rest]
/// follow. Spaces must be `%20`, so the query is encoded by hand.
Uri ankiMobileLink(VocabularyWord w, AnkiTarget t, {bool rest = false}) {
  final query = {
    'type': t.noteType,
    'deck': t.deck,
    'fld${t.front}': ankiFront(w),
    'fld${t.back}': ankiBack(w),
    'tags': 'tabiyomi',
    if (t.profile.isNotEmpty) 'profile': t.profile,
    'x-success':
        'tabiyomi://anki?word=${w.id}&card=${ankiCard(w)}'
        '${rest ? '&rest=1' : ''}',
  };
  return Uri.parse(
    'anki://x-callback-url/addnote?${[for (final MapEntry(:key, :value) in query.entries) '${Uri.encodeComponent(key)}=${Uri.encodeComponent(value)}'].join('&')}',
  );
}

/// Anki desktop isn't running, or lacks AnkiConnect.
class AnkiUnreachable implements Exception {
  const AnkiUnreachable();
}

/// A missing deck or note type, say.
class AnkiRefused implements Exception {
  const AnkiRefused(this.message);
  final String message;

  @override
  String toString() => message;
}

/// AnkiConnect listens on 127.0.0.1:8765 while Anki runs.
Future<Object?> _ankiConnect(String action, Map<String, Object?> params) async {
  final http.Response response;
  try {
    response = await http
        .post(
          Uri.parse('http://127.0.0.1:8765'),
          body: jsonEncode({'action': action, 'version': 6, 'params': params}),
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
  if (json is! Map) throw const AnkiUnreachable();
  if (json['error'] != null) throw AnkiRefused('${json['error']}');
  return json['result'];
}

/// [text] as Anki's search takes it letter for letter.
String _literal(String text) =>
    text.replaceAllMapped(RegExp(r'[\\"*_:]'), (m) => '\\${m[0]}');

/// Updates the word's note or adds one. A same-front note from before the app
/// kept count is taken over, unless it is in [taken].
Future<({int note, bool updated})> sendThroughAnkiConnect(
  VocabularyWord w,
  AnkiTarget t, {
  Set<int> taken = const {},
}) async {
  final fields = {t.front: ankiFront(w), t.back: ankiBack(w)};
  Future<bool> update(int note) async {
    try {
      await _ankiConnect('updateNoteFields', {
        'note': {'id': note, 'fields': fields},
      });
      return true;
    } on AnkiRefused catch (e) {
      // Deleted in Anki since.
      if (e.message.contains('not found')) return false;
      rethrow;
    }
  }

  Future<int> add({required bool twice}) async =>
      await _ankiConnect('addNote', {
        'note': {
          'deckName': t.deck,
          'modelName': t.noteType,
          'fields': fields,
          'tags': ['tabiyomi'],
          'options': {'allowDuplicate': twice, 'duplicateScope': 'deck'},
        },
      }) as int;

  if (w.ankiNote case final note?) {
    if (await update(note)) return (note: note, updated: true);
  }
  try {
    return (note: await add(twice: false), updated: false);
  } on AnkiRefused catch (e) {
    if (!e.message.contains('duplicate')) rethrow;
    final found = await _ankiConnect('findNotes', {
      'query':
          '(tag:tabiyomi or tag:mangayomi) '
          '"deck:${t.deck.replaceAll('"', r'\"')}" '
          '"${_literal(t.front)}:${_literal(ankiFront(w))}"',
    });
    for (final note in (found as List).cast<int>()) {
      if (!taken.contains(note) && await update(note)) {
        return (note: note, updated: true);
      }
    }
    return (note: await add(twice: true), updated: false);
  }
}
