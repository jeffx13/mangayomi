import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech.dart';
import 'package:mangayomi/modules/read_aloud/azure_speech_engine.dart';
import 'package:mangayomi/modules/read_aloud/speech_engine.dart';

import '../../support/pump_until.dart';

/// A local stand-in for Azure Speech: voices, the WebSocket and REST.
class FakeAzure {
  late final HttpServer server;
  var wsMode = 'ok';
  var restStatus = 200;
  var restCalls = 0;
  var wsAttempts = 0;
  final texts = <String>[];
  String? restBody;
  String? restFormat;

  Uri get base => Uri.parse('http://127.0.0.1:${server.port}');

  static final audio1 = Uint8List.fromList([1, 2, 3, 4]);
  static final audio2 = Uint8List.fromList([5, 6]);

  Future<void> start() async {
    server = await HttpServer.bind('127.0.0.1', 0);
    server.listen(_handle);
  }

  Future<void> _handle(HttpRequest req) async {
    final res = req.response;
    if (req.headers.value('Ocp-Apim-Subscription-Key') != 'good') {
      res.statusCode = 401;
      return res.close();
    }
    final path = req.uri.path;
    if (path == '/cognitiveservices/voices/list') {
      res.write(
        jsonEncode([
          {
            'Name': 'Microsoft Server Speech Text to Speech Voice (en-US, AvaMultilingualNeural)',
            'DisplayName': 'Ava Multilingual',
            'LocalName': 'Ava Multilingual',
            'ShortName': 'en-US-AvaMultilingualNeural',
            'Gender': 'Female',
            'Locale': 'en-US',
            'SecondaryLocaleList': ['de-DE', 'zh-CN'],
            'VoiceType': 'Neural',
          },
          {
            'ShortName': 'zh-CN-YunxiNeural',
            'DisplayName': 'Yunxi',
            'LocalName': '云希',
            'Gender': 'Male',
            'Locale': 'zh-CN',
            'VoiceType': 'Neural',
          },
        ]),
      );
      return res.close();
    }
    if (path == '/tts/cognitiveservices/websocket/v1' &&
        WebSocketTransformer.isUpgradeRequest(req)) {
      wsAttempts++;
      if (wsMode == 'quota') {
        res.statusCode = 429;
        return res.close();
      }
      final ws = await WebSocketTransformer.upgrade(req);
      if (wsMode == 'broken') return ws.close(1011, 'boom');
      if (wsMode == 'stall') return;
      ws.listen((m) {
        if (m is! String) return;
        texts.add(m);
        if (!m.contains('Path: ssml')) return;
        String text(String p, String body) =>
            'Path: $p\r\nX-RequestId: r\r\n\r\n$body';
        Uint8List frame(List<int> body) {
          final h = utf8.encode('Path:audio\r\nContent-Type:audio/mpeg\r\n');
          return Uint8List.fromList([
            h.length >> 8,
            h.length & 255,
            ...h,
            ...body,
          ]);
        }

        ws.add(text('turn.start', '{"context":{}}'));
        ws.add(
          text(
            'audio.metadata',
            jsonEncode({
              'Metadata': [
                {
                  'Type': 'WordBoundary',
                  'Data': {
                    'Offset': 1000000,
                    'Duration': 3000000,
                    'text': {
                      'Text': 'Hello',
                      'Length': 5,
                      'BoundaryType': 'WordBoundary',
                    },
                  },
                },
                {
                  'Type': 'WordBoundary',
                  'Data': {
                    'Offset': 5000000,
                    'Duration': 3000000,
                    'text': {
                      'Text': 'world',
                      'Length': 5,
                      'BoundaryType': 'WordBoundary',
                    },
                  },
                },
                {
                  'Type': 'SessionEnd',
                  'Data': {'Offset': 9000000},
                },
              ],
            }),
          ),
        );
        ws.add(frame(audio1));
        ws.add(frame(audio2));
        ws.add(text('turn.end', '{}'));
      });
      return;
    }
    if (path == '/cognitiveservices/v1' && req.method == 'POST') {
      restCalls++;
      restBody = await utf8.decodeStream(req);
      restFormat = req.headers.value('X-Microsoft-OutputFormat');
      res.statusCode = restStatus;
      if (restStatus == 200) {
        res.add([9, 9, 9]);
      } else {
        res.write('{"error": {"code": "x", "message": "why it failed"}}');
      }
      return res.close();
    }
    res.statusCode = 404;
    await res.close();
  }

