/// Advertising spliced into a film's playlist between discontinuities, told
/// apart from the film and left out. A film cut into chapters stays whole, and
/// so does whatever is not surely an advertisement.
library;

import 'dart:convert';

import 'package:http/http.dart' show Client, Request;
import 'package:mangayomi/services/download_manager/m3u8/m3u8_playlist.dart';

/// A break is no longer than this; what is longer is part of the film.
const _longestBreak = 60.0;

/// The share of the playlist the film's own place and encryption must have,
/// and that breaks may not take away more than the rest of.
const _filmShare = 0.8;

/// How far apart two timestamps may be and still continue each other.
const _slack = 3.0;

class _Segment {
  _Segment({
    required this.tags,
    required this.address,
    required this.uri,
    required this.seconds,
    required this.key,
    required this.map,
    required this.number,
  });

  /// What stands before its address, but the discontinuity, key and map.
  final List<String> tags;

  /// As written, and resolved.
  final String address;
  final Uri uri;
  final double seconds;
  final String? key, map;

  /// Its media sequence number, which an encrypted one is opened with.
  final int number;

  bool get encrypted => key != null && !key!.contains('METHOD=NONE');
  String get place =>
      '${uri.host}${uri.path.substring(0, uri.path.lastIndexOf('/') + 1)}';
}

typedef _Block = List<_Segment>;

double _length(Iterable<_Segment> segments) =>
    segments.fold(0, (sum, s) => sum + s.seconds);

/// The value most of the playlist has, when that is most of it.
T? _ofTheFilm<T>(List<_Segment> all, T Function(_Segment s) of) {
  final seconds = <T, double>{};
  for (final s in all) {
    seconds.update(of(s), (t) => t + s.seconds, ifAbsent: () => s.seconds);
  }
  final total = _length(all);
  for (final MapEntry(:key, :value) in seconds.entries) {
    if (value >= total * _filmShare) return key;
  }
  return null;
}

/// Whether a [master] playlist keeps its sound in playlists of its own. Their
/// timestamps don't say what the picture's do: both are then judged by place
/// and encryption alone, so that they lose the same.
bool hasSeparateSound(String master) => const LineSplitter()
    .convert(master)
    .any(
      (line) =>
          line.startsWith('#EXT-X-MEDIA:') &&
          line.contains('TYPE=AUDIO') &&
          line.contains('URI='),
    );

/// The first bytes of the segment [request] names, enough for its first
/// timestamp; null when it doesn't come.
Future<List<int>?> hlsSegmentHead(Client client, Request request) async {
  const enough = 188 * 600;
  request.headers['Range'] = 'bytes=0-${enough - 1}';
  try {
    final response = await client
        .send(request)
        .timeout(const Duration(seconds: 6));
    if (response.statusCode != 200 && response.statusCode != 206) return null;
    final head = <int>[];
    // Leaving the loop hangs up, where a server ignores the range.
    await for (final chunk in response.stream.timeout(
      const Duration(seconds: 6),
    )) {
      head.addAll(chunk);
      if (head.length >= enough) break;
    }
    return head;
  } catch (_) {
    return null;
  }
}

/// The first presentation time in an MPEG-TS segment's first bytes, in
/// seconds; null for anything else.
double? firstTimestamp(List<int> bytes) {
  var start = -1;
  // Some are disguised behind a picture's first bytes.
  for (var i = 0; i + 376 < bytes.length && i < 4096; i++) {
    if (bytes[i] == 0x47 && bytes[i + 188] == 0x47 && bytes[i + 376] == 0x47) {
      start = i;
      break;
    }
  }
  if (start < 0) return null;
  double? sound;
  for (var at = start; at + 188 <= bytes.length; at += 188) {
    if (bytes[at] != 0x47 || bytes[at + 1] & 0x40 == 0) continue;
    var from = at + 4;
    if (bytes[at + 3] & 0x20 != 0) from += 1 + bytes[from];
    if (from + 14 > at + 188 ||
        bytes[from] != 0 ||
        bytes[from + 1] != 0 ||
        bytes[from + 2] != 1 ||
        bytes[from + 7] & 0x80 == 0) {
      continue;
    }
    final stream = bytes[from + 3];
    final t = from + 9;
    final pts =
        ((bytes[t] >> 1) & 7) * 0x40000000 +
        (bytes[t + 1] << 22) +
        ((bytes[t + 2] >> 1) << 15) +
        (bytes[t + 3] << 7) +
        (bytes[t + 4] >> 1);
    // Video's, else sound's.
    if (stream >= 0xE0 && stream <= 0xEF) return pts / 90000;
    if (stream >= 0xC0 && stream <= 0xDF) sound ??= pts / 90000;
  }
  return sound;
}

