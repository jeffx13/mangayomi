// Pure Dart, so it runs in VM tests.
import 'dart:async';
import 'dart:convert';

import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/translations.dart';

/// Asks a model for [texts], a book's paragraphs in order, into [target].
List<Map<String, String>> aiManyRequest(List<String> texts, String target) => [
  {
    'role': 'system',
    'content':
        'You translate the paragraphs of a book. Reply with one JSON object '
        'and nothing else.',
  },
  {
    'role': 'user',
    'content':
        'Translate each string of this array into '
        '${languageForModel(target)}: ${jsonEncode(texts)}\n'
        'Reply as {"texts": [their translations, one for each, in order]}. '
        'Give "" for one that is in that language already.',
  },
];

List<String> parseAiMany(String reply, int count) {
  final out = _jsonObjectIn(visibleAnswer(reply))?['texts'];
  if (out is! List || out.length != count) {
    throw const TranslateFailure('ai', 'error', detail: 'lines missing');
  }
  return [for (final t in out) '${t ?? ''}'.trim()];
}

/// The translations of a batch whose answer was cut off or stopped: [whole]
/// are those of its first paragraphs.
class TranslateCut extends TranslateFailure {
  const TranslateCut(this.whole, String kind)
    : super('ai', kind, detail: 'cut');
  final List<String> whole;
}

/// The strings that came whole of an answer [parseAiMany] would read.
List<String> _wholeOf(String reply) {
  final text = visibleAnswer(reply);
  var at = RegExp(r'"texts"\s*:\s*\[').firstMatch(text)?.end;
  final string = RegExp(r'\s*("(?:[^"\\]|\\.)*")\s*(,?)', dotAll: true);
  final out = <String>[];
  while (at != null) {
    final found = string.matchAsPrefix(text, at);
    if (found == null) break;
    try {
      out.add('${jsonDecode(found[1]!)}'.trim());
    } on FormatException {
      break;
    }
    at = found[2]!.isEmpty ? null : found.end;
  }
  return out;
}

/// Throws [TranslateCut] with what came when the answer is not all there.
Future<List<String>> aiMany(
  List<String> texts,
  String target, {
  required AiConfig? config,
  Future<void>? stop,
}) async {
  final (text: reply, :failure) = await _askModel(
    config,
    aiManyRequest(texts, target),
    patience: const Duration(seconds: 60),
    room: _roomFor(jsonEncode(texts), target),
    stop: stop,
  );
  if (failure == null) return parseAiMany(reply, texts.length);
  if (failure.kind == 'cut' || failure.kind == 'stopped') {
    throw TranslateCut([
      ..._wholeOf(reply).take(texts.length),
    ], failure.kind == 'cut' ? 'error' : 'stopped');
  }
  throw AiTranslateFailure(failure, config!);
}

/// The tokens a translation of [text] and what stands around it may take.
int _roomFor(String text, String target) =>
    100 +
    tokensFor(text) *
        (const {
              'ar',
              'as',
              'bn',
              'fa',
              'he',
              'hi',
              'ta',
              'th',
              'ur',
            }.contains(target)
            ? 2
            : 1);

/// [code]'s English name, for a model's instructions; else the code itself.
String languageForModel(String code) => _modelLanguages[code] ?? code;

const _modelLanguages = {
  'en': 'English',
  'zh-Hans': 'Simplified Chinese',
  'zh-Hant': 'Traditional Chinese',
  'ja': 'Japanese',
  'ko': 'Korean',
  'ar': 'Arabic',
  'de': 'German',
  'es': 'Spanish',
  'fr': 'French',
  'hi': 'Hindi',
  'id': 'Indonesian',
  'it': 'Italian',
  'nl': 'Dutch',
  'pl': 'Polish',
  'pt': 'Portuguese',
  'ru': 'Russian',
  'th': 'Thai',
  'tr': 'Turkish',
  'uk': 'Ukrainian',
  'vi': 'Vietnamese',
  'bg': 'Bulgarian',
  'bn': 'Bengali',
  'ca': 'Catalan',
  'cs': 'Czech',
  'da': 'Danish',
  'el': 'Greek',
  'fa': 'Persian',
  'fi': 'Finnish',
  'he': 'Hebrew',
  'hr': 'Croatian',
  'hu': 'Hungarian',
  'ms': 'Malay',
  'no': 'Norwegian',
  'ro': 'Romanian',
  'sk': 'Slovak',
  'sr': 'Serbian',
  'sv': 'Swedish',
  'ta': 'Tamil',
  'ur': 'Urdu',
};

