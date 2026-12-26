// Azure AI Speech with the user's own key; the WebSocket protocol is the one of
// Microsoft's Speech SDK for JavaScript.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/modules/lookup/lookup_http.dart' show goesInHeader;
import 'package:mangayomi/modules/read_aloud/speech_engine.dart';
import 'package:mangayomi/utils/constant.dart';

class AzureVoice {
  const AzureVoice({
    required this.name,
    required this.localName,
    required this.displayName,
    required this.locale,
    required this.voiceType,
  });

  factory AzureVoice.fromJson(Map<String, dynamic> j) => AzureVoice(
    name: j['ShortName'] as String,
    localName: (j['LocalName'] ?? j['DisplayName'] ?? '') as String,
    displayName: (j['DisplayName'] ?? j['LocalName'] ?? '') as String,
    locale: (j['Locale'] ?? '') as String,
    voiceType: (j['VoiceType'] ?? '') as String,
  );

  /// The ShortName, such as en-US-AvaMultilingualNeural: what SSML names.
  final String name;
  final String localName;
  final String displayName;
  final String locale;
  final String voiceType;
}

class AzureWord {
  const AzureWord(this.start, this.duration, this.text);

  final Duration start;
  final Duration duration;

  /// The word as the service spoke it, unescaped.
  final String text;
}

/// Synthesized audio (MP3) with its word timings, null when the path that
/// made it gives none (REST).
class AzureAudio {
  const AzureAudio(this.bytes, this.words);

  final Uint8List bytes;
  final List<AzureWord>? words;
}

class AzureCancel {
  final _listeners = <void Function()>[];
  final _done = Completer<void>();
  bool _cancelled = false;

  bool get cancelled => _cancelled;

  Future<void> get whenCancelled => _done.future;

  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    _done.complete();
    for (final l in _listeners) {
      l();
    }
    _listeners.clear();
  }

  void _onCancel(void Function() l) {
    if (_cancelled) {
      l();
    } else {
      _listeners.add(l);
    }
  }
}

const azureOutputFormat = 'audio-24khz-48kbitrate-mono-mp3';

final _xmlInvalid = RegExp('[\u0000-\u0008\u000B\u000C\u000E-\u001F]');

String xmlEscape(String s) => s
    .replaceAll(_xmlInvalid, '')
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;')
    .replaceAll("'", '&apos;');

/// The SSML for [texts], a paragraph each, in [voice] or each in its own of
/// [voices]; [pitch] 1.0 is the voice's own, and the rate is left to playback.
String azureSsml(
  List<String> texts, {
  required String voice,
  List<String>? voices,
  double pitch = 1.0,
}) {
  final lang = RegExp(r'^([A-Za-z]{2,3}-[A-Za-z0-9]+)-').firstMatch(voice);
  final pct = ((pitch - 1) * 100).round().clamp(-50, 100);
  String spoken(String name, List<String> own) {
    // A paragraph's pause would break a line of dialogue off its sentence.
    final body = own.length == 1
        ? xmlEscape(own.single)
        : [for (final t in own) '<p>${xmlEscape(t)}</p>'].join();
    final inner = pct == 0
        ? body
        : "<prosody pitch='${pct > 0 ? '+' : ''}$pct%'>$body</prosody>";
    return "<voice name='${xmlEscape(name)}'>$inner</voice>";
  }

  final said = StringBuffer();
  var from = 0;
  for (var i = 1; i <= texts.length; i++) {
    final name = voices?[from] ?? voice;
    if (i < texts.length && (voices?[i] ?? voice) == name) continue;
    said.write(spoken(name, texts.sublist(from, i)));
    from = i;
  }
  return "<speak version='1.0' xmlns='http://www.w3.org/2001/10/synthesis' "
      "xml:lang='${lang?.group(1) ?? 'en-US'}'>$said</speak>";
}

final _wrapTags = RegExp(r'</?(?:speak|voice)\b[^>]*>');
final _han = RegExp(r'\p{Script=Han}', unicode: true);

/// The characters Azure bills for [ssml]: all of it but the speak and voice
/// tags, a code point each, a Han character (kanji and hanja too) twice.
int billableCharacters(String ssml) {
  final s = ssml.replaceAll(_wrapTags, '');
  var n = 0;
  for (final r in s.runes) {
    n += _han.hasMatch(String.fromCharCode(r)) ? 2 : 1;
  }
  return n;
}

