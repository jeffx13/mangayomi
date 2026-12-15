import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/tts/azure_speech.dart';
import 'package:mangayomi/modules/novel/tts/azure_speech_engine.dart';
import 'package:mangayomi/modules/novel/tts/speech_engine.dart';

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
      if (restStatus == 200) res.add([9, 9, 9]);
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
  Future<void> playing() => until(() => _done?.isCompleted == false);

  /// Ends the file playing, or the next to.
  Future<void> finish() async {
    await playing();
    _done!.complete(true);
  }

  @override
  Future<void> pause() async => paused = true;
  @override
  Future<void> resume() async => paused = false;
  @override
  Future<void> stop() async {
    stops++;
    if (_done != null && !_done!.isCompleted) _done!.complete(false);
  }

  @override
  Future<void> dispose() async {}
}

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 30));

Future<void> until(bool Function() ready) async {
  for (var i = 0; !ready(); i++) {
    if (i == 1000) throw TimeoutException('waited in vain');
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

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

  AzureSpeechClient client({String key = 'good', AzureUsage? usage}) =>
      AzureSpeechClient(
        key: key,
        region: 'test',
        base: fake.base,
        usage: usage,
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
    test('parse names, locales and secondary locales', () async {
      final v = await client().voices();
      expect(v.map((x) => x.name), [
        'en-US-AvaMultilingualNeural',
        'zh-CN-YunxiNeural',
      ]);
      expect(v[0].secondaryLocales, ['de-DE', 'zh-CN']);
      expect(v[0].gender, 'Female');
      expect(v[0].voiceType, 'Neural');
      expect(v[1].localName, '云希');
      expect(v[1].displayName, 'Yunxi');
    });

    test('a bad key says to check the key', () async {
      final e = await failure(client(key: 'bad').voices());
      expect(e.message, contains('key'));
      expect(e.fallback, isTrue);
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
      final a = await client().synthesize(
        'Hello world',
        voice: 'en-US-AvaNeural',
      );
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
      final a = await client().synthesize('Hi & bye', voice: 'en-US-AvaNeural');
      expect(a.bytes, [9, 9, 9]);
      expect(a.words, isNull);
      expect(fake.restFormat, 'audio-24khz-48kbitrate-mono-mp3');
      expect(fake.restBody, contains('Hi &amp; bye'));
    });

    test('a silent socket times out, then REST answers', () async {
      fake.wsMode = 'stall';
      final a = await client().synthesize('Hi', voice: 'en-US-AvaNeural');
      expect(a.words, isNull);
      expect(fake.restCalls, 1);
    });

    test('a bad key is reported as the key', () async {
      final e = await failure(client(key: 'bad').synthesize('Hi', voice: 'v'));
      expect(e.message, contains('key'));
      expect(e.fallback, isTrue);
    });

    test(
      'a refused socket and a spent quota is reported as the quota',
      () async {
        fake.wsMode = 'quota';
        fake.restStatus = 429;
        final e = await failure(client().synthesize('Hi', voice: 'v'));
        expect(e.message, contains('quota'));
      },
    );

    test('REST errors map to messages', () async {
      fake.wsMode = 'broken';
      fake.restStatus = 429;
      var e = await failure(client().synthesize('Hi', voice: 'v'));
      expect(e.message, contains('quota'));
      fake.restStatus = 400;
      e = await failure(client().synthesize('Hi', voice: 'v'));
      expect(e.message, contains('voice'));
      fake.restStatus = 503;
      e = await failure(client().synthesize('Hi', voice: 'v'));
      expect(e.message, contains('503'));
      expect(e.fallback, isTrue);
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
      final e = await failure(c.synthesize('Hi', voice: 'v'));
      expect(e.fallback, isTrue);
      fake = FakeAzure();
      await fake.start();
    });

    test('cancel ends a request in flight', () async {
      fake.wsMode = 'stall';
      final cancel = AzureCancel();
      final f = failure(client().synthesize('Hi', voice: 'v', cancel: cancel));
      await settle();
      cancel.cancel();
      final e = await f;
      expect(e.fallback, isFalse);
    });
  });

  group('SSML and billing', () {
    test('escapes the text and sets the pitch', () {
      final s = azureSsml('a < b & "c" > \'d\'', voice: 'en-US-AvaNeural');
      expect(s, contains('a &lt; b &amp; &quot;c&quot; &gt; &apos;d&apos;'));
      expect(s, contains("xml:lang='en-US'"));
      expect(s, isNot(contains('prosody')));
      expect(
        azureSsml('x', voice: 'zh-CN-YunxiNeural', pitch: 1.1),
        contains("<prosody pitch='+10%'>x</prosody>"),
      );
      expect(
        azureSsml('x', voice: 'zh-CN-YunxiNeural', pitch: 0.8),
        contains("pitch='-20%'"),
      );
      expect(azureSsml('a\u0001b', voice: 'v'), contains('>ab<'));
    });

    test('counts what Azure bills', () {
      expect(
        billableCharacters(azureSsml('Hello', voice: 'en-US-AvaNeural')),
        5,
      );
      // an entity counts as written, a Han character twice, kana once
      expect(billableCharacters(azureSsml('A&B', voice: 'v')), 3 + 4);
      expect(billableCharacters(azureSsml('云希の', voice: 'v')), 5);
      expect(
        billableCharacters(azureSsml('x', voice: 'v', pitch: 1.1)),
        "<prosody pitch='+10%'>x</prosody>".length,
      );
      expect(billableCharacters(azureSsml('😀', voice: 'v')), 1);
    });

    test('usage counts fetched audio per month and persists', () async {
      var now = DateTime.utc(2026, 12, 31, 23);
      final file = File('${tmp.path}/usage.json');
      final usage = AzureUsage(file, now: () => now);
      final c = client(usage: usage);
      await c.synthesize('Hello world', voice: 'en-US-AvaNeural');
      expect(await usage.charactersThisMonth(), 11);
      expect(await AzureUsage(file, now: () => now).charactersThisMonth(), 11);
      now = DateTime.utc(2027, 1, 1);
      expect(await usage.charactersThisMonth(), 0);
      await c.synthesize('Hi', voice: 'en-US-AvaNeural');
      expect(await usage.charactersThisMonth(), 2);
    });

    test('a failed request counts nothing', () async {
      final usage = AzureUsage(File('${tmp.path}/u.json'));
      await failure(
        client(key: 'bad', usage: usage).synthesize('Hi', voice: 'v'),
      );
      expect(await usage.charactersThisMonth(), 0);
    });
  });

  group('engine', () {
    late FakePlayer player;
    late List<String> calls;
    Completer<void>? gate;
    late AzureCancel? lastCancel;

    AzureSpeechEngine engine({int lookahead = 3, int concurrency = 2}) {
      calls = [];
      return AzureSpeechEngine(
        synthesize: (text, {required voice, pitch = 1.0, cancel}) async {
          calls.add(text);
          lastCancel = cancel;
          if (gate != null) {
            await Future.any([gate!.future, cancel!.whenCancelled]);
          }
          if (cancel!.cancelled) {
            throw const SpeechEngineError('Cancelled.', fallback: false);
          }
          return AzureAudio(Uint8List.fromList(utf8.encode('audio:$text')), [
            for (var i = 0; i < text.split(' ').length; i++)
              AzureWord(
                Duration(milliseconds: i * 100),
                const Duration(milliseconds: 90),
                text.split(' ')[i],
              ),
          ]);
        },
        player: player = FakePlayer(),
        cacheDir: Directory('${tmp.path}/cache'),
        lookahead: lookahead,
        concurrency: concurrency,
      );
    }

    setUp(() {
      gate = null;
      lastCancel = null;
    });

    Future<bool> speak(
      AzureSpeechEngine e,
      String t, [
      void Function(int, int)? w,
    ]) => e.speak(t, voice: 'en-US-AvaNeural', rate: 1, pitch: 1, onWord: w);

    test('onWord maps words into the text given, escapes and all', () async {
      final e = engine();
      const text = 'Tom & Jerry <say> hi';
      final got = <String>[];
      final f = speak(e, text, (s, en) => got.add(text.substring(s, en)));
      await player.playing();
      player.emit(0);
      await settle();
      player.emit(250);
      await settle();
      player.emit(10000);
      await settle();
      // '&' and '<say>' have no letters of their own; 'Tom' (0), 'Jerry' (200)
      // and 'hi' are the words, each given once as it is reached
      expect(got.first, 'Tom');
      await player.finish();
      expect(await f, isTrue);
      expect(got.last, 'hi');
      expect(got.toSet().length, got.length);
    });

    test('from a place inside, the audio starts at its word', () async {
      final e = engine();
      const text = 'Tom & Jerry <say> hi';
      final got = <String>[];
      final f = e.speak(
        text,
        from: 6,
        voice: 'en-US-AvaNeural',
        rate: 1,
        pitch: 1,
        onWord: (s, en) => got.add(text.substring(s, en)),
      );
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
      await until(() => calls.isNotEmpty);
      expect(await e.pause(), isTrue);
      gate!.complete();
      await player.playing();
      expect(player.paused, isTrue);
      await e.resume();
      await player.finish();
      expect(await a, isTrue);
    });

    test('a speak cut while fetching stops the fetch', () async {
      final e = engine();
      gate = Completer<void>();
      final a = speak(e, 'one two');
      await until(() => calls.isNotEmpty);
      final cancel = lastCancel!;
      final b = speak(e, 'three');
      expect(await a, isFalse);
      expect(cancel.cancelled, isTrue);
      gate!.complete();
      await player.finish();
      expect(await b, isTrue);
    });

    test('a cache hit costs nothing, in the same scope', () async {
      final e = engine();
      e.cacheScope('book', 1);
      var f = speak(e, 'one two');
      await player.finish();
      await f;
      f = speak(e, 'one two');
      await player.finish();
      await f;
      expect(calls, ['one two']);
      expect(player.played.toSet().length, 1);
      // another chapter is another file
      e.cacheScope('book', 2);
      f = speak(e, 'one two');
      await player.finish();
      await f;
      expect(calls.length, 2);
    });

    test('retain deletes the other sections of the book only', () async {
      final e = engine();
      for (final (b, s) in [
        ('book', 1),
        ('book', 2),
        ('book', 3),
        ('other', 1),
      ]) {
        e.cacheScope(b, s);
        final f = speak(e, 'x $s');
        await player.finish();
        await f;
      }
      await e.retain('book', {2, 3});
      e.cacheScope('book', 1);
      var f = speak(e, 'x 1');
      await player.finish();
      await f;
      expect(calls.where((c) => c == 'x 1').length, 3);
      for (final (b, s) in [('book', 2), ('book', 3), ('other', 1)]) {
        e.cacheScope(b, s);
        f = speak(e, 'x $s');
        await player.finish();
        await f;
      }
      expect(calls.where((c) => c == 'x 2' || c == 'x 3').length, 2);
      expect(calls.where((c) => c == 'x 1').length, 3);
    });

    test('partial files are refetched, not played', () async {
      final e = engine();
      var f = speak(e, 'one two');
      await settle();
      final mp3 = File(player.played.single);
      await player.finish();
      await f;
      // truncated audio
      mp3.writeAsBytesSync([1]);
      f = speak(e, 'one two');
      await player.finish();
      await f;
      expect(calls.length, 2);
      expect(mp3.lengthSync(), greaterThan(1));
      // audio without its meta, as a crash between the two writes leaves it
      File(mp3.path.replaceAll('.mp3', '.json')).deleteSync();
      f = speak(e, 'one two');
      await player.finish();
      await f;
      expect(calls.length, 3);
      expect(File('${mp3.path}.tmp').existsSync(), isFalse);
    });

    test('prepare makes the next texts ahead, two at a time', () async {
      final e = engine();
      gate = Completer<void>();
      e.prepare(
        ['a', 'b', 'c', 'd'],
        voice: 'en-US-AvaNeural',
        rate: 1,
        pitch: 1,
      );
      await until(() => calls.length == 2);
      await settle();
      expect(calls, ['a', 'b']);
      gate!.complete();
      await until(() => calls.length == 3);
      expect(calls, ['a', 'b', 'c']);
      // spoken from the made audio
      final f = speak(e, 'a');
      await player.finish();
      await f;
      expect(calls.where((c) => c == 'a').length, 1);
    });

    test('a new prepare or another voice cancels stale fetches', () async {
      final e = engine();
      gate = Completer<void>();
      e.prepare(['a', 'b'], voice: 'en-US-AvaNeural', rate: 1, pitch: 1);
      await until(() => calls.length == 2);
      final stale = lastCancel!;
      e.prepare(['x'], voice: 'en-US-AndrewNeural', rate: 1, pitch: 1);
      await until(() => calls.last == 'x');
      expect(stale.cancelled, isTrue);
      gate!.complete();
    });

    test('speak joins a prefetch in flight', () async {
      final e = engine();
      gate = Completer<void>();
      e.prepare(['a'], voice: 'en-US-AvaNeural', rate: 1, pitch: 1);
      await until(() => calls.isNotEmpty);
      final f = speak(e, 'a');
      await settle();
      gate!.complete();
      await player.finish();
      expect(await f, isTrue);
      expect(calls, ['a']);
    });

    test('a failed fetch throws and an unplayable file is dropped', () async {
      final e = AzureSpeechEngine(
        synthesize: (t, {required voice, pitch = 1.0, cancel}) =>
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
      final f = speak(e2, 'one two');
      await player.finish();
      await f;
      expect(calls.length, 2);
    });
  });
}
