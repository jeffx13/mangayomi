import 'dart:developer';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show Client;
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/subtitle_download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/subtitles/subtitle_file.dart';

class MDownloader {
  List<PageUrl> pageUrls;
  static const _concurrentDownloads = 3;
  final Chapter chapter;
  final List<Track>? subtitles;
  final String? subDownloadDir;

  /// What the video is asked with, and so its subtitles.
  final Map<String, String>? headers;

  /// Asked as the files are handed to the pool, so a pause or cancel that came
  /// while they were made ready still stops the download.
  final bool Function()? shouldStop;

  static Client? _client;
  static Client get httpClient =>
      _client ?? MClient.downloadClient(MClient.dohProvider);
  @visibleForTesting
  static set httpClient(Client client) => _client = client;

  MDownloader({
    required this.chapter,
    required this.pageUrls,
    required this.subtitles,
    required this.subDownloadDir,
    this.headers,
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
      final subtitled = await downloadSubtitles(
        tracks,
        '${subDownloadDir}_subtitles',
        (file) => fetchSubtitle(
          file,
          httpClient,
          video: pageUrls.firstOrNull?.url ?? '',
          headers: headers,
        ),
        _log,
      );
      if (!subtitled) {
        await downloadRepository.change(
          chapter.id!,
          (record) => record.subtitlesMissing = true,
        );
      }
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
