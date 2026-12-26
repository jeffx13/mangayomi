import 'dart:developer';
import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'dart:io';
import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show Client, Request;
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/http/hls_ads.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_retry.dart';
import 'package:mangayomi/services/download_manager/m3u8/m3u8_playlist.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/ts_info.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/subtitle_download.dart';
import 'package:mangayomi/services/downloaded_chapter.dart'
    show segmentFolderPrefix;
import 'package:mangayomi/services/subtitles/subtitle_file.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as path;

class M3u8Downloader {
  final String m3u8Url;
  final String downloadDir;
  final Map<String, String>? headers;
  final String fileName;
  static const _concurrentDownloads = 4;
  final Chapter chapter;
  final List<Track>? subtitles;

  /// Asked once the playlist is read, before any segment is requested, so a
  /// pause or cancel that came during the fetch still stops the download.
  final bool Function()? shouldStop;

  /// Follows the lowest-bandwidth variant of a master playlist, not the
  /// highest.
  final bool smallestVariant;

  /// Set where the sound has a playlist of its own, see [hasSeparateSound].
  bool separateSound = false;

  static Client? _client;
  static Client get httpClient =>
      _client ?? MClient.downloadClient(MClient.dohProvider);
  @visibleForTesting
  static set httpClient(Client client) => _client = client;

  M3u8Downloader({
    required this.m3u8Url,
    required this.downloadDir,
    required this.fileName,
    this.headers,
    required this.chapter,
    required this.subtitles,
    this.shouldStop,
    this.smallestVariant = false,
  });

  void _log(String message) {
    if (kDebugMode) {
      log('[M3u8Downloader] $message');
    }
    AppLogger.log(message);
  }

  void close() {
    DownloadIsolatePool.instance.cancelTask('m3u8_${chapter.id}');
  }

  Future<T> _withRetry<T>(Future<T> Function() operation) => withRetry(
    operation,
    3,
    (attempts, e) =>
        M3u8DownloaderException('Operation failed after $attempts attempts', e),
    timeout: const Duration(seconds: 30),
  );

  /// The sound renditions that go with the variant taken here: their segments
  /// are not among its own.
  Future<List<M3u8Sound>> soundRenditions() async => m3u8SoundRenditions(
    m3u8Url,
    await _withRetry(() => _getM3u8Body(m3u8Url)),
    smallest: smallestVariant,
  );

  Future<(List<TsInfo>, String)> _getTsList() async {
    try {
      var (playlistUri, m3u8Body) = await _getMediaPlaylist();
      if (settingsRepository.currentOrNull?.skipStreamAds ?? true) {
        m3u8Body = await withoutHlsAds(
          m3u8Body,
          playlistUri,
          head: separateSound
              ? null
              : (segment) => hlsSegmentHead(
                  httpClient,
                  Request('GET', segment)..headers.addAll(headers ?? const {}),
                ),
        );
      }
      final tsList = m3u8Segments(playlistUri.toString(), m3u8Body);

      _log("Total TS files to download: ${tsList.length}");

      await _getKeys(tsList);

      return (tsList, _shapeOf(m3u8Body));
    } catch (e) {
      throw M3u8DownloaderException('Failed to get TS list', e);
    }
  }

