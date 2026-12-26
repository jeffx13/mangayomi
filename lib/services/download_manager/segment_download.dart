import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:http/http.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/download_retry.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/ts_info.dart';
import 'package:mangayomi/services/download_manager/video_download.dart'
    show isWebPage;
import 'package:path/path.dart' as path;

/// Parameters for M3U8 download
class M3u8DownloadParams {
  final List<TsInfo> segments;
  final String tempDir;
  final int concurrentDownloads;
  final Map<String, String>? headers;
  final ItemType itemType;

  M3u8DownloadParams({
    required this.segments,
    required this.tempDir,
    required this.concurrentDownloads,
    required this.headers,
    required this.itemType,
  });
}

/// Process an M3U8 download
Future<void> processM3u8Download(
  M3u8DownloadParams params,
  SendPort replyPort,
  Client client,
) async {
  int completed = 0;
  // Of this run, for how fast it goes.
  int bytes = 0;
  final total = params.segments.length;
  final queue = Queue<TsInfo>.from(params.segments);
  Object? failure;
  Future<void> worker() async {
    while (queue.isNotEmpty && failure == null) {
      final segment = queue.removeFirst();
      try {
        await _downloadSegment(segment, params, client);
        final file = File(path.join(params.tempDir, '${segment.name}.ts'));
        bytes += await file.length();
        completed++;
        replyPort.send(
          DownloadProgress(completed, total, params.itemType, bytes: bytes),
        );
      } catch (error) {
        failure ??= error;
      }
    }
  }

  // Refill each slot immediately; a slow segment must not hold up a batch.
  // Settle all writers before reporting failure or reusing this worker.
  await Future.wait(
    List.generate(params.concurrentDownloads.clamp(1, 8), (_) => worker()),
  );
  if (failure != null) {
    replyPort.send(DownloadPoolException('M3U8 download failed', failure));
  } else {
    replyPort.send(DownloadComplete());
  }
}

/// Download a TS segment
Future<void> _downloadSegment(
  TsInfo ts,
  M3u8DownloadParams params,
  Client client,
) async {
  final file = File(path.join(params.tempDir, '${ts.name}.ts'));
  final partial = File('${file.path}.part');
  try {
    await retryDownload(() async {
      try {
        final request = Request('GET', Uri.parse(ts.url));
        request.headers.addAll(params.headers ?? {});
        if (ts.range case (:final start, :final length)) {
          request.headers.removeWhere(
            (name, _) => name.toLowerCase() == HttpHeaders.rangeHeader,
          );
          request.headers[HttpHeaders.rangeHeader] =
              'bytes=$start-${start + length - 1}';
        } else if (!request.headers.keys.any(
          (name) => name.toLowerCase() == HttpHeaders.rangeHeader,
        )) {
          request.headers[HttpHeaders.rangeHeader] = 'bytes=0-';
        }
        final response = await client
            .send(request)
            .timeout(const Duration(seconds: 30));
        if (response.statusCode != 200 && response.statusCode != 206) {
          await response.stream.listen((_) {}).cancel();
          final limited = RateLimitedException.fromResponse(
            response.statusCode,
            response.headers['retry-after'],
          );
          if (limited != null) throw limited;
          throw DownloadPoolException(
            'Failed to download segment: ${ts.name} (status ${response.statusCode})',
          );
        }
        final sink = partial.openWrite();
        try {
          await sink.addStream(
            response.stream.timeout(const Duration(seconds: 30)),
          );
          await sink.flush();
        } finally {
          await sink.close();
        }
        final length = await partial.length();
        if (length == 0 ||
            (response.contentLength != null &&
                length != response.contentLength) ||
            // A server that ignores the range sends the whole file.
            (ts.range != null && length != ts.range!.length)) {
          throw DownloadPoolException('Incomplete segment: ${ts.name}');
        }
        if (ts.key case final key?) {
          final bytes = await partial.readAsBytes();
          final decrypted = _aesDecrypt(
            ts.sequence,
            bytes,
            key,
            iv: ts.encryption?.iv,
          );
          await partial.writeAsBytes(decrypted);
        }
        final head = await partial
            .openRead(0, 64)
            .expand((chunk) => chunk)
            .toList();
        if (isWebPage(head)) {
          throw DownloadPoolException(
            'A web page came instead of segment ${ts.name}',
          );
        }
        // Only complete, decrypted segments may be reused after a retry.
        await partial.rename(file.path);
      } catch (_) {
        if (await partial.exists()) await partial.delete();
        rethrow;
      }
    }, 3);
  } catch (e) {
    throw DownloadPoolException('Failed to process segment: ${ts.name}', e);
  }
}

/// AES decryption
Uint8List _aesDecrypt(
  int sequence,
  Uint8List encrypted,
  Uint8List key, {
  Uint8List? iv,
}) {
  try {
    if (iv == null) {
      iv = Uint8List(16);
      ByteData.view(iv.buffer).setUint64(8, sequence);
    }
    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key(key), mode: encrypt.AESMode.cbc),
    );
    return Uint8List.fromList(
      encrypter.decryptBytes(encrypt.Encrypted(encrypted), iv: encrypt.IV(iv)),
    );
  } catch (e) {
    throw DownloadPoolException('Decryption failed', e);
  }
}
