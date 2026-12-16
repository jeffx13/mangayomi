import 'dart:developer';
import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'dart:io';
import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_retry.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/download.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/ts_info.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/download_manager/subtitle_download.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:path/path.dart' as path;
import 'package:convert/convert.dart';

class M3u8Downloader {
  final String m3u8Url;
  final String downloadDir;
  final Map<String, String>? headers;
  final String fileName;
  final int concurrentDownloads;
  final Chapter chapter;
  final List<Track>? subtitles;
  final String? subDownloadDir;

  /// Asked once the playlist is read, before any segment is requested, so a
  /// pause or cancel that came during the fetch still stops the download.
  final bool Function()? shouldStop;

  /// Follows the lowest-bandwidth variant of a master playlist, not the
  /// highest.
  final bool smallestVariant;

  static var httpClient = MClient.httpClient(
    settings: MClient.downloadSettings,
  );

  M3u8Downloader({
    required this.m3u8Url,
    required this.downloadDir,
    required this.fileName,
    this.headers,
    required this.chapter,
    this.concurrentDownloads = 4,
    required this.subtitles,
    this.subDownloadDir,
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

  Future<(List<TsInfo>, Uint8List?, Uint8List?, int?)> _getTsList() async {
    try {
      final (playlistUri, m3u8Body) = await _getMediaPlaylist();
      requireSupportedM3u8(m3u8Body);
      final tsList = _parseTsList(playlistUri, m3u8Body);
      final mediaSequence = _extractMediaSequence(m3u8Body);

      _log("Total TS files to download: ${tsList.length}");

      final (key, iv) = await _getM3u8KeyAndIv(m3u8Body, playlistUri);
      if (key != null) _log("TS Key found");
      if (iv != null) _log("TS IV found");
      if (mediaSequence != null) _log("Media sequence: $mediaSequence");

      return (tsList, key, iv, mediaSequence);
    } catch (e) {
      throw M3u8DownloaderException('Failed to get TS list', e);
    }
  }

  Future<void> download(void Function(DownloadProgress) onProgress) async {
    // Do not repeat the episode title: Windows directory enumeration can fail
    // on the resulting long path even when segment writes succeeded.
    final tempDir = path.join(
      path.dirname(fileName),
      m3u8TempDirectoryName(chapter.id, m3u8Url),
    );
    // A source that signs a new URL per fetch strands the earlier attempt.
    for (final stale in await m3u8TempDirectoriesOf(
      Directory(path.dirname(fileName)),
      chapter.id,
    )) {
      if (stale.path != tempDir) {
        try {
          await stale.delete(recursive: true);
        } catch (_) {}
      }
    }
    await Directory(tempDir).create(recursive: true);

    try {
      final (tsList, key, iv, mediaSequence) = await _getTsList();

      if (tsList.isEmpty) {
        throw M3u8DownloaderException('Playlist contains no media segments');
      }
      if (shouldStop?.call() ?? false) {
        throw const DownloadCancelledException();
      }
      final tsListToDownload = await _filterExistingSegments(tsList, tempDir);
      _log('Downloading ${tsListToDownload.length} segments...');

      await _downloadSegmentsWithProgress(
        tsListToDownload,
        tsList.length,
        tempDir,
        key,
        iv,
        mediaSequence,
        onProgress,
      );
      await downloadSubtitles(
        subtitles ?? <Track>[],
        '${subDownloadDir ?? downloadDir}_subtitles',
        (track) async {
          final file = track.file?.trim() ?? '';
          if (file.isEmpty) return null;
          if (!file.startsWith('http')) return utf8.encode(file);
          final response = await _withRetry(
            () => httpClient.get(Uri.parse(file), headers: headers),
          );
          return response.statusCode == 200 ? response.bodyBytes : null;
        },
        _log,
      );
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

  Future<List<TsInfo>> _filterExistingSegments(
    List<TsInfo> tsList,
    String tempDir,
  ) async {
    return tsList.where((ts) {
      final file = File(path.join(tempDir, '${ts.name}.ts'));
      return !file.existsSync() || file.lengthSync() == 0;
    }).toList();
  }

  Future<void> _downloadSegmentsWithProgress(
    List<TsInfo> segments,
    int totalSegments,
    String tempDir,
    Uint8List? key,
    Uint8List? iv,
    int? mediaSequence,
    void Function(DownloadProgress) onProgress,
  ) async {
    final completer = Completer<void>();
    final taskId = 'm3u8_${chapter.id}';

    await DownloadIsolatePool.instance.submitM3u8Download(
      taskId: taskId,
      segments: segments,
      tempDir: tempDir,
      key: key,
      iv: iv,
      mediaSequence: mediaSequence,
      concurrentDownloads: concurrentDownloads,
      headers: headers,
      itemType: chapter.manga.value!.itemType,
      onProgress: (progress) {
        onProgress(
          DownloadProgress(
            totalSegments - segments.length + progress.completed,
            totalSegments,
            progress.itemType,
            segment: progress.segment,
          ),
        );
      },
      onComplete: () async {
        try {
          // Merge the segments after downloading
          await _mergeSegments(fileName, tempDir, totalSegments);

          // Clean up the temporary directory
          if (await Directory(tempDir).exists()) {
            try {
              await Directory(tempDir).delete(recursive: true);
            } catch (e) {
              _log('Warning: Failed to clean up temporary directory: $e');
            }
          }

          if (!completer.isCompleted) {
            completer.complete();
          }
        } catch (error, stackTrace) {
          if (!completer.isCompleted) {
            completer.completeError(error, stackTrace);
          }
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

  Future<String> _getM3u8Body(String url) async {
    final response = await httpClient
        .get(Uri.parse(url), headers: headers)
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) {
      throw M3u8DownloaderException('Failed to load m3u8 body');
    }
    return response.body;
  }

  Future<(Uri, String)> _getMediaPlaylist() async {
    var playlistUri = Uri.parse(m3u8Url);
    var body = await _withRetry(() => _getM3u8Body(playlistUri.toString()));

    // A source may return a master playlist even when the selected video URL
    // looks like a media playlist. Follow the highest-bandwidth variant before
    // interpreting playlist entries as TS segments.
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

  List<TsInfo> _parseTsList(Uri playlistUri, String body) {
    final lines = body.split('\n');
    final tsList = <TsInfo>[];
    var index = 0;

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      index++;
      final tsUrl = resolveM3u8Reference(playlistUri.toString(), line);
      tsList.add(TsInfo('TS_$index', tsUrl));
    }
    return tsList;
  }

  Future<(Uint8List?, Uint8List?)> _getM3u8KeyAndIv(
    String m3u8Body,
    Uri playlistUri,
  ) async {
    try {
      final encryption = m3u8EncryptionOf(m3u8Body);
      if (encryption == null) return (null, null);
      final keyUrl = resolveM3u8Reference(
        playlistUri.toString(),
        encryption.uri,
      );
      final response = await _withRetry(
        () => httpClient.get(Uri.parse(keyUrl), headers: headers),
      );
      if (response.statusCode != 200) {
        throw M3u8DownloaderException(
          'The key was refused (status ${response.statusCode})',
        );
      }
      return (Uint8List.fromList(response.bodyBytes), encryption.iv);
    } catch (e) {
      throw M3u8DownloaderException('Failed to get m3u8 key and IV', e);
    }
  }

  int? _extractMediaSequence(String content) {
    for (final line in content.split('\n')) {
      if (!line.startsWith('#EXT-X-MEDIA-SEQUENCE')) continue;
      return int.tryParse(line.substringAfter(':').trim());
    }
    return null;
  }
}

/// Throws for a media playlist whose segments cannot be saved by joining them:
/// an init section (#EXT-X-MAP) or byte ranges, as fragmented MP4 streams use.
void requireSupportedM3u8(String body) {
  for (final raw in body.split('\n')) {
    final line = raw.trim().toUpperCase();
    if (line.startsWith('#EXT-X-MAP:') ||
        line.startsWith('#EXT-X-BYTERANGE:')) {
      throw M3u8DownloaderException(
        'Fragmented MP4 streams (init section or byte ranges) are not supported',
      );
    }
  }
}

/// The attributes of a tag such as `METHOD=AES-128,URI="k"`, in any order,
/// keyed by upper-case name with quotes removed.
Map<String, String> m3u8Attributes(String attributes) => {
  for (final m in RegExp(
    r'([A-Za-z0-9-]+)=("[^"]*"|[^,]*)',
  ).allMatches(attributes))
    m.group(1)!.toUpperCase(): m.group(2)!.replaceAll('"', ''),
};

/// The key and IV an AES-128 playlist is encrypted with, or null when its
/// segments are plain. Throws for what cannot be decrypted correctly: another
/// method, a missing key URI, or a key that changes within the playlist.
({String uri, Uint8List? iv})? m3u8EncryptionOf(String body) {
  final keys = <({String method, String? uri, String? iv})>{};
  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (!line.toUpperCase().startsWith('#EXT-X-KEY:')) continue;
    final attributes = m3u8Attributes(line.substring(line.indexOf(':') + 1));
    keys.add((
      method: (attributes['METHOD'] ?? '').toUpperCase(),
      uri: attributes['URI'],
      iv: attributes['IV'],
    ));
  }
  if (keys.isEmpty) return null;
  if (keys.length > 1) {
    throw M3u8DownloaderException('The playlist changes its key part way');
  }
  final key = keys.single;
  if (key.method == 'NONE') return null;
  if (key.method != 'AES-128') {
    throw M3u8DownloaderException('Unsupported encryption: ${key.method}');
  }
  final uri = key.uri;
  if (uri == null || uri.isEmpty) {
    throw M3u8DownloaderException('The encrypted playlist names no key');
  }
  final iv = key.iv?.replaceFirst(RegExp('^0[xX]'), '');
  return (
    uri: uri,
    iv: iv == null ? null : Uint8List.fromList(hex.decode(iv.padLeft(32, '0'))),
  );
}

/// Resolves a playlist reference using URI semantics rather than string
/// concatenation. Mihon's video proxy routes child URLs through `/video/`; keep
/// that route rooted whether a manifest includes its leading slash or not.
String resolveM3u8Reference(String playlistUrl, String reference) {
  final base = Uri.parse(playlistUrl);
  final value = reference.trim();
  if (value.isEmpty) return base.toString();

  final parsed = Uri.parse(value);
  if (parsed.hasScheme) return parsed.toString();
  if (parsed.host.isNotEmpty) return base.resolve(value).toString();

  if (base.pathSegments.isNotEmpty &&
      base.pathSegments.first == 'video' &&
      parsed.pathSegments.isNotEmpty &&
      parsed.pathSegments.first == 'video') {
    return base
        .replace(
          path: parsed.path.startsWith('/') ? parsed.path : '/${parsed.path}',
          query: parsed.hasQuery ? parsed.query : null,
          fragment: parsed.hasFragment ? parsed.fragment : null,
        )
        .toString();
  }
  return base.resolve(value).toString();
}

/// Returns the highest-bandwidth variant URL, or with [smallest] the lowest,
/// when [body] is a master playlist. A media playlist returns null so callers
/// can parse its segment entries.
String? selectM3u8VariantUrl(
  String playlistUrl,
  String body, {
  bool smallest = false,
}) {
  final lines = body.split('\n');
  String? bestUrl;
  var bestBandwidth = -1;
  int? pendingBandwidth;

  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    if (line.toUpperCase().startsWith('#EXT-X-STREAM-INF:')) {
      final bandwidth = RegExp(
        r'(?:^|,)BANDWIDTH=(\d+)',
        caseSensitive: false,
      ).firstMatch(line)?.group(1);
      pendingBandwidth = int.tryParse(bandwidth ?? '') ?? 0;
      continue;
    }
    if (pendingBandwidth == null || line.startsWith('#')) continue;

    final resolved = resolveM3u8Reference(playlistUrl, line);
    if (bestUrl == null ||
        (smallest
            ? pendingBandwidth <= bestBandwidth
            : pendingBandwidth >= bestBandwidth)) {
      bestUrl = resolved;
      bestBandwidth = pendingBandwidth;
    }
    pendingBandwidth = null;
  }
  return bestUrl;
}

class M3u8DownloaderException implements WrappedFailure {
  @override
  final String message;
  @override
  final dynamic originalError;

  M3u8DownloaderException(this.message, [this.originalError]);

  @override
  String toString() =>
      'M3u8DownloaderException: $message${originalError != null ? ' ($originalError)' : ''}';
}

/// Short, source-specific name prevents long Windows paths and mixing variants.
/// The chapter id leads so [m3u8TempDirectoriesOf] can find it again.
String m3u8TempDirectoryName(int? chapterId, String url) =>
    '.tmp_hls_${chapterId}_${sha256.convert(utf8.encode(url)).toString().substring(0, 16)}';

/// The segment folders chapter [chapterId] left in [dir], whatever stream URL
/// named them.
Future<List<Directory>> m3u8TempDirectoriesOf(
  Directory dir,
  int? chapterId,
) async {
  if (!await dir.exists()) return const [];
  final prefix = '.tmp_hls_${chapterId}_';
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
