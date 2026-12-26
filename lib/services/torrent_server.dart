import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/backup_exclusion.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/source_failure.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/ffi/torrent_server_ffi.dart' as libmtorrentserver_ffi;
import 'package:mangayomi/utils/platform_utils.dart';

Never _noPeers() => throw SourceFailure(
  localizedMessage((l10n) => l10n.torrent_no_peers),
  SourceProblem.timedOut,
);

String _buildQueryString(Map<String, List<String>> parameters) {
  final segments = <String>[];
  parameters.forEach((key, values) {
    for (final value in values) {
      segments.add(
        '${Uri.encodeQueryComponent(key)}=${Uri.encodeQueryComponent(value)}',
      );
    }
  });
  return segments.join('&');
}

/// The infohash `/torrent/add` answers with; its error reply is JSON with an
/// `error` field and a failure status.
@visibleForTesting
String parseInfohash(int statusCode, String body) {
  final text = body.trim();
  if (statusCode == 200 &&
      RegExp(r'^([0-9a-fA-F]{40}|[0-9a-fA-F]{64})$').hasMatch(text)) {
    return text;
  }
  String? message;
  try {
    final decoded = jsonDecode(text);
    if (decoded is Map) message = decoded['error']?.toString();
  } catch (_) {}
  throw Exception(message ?? 'Torrent server error ($statusCode)');
}

/// Whether a reply to `GET /` came from this app's torrent server rather than
/// another local service on the saved port.
@visibleForTesting
bool isTorrentServerGreeting(int statusCode, String body) =>
    statusCode == 200 && body.startsWith('Torrent server is running');

/// Returns [body] for a 200 reply and otherwise throws with its first line.
@visibleForTesting
String requireOkReply(int statusCode, String body) {
  if (statusCode == 200) return body;
  final line = body.trim().split('\n').first.trim();
  throw Exception(
    line.isEmpty || line.startsWith('<')
        ? 'Torrent request failed ($statusCode)'
        : line,
  );
}

/// The peers of the torrent in the server's reply to `/torrent/torrents`, and
/// how much of its [file] is on this device, from 0 to 1.
@visibleForTesting
({int peers, double done})? parseTorrentProgress(String body, String file) {
  try {
    final torrent = (jsonDecode(body) as Map)['Torrents'][0] as Map;
    final onDisk = torrent['Files']['OnDisk'] as List?;
    var done = 0.0;
    for (final entry in onDisk ?? const []) {
      if (entry['FileName'] != file) continue;
      final size = entry['FileSizeBytes'] as num;
      if (size > 0) done = (entry['BytesDownloaded'] as num) / size;
    }
    return (peers: torrent['ActivePeers'] as int, done: done);
  } catch (_) {
    return null;
  }
}

const _metadataTimeout = Duration(seconds: 60);

List<String> _normalizeHttpUrls(Iterable<String> values) {
  final normalized = <String>[];
  final seen = <String>{};
  for (final value in values) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) continue;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) continue;
    if (uri.scheme != 'http' && uri.scheme != 'https') continue;
    final normalizedValue = uri.toString();
    if (seen.add(normalizedValue)) {
      normalized.add(normalizedValue);
    }
  }
  return normalized;
}

(List<String>, List<String>) _extractMagnetFallbacks(String magnetUrl) {
  final uri = Uri.tryParse(magnetUrl);
  if (uri == null || uri.scheme != 'magnet') {
    return (const [], const []);
  }

  final sources = _normalizeHttpUrls([
    ...uri.queryParametersAll['xs'] ?? const [],
    ...uri.queryParametersAll['as'] ?? const [],
  ]);
  final webseeds = _normalizeHttpUrls(uri.queryParametersAll['ws'] ?? const []);
  return (sources, webseeds);
}

List<String> _mergeTorrentFallbacks(
  Iterable<String> base,
  Iterable<String> discovered,
) {
  return _normalizeHttpUrls([...base, ...discovered]);
}

String _normalizeInfoHash(String hash) =>
    MTorrentServer.normalizeInfoHash(hash);

