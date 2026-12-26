import 'dart:convert';
import 'dart:io';

import 'package:flutter_qjs/flutter_qjs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/eval/javascript/utils.dart';
import 'package:mangayomi/services/http/hls_ads.dart';
import 'package:mangayomi/services/http/hls_playlist.dart';
import 'package:mangayomi/services/http/hls_proxy.dart';
import 'package:mangayomi/eval/js_runtime.dart';
import 'package:mangayomi/services/http/part_headers.dart';

import '../support/test_db.dart';

void main() {
  String proxyUrl(Uri upstream, HlsProxyResourceType type) {
    final suffix = switch (type) {
      HlsProxyResourceType.playlist => 'playlist.m3u8',
      HlsProxyResourceType.fmp4 => 'segment.mp4',
      HlsProxyResourceType.transportStream => 'segment.ts',
      HlsProxyResourceType.subtitle => 'subtitle.vtt',
      HlsProxyResourceType.key => 'key.bin',
    };
    return 'http://127.0.0.1/session/$suffix?url='
        '${base64UrlEncode(utf8.encode(upstream.toString()))}';
  }

  test('rewrites master variants and rendition playlists', () {
    const playlist = '''
#EXTM3U
#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="audio",URI="audio/en.m3u8"
#EXT-X-STREAM-INF:BANDWIDTH=2400000,AUDIO="audio"
video/1080/index.m3u8
''';

    final result = rewriteHlsPlaylist(
      playlist,
      Uri.parse('https://cdn.example/path/master.m3u8'),
      proxyUrl,
    );

    expect(result, contains('/playlist.m3u8?url='));
    expect(
      result,
      contains(
        base64UrlEncode(utf8.encode('https://cdn.example/path/audio/en.m3u8')),
      ),
    );
    expect(
      result,
      contains(
        base64UrlEncode(
          utf8.encode('https://cdn.example/path/video/1080/index.m3u8'),
        ),
      ),
    );
  });

  test('gives disguised fMP4 initialization and media chunks mp4 paths', () {
    const playlist = '''
#EXTM3U
#EXT-X-MAP:URI="init_0_0.html"
#EXTINF:4.0,
segment_0_1.html
''';

    final result = rewriteHlsPlaylist(
      playlist,
      Uri.parse('https://cdn.example/media/index.m3u8'),
      proxyUrl,
    );

    expect(RegExp(r'/segment\.mp4\?url=').allMatches(result), hasLength(2));
    expect(result, isNot(contains('.html"')));
  });

  test('rewrites encryption keys and ordinary transport stream segments', () {
    const playlist = '''
#EXTM3U
#EXT-X-KEY:METHOD=AES-128,URI="../keys/episode.key"
#EXTINF:4.0,
segments/1.ts
''';

    final result = rewriteHlsPlaylist(
      playlist,
      Uri.parse('https://cdn.example/media/index.m3u8'),
      proxyUrl,
    );

    expect(result, contains('/key.bin?url='));
    expect(result, contains('/segment.ts?url='));
    expect(
      result,
      contains(
        base64UrlEncode(utf8.encode('https://cdn.example/keys/episode.key')),
      ),
    );
  });

  test('rewrites low-latency HLS parts as fMP4 resources', () {
    const playlist = '''
#EXTM3U
#EXT-X-MAP:URI="init.html"
#EXT-X-PART:DURATION=0.5,URI="part-1.html"
#EXT-X-PRELOAD-HINT:TYPE=PART,URI="part-2.html"
''';

    final result = rewriteHlsPlaylist(
      playlist,
      Uri.parse('https://cdn.example/media/index.m3u8'),
      proxyUrl,
    );

    expect(RegExp(r'/segment\.mp4\?url=').allMatches(result), hasLength(3));
  });

  test('proxies disguised fMP4 bytes with a media type and length', () async {
    final upstream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => upstream.close(force: true));
    upstream.listen((request) async {
      if (request.uri.path == '/master.m3u8') {
        request.response.write(
          '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1000\nmedia.m3u8\n',
        );
      } else if (request.uri.path == '/media.m3u8') {
        request.response.write(
          '#EXTM3U\n#EXT-X-MAP:URI="init.html"\n'
          '#EXTINF:4,\nchunk.html\n',
        );
      } else {
        request.response
          ..headers.contentType = ContentType.html
          ..contentLength = 8
          ..add([0, 0, 0, 16, 109, 111, 111, 102]);
      }
      await request.response.close();
    });

    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    final localMaster = await HlsProxyService.instance.createUrl(
      'http://127.0.0.1:${upstream.port}/master.m3u8',
      const {},
    );
    final master = await _readText(client, localMaster);
    final localMedia = master
        .split('\n')
        .firstWhere((line) => line.startsWith('http://'));
    final media = await _readText(client, localMedia);
    final segmentUrl = RegExp(r'http://[^\s"]+/segment\.mp4\?[^\s"]+')
        .allMatches(media)
        .last
        .group(0)!;

    final request = await client.getUrl(Uri.parse(segmentUrl));
    final response = await request.close();
    final bytes = await response.fold<int>(
      0,
      (total, chunk) => total + chunk.length,
    );

    expect(response.statusCode, HttpStatus.ok);
    expect(response.headers.contentType?.mimeType, 'video/mp4');
    expect(response.contentLength, 8);
    expect(bytes, 8);
  });

  test('a live playlist is asked anew each time', () async {
    var sequence = 10;
    final upstream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => upstream.close(force: true));
    upstream.listen((request) async {
      request.response.write(
        '#EXTM3U\n#EXT-X-MEDIA-SEQUENCE:${sequence++}\n'
        '#EXTINF:4,\ns.ts\n',
      );
      await request.response.close();
    });

    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    final local = await HlsProxyService.instance.createUrl(
      'http://127.0.0.1:${upstream.port}/live.m3u8',
      const {},
    );
    expect(await _readText(client, local), contains('SEQUENCE:10'));
    expect(await _readText(client, local), contains('SEQUENCE:11'));
  });

  test('cookies reach only the session host and its subdomains', () async {
    final seen = <String, String?>{};
    final upstream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => upstream.close(force: true));
    upstream.listen((request) async {
      seen[request.headers.host ?? ''] = request.headers.value('cookie');
      request.response.write(
        request.uri.path == '/m.m3u8'
            ? '#EXTM3U\n#EXTINF:4,\nhttp://localhost:${upstream.port}/s.ts\n'
            : 'x',
      );
      await request.response.close();
    });

    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    final local = await HlsProxyService.instance.createUrl(
      'http://127.0.0.1:${upstream.port}/m.m3u8',
      const {'Cookie': 'sid=1'},
    );
    final playlist = await _readText(client, local);
    expect(seen['127.0.0.1'], 'sid=1');
    await _readText(
      client,
      playlist.split('\n').firstWhere((l) => l.startsWith('http://')),
    );
    expect(seen['localhost'], isNull);
    Object? cookie(String host) => partHeaders(
      const {'Cookie': 'sid=1'},
      Uri.https(host),
      video: Uri.https('a.com'),
    )['Cookie'];
    expect(cookie('cdn.a.com'), 'sid=1');
    expect(cookie('evila.com'), isNull);
  });

  test('a playlist given as a data address is served', () async {
    final playlist = Uri.dataFromString(
      '#EXTM3U\n#EXTINF:4,\nhttps://cdn.example/1.ts\n',
      mimeType: 'application/vnd.apple.mpegurl',
      base64: true,
    ).toString();
    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    final local = await HlsProxyService.instance.createUrl(playlist, const {});
    expect(local, endsWith('/playlist.m3u8'));
    expect(await _readText(client, local), contains('/segment.ts?url='));
  });

  test('with DNS-over-HTTPS on, a redirected playlist is still read from where '
      'it ended', () async {
    final db = await openTestDb();
    // The database brings the binding, which refuses every request.
    HttpOverrides.global = null;
    db.writeTxnSync(
      () => db.settings.putSync(
        Settings()
          ..doHEnabled = true
          ..doHProviderId = 0,
      ),
    );
    final upstream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => upstream.close(force: true));
    final origin = 'http://127.0.0.1:${upstream.port}';
    final asked = <String>[];
    upstream.listen((request) async {
      asked.add(request.uri.path);
      if (request.uri.path == '/a.m3u8') {
        request.response
          ..statusCode = HttpStatus.found
          ..headers.set(HttpHeaders.locationHeader, '$origin/sub/b.m3u8');
      } else {
        request.response.write('#EXTM3U\n#EXTINF:4,\ns.ts\n');
      }
      await request.response.close();
    });
    // As the native client answers: without the address it ended on.
    final create = MClient.createRhttpClient;
    addTearDown(() {
      MClient.createRhttpClient = create;
      MClient.rhttpPool.clear();
    });
    MClient.rhttpPool.clear();
    MClient.createRhttpClient = (_) => MockClient.streaming((request, _) async {
      final real = http.Client();
      final answer = await real.send(http.Request('GET', request.url));
      return http.StreamedResponse(
        answer.stream,
        answer.statusCode,
        request: request,
      );
    });

    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    final local = await HlsProxyService.instance.createUrl(
      '$origin/a.m3u8',
      const {},
    );
    final playlist = await _readText(client, local);
    await _readText(
      client,
      playlist.split('\n').firstWhere((l) => l.startsWith('http://')),
    );
    expect(asked.last, '/sub/s.ts');
  });

  test('the session in use outlives newer ones', () async {
    final proxy = HlsProxyService.at(InternetAddress.loopbackIPv4);
    addTearDown(proxy.stop);
    final client = HttpClient();
    addTearDown(() => client.close(force: true));
    Future<String> make(String text) =>
        proxy.createTextUrl('a.txt', ContentType.text, () async => text);

    final playing = await make('playing');
    for (var i = 0; i < 31; i++) {
      await make('$i');
    }
    await _readText(client, playing);
    await make('one more');

    expect(await _readText(client, playing), 'playing');
  });

  test('JavaScript extensions can create a loopback HLS URL', () async {
    final runtime = newJsRuntime();
    JsUtils(runtime).init();

    final evaluated = await runtime.evaluateAsync(
      'createHlsProxyUrl("https://cdn.example/master.m3u8", '
      '{"Referer":"https://example.com/"})',
    );
    final result = await runtime.handlePromise(evaluated);

    expect(result.isError, isFalse);
    expect(result.stringResult, startsWith('http://127.0.0.1:'));
    expect(result.stringResult, contains('/playlist.m3u8?url='));
  });

  Future<String> serve(Map<String, String> playlists) async {
    final upstream = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => upstream.close(force: true));
    upstream.listen((request) async {
      if (request.uri.path == '/never.m3u8') return;
      final body = playlists[request.uri.path];
      if (body == null) request.response.statusCode = HttpStatus.notFound;
      request.response.write(body ?? '');
      await request.response.close();
    });
    return 'http://127.0.0.1:${upstream.port}';
  }

  String film({bool ads = true, bool ended = true}) => [
    '#EXTM3U',
    for (var i = 0; i < 30; i++) '#EXTINF:10,\nf$i.ts',
    if (ads) ...['#EXT-X-DISCONTINUITY', '#EXTINF:10,\n/ads/a.ts'],
    '#EXT-X-DISCONTINUITY',
    for (var i = 0; i < 30; i++) '#EXTINF:10,\ng$i.ts',
    if (ended) '#EXT-X-ENDLIST',
  ].join('\n');

  test('a look finds ads behind a master, and none in a live one', () async {
    final proxy = HlsProxyService.instance;
    final origin = await serve({
      '/master.m3u8': '#EXTM3U\n#EXT-X-STREAM-INF:BANDWIDTH=1\nv.m3u8\n',
      '/v.m3u8': film(),
      '/clean.m3u8': film(ads: false),
      '/live.m3u8': film(ended: false),
    });

    expect(await proxy.hasAds('$origin/master.m3u8', const {}), isTrue);
    expect(await proxy.hasAds('$origin/clean.m3u8', const {}), isFalse);
    expect(await proxy.hasAds('$origin/live.m3u8', const {}), isFalse);
    expect(await proxy.hasAds('$origin/never.m3u8', const {}), isFalse);
  });

  test('a stream is looked at only from elsewhere', () {
    final proxy = HlsProxyService.instance;
    expect(proxy.looksForAds('https://film.example/a.m3u8?t=1'), isTrue);
    expect(proxy.looksForAds('https://film.example/a.mp4'), isFalse);
    expect(proxy.looksForAds('http://127.0.0.1:8/a.m3u8'), isFalse);
  });

  test('a picture with its sound apart is not judged by timestamps', () {
    expect(
      hasSeparateSound(
        '#EXTM3U\n#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a",URI="s.m3u8"\n',
      ),
      isTrue,
    );
    // Sound named but muxed into the picture.
    expect(
      hasSeparateSound('#EXTM3U\n#EXT-X-MEDIA:TYPE=AUDIO,GROUP-ID="a"\n'),
      isFalse,
    );
  });
}

Future<String> _readText(HttpClient client, String url) async {
  final request = await client.getUrl(Uri.parse(url));
  final response = await request.close();
  expect(response.statusCode, HttpStatus.ok);
  return utf8.decoder.bind(response).join();
}