/// The characters fetched per calendar month (UTC), in a small JSON file.
class AzureUsage {
  AzureUsage(this.file, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final File file;
  final DateTime Function() _now;
  Map<String, int>? _counts;
  Future<void> _queue = Future.value();

  String get _month {
    final t = _now().toUtc();
    return '${t.year}-${t.month.toString().padLeft(2, '0')}';
  }

  Future<Map<String, int>> _load() async {
    if (_counts != null) return _counts!;
    var counts = <String, int>{};
    try {
      final j = jsonDecode(await file.readAsString());
      if (j is Map) {
        counts = {
          for (final e in j.entries)
            if (e.value is int) e.key as String: e.value as int,
        };
      }
    } catch (_) {}
    return _counts = counts;
  }

  Future<void> add(int characters) {
    if (characters <= 0) return _queue;
    return _queue = _queue.then((_) async {
      final counts = await _load();
      counts[_month] = (counts[_month] ?? 0) + characters;
      final keep = counts.keys.toList()..sort();
      for (final k in keep.take(max(0, keep.length - 3))) {
        counts.remove(k);
      }
      try {
        await file.parent.create(recursive: true);
        final tmp = File('${file.path}.tmp');
        await tmp.writeAsString(jsonEncode(counts), flush: true);
        await tmp.rename(file.path);
      } catch (_) {}
    });
  }

  Future<int> charactersThisMonth() async {
    await _queue;
    return (await _load())[_month] ?? 0;
  }
}

/// A failure of the WebSocket path that REST may still get around.
class _SocketFailure implements Exception {
  const _SocketFailure(this.message);
  final String message;
  @override
  String toString() => message;
}

/// HTTP 429: too many requests at once, or the service short of room.
class _Busy extends SpeechEngineError {
  const _Busy(super.message);
}

class AzureSpeechClient {
  AzureSpeechClient({
    required this.key,
    required this.region,
    this.usage,
    Uri? base,
    this.connectTimeout = const Duration(seconds: 6),
    this.idleTimeout = const Duration(seconds: 15),
    this.totalTimeout = const Duration(seconds: 60),
    this.retryAfter = const [
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
    ],
  }) : base = base ?? Uri.parse('https://$region.tts.speech.microsoft.com');

  final String key;
  final String region;
  final AzureUsage? usage;

  /// The service's address; a test points it at a local server.
  final Uri base;

  final Duration connectTimeout;

  /// The longest the service may stay silent mid-request.
  final Duration idleTimeout;
  final Duration totalTimeout;

  /// How long to wait before each new try while the service is busy.
  final List<Duration> retryAfter;

  /// Since the WebSocket failed where REST worked, as on a network that
  /// blocks it: REST alone is used for a while.
  final _blocked = Stopwatch();

  static const _agent = plainUserAgent;

  SpeechEngineError _http(int status, [String detail = '']) {
    final said = localizedMessage(
      (l10n) => switch (status) {
        401 => l10n.azure_fail_key,
        403 => l10n.azure_fail_refused,
        429 => l10n.azure_fail_limit,
        400 => l10n.azure_fail_voice,
        _ => l10n.azure_fail_other('HTTP $status'),
      },
    );
    final message = detail.isEmpty ? said : '$said ($detail)';
    return status == 429 ? _Busy(message) : SpeechEngineError(message);
  }

  static SpeechEngineError get _timedOut =>
      SpeechEngineError(localizedMessage((l10n) => l10n.azure_fail_timeout));

  SpeechEngineError _network(Object e) => switch (e) {
    TimeoutException() => _timedOut,
    SocketException() ||
    HandshakeException() ||
    TlsException() ||
    HttpException() ||
    WebSocketException() => SpeechEngineError(
      '${localizedMessage((l10n) => l10n.azure_fail_network)} '
      '(${e is SocketException ? e.message : e})',
    ),
    _ => SpeechEngineError(
      localizedMessage((l10n) => l10n.azure_fail_other('$e')),
    ),
  };

  Uri _url(String path, {bool socket = false}) => base.replace(
    scheme: socket ? (base.scheme == 'https' ? 'wss' : 'ws') : base.scheme,
    path: path,
  );

  Future<List<AzureVoice>> voices({AzureCancel? cancel}) async {
    if (!goesInHeader(key)) throw _http(401);
    final c = HttpClient()..connectionTimeout = connectTimeout;
    cancel?._onCancel(() => c.close(force: true));
    try {
      final req = await c
          .getUrl(_url('/cognitiveservices/voices/list'))
          .timeout(connectTimeout);
      req.headers.set('Ocp-Apim-Subscription-Key', key);
      req.headers.set(HttpHeaders.userAgentHeader, _agent);
      final res = await req.close().timeout(idleTimeout);
      final body = await _read(res);
      if (res.statusCode != 200) throw _http(res.statusCode, _said(body));
      final list = jsonDecode(utf8.decode(body)) as List;
      return [
        for (final v in list)
          if (v is Map<String, dynamic> && v['ShortName'] is String)
            AzureVoice.fromJson(v),
      ];
    } on SpeechEngineError {
      rethrow;
    } on FormatException {
      throw SpeechEngineError(localizedMessage((l10n) => l10n.azure_fail_list));
    } catch (e) {
      if (cancel?.cancelled ?? false) throw _cancelled;
      throw _network(e);
    } finally {
      c.close(force: true);
    }
  }