/// [playlist], at [address], without the advertising spliced into it; as it
/// was when nothing is surely that. [head] reads a segment's first bytes, for
/// telling by timestamps.
Future<String> withoutHlsAds(
  String playlist,
  Uri address, {
  Future<List<int>?> Function(Uri segment)? head,
}) async {
  // A live stream has no end to judge by, and byte ranges are one file.
  if (!playlist.contains('#EXT-X-ENDLIST') ||
      !playlist.contains('#EXT-X-DISCONTINUITY') ||
      playlist.contains('#EXT-X-BYTERANGE') ||
      playlist.contains('#EXT-X-STREAM-INF')) {
    return playlist;
  }
  final header = <String>[];
  final blocks = <_Block>[[]];
  var tags = <String>[];
  String? key, map;
  var number = 0;
  var seconds = 0.0;
  var begun = false;
  for (final raw in const LineSplitter().convert(playlist)) {
    final line = raw.trim();
    if (line.isEmpty || line == '#EXT-X-ENDLIST') continue;
    if (line.startsWith('#EXT-X-MEDIA-SEQUENCE:')) {
      number = int.tryParse(line.substring(22)) ?? 0;
      header.add(line);
    } else if (line.startsWith('#EXT-X-KEY:')) {
      key = line;
    } else if (line.startsWith('#EXT-X-MAP:')) {
      map = line;
    } else if (line == '#EXT-X-DISCONTINUITY') {
      if (blocks.last.isNotEmpty) blocks.add([]);
    } else if (line.startsWith('#EXTINF:')) {
      seconds = double.tryParse(line.substring(8).split(',').first) ?? 0;
      tags.add(line);
      begun = true;
    } else if (line.startsWith('#')) {
      (begun ? tags : header).add(line);
    } else {
      final Uri uri;
      try {
        uri = Uri.parse(resolveM3u8Reference('$address', line));
      } on FormatException {
        return playlist;
      }
      blocks.last.add(
        _Segment(
          tags: tags,
          address: line,
          uri: uri,
          seconds: seconds,
          key: key,
          map: map,
          number: number++,
        ),
      );
      tags = [];
      begun = true;
    }
  }
  if (blocks.last.isEmpty) blocks.removeLast();
  if (blocks.length < 2) return playlist;
  final all = [for (final block in blocks) ...block];
  final place = _ofTheFilm(all, (s) => s.place);
  final encrypted = _ofTheFilm(all, (s) => s.encrypted);

  final times = <Uri, Future<double?>>{};
  Future<double?> timeOf(_Block block) {
    final first = block.first;
    if (head == null || first.encrypted) return Future.value();
    return times[first.uri] ??= head(first.uri).then(
      (bytes) => bytes == null ? null : firstTimestamp(bytes),
      onError: (Object _) => null,
    );
  }

  final removed = <int>{};
  // Short neighbours are one break, often cut in two by a discontinuity.
  for (var i = 0; i < blocks.length; i++) {
    if (_length(blocks[i]) > _longestBreak) continue;
    var j = i;
    while (j + 1 < blocks.length && _length(blocks[j + 1]) <= _longestBreak) {
      j++;
    }
    final run = blocks.sublist(i, j + 1);
    final between = i > 0 && j + 1 < blocks.length;
    bool other(_Block block) =>
        place != null && block.every((s) => s.place != place) ||
        encrypted != null && block.every((s) => s.encrypted != encrypted);
    final strange = [
      for (var k = 0; k < run.length; k++)
        if (other(run[k])) i + k,
    ];
    // Where the film would be after the block before it, and is after the run.
    double? due, next;
    if (between) {
      final before = await timeOf(blocks[i - 1]);
      next = await timeOf(blocks[j + 1]);
      if (before != null) due = before + _length(blocks[i - 1]);
    }
    var takes = strange;
    if (due != null && next != null) {
      final first = await timeOf(run.first);
      final whole = run.fold(0.0, (sum, block) => sum + _length(block));
      if (first != null && (first - due).abs() <= _slack) {
        // It runs on the film's own clock.
        if ((next - first - whole).abs() <= _slack) takes = const [];
      } else if (first != null && (next - due).abs() <= _slack) {
        // The film goes on as if nothing stood between.
        takes = [for (var k = i; k <= j; k++) k];
      }
    }
    final length = takes.fold(0.0, (sum, k) => sum + _length(blocks[k]));
    if (length <= _longestBreak) removed.addAll(takes);
    i = j;
  }
  if (removed.isEmpty) return playlist;
  final gone = removed.fold(0.0, (sum, k) => sum + _length(blocks[k]));
  if (gone > _length(all) * (1 - _filmShare)) return playlist;

  final out = [...header];
  String? keyNow, mapNow;
  var cut = false;
  for (var i = 0; i < blocks.length; i++) {
    if (removed.contains(i)) {
      cut = true;
      continue;
    }
    if (i > 0) out.add('#EXT-X-DISCONTINUITY');
    for (final s in blocks[i]) {
      var line = s.key ?? (keyNow == null ? null : '#EXT-X-KEY:METHOD=NONE');
      // Its number is no longer what the player counts: the key says it.
      if (cut && s.encrypted && !s.key!.contains('IV=')) {
        line = '${s.key},IV=0x${s.number.toRadixString(16).padLeft(32, '0')}';
      }
      if (line != keyNow) out.add(line!);
      keyNow = line;
      if (s.map != null && s.map != mapNow) out.add(mapNow = s.map!);
      out
        ..addAll(s.tags)
        ..add(s.address);
    }
  }
  out.add('#EXT-X-ENDLIST');
  return '${out.join('\n')}\n';
}
