// Ask AI against a server on this machine: what is sent, and how answers,
// failures and a closed card come out.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/lookup/ask_conversation.dart';
import 'package:mangayomi/modules/lookup/ask_models.dart';
import 'package:mangayomi/modules/lookup/ask_services.dart';
import 'package:mangayomi/modules/lookup/ask_answer.dart';
import 'package:mangayomi/modules/lookup/ai_translator.dart';
import 'package:mangayomi/modules/book_reader/paragraph_translations.dart';

import '../../support/pump_until.dart';

late HttpServer server;
late Future<void> Function(HttpRequest request, String body) answer;

/// Every request's body, decoded.
final asked = <Map<String, Object?>>[];

AiConfig here(
  String service, {
  String key = 'k',
  int? port,
  String model = 'm',
}) =>
    _At(aiService(service)!, key: key, port: port ?? server.port, model: model);

/// Every service asked at a server on this machine, the fixed addresses too.
class _At extends AiConfig {
  _At(
    super.service, {
    required super.key,
    required this.port,
    required super.model,
  });

  final int port;

  @override
  String get url => 'http://127.0.0.1:$port/v1';
}

String delta(String text) =>
    'data: ${jsonEncode({
      'choices': [
        {
          'delta': {'content': text},
        },
      ],
    })}\n\n';

const stop =
    'data: {"choices":[{"delta":{},"finish_reason":"stop"}]}\n\n'
    'data: [DONE]\n\n';

/// Streams [events], cut into pieces of [size] bytes.
Future<void> send(HttpRequest r, String events, {int size = 4096}) async {
  r.response
    ..bufferOutput = false
    ..headers.contentType = ContentType('text', 'event-stream');
  final bytes = utf8.encode(events);
  for (var i = 0; i < bytes.length; i += size) {
    r.response.add(bytes.sublist(i, (i + size).clamp(0, bytes.length)));
    await r.response.flush();
  }
  await r.response.close();
}

const subject = AskSubject(
  selection: 'took off',
  sentence: 'The plane took off.',
  at: 10,
  paragraph: 'It was late. The plane took off.',
  title: 'Flight',
  author: 'A. Writer',
);

/// The device's model, answering [text] and keeping how it was asked.
class Device {
  Device([this.text = 'On the phone.']);
  String text;
  AiFailure? failure;
  final calls = <({String id, int turns, String prompt, String full})>[];

  Stream<String> call({
    required String id,
    required int turns,
    required String instructions,
    required String prompt,
    required String full,
  }) async* {
    calls.add((id: id, turns: turns, prompt: prompt, full: full));
    if (failure case final f?) {
      failure = null;
      throw f;
    }
    yield text;
  }
}

AskConversation conversation({
  String? service = 'custom',
  String device = 'available',
  Device? model,
  int? port,
  bool standIn = true,
  List<AskTurn>? turns,
  void Function(AiConfig asked, AiFailure? failure, Duration? took)? learn,
}) => AskConversation(
  subject,
  route: () async => AskRoute(
    online: service == null ? null : here(service, port: port),
    device: device,
    language: 'en',
    standIn: standIn,
  ),
  device: (model ?? Device()).call,
  tell: (_) => false,
  learn: learn ?? (_, _, _) {},
  turns: turns,
);

/// Waits for the conversation to finish answering.
Future<void> answered(AskConversation c) =>
    waitUntil(() => !c.running, what: 'the answer to end');

