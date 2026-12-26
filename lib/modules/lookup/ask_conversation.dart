import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/ai_translator.dart';

/// What Ask AI is told about a selection: these and nothing else.
class AskSubject {
  const AskSubject({
    required this.selection,
    this.sentence = '',
    this.at,
    this.paragraph = '',
    this.title = '',
    this.author = '',
  });

  final String selection, sentence, paragraph, title, author;

  /// Where [selection] starts in [sentence], when the page said.
  final int? at;

  /// What the model is told it is here for, answering in [language].
  String instructions(String language, bool long) =>
      _instructions(language, long);

  String get context {
    var marked = sentence;
    final from = at;
    if (from != null &&
        from >= 0 &&
        sentence.startsWith(selection, from) &&
        selection.isNotEmpty) {
      marked = sentence.replaceRange(
        from,
        from + selection.length,
        '⟦$selection⟧',
      );
    }
    return [
      if (title.isNotEmpty)
        'The book: $title${author.isEmpty ? '' : ' by $author'}',
      if (paragraph.isNotEmpty && paragraph != sentence)
        'The paragraph: $paragraph',
      if (sentence.isNotEmpty) 'The sentence: $marked',
      'The selection: $selection',
    ].join('\n');
  }
}

/// Null stands for the reader's own question.
enum AskKind { meaning, grammar, simpler, background, examples }

String _question(AskKind kind, bool inSentence, bool long) => switch (kind) {
  AskKind.meaning => [
    inSentence
        ? 'What does the selection mean in exactly this sentence?'
        : 'What does the selection mean?',
    long
        ? 'Say too what it adds here, and what it often means elsewhere.'
        : 'Answer in two or three short lines.',
  ].join(' '),
  AskKind.grammar =>
    'Explain the grammar and usage of the selection${long ? '' : ', briefly'}.',
  AskKind.simpler =>
    inSentence
        ? 'Say the sentence in simpler words, keeping what it means.'
        : 'Say the selection in simpler words, keeping what it means.',
  AskKind.background =>
    'Give the background needed here: names, places and references. Say '
        'nothing of what happens later in the book.',
  AskKind.examples =>
    'Give three short, everyday example sentences in the language of the '
        'selection that use it with the meaning it has here. Where that is '
        'not the language you answer in, put a translation after each.',
};

String _instructions(String language, bool long) =>
    'You help someone reading a book. Answer in $language, '
    '${long ? 'plainly, in one to three short paragraphs' : 'briefly and plainly'}. '
    'You may use **bold** and lists, no headings. Never reveal anything '
    'that happens later in the book than the text given.';

String _asked(AskTurn t, AskSubject subject, bool long) => t.kind == null
    ? t.own
    : _question(t.kind!, subject.sentence.isNotEmpty, long);

/// What a service is sent for [turn], after those of [history].
List<Map<String, String>> _messages(
  AskSubject subject, {
  required String language,
  required bool long,
  required AskTurn turn,
  List<AskTurn> history = const [],
}) => [
  {
    'role': 'system',
    'content': subject.instructions(languageForModel(language), long),
  },
  for (final (i, t) in [...history, turn].indexed) ...[
    {
      'role': 'user',
      'content': i == 0
          ? '${subject.context}\n\n${_asked(t, subject, long)}'
          : _asked(t, subject, long),
    },
    if (t != turn) {'role': 'assistant', 'content': t.answer},
  ],
];

const _checkSentence = 'After three days of rain the old bridge gave way.';

/// What a model is checked with: the card's first question of a made-up
/// sentence, answered in the language of the code [language].
List<Map<String, String>> askCheckQuestion({
  required String language,
  required bool long,
}) => _messages(
  const AskSubject(
    selection: 'gave way',
    sentence: _checkSentence,
    at: 40,
    paragraph: 'Nobody in the village slept. $_checkSentence',
    title: 'The River Road',
    author: 'A. Writer',
  ),
  language: language,
  long: long,
  turn: AskTurn(AskKind.meaning),
);

/// Who would answer now. A null service is none, or the device's model.
class AskRoute {
  const AskRoute({
    this.online,
    required this.device,
    required this.language,
    this.long = false,
    this.standIn = true,
  });
  final AiConfig? online;

  /// The device model's state, `available` when it can answer.
  final String device;

  /// A [languageForModel] code.
  final String language;

  /// Whether the answer may take its time.
  final bool long;

  /// Whether the device's model answers when the service doesn't.
  final bool standIn;
}

/// A session kept under [id] with [turns] answers takes [prompt], else a new
/// one [full], which says what came before. Yields the answer so far.
typedef AskDevice = Stream<String> Function({
  required String id,
  required int turns,
  required String instructions,
  required String prompt,
  required String full,
});

class AskTurn {
  AskTurn(this.kind, [this.own = '']);

