import 'dart:developer';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/download_retry.dart';
import 'package:mangayomi/services/download_manager/subtitle_download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';

class MDownloader {
  List<PageUrl> pageUrls;
  static const _concurrentDownloads = 3;
  final Chapter chapter;
  final List<Track>? subtitles;
  final String? subDownloadDir;

  /// Asked as the files are handed to the pool, so a pause or cancel that came
  /// while they were made ready still stops the download.
  final bool Function()? shouldStop;

  static var httpClient = MClient.httpClient(
    settings: MClient.downloadSettings,
  );

  MDownloader({
    required this.chapter,
    required this.pageUrls,
    required this.subtitles,
    required this.subDownloadDir,
    this.shouldStop,
  });

  void _log(String message) {
    if (kDebugMode) {
      log('[MDownloader] $message');
    }
  }

  void close() {
    // Cancel the task in the pool
    DownloadIsolatePool.instance.cancelTask('${chapter.id}');
  }

  Future<void> download(void Function(DownloadProgress) onProgress) async {
    try {
      await _downloadFilesWithProgress(pageUrls, onProgress);

      final tracks = subtitles ?? <Track>[];
      await downloadSubtitles(tracks, '${subDownloadDir}_subtitles', (
        track,
      ) async {
        final response = await withRetry(
          () => httpClient.get(Uri.parse(track.file ?? '')),
          3,
          (attempts, e) => MDownloaderException(
            'Operation failed after $attempts attempts',
            e,
          ),
          timeout: const Duration(seconds: 30),
        );
        return response.statusCode == 200 ? response.bodyBytes : null;
      }, _log);
      onProgress(
        DownloadProgress(
          1,
          1,
          chapter.manga.value!.itemType,
          isCompleted: true,
        ),
      );
    } catch (e) {
      throw MDownloaderException('Download failed', e);
    } finally {
      close();
    }
  }

  Future<void> _downloadFilesWithProgress(
    List<PageUrl> pageUrls,
    void Function(DownloadProgress) onProgress,
  ) async {
    final completer = Completer<void>();
    final taskId = '${chapter.id}';

    // Nothing is awaited from here: the pool forgets a cancel that came before.
    if (shouldStop?.call() ?? false) throw const DownloadCancelledException();
    await DownloadIsolatePool.instance.submitFileDownload(
      taskId: taskId,
      pageUrls: pageUrls,
      concurrentDownloads: _concurrentDownloads,
      itemType: chapter.manga.value!.itemType,
      onProgress: (progress) {
        onProgress(progress);
      },
      onComplete: () {
        if (!completer.isCompleted) {
          completer.complete();
        }
      },
      onError: (error) {
        if (!completer.isCompleted) {
          completer.completeError(error);
        }
      },
    );

    return completer.future;
  }
}

class MDownloaderException implements WrappedFailure {
  @override
  final String message;
  @override
  final dynamic originalError;

  MDownloaderException(this.message, [this.originalError]);

  @override
  String toString() =>
      'MDownloaderException: $message${originalError != null ? ' ($originalError)' : ''}';
}