void main() {
  setUpAll(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((r) async {
      final body = await utf8.decodeStream(r);
      asked.add({
        'path': r.uri.path,
        'authorization': r.headers.value('authorization'),
        'x-api-key': r.headers.value('x-api-key'),
        if (body.isNotEmpty) 'body': jsonDecode(body),
      });
      await answer(r, body);
    });
  });
  setUp(asked.clear);
  tearDownAll(() => server.close(force: true));

  test('pieces cut anywhere, inside a character too, read whole', () async {
    const text = '起飞了 ✈️, a plane leaving the ground.';
    for (final size in [1, 2, 5]) {
      answer = (r, _) => send(
        r,
        ': waiting\n\n${delta(text.substring(0, 3))}'
        '${delta(text.substring(3))}$stop',
        size: size,
      );
      final got = await askAi(here('custom'), const []).toList();
      expect(got.last, text);
      expect(got.first, text.substring(0, 3));
    }
  });

  test('an answer is read and copied without the marks of its Markdown', () {
    expect(
      plainAnswer(
        '## Sense\n\n* **took off** means *left* `the ground`\n'
        '1. 2 * 3 * 4 stays',
      ),
      'Sense\n\n\u2022 took off means left the ground\n1. 2 * 3 * 4 stays',
    );
  });

  test('what a model thinks aloud is never shown', () async {
    answer = (r, _) => send(
      r,
      '${delta('<thi')}${delta('nk>hmm')}${delta(' more</think>')}'
      '${delta('Yes.')}$stop',
    );
    expect(await askAi(here('custom'), const []).toList(), ['Yes.']);
  });

  test('an error in the middle ends it after what did arrive', () async {
    answer = (r, _) => send(
      r,
      '${delta('Half')}data: {"error":{"code":502,"message":"gone"}}\n\n',
    );
    final got = <Object>[];
    final done = Completer<void>();
    askAi(
      here('custom'),
      const [],
    ).listen(got.add, onError: got.add, onDone: done.complete);
    await done.future;
    expect(got.first, 'Half');
    expect((got.last as AiFailure).kind, 'server');
  });

  test('a stream that breaks off is not taken for a whole answer', () async {
    answer = (r, _) => send(r, delta('Half'));
    await expectLater(
      askAi(here('custom'), const []).drain<void>(),
      throwsA(isA<AiFailure>().having((f) => f.kind, 'kind', 'network')),
    );
  });

  test('a model that refuses a service\'s extras is asked without', () async {
    answer = (r, body) async {
      if (body.contains('reasoning_effort')) {
        r.response.statusCode = 400;
        return r.response.close();
      }
      await send(r, '${delta('Yes.')}$stop');
    };
    expect(await askAi(here('ovh', key: ''), const []).last, 'Yes.');
    expect(asked, hasLength(2));
  });

  test('Anthropic is asked and read by its Messages API', () async {
    String event(Map<String, Object?> data) =>
        'event: ${data['type']}\ndata: ${jsonEncode(data)}\n\n';
    answer = (r, _) => send(
      r,
      [
        event({
          'type': 'content_block_delta',
          'delta': {'type': 'thinking_delta', 'thinking': 'hmm'},
        }),
        event({
          'type': 'content_block_delta',
          'delta': {'type': 'text_delta', 'text': 'Yes.'},
        }),
        event({
          'type': 'message_delta',
          'delta': {'stop_reason': 'end_turn'},
        }),
        event({'type': 'message_stop'}),
      ].join(),
    );
    final got = await askAi(here('anthropic'), const [
      {'role': 'system', 'content': 'Be brief.'},
      {'role': 'user', 'content': 'Well?'},
    ]).toList();
    expect(got, ['Yes.']);
    expect(asked.single['path'], '/v1/messages');
    expect(asked.single['x-api-key'], 'k');
    expect(asked.single['authorization'], isNull);
    final body = asked.single['body'] as Map;
    expect(body['system'], 'Be brief.');
    expect(body['messages'], [
      {'role': 'user', 'content': 'Well?'},
    ]);
    expect(body.containsKey('temperature'), isFalse);
  });

  test('a key no header takes is refused unsent, and not named', () async {
    for (final service in ['custom', 'anthropic']) {
      final c = here(service, key: 'sk-ab…yz');
      for (final ask in [
        () => askAi(c, const [
          {'role': 'user', 'content': 'Hi'},
        ]).drain<void>(),
        () => aiModels(c),
        () => aiAnswers(c, const []).then((answer) => throw answer.failure!),
      ]) {
        await expectLater(
          ask(),
          throwsA(predicate((e) => '$e' == 'AiFailure(key)')),
        );
      }
    }
    expect(asked, isEmpty);
  });

  test('a redirect is not followed, so the key stays where it was', () async {
    answer = (r, _) async {
      if (r.uri.path.startsWith('/elsewhere')) return r.response.close();
      r.response
        ..statusCode = 307
        ..headers.set('location', '/elsewhere');
      await r.response.close();
    };
    await expectLater(
      askAi(here('custom'), const []).drain<void>(),
      throwsA(isA<AiFailure>()),
    );
    expect(asked.map((r) => r['path']), everyElement('/v1/chat/completions'));
  });

  test('a check is not done with the first words of an answer', () async {
    final rest = Completer<void>();
    answer = (r, _) async {
      r.response
        ..bufferOutput = false
        ..headers.contentType = ContentType('text', 'event-stream')
        ..write(delta('It means'));
      await r.response.flush();
      await rest.future;
      await r.response.close();
    };
    var done = false;
    final check = aiAnswers(
      here('custom'),
      askCheckQuestion(language: 'en', long: false),
    )..whenComplete(() => done = true).ignore();
    await waitUntil(() => asked.isNotEmpty, what: 'the question');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(done, isFalse);
    rest.complete();
    // Broken off before its end, it is no answer.
    expect((await check).failure!.kind, 'network');
  });

  test('a page cut at its length keeps the paragraphs that are whole, and asks '
      'for the rest', () async {
    answer = (r, _) => send(
      r,
      asked.length == 2
          ? '${delta('{"texts": ["三"]}')}$stop'
          : 'data: ${jsonEncode({
                  'type': 'content_block_delta',
                  'delta': {'type': 'text_delta', 'text': '{"texts": ["一", "二 \\"乙\\"", "三'},
                })}\n\n'
                'data: {"type":"message_delta","delta":'
                '{"stop_reason":"max_tokens"}}\n\n',
    );
    final lines = ['One.' * 600, 'Two.', 'Three.'];
    final result = await translateLines(
      lines,
      by: 'ai',
      lang: 'en',
      target: 'zh-Hans',
      send: (batch, _) => aiMany(batch, 'zh-Hans', config: here('anthropic')),
      perRequest: 20,
      characters: 4000,
      parallel: 1,
    );
    expect(result.done, {lines[0]: '一', 'Two.': '二 "乙"', 'Three.': '三'});
    expect(result.failure, isNull);
    // The room for the answer grows with what is to be translated.
    expect((asked.first['body'] as Map)['max_tokens'], greaterThan(4000));
  });

  test('a translation that is given up ends its request', () async {
    final closed = Completer<void>();
    answer = (r, _) async {
      r.response
        ..bufferOutput = false
        ..headers.contentType = ContentType('text', 'event-stream')
        ..add(utf8.encode(delta('{"texts": ["一",')));
      await r.response.flush();
      await closed.future;
      await r.response.close();
    };
    addTearDown(closed.complete);
    final stop = Completer<void>();
    final got = aiMany(
      ['One.', 'Two.'],
      'zh-Hans',
      config: here('custom'),
      stop: stop.future,
    );
    final expected = expectLater(
      got,
      throwsA(isA<TranslateCut>().having((f) => f.kind, 'kind', 'stopped')),
    );
    await waitUntil(() => asked.isNotEmpty, what: 'the request');
    stop.complete();
    await expected;
  });

  test('a request holds the selection, its place and the book alone', () async {
    answer = (r, _) => send(r, '${delta('It left the ground.')}$stop');
    final c = conversation()..ask(AskKind.meaning);
    await answered(c);
    final body = asked.single['body'] as Map;
    expect(body.keys, ['model', 'stream', 'messages']);
    final messages = body['messages'] as List;
    expect(messages.map((m) => (m as Map)['role']), ['system', 'user']);
    expect(
      (messages.last as Map)['content'],
      'The book: Flight by A. Writer\n'
      'The paragraph: It was late. The plane took off.\n'
      'The sentence: The plane ⟦took off⟧.\n'
      'The selection: took off\n'
      '\n'
      'What does the selection mean in exactly this sentence? Answer in two '
      'or three short lines.',
    );
    c.dispose();
  });

  test('a follow-up sends the conversation so far', () async {
    var n = 0;
    answer = (r, _) => send(r, '${delta('answer ${++n}')}$stop');
    final c = conversation()..ask(AskKind.meaning);
    await answered(c);
    c.ask(null, 'And in the past?');
    await answered(c);
    final messages = (asked.last['body'] as Map)['messages'] as List;
    expect(messages.map((m) => (m as Map)['role']), [
      'system',
      'user',
      'assistant',
      'user',
    ]);
    expect((messages[2] as Map)['content'], 'answer 1');
    expect((messages[3] as Map)['content'], 'And in the past?');
    expect(c.turns.map((t) => t.answer), ['answer 1', 'answer 2']);
    c.dispose();
  });

  test('a limit reached has the device answer, and says so', () async {
    answer = (r, _) async {
      r.response
        ..statusCode = 429
        ..headers.set('retry-after', '42')
        ..write('{"error":{"message":"Rate limit reached"}}');
      await r.response.close();
    };
    final c = conversation()..ask(AskKind.meaning);
    await answered(c);
    final turn = c.turns.single;
    expect(
      (turn.by, turn.answer, turn.failure),
      (deviceService, 'On the phone.', null),
    );
    expect(turn.instead!.service, 'custom');
    expect(turn.instead!.failure.kind, 'limit');
    expect(turn.instead!.failure.retryAfter, 42);
    c.dispose();
  });

  test('a question teaches whether its model works, a limit nothing', () async {
    final learned = <(ModelUse?, bool)>[];
    Future<void> ask() async {
      final c = conversation(
        device: 'off',
        learn: (asked, failure, took) =>
            learned.add((ModelUse.after(failure), took != null)),
      )..ask(AskKind.meaning);
      await answered(c);
      c.dispose();
    }

    answer = (r, _) => send(r, '${delta('Yes.')}$stop');
    await ask();
    // What came before the end of it is an answer all the same.
    answer = (r, _) => send(r, delta('Half'));
    await ask();
    for (final (status, said) in [
      (429, 'Rate limit reached'),
      (402, 'Insufficient Balance'),
      (404, 'The model `m` does not exist'),
    ]) {
      answer = (r, _) async {
        r.response
          ..statusCode = status
          ..write(
            jsonEncode({
              'error': {'message': said},
            }),
          );
        await r.response.close();
      };
      await ask();
    }
    expect(learned, [
      (ModelUse.works, true),
      // Broken off: it answers, but how long all takes stays unknown.
      (ModelUse.works, false),
      (null, true),
      (ModelUse.credit, true),
      (ModelUse.unfit, true),
    ]);
  });

  test('without the device\'s model the failure stands', () async {
    answer = (r, _) async {
      r.response.statusCode = 401;
      await r.response.close();
    };
    final c = conversation(device: 'unsupported')..ask(AskKind.meaning);
    await answered(c);
    expect(c.turns.single.failure!.kind, 'key');
    expect(c.turns.single.instead, isNull);
    c.dispose();
  });

  test('asked again, an answer is replaced where it stands', () async {
    var n = 0;
    answer = (r, _) => send(r, '${delta('answer ${++n}')}$stop');
    final c = conversation()..ask(AskKind.meaning);
    await answered(c);
    c.ask(AskKind.grammar);
    await answered(c);
    c.retry(c.turns.first);
    expect(c.running, isTrue);
    await answered(c);
    expect(c.turns.map((t) => t.answer), ['answer 3', 'answer 2']);
    // What stood under it is not sent with it.
    expect((asked.last['body'] as Map)['messages'], hasLength(2));
    c.dispose();
  });

  test('clearing ends the answer and empties what is kept', () async {
    answer = (r, _) => send(r, '${delta('kept')}$stop');
    final kept = keptTurns('clear');
    final c = conversation(turns: kept)..ask(AskKind.meaning);
    await answered(c);
    c.ask(AskKind.grammar);
    c.clear();
    expect(c.running, isFalse);
    expect(keptTurns('clear'), isEmpty);
    c.dispose();
  });

  test('switched off, the device does not stand in', () async {
    answer = (r, _) async {
      r.response.statusCode = 401;
      await r.response.close();
    };
    final model = Device();
    final c = conversation(model: model, standIn: false)..ask(AskKind.meaning);
    await answered(c);
    expect(model.calls, isEmpty);
    expect(c.turns.single.failure!.kind, 'key');
    c.dispose();
  });

  group('a limit counted ahead', () {
    String tooMuch(int asked) =>
        '{"error":{"message":"Request too large for model `qwen/q` in '
        'organization `org_1` service tier `on_demand` on output tokens per '
        'minute (OTPM): Limit 1000, Requested $asked. The request must be '
        'smaller. Need more tokens? Upgrade today","code":'
        '"rate_limit_exceeded"}}';

    /// Lets answers of up to 1,000 tokens through.
    Future<void> strict(HttpRequest r, String _) async {
      final room = (asked.last['body'] as Map)['max_completion_tokens'];
      if (room is int && room <= 1000) {
        return send(r, '${delta('{"text": "我哭了。"}')}$stop');
      }
      r.response
        ..statusCode = 429
        ..write(tooMuch(room as int? ?? 1350));
      await r.response.close();
    }

    List<Object?> rooms() => [
      for (final a in asked) (a['body'] as Map)['max_completion_tokens'],
    ];

    test('a request names how long its answer may get', () async {
      answer = strict;
      final t = await ai(
        'I began to cry. I bawled like a baby – tears falling onto the smock.',
        'zh-Hans',
        config: here('groq', model: 'qwen/q'),
      );
      expect(t.text, '我哭了。');
      expect(rooms().single, inInclusiveRange(100, 200));
      // Thinking would use up what the answer needs.
      expect((asked.single['body'] as Map)['reasoning_effort'], 'none');
    });

    test('asked for too much, it asks for less, then and later', () async {
      answer = strict;
      final config = here('groq', model: 'qwen/long');
      await ai('word ' * 1000, 'zh-Hans', config: config);
      await ai('word ' * 1000, 'zh-Hans', config: config);
      final [first, second, third] = rooms().cast<int>();
      expect(first, greaterThan(1000));
      expect(second, inInclusiveRange(500, 1000));
      expect(third, second);
    });

    test('an answer cut short is asked for again with more room', () async {
      answer = (r, _) => send(
        r,
        asked.length == 1
            ? '${delta('{"text": "我')}data: {"choices":[{"delta":{},'
                  '"finish_reason":"length"}]}\n\n'
            : '${delta('{"text": "我哭了。"}')}$stop',
      );
      final config = here('groq', model: 'qwen/cut');
      expect((await ai('I cried.', 'zh-Hans', config: config)).text, '我哭了。');
      final [first, second] = rooms().cast<int>();
      expect(second, greaterThan(first));
    });

    test('a refusal says which limit it was', () {
      AiLimit? limit(String body) => aiFailure(body, status: 429).limit;
      expect(limit(tooMuch(1350)), (count: 1000, tokens: true, daily: false));
      expect(aiFailure(tooMuch(1350), status: 429).over, 350);
      expect(
        limit(
          'Rate limit reached for model `m` on requests per day (RPD): Limit '
          '1,000, Used 1000, Requested 1. Need more tokens?',
        ),
        (count: 1000, tokens: false, daily: true),
      );
      expect(
        limit(
          '{"error":{"message":"Quota exceeded for metric: generate_content_'
          'free_tier_requests, limit: 20","details":[{"quotaId":'
          '"GenerateRequestsPerMinutePerProjectPerModel-FreeTier"}]}}',
        ),
        (count: 20, tokens: false, daily: false),
      );
      expect(limit('Too many requests'), isNull);
      expect(aiFailure('Try again in 1m26.4s.', status: 429).retryAfter, 86);
    });
  });

  test('only a limit per minute is waited out', () {
    int wait(String message, [String? after]) => aiFailure(
      '{"error":{"message":"$message"}}',
      status: 429,
      headers: {'retry-after': ?after},
    ).minuteWait;
    expect(wait('Rate limit reached on requests per minute', '42'), 42);
    expect(wait('Too many requests'), 30);
    expect(wait('Rate limit reached on requests per day (RPD)', '42'), 0);
    expect(wait('Rate limit exceeded: free-models-per-day'), 0);
    expect(wait('Quota exceeded. GenerateRequestsPerDayPerProject'), 0);
    expect(wait('Rate limit reached', '3600'), 0);
  });

  test('with nothing set up the device answers, keeping its session', () async {
    final model = Device();
    final c = conversation(service: null, model: model)..ask(AskKind.meaning);
    await answered(c);
    c.ask(AskKind.grammar);
    await answered(c);
    expect(asked, isEmpty);
    expect(c.turns.every((t) => t.by == deviceService), isTrue);
    final [first, next] = model.calls;
    expect(next.id, first.id);
    expect((first.turns, next.turns), (0, 1));
    expect(
      next.prompt,
      'Explain the grammar and usage of the selection, briefly.',
    );
    // What a new session would need, should this one be gone.
    expect(next.full, contains('On the phone.'));
    c.dispose();
  });

  test('a conversation too long for the device is let go', () async {
    final model = Device();
    final c = conversation(service: null, model: model)..ask(AskKind.meaning);
    await answered(c);
    model.failure = const AiFailure('tooLong');
    c.ask(null, 'Why?');
    await answered(c);
    expect(c.turns.last.answer, 'On the phone.');
    expect(model.calls.last.turns, -1);
    expect(model.calls.last.full, isNot(contains('On the phone.')));
    c.dispose();
  });

  test('nothing to answer asks for a setup', () async {
    final c = conversation(service: null, device: 'off')..ask(AskKind.meaning);
    await answered(c);
    expect(c.turns.single.failure!.kind, 'setup');
    expect(c.turns.single.failure!.detail, 'off');
    c.dispose();
  });

  test('stopping keeps what came, closing the card ends the request', () async {
    // A bare socket, which tells when the other end has gone.
    final gone = <Future<void>>[];
    final endless = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(endless.close);
    endless.listen((socket) {
      final closed = Completer<void>();
      gone.add(closed.future);
      void done([Object? _]) {
        if (!closed.isCompleted) closed.complete();
        socket.destroy();
      }

      var sent = false;
      socket.listen(
        (_) {
          if (sent) return;
          sent = true;
          socket.write(
            'HTTP/1.1 200 OK\r\ncontent-type: text/event-stream\r\n'
            'connection: close\r\n\r\n${delta('more')}',
          );
        },
        onDone: done,
        onError: done,
      );
    });
    Future<AskConversation> begun() async {
      final c = conversation(port: endless.port)..ask(AskKind.meaning);
      await waitUntil(
        () => c.turns.single.answer.isNotEmpty,
        what: 'the start of the answer',
      );
      return c;
    }

    final stopped = await begun();
    stopped.stop();
    expect(stopped.turns.single.failure!.kind, 'stopped');
    expect(stopped.turns.single.answer, 'more');
    await gone.last.timeout(const Duration(seconds: 10));
    stopped.dispose();

    final closed = await begun();
    closed.dispose();
    await gone.last.timeout(const Duration(seconds: 10));
  });
}