  final AskKind? kind;

  /// For a null [kind].
  final String own;

  String answer = '';

  ({String service, String model, String language})? from;

  /// The service asked last, whose a [failure] is. The old [answer] stays until
  /// the first words of another.
  String by = '';

  AiFailure? failure;

  /// The service that didn't answer, when the device's model stood in.
  ({String service, AiFailure failure})? instead;

  /// The service whose first question this is: what it receives is said here.
  String? told;

  bool running = false;

  /// Whether [answer] is the one asked for last, as far as it has come.
  bool heard = false;

  /// Seconds waited for the first words.
  int seconds = 0;

  /// Seconds until a limit per minute lets it ask again by itself (0: not
  /// waiting), and how often it has, in a row.
  int again = 0, waited = 0;

  bool _asks(AskTurn other) => kind == other.kind && own == other.own;
}

final _kept = <String, List<AskTurn>>{};

/// Kept while the app runs, for the last forty selections.
List<AskTurn> keptTurns(String key) {
  final turns = _kept.remove(key) ?? [];
  if (_kept.length > 39) _kept.remove(_kept.keys.first);
  return _kept[key] = turns;
}

void keepTurns(String key, List<AskTurn> turns) => _kept
  ..removeWhere((_, kept) => identical(kept, turns))
  ..[key] = turns;

@visibleForTesting
void forgetTurns() => _kept.clear();

var _conversations = 0;

class AskConversation extends ChangeNotifier {
  AskConversation(
    this.subject, {
    required this.route,
    required this.device,
    required this.tell,
    required this.learn,
    List<AskTurn>? turns,
  }) : turns = turns ?? [];

  final AskSubject subject;
  final Future<AskRoute> Function() route;
  final AskDevice device;

  /// Whether what [id] receives is still to be said, which it is from then on.
  final bool Function(String id) tell;

  /// Told whether the model asked answers (null), or why it didn't, and how
  /// long that took.
  final void Function(AiConfig asked, AiFailure? failure, Duration? took) learn;

  /// Those handed in are gone on from; only the answered ones are kept.
  final List<AskTurn> turns;

  /// A question typed but not sent yet, for the field shown again.
  String draft = '';
  final _id = 'ask${++_conversations}';

  /// Counts answers begun, so one overtaken or stopped writes nothing.
  int _run = 0;

  /// Counts what the device's kept session can't know of: an answer replaced,
  /// the conversation emptied.
  int _era = 0;
  Timer? _wait, _count;
  StreamSubscription<String>? _reading;
  Completer<AiFailure?>? _read;
  bool _disposed = false;

  bool get running => turns.any((t) => t.running);

  /// Whether a question waits out a limit.
  bool get waiting => turns.any((t) => t.again > 0);

  /// The question asked last since this began.
  AskTurn? latest;

  void ask(AskKind? kind, [String own = '']) {
    if (running || kind == null && own.trim().isEmpty) return;
    final turn = AskTurn(kind, own.trim());
    turns.add(turn);
    unawaited(_answer(turn));
  }

  /// Another answer in place of the one [of], else the last, has.
  void retry([AskTurn? of]) {
    final turn = of ?? turns.lastOrNull;
    if (turn == null) return;
    stop();
    _halt();
    _era++;
    turn.waited = 0;
    unawaited(_answer(turn));
  }

  /// Under the answer it has, to compare the two; else in place of a failure.
  void askAnew() {
    if (turns.firstWhereOrNull((t) => t.running) case final turn?) {
      return retry(turn);
    }
    final last = turns.lastOrNull;
    if (last == null) return;
    if (last.answer.isEmpty) return retry(last);
    ask(last.kind, last.own);
  }

  /// Also drops what is kept of it.
  void clear() {
    _halt();
    _era++;
    latest = null;
    turns.clear();
    notifyListeners();
  }

  /// Keeps what came.
  void stop() {
    if (turns.firstWhereOrNull((t) => t.running) case final turn?) {
      _halt();
      _stopped(turn);
      notifyListeners();
    }
  }

  void _stopped(AskTurn turn) => turn
    ..running = false
    ..failure = turn.heard || turn.answer.isEmpty
        ? const AiFailure('stopped')
        : null;

  @override
  void dispose() {
    _disposed = true;
    _halt();
    turns
      ..where((t) => t.running).forEach(_stopped)
      ..removeWhere((t) => t.answer.isEmpty);
    super.dispose();
  }

  void _endWait() {
    _wait?.cancel();
    _wait = null;
    for (final turn in turns) {
      turn.again = 0;
    }
  }

  void _halt() {
    _count?.cancel();
    _endWait();
    _run++;
    unawaited(_reading?.cancel());
    _reading = null;
    if (_read case final read? when !read.isCompleted) read.complete(null);
  }

