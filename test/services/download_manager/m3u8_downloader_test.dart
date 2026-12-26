import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as encrypt;

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:http/testing.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/segment_download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/ts_info.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_downloader.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_playlist.dart';

import '../../support/titles.dart';

/// A stream server answering [files] by path, whatever follows the path, and a
/// downloader of the playlist [address] of it into [dir]. Each request's path
/// is noted in [asked].
Future<M3u8Downloader Function(String address, {bool Function()? shouldStop})>
_streamServer(
  Directory dir,
  Map<String, List<int>> files,
  List<String> asked,
) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  server.listen((request) async {
    final body = files[request.uri.path];
    asked.add(request.uri.path);
    final response = request.response;
    if (body == null) {
      response.statusCode = HttpStatus.notFound;
    } else if (RegExp(r'^bytes=(\d+)-(\d+)$')
            .firstMatch(request.headers.value(HttpHeaders.rangeHeader) ?? '')
        case final range?) {
      response
        ..statusCode = HttpStatus.partialContent
        ..add(body.sublist(int.parse(range[1]!), int.parse(range[2]!) + 1));
    } else {
      response.add(body);
    }
    await response.close();
  });
  DownloadIsolatePool.configureForTesting();
  addTearDown(DownloadIsolatePool.instance.dispose);
  final original = M3u8Downloader.httpClient;
  addTearDown(() => M3u8Downloader.httpClient = original);
  M3u8Downloader.httpClient = IOClient();
  final chapter = Chapter(mangaId: 1, name: 'episode')
    ..id = 7
    ..manga.value = testManga(itemType: ItemType.anime);
  return (address, {shouldStop}) => M3u8Downloader(
    shouldStop: shouldStop,
    m3u8Url: 'http://127.0.0.1:${server.port}$address',
    downloadDir: '${dir.path}/episode',
    fileName: '${dir.path}/episode.mp4',
    chapter: chapter,
    subtitles: null,
  );
}

List<int> _playlist(List<String> lines) =>
    utf8.encode(['#EXTM3U', ...lines, '#EXT-X-ENDLIST', ''].join('\n'));

