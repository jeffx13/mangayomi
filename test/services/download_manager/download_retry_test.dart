import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/download_manager/segment_download.dart';
import 'package:mangayomi/services/download_manager/download_retry.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/ts_info.dart';

/// A server answering 429 is waited for, not asked again at once.
void main() {
  // The segments come from a server of the test's own.
  setUpAll(() => HttpOverrides.global = null);

  test('429 and 503 ask to slow down, for as long as they say', () {
    for (final (status, header, limited) in [
      (429, null, true),
      (503, null, true),
      (404, '5', false),
      (500, null, false),
    ]) {
      expect(
        RateLimitedException.fromResponse(status, header) != null,
        limited,
        reason: '$status',
      );
    }
    expect(
      RateLimitedException.fromResponse(429, '7')!.retryAfter,
      const Duration(seconds: 7),
    );
  });

  test('Retry-After is read in seconds or as a date', () {
    final now = DateTime.utc(2026, 10, 31, 12);
    String at(Duration from) => HttpDate.format(now.add(from));
    for (final (value, wait) in [
      ('120', const Duration(seconds: 120)),
      (' 3 ', const Duration(seconds: 3)),
      (at(const Duration(seconds: 30)), const Duration(seconds: 30)),
      (at(const Duration(hours: -1)), Duration.zero),
      (null, null),
      ('soon', null),
    ]) {
      expect(parseRetryAfter(value, now: now), wait, reason: '$value');
    }
  });

  test('the wait doubles from half a second to 16 s, unless the server asks, '
      'for up to a minute', () {
    for (final (attempt, asked, wait) in [
      (1, null, const Duration(milliseconds: 500)),
      (2, null, const Duration(seconds: 1)),
      (3, null, const Duration(seconds: 2)),
      (10, null, const Duration(seconds: 16)),
      (1, const Duration(seconds: 5), const Duration(seconds: 5)),
      (1, const Duration(hours: 1), maxRetryDelay),
    ]) {
      expect(retryDelay(attempt, retryAfter: asked), wait);
    }
  });

  testWidgets('the next attempt waits as long as the server asked', (
    tester,
  ) async {
    var attempts = 0;
    final result = retryDownload(() async {
      if (++attempts == 1) {
        throw const RateLimitedException(429, retryAfter: Duration(seconds: 7));
      }
      return attempts;
    }, 3);
    await tester.pump(const Duration(seconds: 6));
    expect(attempts, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(await result, 2);
  });

  test('a segment refused with 429 is fetched again', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var requests = 0;
    server.listen((request) async {
      requests++;
      if (requests == 1) {
        request.response
          ..statusCode = 429
          ..headers.set('retry-after', '0');
      } else {
        request.response.add([1, 2, 3, 4]);
      }
      await request.response.close();
    });
    final dir = Directory.systemTemp.createTempSync('m3u8_retry');
    addTearDown(() => dir.deleteSync(recursive: true));
    final port = ReceivePort();
    addTearDown(port.close);
    final client = http.Client();
    addTearDown(client.close);

    await processM3u8Download(
      M3u8DownloadParams(
        segments: [TsInfo('TS_1', 'http://127.0.0.1:${server.port}/s.ts')],
        tempDir: dir.path,
        key: null,
        iv: null,
        mediaSequence: null,
        concurrentDownloads: 1,
        headers: null,
        itemType: ItemType.anime,
      ),
      port.sendPort,
      client,
    );
    final messages = await port.take(2).toList();

    expect(messages.last, isA<DownloadComplete>());
    expect(requests, 2);
    expect(File('${dir.path}/TS_1.ts').readAsBytesSync(), [1, 2, 3, 4]);
  });
}