  Future<void> stop() => server.close(force: true);
}

class FakePlayer implements AzureAudioPlayer {
  final _pos = StreamController<Duration>.broadcast();
  Completer<bool>? _done;
  final played = <String>[];
  var from = Duration.zero;
  var paused = false;
  var stops = 0;
  var resumed = 0;
  Object? failWith;

  @override
  Stream<Duration> get position => _pos.stream;

  @override
  Future<bool> play(
    String path, {
    required double rate,
    Duration from = Duration.zero,
    bool paused = false,
  }) {
    if (failWith != null) throw failWith!;
    this.from = from;
    if (_done?.isCompleted == false) {
      _done!.complete(false);
    }
    played.add(path);
    this.paused = paused;
    return (_done = Completer<bool>()).future;
  }

  void emit(int ms) => _pos.add(Duration(milliseconds: ms));

  /// Waits for a file to be playing.
  Future<void> playing() => waitUntil(() => _done?.isCompleted == false);

  /// Ends the file playing, or the next to.
  Future<void> finish() async {
    await playing();
    _done!.complete(true);
  }

  @override
  Future<void> pause() async => paused = true;
  @override
  Future<void> resume() async {
    resumed++;
    paused = false;
  }

  @override
  Future<void> stop() async {
    stops++;
    if (_done != null && !_done!.isCompleted) _done!.complete(false);
  }

  @override
  Future<void> dispose() async {}
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  late FakeAzure fake;
  late Directory tmp;
  setUp(() async {
    fake = FakeAzure();
    await fake.start();
    tmp = Directory.systemTemp.createTempSync('azure_speech_test');
  });
  tearDown(() async {
    await fake.stop();
    // A fetch that was cut off may still have its file open.
    for (var i = 0; tmp.existsSync(); i++) {
      try {
        tmp.deleteSync(recursive: true);
      } on FileSystemException {
        if (i == 20) rethrow;
        await settle();
      }
    }
  });

  AzureSpeechClient client({
    String key = 'good',
    AzureUsage? usage,
    List<Duration> retryAfter = const [],
  }) => AzureSpeechClient(
    key: key,
    region: 'test',
    base: fake.base,
    usage: usage,
    retryAfter: retryAfter,
    connectTimeout: const Duration(seconds: 2),
    idleTimeout: const Duration(milliseconds: 400),
    totalTimeout: const Duration(seconds: 5),
  );

  Future<SpeechEngineError> failure(Future<Object?> f) async {
    try {
      await f;
    } on SpeechEngineError catch (e) {
      return e;
    }
    throw StateError('did not throw');
  }

  group('voices', () {
    test('parse their names', () async {
      final v = await client().voices();
      expect(v.map((x) => x.name), [
        'en-US-AvaMultilingualNeural',
        'zh-CN-YunxiNeural',
      ]);
      expect(v[0].voiceType, 'Neural');
      expect(v[1].localName, '云希');
      expect(v[1].displayName, 'Yunxi');
    });

    test('a bad key says to check the key', () async {
      final e = await failure(client(key: 'bad').voices());
      expect(e.message, contains('key'));
      expect(e.fallback, isTrue);
      // One no header takes is not named by the error either.
      final cut = client(key: 'ab…yz');
      for (final ask in [
        cut.voices(),
        cut.synthesize(['Hi'], voice: 'en-US-AvaNeural'),
      ]) {
        expect((await failure(ask)).message, e.message);
      }
    });

    test('an unreachable service is a network error', () async {
      final port = fake.server.port;
      await fake.stop();
      final c = AzureSpeechClient(
        key: 'good',
        region: 'x',
        base: Uri.parse('http://127.0.0.1:$port'),
        connectTimeout: const Duration(seconds: 1),
      );
      final e = await failure(c.voices());
      expect(e.message, contains('Azure Speech'));
      fake = FakeAzure();
      await fake.start();
    });
  });

