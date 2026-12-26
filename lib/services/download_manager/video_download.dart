import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:http/http.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/download_retry.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:path/path.dart' as path;

/// Saves a video as it streams in, going on where a pause or a failed attempt
/// left it.
Future<void> downloadVideo(
  PageUrl pageUrl,
  Client client,
  SendPort replyPort,
) async {
  final file = File(pageUrl.fileName!);
  // Moved into place whole: a cancelled run left a short video that
  // played as the download.
  final part = File('${file.path}.part');
  final meta = File('${part.path}.meta');
  await retryDownload(() async {
    // A pause or a failed attempt leaves the bytes received so far; the
    // download goes on from there if the server still has the same file.
    final saved = await _readPartMeta(meta);
    final held = saved != null && await part.exists() ? await part.length() : 0;
    if (saved != null && held == saved.total) {
      await part.rename(file.path);
      await _deleteQuietly(meta);
      return;
    }
    final resumeFrom = saved != null && held > 0 && held < saved.total
        ? held
        : 0;
    var request = Request('GET', Uri.parse(pageUrl.url));
    request.headers.addAll(pageUrl.headers ?? {});
    if (resumeFrom > 0) {
      request.headers.removeWhere(
        (name, _) => name.toLowerCase() == HttpHeaders.rangeHeader,
      );
      request.headers[HttpHeaders.rangeHeader] = 'bytes=$resumeFrom-';
      if (saved!.validator.isNotEmpty) {
        request.headers[HttpHeaders.ifRangeHeader] = saved.validator;
      }
    }
    // Without it a send after a Wi-Fi drop hangs for good, with no retry.
    StreamedResponse response = await client
        .send(request)
        .timeout(const Duration(seconds: 30));
    // 206 too: some sources send `Range: bytes=0-` and are answered with it.
    if (response.statusCode < 200 || response.statusCode >= 300) {
      await response.stream.listen((_) {}).cancel();
      // The saved bytes do not fit the file any more: start over.
      if (resumeFrom > 0 && response.statusCode == 416) {
        await _discardPart(part, meta);
      }
      final limited = RateLimitedException.fromResponse(
        response.statusCode,
        response.headers['retry-after'],
      );
      if (limited != null) throw limited;
      throw DownloadPoolException(
        'Failed to download file: ${path.basename(pageUrl.fileName!)} '
        '(status ${response.statusCode})',
      );
    }
    final range = parseContentRange(response.headers['content-range']);
    var append = false;
    if (resumeFrom > 0 && response.statusCode == 206) {
      if (range?.start != resumeFrom || range?.total != saved!.total) {
        await response.stream.listen((_) {}).cancel();
        await _discardPart(part, meta);
        throw DownloadPoolException(
          'The server did not continue from byte $resumeFrom',
        );
      }
      append = true;
    }
    int total = append
        ? saved!.total
        : response.statusCode == 206
        ? range?.total ?? 0
        : response.contentLength ?? 0;
    int received = append ? resumeFrom : 0;
    // Each report is a database write on the main isolate: one per percent, and
    // one a second where a percent takes longer, or no speed could be told.
    int lastPercent = -1;
    final progressWatch = Stopwatch()..start();

    // Opened by the first bytes: a web page must not replace what is saved.
    IOSink? sink;
    try {
      // No bytes for 30 s is a stall: fail and retry.
      await for (var value in response.stream.timeout(
        const Duration(seconds: 30),
        onTimeout: (sink) => sink.addError(
          TimeoutException('Download stalled (no data for 30s)'),
        ),
      )) {
        if (sink == null) {
          if (!append) {
            if (isWebPage(value)) {
              throw DownloadPoolException(
                'A web page came instead of the video: '
                '${path.basename(pageUrl.fileName!)}',
              );
            }
            await _writePartMeta(meta, response, total);
          }
          sink = part.openWrite(
            mode: append ? FileMode.append : FileMode.write,
          );
        }
        sink.add(value);
        received += value.length;
        final percent = total > 0 ? (received / total * 100).toInt() : -1;
        final shouldSend = percent >= 0
            ? percent != lastPercent ||
                  progressWatch.elapsedMilliseconds >= 1000
            : progressWatch.elapsedMilliseconds >= 250;
        if (shouldSend) {
          lastPercent = percent;
          progressWatch.reset();
          try {
            replyPort.send(
              DownloadProgress(
                percent < 0 ? 0 : percent,
                100,
                ItemType.anime,
                bytes: received,
                totalBytes: total > 0 ? total : null,
              ),
            );
          } catch (_) {}
        }
      }
    } finally {
      await sink?.flush();
      await sink?.close();
    }
    if (sink == null) {
      throw DownloadPoolException(
        'Nothing came for ${path.basename(pageUrl.fileName!)}',
      );
    }
    await part.rename(file.path);
    await _deleteQuietly(meta);
  }, 3);
}

/// Whether [bytes] begin a web page, which a server may answer with where the
/// video or a part of it was asked for.
bool isWebPage(List<int> bytes) {
  var i = 0;
  // Past a byte order mark and blank space.
  while (i < bytes.length &&
      const [0xEF, 0xBB, 0xBF, 0x20, 0x09, 0x0A, 0x0D].contains(bytes[i])) {
    i++;
  }
  return i < bytes.length && bytes[i] == 0x3C;
}

/// A `Content-Range: bytes start-end/total` header; null when it is missing,
/// unreadable or has no total.
({int start, int total})? parseContentRange(String? header) {
  final match = RegExp(
    r'^bytes\s+(\d+)-\d+/(\d+)$',
    caseSensitive: false,
  ).firstMatch(header?.trim() ?? '');
  if (match == null) return null;
  return (start: int.parse(match.group(1)!), total: int.parse(match.group(2)!));
}

/// Which file a `.part` belongs to, for `If-Range`.
typedef _PartMeta = ({int total, String validator});

Future<_PartMeta?> _readPartMeta(File meta) async {
  try {
    final lines = (await meta.readAsString()).split('\n');
    final total = int.tryParse(lines[0]);
    return total == null || total <= 0
        ? null
        : (total: total, validator: lines.length > 1 ? lines[1] : '');
  } catch (_) {
    return null;
  }
}

/// Records what the `.part` file being written is, so a later attempt may
/// continue it. A body of unknown or encoded length cannot be continued.
Future<void> _writePartMeta(File meta, StreamedResponse response, int total) {
  if (total <= 0 || response.headers['content-encoding'] != null) {
    return _deleteQuietly(meta);
  }
  final etag = response.headers['etag'];
  final validator = etag != null && !etag.startsWith('W/')
      ? etag
      : response.headers['last-modified'] ?? '';
  return meta.writeAsString('$total\n$validator');
}

Future<void> _discardPart(File part, File meta) async {
  await _deleteQuietly(part);
  await _deleteQuietly(meta);
}

Future<void> _deleteQuietly(File file) async {
  try {
    if (await file.exists()) await file.delete();
  } catch (_) {}
}