  static const _cancelled = SpeechEngineError('Cancelled.', fallback: false);

  /// What an error's [body] says, when it says it in JSON.
  static String _said(List<int> body) {
    try {
      final j = jsonDecode(utf8.decode(body));
      final e = j is Map ? j['error'] ?? j : null;
      return e is Map ? '${e['message'] ?? ''}' : '${e ?? ''}';
    } on FormatException {
      return '';
    }
  }

  Future<Uint8List> _read(HttpClientResponse res) async {
    final out = BytesBuilder(copy: false);
    await for (final chunk in res.timeout(idleTimeout)) {
      out.add(chunk);
    }
    return out.takeBytes();
  }

  /// Without word timings (REST alone) only a single text will do. The billable
  /// characters are counted once the audio is in.
  Future<AzureAudio> synthesize(
    List<String> texts, {
    required String voice,
    List<String>? voices,
    double pitch = 1.0,
    AzureCancel? cancel,
  }) async {
    if (!goesInHeader(key)) throw _http(401);
    final ssml = azureSsml(texts, voice: voice, voices: voices, pitch: pitch);
    for (var tries = 0; ; tries++) {
      try {
        final audio = await _make(ssml, cancel, timed: texts.length > 1);
        await usage?.add(billableCharacters(ssml));
        return audio;
      } on _Busy {
        if (tries == retryAfter.length) rethrow;
      }
      await Future.any([
        Future<void>.delayed(retryAfter[tries]),
        ?cancel?.whenCancelled,
      ]);
      if (cancel?.cancelled ?? false) throw _cancelled;
    }
  }

  Future<AzureAudio> _make(
    String ssml,
    AzureCancel? cancel, {
    required bool timed,
  }) async {
    Object? failure;
    if (!_blocked.isRunning || _blocked.elapsed > const Duration(minutes: 2)) {
      try {
        return await _viaSocket(ssml, cancel).timeout(totalTimeout);
      } on SpeechEngineError {
        rethrow;
      } catch (e) {
        if (cancel?.cancelled ?? false) throw _cancelled;
        failure = e;
      }
    }
    if (timed) throw _network(failure ?? 'no WebSocket');
    final audio = await _viaRest(
      ssml,
      cancel,
    ).timeout(totalTimeout, onTimeout: () => throw _timedOut);
    if (failure != null) {
      _blocked
        ..reset()
        ..start();
    }
    return audio;
  }

  static final _random = Random.secure();

