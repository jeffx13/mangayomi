import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/download_manager/video_choice.dart'
    show isHlsUrl;
import 'package:mangayomi/services/download_manager/m3u8/m3u8_playlist.dart';
import 'package:mangayomi/services/http/hls_ads.dart';
import 'package:mangayomi/services/http/hls_playlist.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/part_headers.dart';
import 'package:mangayomi/services/http/response_url.dart';

class HlsProxyService {
  /// A proxy of its own on [_address], for a device on the network to load
  /// from, until [stop].
  HlsProxyService.at(this._address);

  static final HlsProxyService instance = HlsProxyService.at(
    InternetAddress.loopbackIPv4,
  );

  static const _maxSessions = 32;
  static const _sessionLifetime = Duration(hours: 4);
  static const _maxPlaylistBytes = 4 * 1024 * 1024;

  final InternetAddress _address;
  final _client = http.Client();

  /// With DNS-over-HTTPS on, the app's `dart:io` client resolves by it; the
  /// native one would not tell where a redirect ended.
  http.Client get _upstream {
    final doh = MClient.dohProvider;
    return doh == null
        ? _client
        : MClient.httpClient(
            reqcopyWith: {'useDartHttpClient': true},
            dnsSettings: MClient.dnsOf(doh),
          );
  }

  final _random = Random.secure();
  final _sessions = <String, _HlsProxySession>{};
  HttpServer? _server;
  Future<HttpServer>? _startingServer;

  /// Where it listens, which every address given out names.
  int? _port;

  /// How long a player waits for the look before it opens a stream as it is.
  static const _patience = Duration(seconds: 1);

  /// What was found in the streams looked at, for as long as links last.
  final _looked = <String, ({DateTime at, Future<bool> ads})>{};
  final _withAds = <String>{};

