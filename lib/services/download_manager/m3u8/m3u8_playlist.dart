import 'dart:typed_data';

import 'package:convert/convert.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';

/// A rendition of the sound a master playlist keeps apart from its variants;
/// [url] is null for the one the variant carries itself.
typedef M3u8Sound = ({
  String name,
  String? language,
  bool isDefault,
  String? url,
});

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

/// Null when plain; throws for what can't be decrypted right: another method,
/// no key URI, or a key that changes.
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

/// Mihon's video proxy routes children through `/video/`, which stays rooted
/// with or without a leading slash.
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

/// Null for a media playlist.
String? selectM3u8VariantUrl(
  String playlistUrl,
  String body, {
  bool smallest = false,
}) => _selectM3u8Variant(playlistUrl, body, smallest: smallest)?.url;

/// The sound renditions of the variant [selectM3u8VariantUrl] takes of [body];
/// none where it names no group of them.
List<M3u8Sound> m3u8SoundRenditions(
  String playlistUrl,
  String body, {
  bool smallest = false,
}) {
  final group = _selectM3u8Variant(
    playlistUrl,
    body,
    smallest: smallest,
  )?.audio;
  if (group == null) return const [];
  return [
    for (final line in body.split('\n').map((l) => l.trim()))
      if (line.toUpperCase().startsWith('#EXT-X-MEDIA:'))
        if (m3u8Attributes(line.substring(line.indexOf(':') + 1)) case final a
            when a['TYPE'] == 'AUDIO' && a['GROUP-ID'] == group)
          (
            name: a['NAME'] ?? '',
            language: a['LANGUAGE'],
            isDefault: a['DEFAULT'] == 'YES',
            url: switch (a['URI']) {
              final uri? => resolveM3u8Reference(playlistUrl, uri),
              null => null,
            },
          ),
  ];
}

({String url, String? audio})? _selectM3u8Variant(
  String playlistUrl,
  String body, {
  required bool smallest,
}) {
  final lines = body.split('\n');
  ({String url, String? audio})? best;
  var bestBandwidth = -1;
  int? pendingBandwidth;
  String? pendingAudio;

  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    if (line.toUpperCase().startsWith('#EXT-X-STREAM-INF:')) {
      final bandwidth = RegExp(
        r'(?:^|,)BANDWIDTH=(\d+)',
        caseSensitive: false,
      ).firstMatch(line)?.group(1);
      pendingBandwidth = int.tryParse(bandwidth ?? '') ?? 0;
      pendingAudio = m3u8Attributes(
        line.substring(line.indexOf(':') + 1),
      )['AUDIO'];
      continue;
    }
    if (pendingBandwidth == null || line.startsWith('#')) continue;

    final resolved = resolveM3u8Reference(playlistUrl, line);
    if (best == null ||
        (smallest
            ? pendingBandwidth <= bestBandwidth
            : pendingBandwidth >= bestBandwidth)) {
      best = (url: resolved, audio: pendingAudio);
      bestBandwidth = pendingBandwidth;
    }
    pendingBandwidth = null;
  }
  return best;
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