  Future<void> download(void Function(DownloadProgress) onProgress) async {
    try {
      final (tsList, shape) = await _getTsList();

      if (tsList.isEmpty) {
        throw M3u8DownloaderException('Playlist contains no media segments');
      }
      if (shouldStop?.call() ?? false) {
        throw const DownloadCancelledException();
      }
      final tempDir = await _segmentFolder(shape, tsList);
      final missing = await _filterExistingSegments(tsList, tempDir);
      // Checking the saved part takes a request, and the pool forgets a stop
      // that came before the next one.
      if (shouldStop?.call() ?? false) {
        throw const DownloadCancelledException();
      }
      _log('Downloading ${missing.length} segments...');

      await _fetchSegments(
        missing,
        tempDir,
        (progress) => onProgress(
          DownloadProgress(
            tsList.length - missing.length + progress.completed,
            tsList.length,
            progress.itemType,
            bytes: progress.bytes,
          ),
        ),
      );
      await _mergeSegments(fileName, tempDir, tsList.length);
      try {
        await Directory(tempDir).delete(recursive: true);
      } catch (e) {
        _log('Warning: Failed to clean up temporary directory: $e');
      }
      final subtitled = await downloadSubtitles(
        subtitles ?? <Track>[],
        '${downloadDir}_subtitles',
        (file) =>
            fetchSubtitle(file, httpClient, video: m3u8Url, headers: headers),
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
      AppLogger.log("Download failed", logLevel: LogLevel.error);
      AppLogger.log(e.toString(), logLevel: LogLevel.error);
      throw M3u8DownloaderException('Download failed', e);
    } finally {
      close();
    }
  }

  /// The folder for the segments of a stream of this [shape], with those an
  /// earlier attempt left where they are of the same stream. A source may sign a
  /// new address for every visit, so the address alone does not tell.
  Future<String> _segmentFolder(String shape, List<TsInfo> segments) async {
    final parent = path.dirname(fileName);
    final folder = path.join(parent, m3u8TempDirectoryName(chapter.id, shape));
    for (final stale in await m3u8TempDirectoriesOf(
      Directory(parent),
      chapter.id,
    )) {
      if (stale.path != folder) {
        try {
          await stale.delete(recursive: true);
        } catch (_) {}
      }
    }
    await Directory(folder).create(recursive: true);
    final address = File(path.join(folder, 'address'));
    if (await address.exists() && await address.readAsString() == m3u8Url) {
      return folder;
    }
    // Two qualities can be cut alike: the last saved segment is asked for
    // again and has to come out the same.
    final missing = {
      for (final ts in await _filterExistingSegments(segments, folder)) ts.name,
    };
    final kept = segments.where((ts) => !missing.contains(ts.name)).lastOrNull;
    if (kept != null) {
      final check = Directory(path.join(folder, 'check'));
      await check.create();
      await _fetchSegments([kept], check.path, (_) {});
      final saved = await File(path.join(folder, '${kept.name}.ts'))
          .readAsBytes();
      final fresh = await File(path.join(check.path, '${kept.name}.ts'))
          .readAsBytes();
      if (listEquals(saved, fresh)) {
        await check.delete(recursive: true);
      } else {
        await Directory(folder).delete(recursive: true);
        await Directory(folder).create();
      }
    }
    await address.writeAsString(m3u8Url);
    return folder;
  }

  /// What stays of a media playlist when its addresses change.
  String _shapeOf(String body) => [
    for (final line in body.split('\n').map((l) => l.trim()))
      if (line.startsWith('#EXTINF:'))
        line.split(',').first
      else if (line.startsWith('#EXT-X-MEDIA-SEQUENCE:') ||
          line.startsWith('#EXT-X-BYTERANGE:'))
        line,
  ].join('\n');

  Future<List<TsInfo>> _filterExistingSegments(
    List<TsInfo> tsList,
    String tempDir,
  ) async {
    return tsList.where((ts) {
      final file = File(path.join(tempDir, '${ts.name}.ts'));
      return !file.existsSync() || file.lengthSync() == 0;
    }).toList();
  }

  Future<void> _fetchSegments(
    List<TsInfo> segments,
    String directory,
    void Function(DownloadProgress) onProgress,
  ) async {
    final completer = Completer<void>();

    await DownloadIsolatePool.instance.submitM3u8Download(
      taskId: 'm3u8_${chapter.id}',
      segments: segments,
      tempDir: directory,
      concurrentDownloads: _concurrentDownloads,
      headers: headers,
      itemType: chapter.manga.value!.itemType,
      onProgress: onProgress,
      onComplete: () {
        if (!completer.isCompleted) completer.complete();
      },
      onError: (error) {
        if (!completer.isCompleted) completer.completeError(error);
      },
    );

    return completer.future;
  }

  Future<void> _mergeSegments(
    String outputFile,
    String tempDir,
    int totalSegments,
  ) async {
    _log('Merging segments...');
    try {
      await _mergeTsToMp4(outputFile, tempDir, totalSegments);
      _log('Merge completed successfully');
    } catch (e) {
      throw M3u8DownloaderException('Failed to merge segments', e);
    }
  }

  Future<void> _mergeTsToMp4(
    String fileName,
    String directory,
    int total,
  ) async {
    try {
      await Isolate.run(() => mergeM3u8Segments(fileName, directory, total));
    } catch (e) {
      throw M3u8DownloaderException('Failed to merge TS files', e);
    }
  }

  /// What [url] answers with, from its first bytes: true for a playlist, false
  /// for a video file, null for neither.
  static Future<bool?> answersWithPlaylist(
    String url,
    Map<String, String> headers,
  ) async {
    try {
      final request = Request('GET', Uri.parse(url))
        ..headers.addAll(headers)
        ..headers[HttpHeaders.rangeHeader] = 'bytes=0-1023';
      final response = await httpClient
          .send(request)
          .timeout(const Duration(seconds: 30));
      final head = <int>[];
      // Leaving the loop hangs up, where a server ignores the range.
      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 30),
      )) {
        head.addAll(chunk);
        if (head.length >= 16) break;
      }
      if (response.statusCode != 200 && response.statusCode != 206) return null;
      final type = response.headers['content-type']?.toLowerCase() ?? '';
      final start = utf8.decode(head.take(16).toList(), allowMalformed: true);
      if (start.trimLeft().startsWith('#EXTM3U') || type.contains('mpegurl')) {
        return true;
      }
      final isFile =
          type.startsWith('video/') ||
          start.length > 8 && start.substring(4, 8) == 'ftyp';
      return isFile ? false : null;
    } catch (e) {
      AppLogger.log('Could not tell what $url holds: $e');
      return null;
    }
  }

  Future<String> _getM3u8Body(String url) async {
    // A source may give the playlist itself.
    if (url.startsWith('data:')) {
      return utf8.decode(Uri.parse(url).data!.contentAsBytes());
    }
    final response = await httpClient
        .get(Uri.parse(url), headers: headers)
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw M3u8DownloaderException('Failed to load m3u8 body');
    }
    // Playlists are UTF-8, which servers seldom say.
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }

  Future<(Uri, String)> _getMediaPlaylist() async {
    var playlistUri = Uri.parse(m3u8Url);
    var body = await _withRetry(() => _getM3u8Body(playlistUri.toString()));

    // A source may name a master playlist where a media one is expected.
    for (var depth = 0; depth < 5; depth++) {
      final variantUrl = selectM3u8VariantUrl(
        playlistUri.toString(),
        body,
        smallest: smallestVariant,
      );
      if (variantUrl == null) return (playlistUri, body);
      playlistUri = Uri.parse(variantUrl);
      body = await _withRetry(() => _getM3u8Body(playlistUri.toString()));
    }
    throw M3u8DownloaderException('Too many nested m3u8 playlists');
  }

  /// Each key the pieces name, asked for once.
  Future<void> _getKeys(List<TsInfo> pieces) async {
    final keys = <String, Uint8List>{};
    for (final piece in pieces) {
      final url = piece.encryption?.url;
      if (url == null) continue;
      piece.key = keys[url] ??= await _getKey(url);
    }
  }

  Future<Uint8List> _getKey(String url) async {
    try {
      final response = await _withRetry(
        () => httpClient.get(Uri.parse(url), headers: headers),
      );
      if (response.statusCode != 200) {
        throw M3u8DownloaderException(
          'The key was refused (status ${response.statusCode})',
        );
      }
      return Uint8List.fromList(response.bodyBytes);
    } catch (e) {
      throw M3u8DownloaderException('Failed to get the m3u8 key', e);
    }
  }
}