  group('synthesis over the WebSocket', () {
    test('frames, binary audio and word boundaries', () async {
      final a = await client().synthesize([
        'Hello world',
      ], voice: 'en-US-AvaNeural');
      expect(a.bytes, [1, 2, 3, 4, 5, 6]);
      expect(a.words!.map((w) => w.text), ['Hello', 'world']);
      expect(a.words![0].start, const Duration(milliseconds: 100));
      expect(a.words![1].start, const Duration(milliseconds: 500));
      expect(a.words![0].duration, const Duration(milliseconds: 300));

      expect(fake.texts.length, 3);
      expect(fake.texts[0], contains('Path: speech.config'));
      expect(fake.texts[1], contains('Path: synthesis.context'));
      final ctx = jsonDecode(fake.texts[1].split('\r\n\r\n')[1]);
      final audio = ctx['synthesis']['audio'];
      expect(audio['metadataOptions']['wordBoundaryEnabled'], 'true');
      expect(audio['outputFormat'], 'audio-24khz-48kbitrate-mono-mp3');
      expect(fake.texts[2], contains('Content-Type: application/ssml+xml'));
      expect(
        fake.texts[2],
        contains('<voice name=\'en-US-AvaNeural\'>Hello world</voice>'),
      );
      expect(fake.restCalls, 0);
    });

    test('a failed socket falls back to REST without timings', () async {
      fake.wsMode = 'broken';
      final a = await client().synthesize([
        'Hi & bye',
      ], voice: 'en-US-AvaNeural');
      expect(a.bytes, [9, 9, 9]);
      expect(a.words, isNull);
      expect(fake.restFormat, 'audio-24khz-48kbitrate-mono-mp3');
      expect(fake.restBody, contains('Hi &amp; bye'));
    });

    test('several paragraphs go in one request, marked as such', () async {
      await client().synthesize(['One.', 'Two & three'], voice: 'en-US-Ava');
      expect(fake.wsAttempts, 1);
      expect(
        fake.texts[2],
        contains('<p>One.</p><p>Two &amp; three</p></voice>'),
      );
    });

    test('several paragraphs are no use without timings: no REST', () async {
      fake.wsMode = 'broken';
      final e = await failure(
        client().synthesize(['One.', 'Two.'], voice: 'en-US-AvaNeural'),
      );
      expect(e.fallback, isTrue);
      expect(fake.restCalls, 0);
    });

    test('a network that blocks the socket is not asked again soon', () async {
      fake.wsMode = 'broken';
      final c = client();
      await c.synthesize(['One.'], voice: 'en-US-AvaNeural');
      await c.synthesize(['Two.'], voice: 'en-US-AvaNeural');
      expect((fake.wsAttempts, fake.restCalls), (1, 2));
    });

    test('a busy service is asked again', () async {
      fake
        ..wsMode = 'quota'
        ..restStatus = 429;
      final f = client(retryAfter: const [Duration(milliseconds: 200)])
          .synthesize(['Hello world'], voice: 'en-US-AvaNeural');
      await waitUntil(() => fake.restCalls == 1);
      fake.wsMode = 'ok';
      expect((await f).words, isNotNull);
    });

    test('a silent socket times out, then REST answers', () async {
      fake.wsMode = 'stall';
      final a = await client().synthesize(['Hi'], voice: 'en-US-AvaNeural');
      expect(a.words, isNull);
      expect(fake.restCalls, 1);
    });

    test('a bad key is reported as the key', () async {
      final e = await failure(
        client(key: 'bad').synthesize(['Hi'], voice: 'v'),
      );
      expect(e.message, contains('key'));
      expect(e.fallback, isTrue);
    });

    test(
      'a refused socket and a spent quota is reported as the quota',
      () async {
        fake.wsMode = 'quota';
        fake.restStatus = 429;
        final e = await failure(client().synthesize(['Hi'], voice: 'v'));
        expect(e.message, contains('quota'));
      },
    );

    test('REST errors map to messages', () async {
      fake.wsMode = 'broken';
      fake.restStatus = 429;
      var e = await failure(client().synthesize(['Hi'], voice: 'v'));
      expect(e.message, contains('quota'));
      fake.restStatus = 400;
      e = await failure(client().synthesize(['Hi'], voice: 'v'));
      expect(e.message, contains('voice'));
      fake.restStatus = 503;
      e = await failure(client().synthesize(['Hi'], voice: 'v'));
      expect(e.message, contains('503'));
      expect(e.fallback, isTrue);
      fake.restStatus = 403;
      e = await failure(client().synthesize(['Hi'], voice: 'v'));
      expect(e.message, contains('why it failed'));
    });

    test('nothing is reachable: an error, not a hang', () async {
      final port = fake.server.port;
      await fake.stop();
      final c = AzureSpeechClient(
        key: 'good',
        region: 'x',
        base: Uri.parse('http://127.0.0.1:$port'),
        connectTimeout: const Duration(seconds: 1),
      );
      final e = await failure(c.synthesize(['Hi'], voice: 'v'));
      expect(e.fallback, isTrue);
      fake = FakeAzure();
      await fake.start();
    });

    test('cancel ends a request in flight', () async {
      fake.wsMode = 'stall';
      final cancel = AzureCancel();
      final f = failure(
        client().synthesize(['Hi'], voice: 'v', cancel: cancel),
      );
      await settle();
      cancel.cancel();
      final e = await f;
      expect(e.fallback, isFalse);
    });
  });