class MTorrentServer {
  static String normalizeInfoHash(String hash) {
    final clean = hash.trim();
    if (clean.length == 40) return clean.toLowerCase();
    if (clean.length == 32) {
      const base32Chars = 'abcdefghijklmnopqrstuvwxyz234567';
      final lower = clean.toLowerCase();
      int buffer = 0;
      int bitsLeft = 0;
      final bytes = <int>[];
      for (int i = 0; i < lower.length; i++) {
        final val = base32Chars.indexOf(lower[i]);
        if (val < 0) return clean;
        buffer = (buffer << 5) | val;
        bitsLeft += 5;
        if (bitsLeft >= 8) {
          bitsLeft -= 8;
          bytes.add((buffer >> bitsLeft) & 0xFF);
        }
      }
      if (bytes.length == 20) {
        return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      }
    }
    return clean;
  }

  final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});

  // Torrents of a player that the next episode's player replaced; they are
  // removed once the new player knows which ones it still uses.
  static final Set<String> _handedOver = {};

  static void handOver(Iterable<String> hashes) =>
      _handedOver.addAll(hashes.map(normalizeInfoHash));

  void settleHandOver(Iterable<String> inUse) {
    final used = inUse.map(normalizeInfoHash).toSet();
    final stale = _handedOver.difference(used).toList();
    _handedOver.clear();
    for (final hash in stale) {
      removeTorrent(hash);
    }
  }

  Future<bool> removeTorrent(String? inforHash) async {
    if (inforHash == null || inforHash.isEmpty) return false;
    final cleanHash = normalizeInfoHash(inforHash);
    try {
      final res = await http.delete(
        Uri.parse("$_baseUrl/torrent/remove?infohash=$cleanHash"),
      );
      if (res.statusCode == 200 || res.statusCode == 202) {
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// What the torrent behind a [stream] address of the server has so far.
  Future<({int peers, double done})?> progress(Uri stream) async {
    final hash = stream.queryParameters['infohash'];
    final file = stream.queryParameters['file'];
    if (hash == null || file == null) return null;
    try {
      final res = await http
          .get(
            Uri.parse(
              '$_baseUrl/torrent/torrents?infohash=${normalizeInfoHash(hash)}',
            ),
          )
          .timeout(const Duration(seconds: 5));
      return res.statusCode == 200
          ? parseTorrentProgress(res.body, file)
          : null;
    } catch (_) {
      return null;
    }
  }

  Future<bool> check() async {
    if (_baseUrl == "http://127.0.0.1:0") return false;
    try {
      final res = await http.get(Uri.parse("$_baseUrl/"));
      return isTorrentServerGreeting(res.statusCode, res.body);
    } catch (_) {
      return false;
    }
  }

  Future<String> getInfohash(
    String url,
    bool isFilePath, {
    List<String> sources = const [],
    List<String> webseeds = const [],
  }) async {
    try {
      final Uint8List torrentByte;
      if (isFilePath) {
        torrentByte = File(url).readAsBytesSync();
      } else {
        final res = await http.get(Uri.parse(url));
        requireOkReply(res.statusCode, res.body);
        torrentByte = res.bodyBytes;
      }
      var request = MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/torrent/add'),
      );

      request.files.add(
        MultipartFile.fromBytes('file', torrentByte, filename: 'file.torrent'),
      );
      request.fields.addAll({
        for (final source in sources) 'source': source,
        for (final webseed in webseeds) 'webseed': webseed,
      });
      final response = await http.send(request);
      return parseInfohash(
        response.statusCode,
        await response.stream.bytesToString(),
      );
    } catch (e) {
      rethrow;
    }
  }

  static Future<void>? _starting;

  /// What a run that was ended left behind, on iOS among the app's documents
  /// and counted nowhere: only a start of the server sweeps, and there may be
  /// none again.
  Future<void> sweepLeftovers() async {
    if (!isIOS) return;
    final folder = await StorageProvider().getBtDirectory();
    if (folder == null || !await folder.exists()) return;
    if (await check() || _starting != null) return;
    // All at once, so that no server starts in between.
    for (final entry in folder.listSync()) {
      try {
        entry.deleteSync(recursive: true);
      } on FileSystemException {
        // The server's own start sweeps again.
      }
    }
  }

  // Concurrent callers share one start.
  Future<void> _ensureRunning() {
    return _starting ??= () async {
      try {
        if (await check()) return;
        final path = (await StorageProvider().getBtDirectory())!.path;
        // Gigabytes that can be fetched again.
        await excludeFromBackup(path);
        final config = jsonEncode({"path": path, "address": "127.0.0.1:0"});
        int port = 0;
        if (isMobile) {
          const channel = MethodChannel(
            'com.kodjodevf.mangayomi.libmtorrentserver',
          );
          port = await channel.invokeMethod('start', {"config": config});
        } else {
          port = await Isolate.run(() async {
            return libmtorrentserver_ffi.start(config);
          });
        }
        _setBtServerPort(port);
      } finally {
        _starting = null;
      }
    }();
  }

  Future<(List<Video>, String?)> getTorrentPlaylist(
    String? url,
    String? archivePath, {
    List<String> sources = const [],
    List<String> webseeds = const [],
  }) async {
    try {
      final isFilePath = archivePath?.isNotEmpty ?? false;
      await _ensureRunning();
      url = isFilePath ? archivePath! : url!;
      bool isMagnet = url.startsWith("magnet:?");
      final magnetFallbacks = _extractMagnetFallbacks(url);
      final mergedSources = _mergeTorrentFallbacks(sources, magnetFallbacks.$1);
      final mergedWebseeds = _mergeTorrentFallbacks(
        webseeds,
        magnetFallbacks.$2,
      );
      final remoteTorrentSources = !isMagnet && !isFilePath
          ? _normalizeHttpUrls([url])
          : const <String>[];
      final effectiveSources = _mergeTorrentFallbacks(
        mergedSources,
        remoteTorrentSources,
      );
      String finalUrl = "";
      String? infohash;
      if (!isMagnet) {
        infohash = await getInfohash(
          url,
          isFilePath,
          sources: effectiveSources,
          webseeds: mergedWebseeds,
        );
        finalUrl =
            '$_baseUrl/torrent/play?${_buildQueryString({
              'infohash': [infohash],
              if (effectiveSources.isNotEmpty) 'source': effectiveSources,
              if (mergedWebseeds.isNotEmpty) 'webseed': mergedWebseeds,
            })}';
      } else {
        finalUrl =
            '$_baseUrl/torrent/play?${_buildQueryString({
              'magnet': [url],
              if (effectiveSources.isNotEmpty) 'source': effectiveSources,
              if (mergedWebseeds.isNotEmpty) 'webseed': mergedWebseeds,
            })}';
      }

      final playlistRes = await http
          .get(Uri.parse(finalUrl))
          .timeout(_metadataTimeout, onTimeout: _noPeers);
      // The server gives up on a magnet's metadata with a JSON 504.
      if (playlistRes.statusCode == 504) _noPeers();
      final masterPlaylist = requireOkReply(
        playlistRes.statusCode,
        playlistRes.body,
      );
      final videoList = <Video>[];
      const separator = "#EXTINF:";
      for (var e in masterPlaylist.substringAfter(separator).split(separator)) {
        final fileName = e.substringAfter("-1,").substringBefore("\n");
        if (fileName.isMediaVideo()) {
          var videoUrl = e.substringAfter("\n").substringBefore("\n");
          if (!videoUrl.startsWith('$_baseUrl/torrent/')) continue;
          videoList.add(Video(videoUrl, fileName, videoUrl));
          if (infohash == null || infohash.isEmpty) {
            final h = Uri.tryParse(videoUrl)?.queryParameters['infohash'];
            if (h != null && h.isNotEmpty) {
              infohash = _normalizeInfoHash(h);
            }
          }
        }
      }

      if (infohash == null || infohash.isEmpty) {
        final match = RegExp(
          r'urn:btih:([a-zA-Z0-9]+)',
          caseSensitive: false,
        ).firstMatch(url);
        if (match != null) {
          infohash = _normalizeInfoHash(match.group(1)!);
        }
      }

      return (videoList, infohash);
    } catch (e) {
      rethrow;
    }
  }
}

String get _baseUrl {
  final settings = settingsRepository.current;
  final port = settings.btServerPort ?? 0;
  return "http://127.0.0.1:$port";
}

void _setBtServerPort(int newPort) {
  settingsRepository.update((s) => s.btServerPort = newPort);
}