/// Short, stream-specific name prevents long Windows paths and mixing variants.
/// The chapter id leads so [m3u8TempDirectoriesOf] can find it again.
String m3u8TempDirectoryName(int? chapterId, String stream) =>
    '${segmentFolderPrefix(chapterId)}'
    '${sha256.convert(utf8.encode(stream)).toString().substring(0, 16)}';

/// The segment folders chapter [chapterId] left in [dir], whatever stream URL
/// named them.
Future<List<Directory>> m3u8TempDirectoriesOf(
  Directory dir,
  int? chapterId,
) async {
  if (!await dir.exists()) return const [];
  final prefix = segmentFolderPrefix(chapterId);
  return [
    await for (final e in dir.list())
      if (e is Directory && path.basename(e.path).startsWith(prefix)) e,
  ];
}

Future<void> mergeM3u8Segments(
  String output,
  String directory,
  int total,
) async {
  if (total <= 0) throw StateError('No segments to merge');
  final partial = File('$output.part');
  final sink = partial.openWrite();
  try {
    try {
      for (var index = 1; index <= total; index++) {
        final file = File(path.join(directory, 'TS_$index.ts'));
        if (!await file.exists() || await file.length() == 0) {
          throw StateError('Missing or empty segment $index');
        }
        await sink.addStream(file.openRead());
      }
      await sink.flush();
    } finally {
      await sink.close();
    }
    await partial.rename(output);
  } catch (_) {
    if (await partial.exists()) await partial.delete();
    rethrow;
  }
}