  /// Whether the stream at [url] is worth a look: a playlist from elsewhere,
  /// with ads to be left out.
  bool looksForAds(String url) {
    if (!(settingsRepository.currentOrNull?.skipStreamAds ?? true)) {
      return false;
    }
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.isScheme('http') || uri.isScheme('https')) &&
        uri.host != 'localhost' &&
        !uri.host.startsWith('127.') &&
        isHlsUrl(url);
  }

  /// Whether a look has found ads in the stream at [url].
  bool foundAds(String url) => looksForAds(url) && _withAds.contains(url);

  /// Looks once at the playlist at [url]. A look that takes too long answers
  /// no and goes on, so that the next one knows.
  Future<bool> hasAds(String url, Map<String, String>? headers) {
    final now = DateTime.now();
    _looked.removeWhere(
      (_, look) => now.difference(look.at) > const Duration(minutes: 10),
    );
    final key = '$url\n$headers';
    final look = _looked[key] ??= (
      at: now,
      ads: _look(Uri.parse(url), headers ?? const {}).then(
        (ads) {
          ads ? _withAds.add(url) : _withAds.remove(url);
          return ads;
        },
        onError: (Object _) {
          _looked.remove(key);
          return false;
        },
      ),
    );
    return look.ads.timeout(_patience, onTimeout: () => false);
  }

  Future<bool> _look(Uri url, Map<String, String> headers) async {
    Future<(Uri, String)> read(Uri address) async {
      final request = http.Request('GET', address);
      request.headers.addAll(partHeaders(headers, address, video: url));
      const patience = Duration(seconds: 6);
      final response = await _upstream.send(request).timeout(patience);
      if (response.statusCode != 200) throw StateError('No playlist');
      final bytes = await _readLimited(
        response.stream,
        _maxPlaylistBytes,
      ).timeout(patience);
      return (responseUrl(response), utf8.decode(bytes, allowMalformed: true));
    }

    var (base, body) = await read(url);
    var separate = false;
    if (m3u8Variants('$base', body).firstOrNull case final variant?) {
      separate = hasSeparateSound(body);
      (base, body) = await read(Uri.parse(variant.url));
    }
    final cleaned = await withoutHlsAds(
      body,
      base,
      head: separate ? null : (segment) => _head(headers, url, segment),
    );
    return cleaned != body;
  }

  /// The stream at [upstreamUrl]; [subtitles] are added to a playlist.
  Future<String> createUrl(
    String upstreamUrl,
    Map<String, String> headers, {
    ContentType? contentType,
    List<(String, String)> subtitles = const [],
    int? shownSubtitle,
  }) async {
    final upstream = _validatedUpstream(upstreamUrl);
    final (server, token) = await _newSession(
      _HlsProxySession(
        Map.unmodifiable(headers),
        upstream,
        contentType: contentType,
        subtitles: subtitles,
        shownSubtitle: shownSubtitle,
      ),
    );
    return _buildUrl(
      server,
      token,
      upstream,
      contentType == null
          ? HlsProxyResourceType.playlist
          : HlsProxyResourceType.fmp4,
    );
  }

  /// A file of this device, which may be asked for in parts.
  Future<String> createFileUrl(File file, ContentType contentType) =>
      _createLocalUrl(
        // Some players go by the ending.
        'file.${switch (contentType.subType) {
          'mp2t' => 'ts',
          'x-matroska' => 'mkv',
          final other => other,
        }}',
        (request) => _sendFile(request, file, contentType),
      );

  /// A text made by [body] when it is asked for.
  Future<String> createTextUrl(
    String name,
    ContentType contentType,
    Future<String> Function() body,
  ) => _createLocalUrl(name, (request) async {
    final bytes = utf8.encode(await body());
    request.response
      ..headers.contentType = contentType
      ..contentLength = bytes.length;
    if (request.method != 'HEAD') request.response.add(bytes);
    await request.response.close();
  });

  Future<String> _createLocalUrl(
    String name,
    Future<void> Function(HttpRequest) serve,
  ) async {
    final (server, token) = await _newSession(
      _HlsProxySession(const {}, null, serve: serve),
    );
    return Uri(
      scheme: 'http',
      host: _address.address,
      port: server.port,
      pathSegments: [token, name],
    ).toString();
  }

  Future<(HttpServer, String)> _newSession(_HlsProxySession session) async {
    final server = await _ensureServer();
    _removeExpiredSessions();

    // One on the network ends with its casting, and all it gave out must last.
    while (_address.isLoopback && _sessions.length >= _maxSessions) {
      _sessions.remove(_sessions.entries.first.key);
    }

    final token = _createToken();
    _sessions[token] = session;
    return (server, token);
  }

  /// Ends the server, cutting off what it is sending.
  Future<void> stop() async {
    _sessions.clear();
    final server = _server ?? await _startingServer;
    _server = null;
    _client.close();
    await server?.close(force: true);
  }

  static Future<void> _sendFile(
    HttpRequest request,
    File file,
    ContentType contentType,
  ) async {
    final response = request.response;
    if (!await file.exists()) {
      response.statusCode = HttpStatus.notFound;
      return response.close();
    }
    final length = await file.length();
    var start = 0, end = length - 1;
    final range = RegExp(r'^bytes=(\d*)-(\d*)$')
        .firstMatch(request.headers.value(HttpHeaders.rangeHeader) ?? '');
    if (range != null) {
      final from = int.tryParse(range[1]!), to = int.tryParse(range[2]!);
      if (from != null) {
        start = from;
        if (to != null && to < end) end = to;
      } else if (to != null) {
        start = max(0, length - to);
      }
      if (start > end) {
        response
          ..statusCode = HttpStatus.requestedRangeNotSatisfiable
          ..headers.set(HttpHeaders.contentRangeHeader, 'bytes */$length');
        return response.close();
      }
      response
        ..statusCode = HttpStatus.partialContent
        ..headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $start-$end/$length',
        );
    }
    response
      ..headers.contentType = contentType
      ..headers.set(HttpHeaders.acceptRangesHeader, 'bytes')
      ..contentLength = end - start + 1;
    if (request.method != 'HEAD') {
      await response.addStream(file.openRead(start, end + 1));
    }
    await response.close();
  }

  Future<HttpServer> _ensureServer() {
    final existing = _server;
    if (existing != null) return Future.value(existing);
    final starting = _startingServer;
    if (starting != null) return starting;

    final future = _bindServer();
    _startingServer = future;
    unawaited(
      future.then<void>(
        (_) {
          if (identical(_startingServer, future)) _startingServer = null;
        },
        onError: (Object _, StackTrace _) {
          if (identical(_startingServer, future)) _startingServer = null;
        },
      ),
    );
    return future;
  }

  Future<HttpServer> _bindServer() async {
    final server = await HttpServer.bind(_address, _port ?? 0);
    _server = server;
    _port = server.port;
    unawaited(
      server
          .forEach(_handleRequest)
          .catchError((Object _) {})
          .whenComplete(() => _ended(server)),
    );
    return server;
  }

  /// iOS can take the socket of an app it had suspended: the same port is
  /// bound again, for the addresses given out.
  Future<void> _ended(HttpServer server) async {
    if (!identical(_server, server)) return;
    _server = null;
    try {
      await _ensureServer();
    } on SocketException {
      _port = null; // gone: a new one for the next video
    }
  }

  /// Ends the listening as iOS does.
  @visibleForTesting
  Future<void> debugCutOff() async => _server?.close(force: true);

  Future<void> _handleRequest(HttpRequest request) async {
    try {
      // A TV's player is a web page of another origin.
      if (!_address.isLoopback) {
        request.response.headers
          ..set('access-control-allow-origin', '*')
          ..set('access-control-allow-headers', 'content-type, range')
          ..set(
            'access-control-expose-headers',
            'content-length, content-range, accept-ranges',
          );
        if (request.method == 'OPTIONS') {
          request.response.statusCode = HttpStatus.noContent;
          await request.response.close();
          return;
        }
      }
      if (request.method != 'GET' && request.method != 'HEAD') {
        request.response.statusCode = HttpStatus.methodNotAllowed;
        request.response.headers.set(HttpHeaders.allowHeader, 'GET, HEAD');
        await request.response.close();
        return;
      }

      final segments = request.uri.pathSegments;
      final token = segments.isEmpty ? '' : segments.first;
      final session = _sessions[token];
      if (session == null || session.isExpired) {
        _sessions.remove(token);
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }
      session.touch();
      // To the end of the line for making room.
      _sessions
        ..remove(token)
        ..[token] = session;
      if (session.serve case final serve?) return await serve(request);

      final encodedTarget = request.uri.queryParameters['url'];
      // A playlist given as text is not named in its address.
      final upstream = encodedTarget != null
          ? _validatedUpstream(
              utf8.decode(base64Url.decode(base64Url.normalize(encodedTarget))),
            )
          : session.top?.scheme == 'data'
          ? session.top!
          : throw const FormatException('Missing URL');
      // Over a network the token can be overheard: it opens only what this
      // proxy named itself.
      if (!_address.isLoopback &&
          !session.offered.contains(upstream.toString())) {
        request.response.statusCode = HttpStatus.notFound;
        await request.response.close();
        return;
      }

      if (upstream.scheme == 'data') {
        final body = upstream.data!.contentAsString(encoding: utf8);
        await _sendPlaylist(request, session, token, upstream, upstream, body);
        return;
      }

      final upstreamRequest = http.Request(request.method, upstream);
      upstreamRequest.headers.addAll(
        partHeaders(session.headers, upstream, video: session.top!),
      );
      upstreamRequest.headers[HttpHeaders.acceptEncodingHeader] = 'identity';
      final range = request.headers.value(HttpHeaders.rangeHeader);
      if (range != null) {
        upstreamRequest.headers[HttpHeaders.rangeHeader] = range;
      }

      final upstreamResponse = await _upstream.send(upstreamRequest);
      request.response.statusCode = upstreamResponse.statusCode;
      _copyHeaders(upstreamResponse.headers, request.response.headers);

      final isPlaylist = segments.length >= 2 && segments[1].endsWith('.m3u8');
      if (request.method == 'HEAD') {
        request.response.headers.contentType = isPlaylist
            ? ContentType('application', 'vnd.apple.mpegurl', charset: 'utf-8')
            : session.contentType ??
                  _contentTypeForPath(segments.length >= 2 ? segments[1] : '');
        if (!isPlaylist && upstreamResponse.contentLength != null) {
          request.response.contentLength = upstreamResponse.contentLength!;
        }
        await request.response.close();
        return;
      }

      if (isPlaylist &&
          upstreamResponse.statusCode >= 200 &&
          upstreamResponse.statusCode < 300) {
        final bytes = await _readLimited(
          upstreamResponse.stream,
          _maxPlaylistBytes,
        );
        await _sendPlaylist(
          request,
          session,
          token,
          upstream,
          responseUrl(upstreamResponse),
          utf8.decode(bytes, allowMalformed: true),
        );
        return;
      } else {
        request.response.headers.contentType =
            session.contentType ??
            _contentTypeForPath(segments.length >= 2 ? segments[1] : '');
        if (upstreamResponse.contentLength != null) {
          request.response.contentLength = upstreamResponse.contentLength!;
        }
        await request.response.addStream(upstreamResponse.stream);
      }
      await request.response.close();
    } on FormatException {
      await _sendBadGateway(request.response);
    } on StateError {
      await _sendBadGateway(request.response);
    } on http.ClientException {
      await _sendBadGateway(request.response);
    } on SocketException {
      await _sendBadGateway(request.response);
    } catch (_) {
      // Such as a player that hung up halfway, or an upstream that timed out.
      await _sendBadGateway(request.response);
    }
  }

  /// Sends the playlist [body], read from [base], with its addresses pointing
  /// here.
  Future<void> _sendPlaylist(
    HttpRequest request,
    _HlsProxySession session,
    String token,
    Uri upstream,
    Uri base,
    String body,
  ) async {
    if (hasSeparateSound(body)) session.separateSound = true;
    // A live one changes with every ask, and has no end to judge by.
    if ((settingsRepository.currentOrNull?.skipStreamAds ?? true) &&
        body.contains('#EXT-X-ENDLIST')) {
      // Kept: a player asks again, and the judging costs requests.
      body = await (session.cleaned[(base, body)] ??= withoutHlsAds(
        body,
        base,
        head: session.separateSound
            ? null
            : (segment) => _head(session.headers, session.top!, segment),
      ));
    }
    var rewritten = rewriteHlsPlaylist(
      body,
      base,
      (target, type) => _buildUrl(_server!, token, target, type),
    );
    if (session.subtitles.isNotEmpty &&
        upstream == session.top &&
        !request.uri.queryParameters.containsKey('inner')) {
      final self = Uri.parse(
        _buildUrl(_server!, token, upstream, HlsProxyResourceType.playlist),
      );
      rewritten = addHlsSubtitles(
        rewritten,
        '${self.replace(queryParameters: {...self.queryParameters, 'inner': '1'})}',
        session.subtitles,
        session.shownSubtitle,
      );
    }
    final output = utf8.encode(rewritten);
    request.response.headers
      ..removeAll(HttpHeaders.contentEncodingHeader)
      ..contentType = ContentType(
        'application',
        'vnd.apple.mpegurl',
        charset: 'utf-8',
      )
      ..contentLength = output.length;
    if (request.method != 'HEAD') request.response.add(output);
    await request.response.close();
  }

  /// The first bytes of a segment, asked as the player would.
  Future<List<int>?> _head(
    Map<String, String> headers,
    Uri video,
    Uri segment,
  ) async {
    final request = http.Request('GET', segment);
    request.headers.addAll(partHeaders(headers, segment, video: video));
    return hlsSegmentHead(_upstream, request);
  }

  String _buildUrl(
    HttpServer server,
    String token,
    Uri upstream,
    HlsProxyResourceType type,
  ) {
    if (!_address.isLoopback) {
      _sessions[token]?.offered.add(upstream.toString());
    }
    final text = upstream.scheme == 'data' && upstream == _sessions[token]?.top;
    final encoded = base64UrlEncode(utf8.encode(upstream.toString()))
        .replaceAll('=', '');
    return Uri(
      scheme: 'http',
      host: _address.address,
      port: server.port,
      pathSegments: [token, _fileNameFor(type)],
      queryParameters: text ? null : {'url': encoded},
    ).toString();
  }

  Uri _validatedUpstream(String value) {
    final uri = Uri.parse(value);
    if (uri.scheme != 'data' &&
        (!uri.hasAuthority ||
            (uri.scheme != 'http' && uri.scheme != 'https'))) {
      throw const FormatException('Only HTTP(S) URLs can be proxied');
    }
    return uri;
  }

  String _createToken() {
    final bytes = Uint8List.fromList(
      List<int>.generate(32, (_) => _random.nextInt(256)),
    );
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  void _removeExpiredSessions() {
    _sessions.removeWhere((_, session) => session.isExpired);
  }

  static void _copyHeaders(
    Map<String, String> upstream,
    HttpHeaders downstream,
  ) {
    const skipped = {
      HttpHeaders.connectionHeader,
      HttpHeaders.contentEncodingHeader,
      HttpHeaders.contentLengthHeader,
      HttpHeaders.contentTypeHeader,
      'keep-alive',
      HttpHeaders.setCookieHeader,
      HttpHeaders.transferEncodingHeader,
    };
    for (final entry in upstream.entries) {
      if (!skipped.contains(entry.key.toLowerCase())) {
        downstream.set(entry.key, entry.value);
      }
    }
  }

  static Future<List<int>> _readLimited(
    Stream<List<int>> stream,
    int maximumBytes,
  ) async {
    final output = BytesBuilder(copy: false);
    await for (final chunk in stream) {
      if (output.length + chunk.length > maximumBytes) {
        throw StateError('HLS playlist is too large');
      }
      output.add(chunk);
    }
    return output.takeBytes();
  }

  static Future<void> _sendBadGateway(HttpResponse response) async {
    try {
      response.statusCode = HttpStatus.badGateway;
      response.headers.contentType = ContentType.text;
      response.write('Unable to load the HLS resource');
    } on StateError {
      // The upstream stream can fail after headers have already been sent.
      // Closing the local response is the only safe recovery at that point.
    }
    try {
      await response.close();
    } catch (_) {
      // Nobody is left to tell.
    }
  }
}

