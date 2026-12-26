import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';

void main() {
  test('a video cut off mid-body continues with a Range request', () async {
    final dir = await Directory.systemTemp.createTemp('video_resume');
    addTearDown(() => dir.delete(recursive: true));
    final content = List.generate(1000, (i) => i % 251);
    final ranges = <String?>[];
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      final range = request.headers.value(HttpHeaders.rangeHeader);
      ranges.add(range);
      final response = request.response;
      if (range == null) {
        // Promises everything, sends part, then drops the connection.
        final socket = await response.detachSocket(writeHeaders: false);
        socket.write(
          'HTTP/1.1 200 OK\r\nContent-Length: 1000\r\nETag: "v1"\r\n\r\n',
        );
        socket.add(content.sublist(0, 400));
        await socket.flush();
        socket.destroy();
      } else {
        response.headers.set(HttpHeaders.etagHeader, '"v1"');
        final start = int.parse(RegExp(r'bytes=(\d+)-').firstMatch(range)![1]!);
        response.statusCode = HttpStatus.partialContent;
        response.headers.set(
          HttpHeaders.contentRangeHeader,
          'bytes $start-999/1000',
        );
        response.contentLength = content.length - start;
        response.add(content.sublist(start));
        await response.close();
      }
    });
    final target = '${dir.path}/episode.mp4';
    DownloadIsolatePool.configureForTesting();
    final pool = DownloadIsolatePool.instance;
    addTearDown(pool.dispose);
    final done = Completer<void>();
    await pool.submitFileDownload(
      taskId: 'resume',
      pageUrls: [
        PageUrl('http://127.0.0.1:${server.port}/video', fileName: target),
      ],
      concurrentDownloads: 1,
      itemType: ItemType.anime,
      onProgress: (_) {},
      onComplete: done.complete,
      onError: done.completeError,
    );
    await done.future.timeout(const Duration(seconds: 20));
    expect(await File(target).readAsBytes(), content);
    expect(ranges.last, 'bytes=400-');
    expect(File('$target.part').existsSync(), isFalse);
    expect(File('$target.part.meta').existsSync(), isFalse);
  });

  test('a web page answered with 200 is not saved as the episode', () async {
    final dir = await Directory.systemTemp.createTemp('video_page');
    addTearDown(() => dir.delete(recursive: true));
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      request.response
        ..headers.contentType = ContentType.html
        ..write('\n<!DOCTYPE html><p>Link expired</p>');
      await request.response.close();
    });
    final target = '${dir.path}/episode.mp4';
    // What an earlier attempt got of the video.
    File('$target.part').writeAsBytesSync([1, 2, 3]);
    File('$target.part.meta').writeAsStringSync('1000\n"v1"');
    DownloadIsolatePool.configureForTesting();
    final pool = DownloadIsolatePool.instance;
    addTearDown(pool.dispose);
    final done = Completer<void>();
    await pool.submitFileDownload(
      taskId: 'page',
      pageUrls: [
        PageUrl('http://127.0.0.1:${server.port}/video', fileName: target),
      ],
      concurrentDownloads: 1,
      itemType: ItemType.anime,
      onProgress: (_) {},
      onComplete: done.complete,
      onError: done.completeError,
    );
    await expectLater(done.future, throwsA(anything));
    expect(File(target).existsSync(), isFalse);
    expect(File('$target.part').readAsBytesSync(), [1, 2, 3]);
  });

  test('a long percent still says what has come, for the speed', () async {
    final dir = await Directory.systemTemp.createTemp('video_slow');
    addTearDown(() => dir.delete(recursive: true));
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    server.listen((request) async {
      final response = request.response
        ..contentLength = 100000
        ..bufferOutput = false;
      response.add(List.filled(10, 1));
      await response.flush();
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      response.add(List.filled(10, 1));
      await response.flush();
      await Future<void>.delayed(const Duration(milliseconds: 200));
      response.add(List.filled(99980, 1));
      await response.close();
    });
    DownloadIsolatePool.configureForTesting();
    final pool = DownloadIsolatePool.instance;
    addTearDown(pool.dispose);
    final done = Completer<void>();
    final came = <int?>[];
    await pool.submitFileDownload(
      taskId: 'slow',
      pageUrls: [
        PageUrl(
          'http://127.0.0.1:${server.port}/video',
          fileName: '${dir.path}/episode.mp4',
        ),
      ],
      concurrentDownloads: 1,
      itemType: ItemType.anime,
      onProgress: (progress) => came.add(progress.bytes),
      onComplete: done.complete,
      onError: done.completeError,
    );
    await done.future.timeout(const Duration(seconds: 20));
    // Both are still the first percent.
    expect(came, containsAllInOrder([10, 20]));
  });
}