  group('SSML and billing', () {
    test('escapes the text and sets the pitch', () {
      final s = azureSsml(['a < b & "c" > \'d\''], voice: 'en-US-AvaNeural');
      expect(s, contains('a &lt; b &amp; &quot;c&quot; &gt; &apos;d&apos;'));
      expect(s, contains("xml:lang='en-US'"));
      expect(s, isNot(contains('prosody')));
      expect(
        azureSsml(['x'], voice: 'zh-CN-YunxiNeural', pitch: 1.1),
        contains("<prosody pitch='+10%'>x</prosody>"),
      );
      expect(
        azureSsml(['x'], voice: 'zh-CN-YunxiNeural', pitch: 0.8),
        contains("pitch='-20%'"),
      );
      expect(azureSsml(['a\u0001b'], voice: 'v'), contains('>ab<'));
    });

    test('counts what Azure bills', () {
      expect(
        billableCharacters(azureSsml(['Hello'], voice: 'en-US-AvaNeural')),
        5,
      );
      // an entity counts as written, a Han character twice, kana once
      expect(billableCharacters(azureSsml(['A&B'], voice: 'v')), 3 + 4);
      expect(billableCharacters(azureSsml(['云希の'], voice: 'v')), 5);
      expect(
        billableCharacters(azureSsml(['x'], voice: 'v', pitch: 1.1)),
        "<prosody pitch='+10%'>x</prosody>".length,
      );
      expect(billableCharacters(azureSsml(['😀'], voice: 'v')), 1);
      expect(
        billableCharacters(azureSsml(['a', 'b'], voice: 'v')),
        '<p>a</p><p>b</p>'.length,
      );
    });

    test('usage counts fetched audio per month and persists', () async {
      var now = DateTime.utc(2026, 12, 31, 23);
      final file = File('${tmp.path}/usage.json');
      final usage = AzureUsage(file, now: () => now);
      final c = client(usage: usage);
      await c.synthesize(['Hello world'], voice: 'en-US-AvaNeural');
      expect(await usage.charactersThisMonth(), 11);
      expect(await AzureUsage(file, now: () => now).charactersThisMonth(), 11);
      now = DateTime.utc(2027, 1, 1);
      expect(await usage.charactersThisMonth(), 0);
      await c.synthesize(['Hi'], voice: 'en-US-AvaNeural');
      expect(await usage.charactersThisMonth(), 2);
    });

    test('a failed request counts nothing', () async {
      final usage = AzureUsage(File('${tmp.path}/u.json'));
      await failure(
        client(key: 'bad', usage: usage).synthesize(['Hi'], voice: 'v'),
      );
      expect(await usage.charactersThisMonth(), 0);
    });
  });

