import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/download_manager/file_download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';

// A JPEG header, enough for the extension sniffer.
const _jpeg = [0xFF, 0xD8, 0xFF, 0xE0, 1, 2, 3, 4];

void main() {
  late HttpServer server;
  late Directory dir;
  var active = 0;
  var peak = 0;

  /// Requests are held until this many are open at once.
  var atOnce = 1;
  var filled = Completer<void>();
  late FutureOr<void> Function(HttpRequest) onRequest;

  setUp(() async {
    active = 0;
    peak = 0;
    atOnce = 1;
    filled = Completer<void>();
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      active++;
      if (active > peak) peak = active;
      if (active >= atOnce && !filled.isCompleted) filled.complete();
      await filled.future;
      await onRequest(request);
      active--;
      await request.response.close();
    });
    dir = Directory.systemTemp.createTempSync('pages');
  });
  tearDown(() async {
    await server.close(force: true);
    dir.deleteSync(recursive: true);
  });

  Future<List<Object?>> run(int pages, int concurrent) async {
    final port = ReceivePort();
    final client = http.Client();
    addTearDown(() {
      port.close();
      client.close();
    });
    final messages = <Object?>[];
    final done = Completer<void>();
    port.listen((m) {
      messages.add(m);
      if (m is DownloadComplete || m is Exception) done.complete();
    });
    await processFileDownload(
      FileDownloadParams(
        pageUrls: [
          for (var i = 0; i < pages; i++)
            PageUrl(
              'http://127.0.0.1:${server.port}/$i',
              fileName: '${dir.path}/$i',
            ),
        ],
        concurrentDownloads: concurrent,
        itemType: ItemType.manga,
      ),
      port.sendPort,
      client,
    );
    await done.future;
    return messages;
  }

  test('pages are fetched concurrently up to the limit', () async {
    onRequest = (request) => request.response.add(_jpeg);
    atOnce = 3;
    final messages = await run(7, 3);

    expect(messages.last, isA<DownloadComplete>());
    expect(peak, 3);
    expect(dir.listSync().whereType<File>().length, 7);
  });

  test('a failed page is reported after the other writers settled', () async {
    onRequest = (request) {
      if (request.uri.path == '/1') {
        request.response.statusCode = 404;
      } else {
        request.response.add(_jpeg);
      }
    };
    final messages = await run(6, 3);

    expect(messages.whereType<Exception>(), hasLength(1));
    expect(messages.last, isA<Exception>());
    expect(active, 0);
  });
}
