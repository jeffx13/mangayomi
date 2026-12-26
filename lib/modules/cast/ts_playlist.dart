import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

/// Where an MPEG-TS video can be cut: a key frame's packet, or the program
/// table just before it, and the frame's time in 90 kHz ticks.
typedef TsCut = ({int offset, int pts});

const _packet = 188;
const _second = 90000;

/// Adds the cuts in [bytes], whole packets at [offset] of the file. [table]
/// is where the last program table since a video frame was.
int? scanTs(Uint8List bytes, int offset, List<TsCut> cuts, [int? table]) {
  for (var at = 0; at + _packet <= bytes.length; at += _packet) {
    if (bytes[at] != 0x47) continue;
    // Only a packet that starts a unit matters.
    if (bytes[at + 1] & 0x40 == 0) continue;
    final pid = (bytes[at + 1] & 0x1F) << 8 | bytes[at + 2];
    if (pid == 0) {
      table = offset + at;
      continue;
    }
    final adapted = bytes[at + 3] & 0x20 != 0;
    final payload = at + 4 + (adapted ? 1 + bytes[at + 4] : 0);
    if (payload + 14 > at + _packet ||
        bytes[payload] != 0 ||
        bytes[payload + 1] != 0 ||
        bytes[payload + 2] != 1 ||
        bytes[payload + 3] & 0xF0 != 0xE0) {
      continue;
    }
    // A random access point with a time of its own.
    final key = adapted && bytes[at + 4] > 0 && bytes[at + 5] & 0x40 != 0;
    if (key && bytes[payload + 7] & 0x80 != 0) {
      final p = payload + 9;
      final pts =
          (bytes[p] & 0x0E) << 29 |
          bytes[p + 1] << 22 |
          (bytes[p + 2] & 0xFE) << 14 |
          bytes[p + 3] << 7 |
          bytes[p + 4] >> 1;
      cuts.add((offset: table ?? offset + at, pts: pts));
    }
    table = null;
  }
  return table;
}

/// [url], a file of [length] bytes, in parts of about six seconds; null where
/// there is nothing to cut at.
String? tsPlaylist(List<TsCut> cuts, int length, Duration total, String url) {
  if (cuts.length < 2) return null;
  final parts = <({int offset, double seconds, bool jump})>[];
  var start = cuts.first;
  var last = cuts.first;
  var offset = 0;
  var jump = false;
  var counted = 0.0;
  for (final cut in cuts.skip(1)) {
    // Joined from streams whose clocks differ.
    final broken = cut.pts < last.pts || cut.pts - last.pts > 30 * _second;
    if (broken || cut.pts - start.pts >= 6 * _second) {
      final seconds = broken
          ? max(1, (last.pts - start.pts) / _second + 2).toDouble()
          : (cut.pts - start.pts) / _second;
      parts.add((offset: offset, seconds: seconds, jump: jump));
      counted += seconds;
      offset = cut.offset;
      start = cut;
      jump = broken;
    }
    last = cut;
  }
  final rest = total.inMilliseconds / 1000 - counted;
  parts.add((
    offset: offset,
    seconds: rest > 0 ? rest : max(1, (last.pts - start.pts) / _second + 2),
    jump: jump,
  ));
  final longest = parts.map((p) => p.seconds).reduce(max).ceil();
  int size(int i) =>
      (i + 1 < parts.length ? parts[i + 1].offset : length) - parts[i].offset;
  return [
    '#EXTM3U',
    '#EXT-X-VERSION:4',
    '#EXT-X-TARGETDURATION:$longest',
    '#EXT-X-MEDIA-SEQUENCE:0',
    '#EXT-X-PLAYLIST-TYPE:VOD',
    for (final (i, part) in parts.indexed) ...[
      if (part.jump) '#EXT-X-DISCONTINUITY',
      '#EXTINF:${part.seconds.toStringAsFixed(3)},',
      '#EXT-X-BYTERANGE:${size(i)}@${part.offset}',
      url,
    ],
    '#EXT-X-ENDLIST',
    '',
  ].join('\n');
}

/// [tsPlaylist] for [file], read off the app's thread.
Future<String?> tsFilePlaylist(File file, Duration total, String url) async {
  final path = file.path;
  final (cuts, length) = await Isolate.run(() {
    final cuts = <TsCut>[];
    final reader = File(path).openSync();
    try {
      final buffer = Uint8List(_packet * 5000);
      var offset = 0;
      int? table;
      while (true) {
        final read = reader.readIntoSync(buffer);
        if (read < _packet) break;
        table = scanTs(
          Uint8List.sublistView(buffer, 0, read),
          offset,
          cuts,
          table,
        );
        offset += read;
      }
      return (cuts, reader.lengthSync());
    } finally {
      reader.closeSync();
    }
  });
  return tsPlaylist(cuts, length, total, url);
}
