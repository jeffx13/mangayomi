// Small audio files built byte by byte, for tests.
import 'dart:convert';
import 'dart:typed_data';

List<int> _u32(int value) => [
  value >> 24 & 0xff,
  value >> 16 & 0xff,
  value >> 8 & 0xff,
  value & 0xff,
];

List<int> box(String type, List<int> contents) => [
  ..._u32(contents.length + 8),
  ...latin1.encode(type),
  ...contents,
];

/// An m4a or m4b with its moov after the sound.
List<int> m4a({
  String? title,
  String? album,
  String? artist,
  String? albumArtist,
  String? description,
  String? longDescription,
  int? track,
  int? disc,
  List<int>? cover,
  int seconds = 1,
  Set<String> utf16 = const {},
  int sound = 16,
  bool quickTime = false,
  bool longSize = false,
}) {
  List<int> item(String type, int kind, List<int> value) =>
      box(type, box('data', [..._u32(kind), 0, 0, 0, 0, ...value]));
  List<int> text(String type, String value) => utf16.contains(type)
      ? item(type, 2, [
          for (final unit in value.codeUnits) ...[unit >> 8, unit & 0xff],
        ])
      : item(type, 1, utf8.encode(value));

  final list = box('ilst', [
    if (title != null) ...text('\u00a9nam', title),
    if (album != null) ...text('\u00a9alb', album),
    if (artist != null) ...text('\u00a9ART', artist),
    if (albumArtist != null) ...text('aART', albumArtist),
    if (description != null) ...text('desc', description),
    if (longDescription != null) ...text('ldes', longDescription),
    if (track != null) ...item('trkn', 0, [0, 0, 0, track, 0, 0, 0, 0]),
    if (disc != null) ...item('disk', 0, [0, 0, 0, disc, 0, 0]),
    if (cover != null) ...item('covr', 13, cover),
  ]);
  final meta = box('meta', [
    if (!quickTime) ...[0, 0, 0, 0],
    ...box('hdlr', List.filled(25, 0)),
    ...list,
  ]);
  final mvhd = box('mvhd', [
    ...List.filled(12, 0),
    ..._u32(1000),
    ..._u32(seconds * 1000),
    ...List.filled(80, 0),
  ]);
  return [
    ...box('ftyp', ascii.encode('M4A \u0000\u0000\u0000\u0000')),
    if (longSize) ...[
      ..._u32(1),
      ...ascii.encode('mdat'),
      ..._u32(0),
      ..._u32(sound + 16),
      ...Uint8List(sound),
    ] else
      ...box('mdat', Uint8List(sound)),
    ...box('moov', [...mvhd, ...box('udta', meta)]),
  ];
}

List<int> frame(String id, List<int> contents, {int version = 3}) {
  final size = contents.length;
  return [
    ...ascii.encode(id),
    if (version == 2) ..._u32(size).sublist(1),
    if (version == 3) ..._u32(size),
    if (version == 4)
      for (var shift = 21; shift >= 0; shift -= 7) size >> shift & 0x7f,
    if (version > 2) ...[0, 0],
    ...contents,
  ];
}

List<int> id3(List<List<int>> frames, {int version = 3, int flags = 0}) {
  final body = [for (final frame in frames) ...frame, ...List.filled(16, 0)];
  return [
    ...ascii.encode('ID3'),
    version,
    0,
    flags,
    for (var shift = 21; shift >= 0; shift -= 7) body.length >> shift & 0x7f,
    ...body,
  ];
}

List<int> latinText(String value) => [0, ...latin1.encode(value), 0];

List<int> utf16Text(String value, {bool bigEndian = false}) => [
  1,
  if (bigEndian) ...[0xfe, 0xff] else ...[0xff, 0xfe],
  for (final unit in value.codeUnits)
    if (bigEndian) ...[unit >> 8, unit & 0xff] else ...[unit & 0xff, unit >> 8],
  0,
  0,
];

List<int> comment(String about, String text) => [
  0,
  ...ascii.encode('eng'),
  ...latin1.encode(about),
  0,
  ...latin1.encode(text),
];

List<int> apic(int kind, List<int> image) => [
  0,
  ...ascii.encode('image/jpeg'),
  0,
  kind,
  0,
  ...image,
];

/// MPEG-1 layer III, 128 kbps, 44.1 kHz. With [xingFrames] one frame that
/// states that many; else [seconds] of them.
List<int> mp3Frames({int seconds = 1, int? xingFrames}) {
  final header = [0xff, 0xfb, 0x90, 0x00];
  if (xingFrames != null) {
    return [
      ...header,
      ...Uint8List(32),
      ...ascii.encode('Xing'),
      ..._u32(1),
      ..._u32(xingFrames),
      ...Uint8List(369),
    ];
  }
  final bytes = Uint8List(seconds * 16000);
  bytes.setAll(0, header);
  return bytes;
}
