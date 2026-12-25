import 'dart:convert';

enum HlsProxyResourceType { playlist, fmp4, transportStream, subtitle, key }

typedef HlsProxyUrlBuilder = String Function(
  Uri upstream,
  HlsProxyResourceType type,
);

/// Points every URI at the loopback proxy, and names disguised fMP4 segments as
/// media: players reject an `.html` suffix before reading the bytes.
String rewriteHlsPlaylist(
  String body,
  Uri playlistUri,
  HlsProxyUrlBuilder buildProxyUrl,
) {
  final isMaster =
      body.contains('#EXT-X-STREAM-INF') || body.contains('#EXT-X-MEDIA:');
  final usesFmp4 = body.contains('#EXT-X-MAP:');
  final uriAttribute = RegExp(r'URI="([^"]+)"');
  final lines = const LineSplitter().convert(body);
  final rewritten = <String>[];

  for (final line in lines) {
    if (line.startsWith('#')) {
      rewritten.add(
        line.replaceAllMapped(uriAttribute, (match) {
          final reference = match.group(1)!;
          final type = switch (line) {
            String value when value.startsWith('#EXT-X-MAP:') =>
              HlsProxyResourceType.fmp4,
            String value
                when value.startsWith('#EXT-X-KEY:') ||
                    value.startsWith('#EXT-X-SESSION-KEY:') =>
              HlsProxyResourceType.key,
            String value
                when value.startsWith('#EXT-X-MEDIA:') ||
                    value.startsWith('#EXT-X-I-FRAME-STREAM-INF:') ||
                    value.startsWith('#EXT-X-RENDITION-REPORT:') =>
              HlsProxyResourceType.playlist,
            String value
                when value.startsWith('#EXT-X-PART:') ||
                    value.startsWith('#EXT-X-PRELOAD-HINT:') =>
              _mediaResourceType(reference, usesFmp4),
            _ => HlsProxyResourceType.playlist,
          };
          return 'URI="${_rewriteReference(reference, type, playlistUri, buildProxyUrl)}"';
        }),
      );
      continue;
    }

    if (line.trim().isEmpty) {
      rewritten.add(line);
      continue;
    }

    final type = isMaster
        ? HlsProxyResourceType.playlist
        : _mediaResourceType(line, usesFmp4);
    rewritten.add(
      _rewriteReference(line.trim(), type, playlistUri, buildProxyUrl),
    );
  }

  return '${rewritten.join('\n')}\n';
}

HlsProxyResourceType _mediaResourceType(String reference, bool usesFmp4) {
  if (usesFmp4) return HlsProxyResourceType.fmp4;

  final path = Uri.tryParse(reference)?.path.toLowerCase() ?? '';
  if (path.endsWith('.m3u8')) return HlsProxyResourceType.playlist;
  if (path.endsWith('.vtt')) return HlsProxyResourceType.subtitle;
  if (path.endsWith('.mp4') || path.endsWith('.m4s') || path.endsWith('.m4a')) {
    return HlsProxyResourceType.fmp4;
  }
  return HlsProxyResourceType.transportStream;
}

String _rewriteReference(
  String reference,
  HlsProxyResourceType type,
  Uri playlistUri,
  HlsProxyUrlBuilder buildProxyUrl,
) {
  try {
    return buildProxyUrl(playlistUri.resolve(reference), type);
  } on FormatException {
    return reference;
  }
}

/// Adds [subtitles] as renditions; a media playlist, which can name none, becomes
/// the one variant of a new master at [self].
String addHlsSubtitles(
  String playlist,
  String self,
  List<(String, String)> subtitles,
  int? shown,
) {
  final media = <String>[];
  for (final (i, (name, url)) in subtitles.indexed) {
    final on = i == shown ? 'YES' : 'NO';
    final quoted = name.replaceAll('"', "'");
    media.add(
      '#EXT-X-MEDIA:TYPE=SUBTITLES,GROUP-ID="cast",NAME="$quoted",'
      'DEFAULT=$on,AUTOSELECT=$on,URI="$url"',
    );
  }
  if (!playlist.contains('#EXT-X-STREAM-INF')) {
    return [
      '#EXTM3U',
      ...media,
      '#EXT-X-STREAM-INF:BANDWIDTH=4000000,SUBTITLES="cast"',
      self,
      '',
    ].join('\n');
  }
  final group = RegExp(r'SUBTITLES="[^"]*"');
  final lines = const LineSplitter().convert(playlist);
  final master = [
    lines.first,
    ...media,
    for (final line in lines.skip(1))
      if (line.startsWith('#EXT-X-STREAM-INF:'))
        line.contains(group)
            ? line.replaceFirst(group, 'SUBTITLES="cast"')
            : '$line,SUBTITLES="cast"'
      else if (!line.startsWith('#EXT-X-MEDIA:TYPE=SUBTITLES'))
        line,
  ];
  return '${master.join('\n')}\n';
}