  static String _id() => List.generate(
    16,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();

  static String _message(String path, String type, String id, String body) =>
      'X-Timestamp: ${DateTime.now().toUtc().toIso8601String()}\r\n'
      'Path: $path\r\n'
      'X-RequestId: $id\r\n'
      'Content-Type: $type\r\n'
      '\r\n$body';

  static Map<String, String> _headers(String block) => {
    for (final line in block.split('\r\n'))
      if (line.contains(':'))
        line.substring(0, line.indexOf(':')).trim().toLowerCase(): line
            .substring(line.indexOf(':') + 1)
            .trim(),
  };

  Future<AzureAudio> _viaSocket(String ssml, AzureCancel? cancel) async {
    final id = _id();
    WebSocket ws;
    try {
      ws = await WebSocket.connect(
        _url('/tts/cognitiveservices/websocket/v1', socket: true).toString(),
        headers: {
          'Ocp-Apim-Subscription-Key': key,
          'X-ConnectionId': id,
          'User-Agent': _agent,
        },
      ).timeout(connectTimeout);
    } on WebSocketException catch (e) {
      // dart:io does not give the status of a refused upgrade reliably; REST
      // says whether it was the key or the quota.
      throw _SocketFailure(e.message);
    }
    cancel?._onCancel(() => ws.close());

    final audio = BytesBuilder(copy: false);
    final words = <AzureWord>[];
    final done = Completer<void>();
    Timer? idle;
    void arm() {
      idle?.cancel();
      idle = Timer(idleTimeout, () {
        if (!done.isCompleted) done.completeError(TimeoutException('idle'));
      });
    }

    arm();
    final sub = ws.listen(
      (data) {
        arm();
        if (data is String) {
          final split = data.indexOf('\r\n\r\n');
          final h = _headers(split < 0 ? data : data.substring(0, split));
          final body = split < 0 ? '' : data.substring(split + 4);
          switch (h['path']) {
            case 'audio.metadata':
              words.addAll(_boundaries(body));
            case 'turn.end':
              if (!done.isCompleted) done.complete();
          }
        } else if (data is List<int>) {
          if (data.length < 2) return;
          final n = (data[0] << 8) | data[1];
          if (n + 2 > data.length) return;
          final h = _headers(utf8.decode(data.sublist(2, 2 + n)));
          if (h['path'] == 'audio' && data.length > 2 + n) {
            audio.add(data.sublist(2 + n));
          }
        }
      },
      onError: (Object e) {
        if (!done.isCompleted) done.completeError(e);
      },
      onDone: () {
        if (done.isCompleted) return;
        done.completeError(
          _SocketFailure('closed ${ws.closeCode} ${ws.closeReason ?? ''}'),
        );
      },
      cancelOnError: true,
    );
    try {
      ws.add(
        _message(
          'speech.config',
          'application/json',
          id,
          jsonEncode({
            'context': {
              'system': {
                'name': 'SpeechSDK',
                'version': '1.40.0',
                'build': 'Dart',
              },
            },
          }),
        ),
      );
      ws.add(
        _message(
          'synthesis.context',
          'application/json',
          id,
          jsonEncode({
            'synthesis': {
              'audio': {
                'metadataOptions': {
                  'bookmarkEnabled': false,
                  'wordBoundaryEnabled': 'true',
                  'punctuationBoundaryEnabled': false,
                  'sentenceBoundaryEnabled': 'false',
                  'sessionEndEnabled': true,
                  'visemeEnabled': false,
                },
                'outputFormat': azureOutputFormat,
              },
            },
          }),
        ),
      );
      ws.add(_message('ssml', 'application/ssml+xml', id, ssml));
      await done.future;
    } catch (e) {
      if (cancel?.cancelled ?? false) throw _cancelled;
      if (e is SpeechEngineError) rethrow;
      throw _SocketFailure('$e');
    } finally {
      idle?.cancel();
      await sub.cancel();
      ws.close();
    }
    if (audio.isEmpty) throw const _SocketFailure('no audio');
    return AzureAudio(audio.takeBytes(), words);
  }

  static Iterable<AzureWord> _boundaries(String body) sync* {
    Object? j;
    try {
      j = jsonDecode(body);
    } on FormatException {
      return;
    }
    final list = j is Map ? j['Metadata'] : null;
    if (list is! List) return;
    for (final m in list) {
      if (m is! Map || m['Type'] != 'WordBoundary') continue;
      final d = m['Data'];
      if (d is! Map) continue;
      final t = d['text'];
      final text = t is Map ? t['Text'] : t;
      final offset = d['Offset'];
      if (text is! String || offset is! num) continue;
      // Offsets and durations are in ticks of 100 ns.
      yield AzureWord(
        Duration(microseconds: offset ~/ 10),
        Duration(microseconds: ((d['Duration'] as num?) ?? 0) ~/ 10),
        text,
      );
    }
  }

  Future<AzureAudio> _viaRest(String ssml, AzureCancel? cancel) async {
    final c = HttpClient()..connectionTimeout = connectTimeout;
    cancel?._onCancel(() => c.close(force: true));
    try {
      final req = await c
          .postUrl(_url('/cognitiveservices/v1'))
          .timeout(connectTimeout);
      req.headers
        ..set('Ocp-Apim-Subscription-Key', key)
        ..set(HttpHeaders.contentTypeHeader, 'application/ssml+xml')
        ..set('X-Microsoft-OutputFormat', azureOutputFormat)
        ..set(HttpHeaders.userAgentHeader, _agent);
      req.add(utf8.encode(ssml));
      final res = await req.close().timeout(idleTimeout);
      final body = await _read(res);
      if (res.statusCode != 200) throw _http(res.statusCode, _said(body));
      if (body.isEmpty) {
        throw SpeechEngineError(
          localizedMessage((l10n) => l10n.azure_fail_no_audio),
        );
      }
      return AzureAudio(body, null);
    } on SpeechEngineError {
      rethrow;
    } catch (e) {
      if (cancel?.cancelled ?? false) throw _cancelled;
      throw _network(e);
    } finally {
      c.close(force: true);
    }
  }
}
