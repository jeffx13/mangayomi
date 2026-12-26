import 'dart:convert';
import 'dart:typed_data';

import 'package:convert/convert.dart';
import 'package:mangayomi/services/download_manager/download_failure.dart';
import 'package:mangayomi/services/download_manager/m3u8/models/ts_info.dart';

/// A rendition of the sound a master playlist keeps apart from its variants;
/// [url] is null for the one the variant carries itself.
typedef M3u8Sound = ({
  String name,
  String? language,
  bool isDefault,
  String? url,
});

/// What a media playlist is saved from, in the order it is joined: each segment,
/// with the init section of a fragmented MP4 stream ahead of those it opens.
List<TsInfo> m3u8Segments(String playlistUrl, String body) {
  final pieces = <TsInfo>[];
  var sequence = 0;
  ({String url, Uint8List? iv})? encryption;
  ({String url, ({int start, int length})? range})? init;
  ({int length, int? start})? pending;
  // Where the last byte range of each file ended: the next may leave it out.
  final ends = <String, int>{};

  ({int length, int? start}) byteRange(String value) {
    final at = value.split('@');
    return (
      length: int.parse(at.first.trim()),
      start: at.length > 1 ? int.parse(at[1].trim()) : null,
    );
  }

  void add(String url, ({int start, int length})? range) {
    pieces.add(
      TsInfo(
        'TS_${pieces.length + 1}',
        url,
        range: range,
        sequence: sequence,
        encryption: encryption,
      ),
    );
  }

  for (final raw in body.split('\n')) {
    final line = raw.trim();
    if (line.startsWith('#EXT-X-KEY:')) {
      encryption = m3u8KeyOf(playlistUrl, line.substring(11));
    } else if (line.startsWith('#EXT-X-MEDIA-SEQUENCE:')) {
      sequence = int.tryParse(line.substring(22)) ?? 0;
    } else if (line.startsWith('#EXT-X-BYTERANGE:')) {
      pending = byteRange(line.substring(17));
    } else if (line.startsWith('#EXT-X-MAP:')) {
      final attributes = m3u8Attributes(line.substring(11));
      final uri = attributes['URI'];
      if (uri == null) continue;
      final url = resolveM3u8Reference(playlistUrl, uri);
      final range = switch (attributes['BYTERANGE']) {
        final value? => byteRange(value),
        null => null,
      };
      final next = (
        url: url,
        range: range == null
            ? null
            : (start: range.start ?? 0, length: range.length),
      );
      if (next != init) add(url, next.range);
      init = next;
    } else if (line.isNotEmpty && !line.startsWith('#')) {
      final url = resolveM3u8Reference(playlistUrl, line);
      ({int start, int length})? range;
      if (pending case final given?) {
        final start = given.start ?? ends[url] ?? 0;
        ends[url] = start + given.length;
        range = (start: start, length: given.length);
        pending = null;
      }
      add(url, range);
      sequence++;
    }
  }
  return pieces;
}

/// The attributes of a tag such as `METHOD=AES-128,URI="k"`, in any order,
/// keyed by upper-case name with quotes removed.
Map<String, String> m3u8Attributes(String attributes) => {
  for (final m in RegExp(
    r'([A-Za-z0-9-]+)=("[^"]*"|[^,]*)',
  ).allMatches(attributes))
    m.group(1)!.toUpperCase(): m.group(2)!.replaceAll('"', ''),
};

/// The key that a tag with these [attributes] names for what follows it, null
/// when that is plain; throws for what can't be decrypted right: another method
/// or no key URI.
({String url, Uint8List? iv})? m3u8KeyOf(
  String playlistUrl,
  String attributes,
) {
  final key = m3u8Attributes(attributes);
  final method = (key['METHOD'] ?? '').toUpperCase();
  if (method == 'NONE') return null;
  if (method != 'AES-128') {
    throw M3u8DownloaderException('Unsupported encryption: $method');
  }
  final uri = key['URI'];
  if (uri == null || uri.isEmpty) {
    throw M3u8DownloaderException('The encrypted playlist names no key');
  }
  final iv = key['IV']?.replaceFirst(RegExp('^0[xX]'), '');
  return (
    url: resolveM3u8Reference(playlistUrl, uri),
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
  )?.sound;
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

/// A stream of a master playlist; [sound] names its group of sound renditions.
typedef M3u8Variant = ({
  String url,
  int? height,
  int? bandwidth,
  String? sound,
});

/// None for a media playlist.
List<M3u8Variant> m3u8Variants(String playlistUrl, String body) {
  final variants = <M3u8Variant>[];
  Map<String, String>? stream;
  for (final raw in const LineSplitter().convert(body)) {
    final line = raw.trim();
    if (line.toUpperCase().startsWith('#EXT-X-STREAM-INF:')) {
      stream = m3u8Attributes(line.substring(18));
    } else if (stream != null && line.isNotEmpty && !line.startsWith('#')) {
      variants.add((
        url: resolveM3u8Reference(playlistUrl, line),
        height: int.tryParse(
          stream['RESOLUTION']?.toLowerCase().split('x').last ?? '',
        ),
        bandwidth: int.tryParse(stream['BANDWIDTH'] ?? ''),
        sound: stream['AUDIO'],
      ));
      stream = null;
    }
  }
  return variants;
}

M3u8Variant? _selectM3u8Variant(
  String playlistUrl,
  String body, {
  required bool smallest,
}) {
  M3u8Variant? best;
  for (final variant in m3u8Variants(playlistUrl, body)) {
    final more = (variant.bandwidth ?? 0) - (best?.bandwidth ?? 0);
    if (best == null || (smallest ? more <= 0 : more >= 0)) best = variant;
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