void main() {
  // The stream comes from a server of the test's own.
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null;
  });

  test('a new address for the same stream goes on where it was', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    addTearDown(() => dir.delete(recursive: true));
    final files = <String, List<int>>{
      '/a.m3u8': _playlist([
        '#EXTINF:4,',
        '1.ts?t=a',
        '#EXTINF:4,',
        '2.ts?t=a',
        '#EXTINF:3,',
        '3.ts?t=a',
      ]),
      '/1.ts': [1],
      '/2.ts': [2],
    };
    files['/b.m3u8'] = files['/a.m3u8']!;
    final asked = <String>[];
    final download = await _streamServer(dir, files, asked);
    await expectLater(download('/a.m3u8').download((_) {}), throwsA(anything));

    files['/3.ts'] = [3];
    asked.clear();
    await download('/b.m3u8').download((_) {});

    expect(await File('${dir.path}/episode.mp4').readAsBytes(), [1, 2, 3]);
    // The last one saved is asked again to tell the stream, the first is not.
    expect(asked, isNot(contains('/1.ts')));
  });

  test('segments of another quality cut alike are not mixed in', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    addTearDown(() => dir.delete(recursive: true));
    List<int> variant(String q) =>
        _playlist(['#EXTINF:4,', '${q}1.ts', '#EXTINF:4,', '${q}2.ts']);
    final files = <String, List<int>>{
      '/hi.m3u8': variant('hi'),
      '/lo.m3u8': variant('lo'),
      '/hi1.ts': [8],
      '/lo1.ts': [1],
      '/lo2.ts': [2],
    };
    final asked = <String>[];
    final download = await _streamServer(dir, files, asked);
    await expectLater(download('/hi.m3u8').download((_) {}), throwsA(anything));

    await download('/lo.m3u8').download((_) {});

    expect(await File('${dir.path}/episode.mp4').readAsBytes(), [1, 2]);
  });

  test('a stop while the saved part is checked ends the download', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    addTearDown(() => dir.delete(recursive: true));
    final files = <String, List<int>>{
      '/a.m3u8': _playlist(['#EXTINF:4,', '1.ts', '#EXTINF:4,', '2.ts']),
      '/1.ts': [1],
    };
    files['/b.m3u8'] = files['/a.m3u8']!;
    final asked = <String>[];
    final download = await _streamServer(dir, files, asked);
    await expectLater(download('/a.m3u8').download((_) {}), throwsA(anything));

    files['/2.ts'] = [2];
    asked.clear();
    await expectLater(
      download(
        '/b.m3u8',
        shouldStop: () => asked.contains('/1.ts'),
      ).download((_) {}),
      throwsA(anything),
    );

    expect(asked, isNot(contains('/2.ts')));
  });

  test('temporary paths stay short and distinguish stream variants', () {
    final url = 'https://example.com/${List.filled(300, 'episode').join()}';
    expect(m3u8TempDirectoryName(7, url).length, lessThan(32));
    expect(m3u8TempDirectoryName(7, url), m3u8TempDirectoryName(7, url));
    expect(
      m3u8TempDirectoryName(7, '$url/other'),
      isNot(m3u8TempDirectoryName(7, url)),
    );
  });

  test('a chapter finds its segment folders whatever URL named them', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    addTearDown(() => dir.delete(recursive: true));
    final names = [
      m3u8TempDirectoryName(7, 'https://a/1.m3u8'),
      m3u8TempDirectoryName(7, 'https://a/1.m3u8?sig=2'),
      m3u8TempDirectoryName(70, 'https://a/1.m3u8'),
      'Episode 7',
    ];
    for (final name in names) {
      await Directory('${dir.path}/$name').create();
    }
    final found = await m3u8TempDirectoriesOf(dir, 7);
    expect(
      found.map((d) => d.uri.pathSegments[d.uri.pathSegments.length - 2]),
      {names[0], names[1]},
    );
  });

  test('a web page is not saved as a segment', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    final port = ReceivePort();
    addTearDown(port.close);
    addTearDown(() => dir.delete(recursive: true));
    final client = MockClient.streaming(
      (request, _) async => http.StreamedResponse(
        Stream.value(utf8.encode('<html>blocked</html>')),
        200,
      ),
    );
    addTearDown(client.close);
    await processM3u8Download(
      M3u8DownloadParams(
        segments: [TsInfo('TS_1', 'https://example.com/1.ts')],
        tempDir: dir.path,
        headers: null,
        concurrentDownloads: 1,
        itemType: ItemType.anime,
      ),
      port.sendPort,
      client,
    );
    expect(await File('${dir.path}/TS_1.ts').exists(), isFalse);
  });

  test('merge uses playlist order and ignores leftover files', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    addTearDown(() => dir.delete(recursive: true));
    await File('${dir.path}/TS_2.ts').writeAsBytes([2]);
    await File('${dir.path}/TS_1.ts').writeAsBytes([1]);
    await File('${dir.path}/TS_3.ts').writeAsBytes([99]);
    final output = '${dir.path}/video.mp4';
    await mergeM3u8Segments(output, dir.path, 2);
    expect(await File(output).readAsBytes(), [1, 2]);
  });

  test('failed merge preserves output and removes partial output', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    addTearDown(() => dir.delete(recursive: true));
    await File('${dir.path}/TS_1.ts').writeAsBytes([1]);
    final output = '${dir.path}/video.mp4';
    await File(output).writeAsBytes([42]);
    await expectLater(mergeM3u8Segments(output, dir.path, 2), throwsStateError);
    expect(await File(output).readAsBytes(), [42]);
    expect(await File('$output.part').exists(), isFalse);
  });

  test(
    'segment retries HTTP errors and interrupted bodies before publishing',
    () async {
      final dir = await Directory.systemTemp.createTemp('hls_test');
      final port = ReceivePort();
      addTearDown(port.close);
      addTearDown(() => dir.delete(recursive: true));
      var attempts = 0;
      final client = MockClient.streaming((request, _) async {
        attempts++;
        if (attempts == 1) return http.StreamedResponse(Stream.value([0]), 503);
        if (attempts == 2) {
          return http.StreamedResponse(() async* {
            yield [9];
            throw http.ClientException('connection interrupted');
          }(), 200);
        }
        return http.StreamedResponse(
          Stream.value([1, 2, 3]),
          200,
          contentLength: 3,
        );
      });
      addTearDown(client.close);
      await processM3u8Download(
        M3u8DownloadParams(
          segments: [TsInfo('TS_1', 'https://example.com/1.ts')],
          tempDir: dir.path,
          headers: null,
          concurrentDownloads: 2,
          itemType: ItemType.anime,
        ),
        port.sendPort,
        client,
      );
      expect(attempts, 3);
      expect(await File('${dir.path}/TS_1.ts').readAsBytes(), [1, 2, 3]);
      expect(await File('${dir.path}/TS_1.ts.part').exists(), isFalse);
    },
  );

  test('free slots continue while another segment is stalled', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    final port = ReceivePort();
    addTearDown(port.close);
    addTearDown(() => dir.delete(recursive: true));
    final releaseFirst = Completer<void>();
    final thirdStarted = Completer<void>();
    final client = MockClient.streaming((request, _) async {
      if (request.url.path == '/1.ts') await releaseFirst.future;
      if (request.url.path == '/3.ts') thirdStarted.complete();
      return http.StreamedResponse(Stream.value([1]), 200);
    });
    addTearDown(client.close);
    final download = processM3u8Download(
      M3u8DownloadParams(
        segments: List.generate(
          3,
          (i) => TsInfo('TS_${i + 1}', 'https://example.com/${i + 1}.ts'),
        ),
        tempDir: dir.path,
        headers: null,
        concurrentDownloads: 2,
        itemType: ItemType.anime,
      ),
      port.sendPort,
      client,
    );
    try {
      await thirdStarted.future.timeout(const Duration(seconds: 5));
    } finally {
      releaseFirst.complete();
      await download;
    }
  });

  test('a key is read whatever the order of its attributes', () {
    final key = m3u8KeyOf(
      'https://k/a.m3u8',
      'IV=0x000102030405060708090A0B0C0D0E0F,METHOD=AES-128,URI="key.bin"',
    );
    expect(key?.url, 'https://k/key.bin');
    expect(key?.iv, List.generate(16, (i) => i));
    expect(m3u8KeyOf('https://k/a.m3u8', 'METHOD=NONE'), isNull);
  });

  test('a playlist that cannot be saved correctly is refused', () {
    for (final attributes in ['METHOD=SAMPLE-AES,URI="k"', 'METHOD=AES-128']) {
      expect(
        () => m3u8KeyOf('https://k/a.m3u8', attributes),
        throwsA(isA<M3u8DownloaderException>()),
      );
    }
  });

  test('each segment is opened with the key of its own block', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    addTearDown(() => dir.delete(recursive: true));
    final keys = [
      for (final n in [1, 2]) List.filled(16, n),
    ];
    List<int> locked(List<int> key, List<int> bytes, int sequence) {
      final iv = Uint8List(16)..last = sequence;
      return encrypt.Encrypter(
        encrypt.AES(
          encrypt.Key(Uint8List.fromList(key)),
          mode: encrypt.AESMode.cbc,
        ),
      ).encryptBytes(bytes, iv: encrypt.IV(iv)).bytes;
    }

    final asked = <String>[];
    final download = await _streamServer(dir, {
      '/a.m3u8': _playlist([
        '#EXT-X-MEDIA-SEQUENCE:5',
        '#EXT-X-KEY:METHOD=AES-128,URI="k1"',
        '#EXTINF:4,',
        '1.ts',
        '#EXT-X-DISCONTINUITY',
        '#EXT-X-KEY:METHOD=NONE',
        '#EXTINF:4,',
        'ad.ts',
        '#EXT-X-KEY:METHOD=AES-128,URI="k2"',
        '#EXTINF:4,',
        '3.ts',
      ]),
      '/k1': keys[0],
      '/k2': keys[1],
      '/1.ts': locked(keys[0], [1], 5),
      '/ad.ts': [2],
      '/3.ts': locked(keys[1], [3], 7),
    }, asked);

    await download('/a.m3u8').download((_) {});

    expect(await File('${dir.path}/episode.mp4').readAsBytes(), [1, 2, 3]);
  });

  test('a fragmented MP4 stream is saved behind its init section', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    addTearDown(() => dir.delete(recursive: true));
    final asked = <String>[];
    final download = await _streamServer(dir, {
      '/a.m3u8': _playlist([
        '#EXT-X-MAP:URI="init.mp4"',
        '#EXTINF:4,',
        '1.m4s',
        '#EXTINF:4,',
        '2.m4s',
      ]),
      '/init.mp4': [0, 1],
      '/1.m4s': [2],
      '/2.m4s': [3],
    }, asked);

    await download('/a.m3u8').download((_) {});

    expect(await File('${dir.path}/episode.mp4').readAsBytes(), [0, 1, 2, 3]);
  });

  test('byte ranges are asked for and joined', () async {
    final dir = await Directory.systemTemp.createTemp('hls_test');
    addTearDown(() => dir.delete(recursive: true));
    final asked = <String>[];
    final download = await _streamServer(dir, {
      '/a.m3u8': _playlist([
        '#EXT-X-MAP:URI="all.mp4",BYTERANGE="2@0"',
        '#EXTINF:4,',
        '#EXT-X-BYTERANGE:3@2',
        'all.mp4',
        '#EXTINF:4,',
        '#EXT-X-BYTERANGE:2',
        'all.mp4',
      ]),
      '/all.mp4': [0, 1, 2, 3, 4, 5, 6],
    }, asked);

    await download('/a.m3u8').download((_) {});

    expect(await File('${dir.path}/episode.mp4').readAsBytes(), [
      0,
      1,
      2,
      3,
      4,
      5,
      6,
    ]);
  });

  test(
    'a stop asked for during the playlist fetch ends the download',
    () async {
      final dir = await Directory.systemTemp.createTemp('hls_test');
      addTearDown(() => dir.delete(recursive: true));
      final original = M3u8Downloader.httpClient;
      addTearDown(() => M3u8Downloader.httpClient = original);
      var stop = false;
      final requested = <Uri>[];
      M3u8Downloader.httpClient = MockClient((request) async {
        requested.add(request.url);
        stop = true;
        return http.Response('#EXTM3U\n#EXTINF:4,\na.ts\n', 200);
      });
      final downloader = M3u8Downloader(
        m3u8Url: 'https://example.com/index.m3u8',
        downloadDir: dir.path,
        fileName: '${dir.path}/episode.mp4',
        chapter: Chapter(mangaId: 1, name: 'episode'),
        subtitles: null,
        shouldStop: () => stop,
      );
      await expectLater(
        downloader.download((_) {}),
        throwsA(isA<M3u8DownloaderException>()),
      );
      expect(requested, hasLength(1));
      expect(downloadTaskCancellation, isEmpty);
    },
  );

  test('resolves ordinary playlist references relative to the playlist', () {
    expect(
      resolveM3u8Reference(
        'https://cdn.example/video/master.m3u8',
        'segments/1.ts',
      ),
      'https://cdn.example/video/segments/1.ts',
    );
    expect(
      resolveM3u8Reference(
        'https://cdn.example/video/master.m3u8',
        '/segments/1.ts',
      ),
      'https://cdn.example/segments/1.ts',
    );
  });

  test('roots Mihon video proxy references at the video route', () {
    expect(
      resolveM3u8Reference(
        'http://127.0.0.1:54758/video/master-token',
        'video/variant-token.m3u8',
      ),
      'http://127.0.0.1:54758/video/variant-token.m3u8',
    );
    expect(
      resolveM3u8Reference(
        'http://127.0.0.1:54758/video/master-token.m3u8',
        '/video/segment-token.ts',
      ),
      'http://127.0.0.1:54758/video/segment-token.ts',
    );
  });

  test('selects the highest-bandwidth master playlist variant', () {
    const body = '''
#EXTM3U
#EXT-X-STREAM-INF:BANDWIDTH=800000
low/index.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=2400000
high/index.m3u8
''';

    expect(
      selectM3u8VariantUrl('https://cdn.example/master.m3u8', body),
      'https://cdn.example/high/index.m3u8',
    );
    expect(
      selectM3u8VariantUrl(
        'https://cdn.example/media.m3u8',
        '#EXTM3U\n#EXTINF:4,\nsegment.ts\n',
      ),
      isNull,
    );
  });

  test('selects the lowest-bandwidth variant when asked for the smallest', () {
    const body = '''
#EXTM3U
#EXT-X-STREAM-INF:BANDWIDTH=2400000
high/index.m3u8
#EXT-X-STREAM-INF:BANDWIDTH=800000
low/index.m3u8
''';

    expect(
      selectM3u8VariantUrl(
        'https://cdn.example/master.m3u8',
        body,
        smallest: true,
      ),
      'https://cdn.example/low/index.m3u8',
    );
  });
}