  group('engine', () {
    late FakePlayer player;
    late List<List<String>> calls;
    Completer<void>? gate;
    late AzureCancel? lastCancel;
    var timed = true;

    /// Each paragraph's words are a tenth of a second apart, and paragraphs a
    /// second.
    AzureSpeechEngine engine() {
      calls = [];
      return AzureSpeechEngine(
        synthesize:
            (texts, {required voice, voices, pitch = 1.0, cancel}) async {
              calls.add(texts);
              lastCancel = cancel;
              if (gate != null) {
                await Future.any([gate!.future, cancel!.whenCancelled]);
              }
              if (cancel!.cancelled) {
                throw const SpeechEngineError('Cancelled.', fallback: false);
              }
              if (!timed && texts.length > 1) {
                throw const SpeechEngineError('no socket');
              }
              return AzureAudio(
                Uint8List.fromList(utf8.encode('audio:$texts')),
                !timed
                    ? null
                    : [
                        for (final (p, text) in texts.indexed)
                          for (final (i, word) in text.split(' ').indexed)
                            AzureWord(
                              Duration(milliseconds: p * 1000 + i * 100),
                              const Duration(milliseconds: 90),
                              word,
                            ),
                      ],
              );
            },
        player: player = FakePlayer(),
        cacheDir: Directory('${tmp.path}/cache'),
      );
    }

    setUp(() {
      gate = null;
      lastCancel = null;
      timed = true;
    });

    Future<bool> speak(
      AzureSpeechEngine e,
      String t, {
      int from = 0,
      String scope = '',
      double rate = 1,
      void Function(String word)? onWord,
    }) => e.speak(
      t,
      from: from,
      scope: scope,
      voice: 'en-US-AvaNeural',
      rate: rate,
      pitch: 1,
      onWord: (start, end) => onWord?.call(t.substring(start, end)),
    );

    /// Speaks [t] to the end of its file.
    Future<void> hear(
      AzureSpeechEngine e,
      String t, {
      String scope = '',
    }) async {
      final f = speak(e, t, scope: scope);
      await player.finish();
      expect(await f, isTrue);
    }

    void prepare(
      AzureSpeechEngine e,
      List<String> texts, {
      double rate = 1,
      String voice = 'en-US-AvaNeural',
    }) => e.prepare(
      [for (final t in texts) (text: t, scope: '', quoted: false)],
      voice: voice,
      rate: rate,
      pitch: 1,
    );

    /// Whether [count] texts have their audio on disk.
    Future<void> made(int count) => waitUntil(
      () =>
          Directory('${tmp.path}/cache').existsSync() &&
          Directory('${tmp.path}/cache')
                  .listSync(recursive: true)
                  .where((f) => f.path.endsWith('.json'))
                  .length ==
              count,
    );

    test('onWord maps words into the text given, escapes and all', () async {
      final e = engine();
      final got = <String>[];
      final f = speak(e, 'Tom & Jerry <say> hi', onWord: got.add);
      await player.playing();
      player.emit(0);
      await settle();
      player.emit(250);
      await settle();
      player.emit(10000);
      await settle();
      // '&' has no letters of its own; 'Tom' (0), 'Jerry' (200), '<say>' (300)
      // and 'hi' are the words, each given once as it is reached
      expect(got.first, 'Tom');
      await player.finish();
      expect(await f, isTrue);
      expect(got.last, 'hi');
      expect(got.toSet().length, got.length);
    });

    test('from a place inside, the audio starts at its word', () async {
      final e = engine();
      final got = <String>[];
      final f = speak(e, 'Tom & Jerry <say> hi', from: 6, onWord: got.add);
      await player.playing();
      expect(player.from, const Duration(milliseconds: 200));
      player.emit(200);
      await settle();
      expect(got, ['Jerry']);
      await player.finish();
      expect(await f, isTrue);
    });

    test('a second speak cuts the first, which completes false', () async {
      final e = engine();
      final a = speak(e, 'one two');
      await player.playing();
      final b = speak(e, 'three four');
      expect(await a, isFalse);
      await waitUntil(() => player.played.length == 2);
      await player.finish();
      expect(await b, isTrue);
    });

    test(
      'stop completes the speak false; pause and resume reach the player',
      () async {
        final e = engine();
        final a = speak(e, 'one two');
        await player.playing();
        expect(await e.pause(), isTrue);
        expect(player.paused, isTrue);
        await e.resume();
        expect(player.paused, isFalse);
        await e.stop();
        expect(await a, isFalse);
        expect(await e.pause(), isFalse);
      },
    );

    test('a pause before the audio is ready starts it held', () async {
      final e = engine();
      gate = Completer<void>();
      final a = speak(e, 'one two');
      await waitUntil(() => calls.isNotEmpty);
      expect(await e.pause(), isTrue);
      gate!.complete();
      await player.playing();
      expect(player.paused, isTrue);
      await e.resume();
      await player.finish();
      expect(await a, isTrue);
    });

    test('paused between two files, the last is not played again', () async {
      final e = engine();
      await hear(e, 'one');
      gate = Completer<void>();
      final f = speak(e, 'two');
      await waitUntil(() => calls.length == 2);
      expect(await e.pause(), isTrue);
      await e.resume();
      expect(player.resumed, 0);
      gate!.complete();
      await player.finish();
      expect(await f, isTrue);
      expect(player.paused, isFalse);
    });

    test('a request ends once another text is spoken', () async {
      final e = engine();
      gate = Completer<void>();
      final a = speak(e, 'one two');
      await waitUntil(() => calls.isNotEmpty);
      final cancel = lastCancel!;
      final b = speak(e, 'three');
      expect(await a, isFalse);
      await waitUntil(() => cancel.cancelled);
      gate!.complete();
      await player.finish();
      expect(await b, isTrue);
    });

    test('a text cut off and asked for again is requested once', () async {
      final e = engine();
      gate = Completer<void>();
      final a = speak(e, 'one two');
      await waitUntil(() => calls.isNotEmpty);
      await e.stop();
      final b = speak(e, 'one two');
      expect(await a, isFalse);
      gate!.complete();
      await player.finish();
      expect(await b, isTrue);
      expect(calls, hasLength(1));
    });

    test('a cache hit costs nothing, in the same scope', () async {
      final e = engine();
      await hear(e, 'one two', scope: 'book/1');
      await hear(e, 'one two', scope: 'book/1');
      expect(calls, [
        ['one two'],
      ]);
      expect(player.played.toSet().length, 1);
      // another chapter is another file
      await hear(e, 'one two', scope: 'book/2');
      expect(calls, hasLength(2));
    });

    test('retain deletes what other chapters left', () async {
      final e = engine();
      List<Object> kept() => Directory('${tmp.path}/cache').listSync();
      for (final scope in ['book/1', 'book/2', 'book/3', 'other/1']) {
        await hear(e, 'one two', scope: scope);
      }
      expect(kept(), hasLength(4));
      e.retain({'book/2', 'book/3'});
      await waitUntil(() => kept().length == 2);
      calls.clear();
      await hear(e, 'one two', scope: 'book/2');
      await hear(e, 'one two', scope: 'book/3');
      expect(calls, isEmpty);
      await hear(e, 'one two', scope: 'book/1');
      expect(calls, hasLength(1));
    });

    test('partial files are refetched, not played', () async {
      final e = engine();
      await hear(e, 'one two');
      final mp3 = File(player.played.single);
      // truncated audio
      mp3.writeAsBytesSync([1]);
      await hear(e, 'one two');
      expect(calls, hasLength(2));
      expect(mp3.lengthSync(), greaterThan(1));
      // audio without its meta, as a crash between the two writes leaves it
      File(mp3.path.replaceAll('.mp3', '.json')).deleteSync();
      await hear(e, 'one two');
      expect(calls, hasLength(3));
      expect(File('${mp3.path}.tmp').existsSync(), isFalse);
    });

    test('texts whose file iOS deleted are made again, together', () async {
      final e = engine();
      prepare(e, ['one', 'two', 'three']);
      await made(3);
      var f = speak(e, 'one');
      await player.playing();
      File(player.played.single).deleteSync();
      player.emit(920);
      expect(await f, isTrue);
      // The player has the file open, and would go on into the next text.
      f = speak(e, 'two');
      await waitUntil(() => calls.length == 2);
      expect(player.stops, 1);
      prepare(e, ['three', 'four']);
      expect(calls, [
        ['one', 'two', 'three'],
        ['two'],
        ['three', 'four'],
      ]);
      await player.finish();
      expect(await f, isTrue);
    });

    // Lines of dialogue, 49 letters each.
    final lines = [
      for (var i = 10; i < 30; i++) List.filled(10, 'ab$i').join(' '),
    ];

    test('short paragraphs are made together, well ahead', () async {
      final e = engine();
      final long = List.filled(200, 'long').join(' ');
      prepare(e, [...lines, long, 'the end']);
      // A short file first, as it is waited for: 20 seconds of speech.
      expect(calls.map((c) => c.length), [6]);
      // Less than that is left once the first is spoken.
      prepare(e, [...lines.skip(1), long, 'the end']);
      expect(calls.map((c) => c.length), [6, 14]);
      expect(calls.expand((c) => c), lines);
      await made(20);
      calls.clear();
      prepare(e, [...lines.skip(14), long, 'the end']);
      expect(calls, isEmpty);
      prepare(e, [...lines.skip(15), long, 'the end']);
      expect(calls, [
        [long],
      ]);
    });

    test('a faster voice has more made ahead', () async {
      final e = engine();
      prepare(e, lines);
      prepare(e, lines.sublist(1));
      await made(20);
      calls.clear();
      final left = [...lines.skip(12), 'the end'];
      prepare(e, left);
      expect(calls, isEmpty);
      prepare(e, left, rate: 2);
      expect(calls, [
        ['the end'],
      ]);
    });

    test('another chapter is a file of its own, in its directory', () async {
      final e = engine();
      e.prepare(
        [
          (text: 'the end', scope: 'book/1', quoted: false),
          (text: 'a new day', scope: 'book/2', quoted: false),
        ],
        voice: 'en-US-AvaNeural',
        rate: 1,
        pitch: 1,
      );
      expect(calls, [
        ['the end'],
        ['a new day'],
      ]);
      await made(2);
      e.retain({'book/2'});
      await made(1);
      await hear(e, 'a new day', scope: 'book/2');
      expect(calls, hasLength(2));
    });

    test('the voice goes on through a file without opening it again', () async {
      final e = engine();
      prepare(e, ['one two', 'three four', 'five']);
      final got = <String>[];
      var f = speak(e, 'one two', onWord: got.add);
      await player.playing();
      for (final ms in [0, 150, 910]) {
        player.emit(ms);
        await settle();
      }
      // The second paragraph starts just before its first word, at 1000.
      player.emit(920);
      expect(await f, isTrue);
      f = speak(e, 'three four', onWord: got.add);
      await settle();
      for (final ms in [1000, 1120]) {
        player.emit(ms);
        await settle();
      }
      expect(got, ['one', 'two', 'three', 'four']);
      expect(player.played, hasLength(1));
      expect(player.stops, 0);

      // Cut off and started again, it is opened at its place.
      await e.stop();
      expect(await f, isFalse);
      expect(player.stops, 1);
      f = speak(e, 'three four', from: 6);
      await player.playing();
      expect(player.from, const Duration(milliseconds: 1100));
      player.emit(1930);
      expect(await f, isTrue);
      f = speak(e, 'five');
      await settle();
      await player.finish();
      expect(await f, isTrue);
      expect(player.played, hasLength(2));
      expect(calls, hasLength(1));
    });

    test('a new speed opens the file again at the next paragraph', () async {
      final e = engine();
      prepare(e, ['one two', 'three four']);
      var f = speak(e, 'one two');
      await player.playing();
      player.emit(950);
      expect(await f, isTrue);
      f = speak(e, 'three four', rate: 2);
      await waitUntil(() => player.played.length == 2);
      expect(player.from, const Duration(milliseconds: 920));
      await player.finish();
      expect(await f, isTrue);
    });

    test('a paragraph out of turn is opened at its own place', () async {
      final e = engine();
      prepare(e, ['one two', 'three four', 'five']);
      var f = speak(e, 'one two');
      await player.playing();
      player.emit(2000);
      expect(await f, isTrue);
      f = speak(e, 'five');
      await waitUntil(() => player.played.length == 2);
      expect(player.stops, 1);
      expect(player.from, const Duration(milliseconds: 1920));
      await player.finish();
      expect(await f, isTrue);
    });

    test(
      'the next paragraph asked for early starts at its own place',
      () async {
        final e = engine();
        prepare(e, ['one two', 'three four']);
        final a = speak(e, 'one two');
        await player.playing();
        final b = speak(e, 'three four');
        expect(await a, isFalse);
        await waitUntil(() => player.played.length == 2);
        expect(player.from, const Duration(milliseconds: 920));
        await player.finish();
        expect(await b, isTrue);
      },
    );

    test('a paragraph of signs is passed over, and costs nothing', () async {
      final e = engine();
      prepare(e, ['* * *', '……']);
      expect(await speak(e, '* * *'), isTrue);
      expect(calls, isEmpty);
      expect(player.played, isEmpty);
    });

    test('another voice cancels what was on its way', () async {
      final e = engine();
      gate = Completer<void>();
      prepare(e, ['a', 'b']);
      final stale = lastCancel!;
      prepare(e, ['a', 'b'], voice: 'en-US-AndrewNeural');
      expect(stale.cancelled, isTrue);
      expect(calls, hasLength(2));
      gate!.complete();
      await made(2);
    });

    test('what is asked for ahead leaves the text spoken alone', () async {
      final e = engine();
      gate = Completer<void>();
      final f = speak(e, 'a');
      await waitUntil(() => calls.isNotEmpty);
      prepare(e, ['b'], voice: 'en-US-AndrewNeural');
      gate!.complete();
      await player.finish();
      expect(await f, isTrue);
    });

    test('speak joins a file on its way', () async {
      final e = engine();
      gate = Completer<void>();
      prepare(e, ['a', 'b']);
      final f = speak(e, 'b');
      await settle();
      gate!.complete();
      await player.finish();
      expect(await f, isTrue);
      expect(calls, [
        ['a', 'b'],
      ]);
    });

    test('without word timings each paragraph is made alone', () async {
      timed = false;
      final e = engine();
      prepare(e, ['one two', 'three', 'four']);
      await hear(e, 'one two');
      expect(calls, [
        ['one two', 'three', 'four'],
        ['one two'],
      ]);
      calls.clear();
      prepare(e, ['three', 'four']);
      expect(calls, [
        ['three'],
        ['four'],
      ]);
      // From a place inside, only the rest of it can be made.
      final f = speak(e, 'one two', from: 4);
      await player.finish();
      expect(await f, isTrue);
      expect(calls.last, ['two']);
    });

    test('a failed fetch throws and an unplayable file is dropped', () async {
      final e = AzureSpeechEngine(
        synthesize: (t, {required voice, voices, pitch = 1.0, cancel}) =>
            throw const SpeechEngineError('no network'),
        player: player = FakePlayer(),
        cacheDir: Directory('${tmp.path}/c2'),
      );
      final err = await failure(speak(e, 'hello'));
      expect(err.message, 'no network');

      final e2 = engine();
      player.failWith = const SpeechEngineError('bad file');
      await failure(speak(e2, 'one two'));
      player.failWith = null;
      await hear(e2, 'one two');
      expect(calls, hasLength(2));
    });
  });
}