class _HlsProxySession {
  _HlsProxySession(
    this.headers,
    this.top, {
    this.contentType,
    this.subtitles = const [],
    this.shownSubtitle,
    this.serve,
  }) : _lastUsed = DateTime.now();

  final Map<String, String> headers;
  final offered = <String>{};

  bool separateSound = false;

  /// Playlists with their advertising left out.
  final cleaned = <(Uri, String), Future<String>>{};

  /// The stream asked for; null when [serve] answers from this device.
  final Uri? top;
  final ContentType? contentType;
  final List<(String, String)> subtitles;
  final int? shownSubtitle;
  final Future<void> Function(HttpRequest)? serve;
  DateTime _lastUsed;

  bool get isExpired =>
      DateTime.now().difference(_lastUsed) > HlsProxyService._sessionLifetime;

  void touch() => _lastUsed = DateTime.now();
}

String _fileNameFor(HlsProxyResourceType type) => switch (type) {
  HlsProxyResourceType.playlist => 'playlist.m3u8',
  HlsProxyResourceType.fmp4 => 'segment.mp4',
  HlsProxyResourceType.transportStream => 'segment.ts',
  HlsProxyResourceType.subtitle => 'subtitle.vtt',
  HlsProxyResourceType.key => 'key.bin',
};

ContentType _contentTypeForPath(String path) {
  if (path.endsWith('.m3u8')) {
    return ContentType('application', 'vnd.apple.mpegurl', charset: 'utf-8');
  }
  if (path.endsWith('.mp4')) return ContentType('video', 'mp4');
  if (path.endsWith('.ts')) return ContentType('video', 'mp2t');
  if (path.endsWith('.vtt')) {
    return ContentType('text', 'vtt', charset: 'utf-8');
  }
  return ContentType.binary;
}