/// Asks for [text]: a word or phrase with its [sentence], or a passage.
List<Map<String, String>> aiRequest(
  String text,
  String target, {
  String sentence = '',
}) {
  final language = languageForModel(target);
  final word = sentence.isNotEmpty;
  return [
    {
      'role': 'system',
      'content':
          'You help someone reading a book. Reply with one JSON object '
          'and nothing else.',
    },
    {
      'role': 'user',
      'content': word
          ? 'Into $language. Sentence: ${jsonEncode(sentence)}\n'
                'Word or phrase from it: ${jsonEncode(text)}\n'
                'Reply as {"word": its translation as used in this '
                'sentence, "meanings": [{"pos": "noun", "terms": [its '
                'usual translations for that part of speech, commonest '
                'first, at most 4]}], "sentence": the whole sentence '
                'translated, "here": what it means in this sentence, in a '
                'few words of $language}'
          : 'Translate into $language: ${jsonEncode(text)}\n'
                'Reply as {"text": the translation}',
    },
  ];
}

Map<String, dynamic>? _jsonObjectIn(String text) {
  final end = text.lastIndexOf('}');
  for (
    var start = text.indexOf('{');
    start >= 0 && start < end;
    start = text.indexOf('{', start + 1)
  ) {
    try {
      final o = jsonDecode(text.substring(start, end + 1));
      if (o is Map<String, dynamic>) return o;
    } catch (_) {}
  }
  return null;
}

/// Some models wrap the JSON object in prose or a code fence.
Translated parseAi(String reply, {required bool word}) {
  final o = _jsonObjectIn(visibleAnswer(reply));
  if (o == null) {
    throw const TranslateFailure('ai', 'error', detail: 'no JSON in the reply');
  }
  String? text(Object? v) {
    final s = '${v ?? ''}'.trim();
    return s.isEmpty ? null : s;
  }

  if (!word) {
    final t = text(o['text']);
    if (t == null) throw const TranslateFailure('ai', 'error', detail: 'empty');
    return Translated(text: t, by: 'ai');
  }
  final parts = <CandidateGroup>[
    for (final m in (o['meanings'] as List? ?? const []).whereType<Map>())
      if ([for (final t in (m['terms'] as List? ?? const [])) ?text(t)]
          case final terms when terms.isNotEmpty)
        (
          part: '${m['pos'] ?? ''}',
          terms: [for (final t in terms) (term: t, back: const <String>[])],
        ),
  ];
  final w = text(o['word']);
  final sentence = text(o['sentence']);
  if (w == null && sentence == null) {
    throw const TranslateFailure('ai', 'error', detail: 'empty');
  }
  return Translated(
    text: w ?? '',
    by: 'ai',
    parts: parts,
    word: w,
    here: text(o['here']),
    sentence: sentence,
  );
}

/// [stop] ends the request.
Future<Translated> ai(
  String text,
  String target, {
  required AiConfig? config,
  String sentence = '',
  Future<void>? stop,
}) async {
  Future<({String text, AiFailure? failure})> ask(int room) => _askModel(
    config,
    aiRequest(text, target, sentence: sentence),
    patience: const Duration(seconds: 30),
    room: room,
    stop: stop,
  );
  // A word's answer has its meanings beside its sentence.
  final room =
      _roomFor('$text$sentence', target) + (sentence.isEmpty ? 0 : 300);
  var (text: reply, :failure) = await ask(room);
  if (failure?.kind == 'cut') {
    (text: reply, :failure) = await ask(room * 4);
  }
  if (failure != null) throw AiTranslateFailure(failure, config!);
  return parseAi(reply, word: sentence.isNotEmpty);
}

Future<({String text, AiFailure? failure})> _askModel(
  AiConfig? config,
  List<Map<String, String>> messages, {
  required Duration patience,
  int room = 0,
  Future<void>? stop,
}) async {
  if (config == null || !config.ready) {
    throw const TranslateFailure('ai', 'key');
  }
  return askAiWhole(
    config,
    messages,
    patience: patience,
    room: room,
    stop: stop,
  );
}

/// Why a model gave no translation, in Ask AI's own terms.
class AiTranslateFailure extends TranslateFailure {
  AiTranslateFailure(this.why, AiConfig asked)
    : service = asked.service.id,
      model = asked.model,
      resumes = why.minuteWait == 0
          ? null
          : DateTime.now().add(Duration(seconds: why.minuteWait)),
      super('ai', switch (why.kind) {
        'key' => 'auth',
        'limit' || 'credit' => 'quota',
        'network' || 'timeout' || 'stopped' => why.kind,
        _ => 'error',
      }, detail: why.detail.isEmpty ? why.kind : why.detail);

  final AiFailure why;
  final String service, model;

  /// When a limit that passes within the minute has passed.
  final DateTime? resumes;
}