  Future<void> _answer(AskTurn turn) async {
    _endWait();
    final run = ++_run;
    latest = turn;
    turn
      ..running = true
      ..heard = false
      ..seconds = 0
      ..by = ''
      ..failure = null
      ..instead = null;
    _count?.cancel();
    _count = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (turn.heard) return timer.cancel();
      turn.seconds++;
      notifyListeners();
    });
    notifyListeners();

    final AskRoute to;
    try {
      to = await route();
    } catch (e) {
      if (run == _run) _done(turn, aiFailureOfError(e));
      return;
    }
    if (run != _run) return;

    // A question there more than once counts with its last answer.
    final above = turns.takeWhile((t) => t != turn).toList();
    final history = [
      for (final (i, t) in above.indexed)
        if (t.answer.isNotEmpty && [...above.skip(i + 1), turn].none(t._asks))
          t,
    ];
    String asked(AskTurn t) => _asked(t, subject, to.long);
    final language = languageForModel(to.language);
    void from(String service, [String model = '']) =>
        turn.from = (service: service, model: model, language: to.language);

    final online = to.online;
    if (online != null) {
      final id = online.service.id;
      turn.by = id;
      AiFailure? failure;
      var took = Duration.zero;
      if (online.ready) {
        if (tell(id)) turn.told = id;
        final time = Stopwatch()..start();
        failure = await _take(
          turn,
          () => from(id, online.modelName),
          askAi(
            online,
            _messages(
              subject,
              language: to.language,
              long: to.long,
              history: history,
              turn: turn,
            ),
            room: to.long ? 1000 : 500,
          ),
        );
        took = time.elapsed;
      } else {
        failure = AiFailure(
          online.service.needsKey && online.key.isEmpty
              ? 'noKey'
              : 'incomplete',
        );
      }
      if (run != _run) return;
      // Words that came say it answers, unless the rest never did.
      if (online.ready) {
        final kind = failure?.kind;
        if (!turn.heard || kind == 'timeout') {
          learn(online, failure, took);
        } else {
          learn(online, null, kind == null || kind == 'cut' ? took : null);
        }
      }
      if (failure == null ||
          turn.heard ||
          to.device != 'available' ||
          !to.standIn) {
        return _done(turn, failure);
      }
      turn.instead = (service: id, failure: failure);
    }

    if (to.device != 'available') {
      return _done(turn, AiFailure('setup', detail: to.device));
    }
    turn
      ..by = deviceService
      ..seconds = 0;
    notifyListeners();
    final first = '${subject.context}\n\n${asked(turn)}';
    Stream<String> onDevice(String id, {required bool withHistory}) => device(
      id: id,
      turns: withHistory ? history.length : -1,
      instructions:
          '${subject.instructions(language, to.long)} '
          'You MUST respond in $language.',
      prompt: asked(turn),
      full: !withHistory || history.isEmpty
          ? first
          : [
              subject.context,
              for (final t in history) 'Question: ${asked(t)}\n${t.answer}',
              'Question: ${asked(turn)}',
            ].join('\n\n'),
    );
    final session = '$_id/$_era/${to.language}/${to.long}';
    void here() => from(deviceService);
    var failure = await _take(turn, here, onDevice(session, withHistory: true));
    // Its window is small: the conversation so far is let go.
    if (run == _run &&
        failure?.kind == 'tooLong' &&
        !turn.heard &&
        history.isNotEmpty) {
      failure = await _take(
        turn,
        here,
        onDevice('$session/short', withHistory: false),
      );
    }
    if (run == _run) _done(turn, failure);
  }

  Future<AiFailure?> _take(
    AskTurn turn,
    VoidCallback begun,
    Stream<String> answer,
  ) {
    final read = _read = Completer<AiFailure?>();
    _reading = answer.listen(
      (text) {
        if (text.isEmpty) return;
        if (!turn.heard) begun();
        turn
          ..heard = true
          ..answer = text;
        notifyListeners();
      },
      onError: (Object e) {
        if (!read.isCompleted) read.complete(aiFailureOfError(e));
      },
      onDone: () {
        if (!read.isCompleted) read.complete(null);
      },
      cancelOnError: true,
    );
    return read.future;
  }

  void _done(AskTurn turn, AiFailure? failure) {
    _count?.cancel();
    if (_disposed) return;
    turn
      ..running = false
      ..failure = failure;
    final seconds = failure?.minuteWait ?? 0;
    if (seconds > 0 && turn.waited < 3) _countDown(turn, seconds);
    notifyListeners();
  }

  void _countDown(AskTurn turn, int seconds) {
    turn.again = seconds;
    _wait = Timer.periodic(const Duration(seconds: 1), (_) {
      if (turn.again > 1) {
        turn.again--;
        notifyListeners();
      } else {
        turn.waited++;
        unawaited(_answer(turn));
      }
    });
  }
}
