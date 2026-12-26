import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:isolate';

import 'package:http/http.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/download_retry.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/download_manager/video_download.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:path/path.dart' as path;

/// Parameters for file download
class FileDownloadParams {
  final List<PageUrl> pageUrls;
  final int concurrentDownloads;
  final ItemType itemType;

  FileDownloadParams({
    required this.pageUrls,
    required this.concurrentDownloads,
    required this.itemType,
  });
}

/// Process a file download: up to `concurrentDownloads` files at once, each
/// slot refilled as it frees. Every writer has settled before the reply.
Future<void> processFileDownload(
  FileDownloadParams params,
  SendPort replyPort,
  Client client,
) async {
  int completed = 0;
  final total = params.pageUrls.length;
  final queue = Queue<PageUrl>.from(params.pageUrls);
  Exception? failure;
  Future<void> worker() async {
    while (queue.isNotEmpty && failure == null) {
      final pageUrl = queue.removeFirst();
      try {
        await _downloadFile(pageUrl, client, params.itemType, replyPort);
        if (params.itemType != ItemType.anime) {
          completed++;
          replyPort.send(DownloadProgress(completed, total, params.itemType));
        }
      } catch (error) {
        failure ??= DownloadPoolException(
          'Error downloading ${pageUrl.fileName}',
          error,
        );
      }
    }
  }

  await Future.wait(
    List.generate(params.concurrentDownloads.clamp(1, 8), (_) => worker()),
  );
  final failed = failure;
  if (failed != null) {
    replyPort.send(failed);
  } else {
    replyPort.send(DownloadComplete());
  }
}

/// Saves one file, a page image or a video.
Future<void> _downloadFile(
  PageUrl pageUrl,
  Client client,
  ItemType itemType,
  SendPort replyPort,
) async {
  try {
    if (itemType != ItemType.anime) {
      await _downloadPage(pageUrl, client);
    } else {
      await downloadVideo(pageUrl, client, replyPort);
    }
  } catch (e) {
    throw DownloadPoolException(
      'Failed to process file: ${path.basename(pageUrl.fileName!)}',
      e,
    );
  }
}

Future<void> _downloadPage(PageUrl pageUrl, Client client) async {
  final response = await retryDownload(() async {
    final response = await client
        .get(Uri.parse(pageUrl.url), headers: pageUrl.headers)
        .timeout(const Duration(seconds: 30));
    final limited = RateLimitedException.fromResponse(
      response.statusCode,
      response.headers['retry-after'],
    );
    if (limited != null) throw limited;
    if (response.statusCode == 200 && isNotPageImage(response.bodyBytes)) {
      throw DownloadPoolException(
        'Not an image: ${path.basename(pageUrl.fileName!)}',
      );
    }
    return response;
  }, 3);
  if (response.statusCode != 200) {
    throw DownloadPoolException(
      'Failed to download file: ${path.basename(pageUrl.fileName!)} '
      '(status ${response.statusCode})',
    );
  }

  final bytes = response.bodyBytes;
  final realExt = detectImageExtension(bytes);
  // fileName has none: the extension is read from the bytes.
  final targetFile = File(path.setExtension(pageUrl.fileName!, realExt));
  // Moved into place whole: a cut page would count as done.
  final part = File('${targetFile.path}.part');
  await part.writeAsBytes(bytes, flush: true);
  await part.rename(targetFile.path);
}
