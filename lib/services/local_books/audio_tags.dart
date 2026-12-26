import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:mangayomi/utils/chapter_marks.dart';

/// What an audio file says of itself: MP4 atoms (m4b, m4a) or an ID3v2 tag,
/// and the length of those and of MP3 files. Anything missing is null.
class AudioTags {
  String? title;
  String? album;
  String? artist;
  String? albumArtist;
  String? description;
  int? track;
  int? disc;
  Duration? duration;
  Uint8List? picture;

  /// The chapters inside the file, in the order of time.
  List<ChapterMark> chapters = const [];
}

// Sizes a broken file cannot talk the reader past.
const _maxText = 1 << 20;
const _maxPicture = 1 << 25;

/// Reads [file] by seeking to what is wanted. A broken or unknown file gives
/// what could be read of it.
Future<AudioTags> readAudioTags(File file, {bool picture = true}) async {
  final tags = AudioTags();
  RandomAccessFile? open;
  try {
    open = await file.open();
    final length = await open.length();
    final head = await open.read(10);
    if (head.length < 10) return tags;
    if (_ascii(head, 4, 8) == 'ftyp') {
      await _readMp4(open, length, tags, picture);
      return tags;
    }
    var audioStart = 0;
    if (_ascii(head, 0, 3) == 'ID3') {
      final size = _synchsafe(head, 6);
      final footer = head[5] & 0x10 != 0 ? 10 : 0;
      audioStart = 10 + size + footer;
      final body = await open.read(min(size, _maxPicture));
      _readId3(head[3], head[5], body, tags, picture);
    }
    if (file.path.toLowerCase().endsWith('.mp3')) {
      tags.duration = await _mp3Duration(open, audioStart, length);
    }
  } catch (_) {
    // Kept as far as it was read.
  } finally {
    await open?.close();
  }
  return tags;
}

String _ascii(List<int> bytes, int start, int end) =>
    String.fromCharCodes(bytes, start, end);

int _uint(List<int> bytes, int start, int count) {
  var value = 0;
  for (var i = start; i < start + count; i++) {
    value = value << 8 | bytes[i];
  }
  return value;
}

int _synchsafe(List<int> bytes, int start) {
  var value = 0;
  for (var i = start; i < start + 4; i++) {
    value = value << 7 | (bytes[i] & 0x7f);
  }
  return value;
}

String? _clean(String text) {
  final end = text.indexOf('\u0000');
  final value = (end < 0 ? text : text.substring(0, end)).trim();
  return value.isEmpty ? null : value;
}

String _utf16(List<int> bytes, {Endian endian = Endian.big}) {
  var start = 0;
  if (bytes.length >= 2) {
    if (bytes[0] == 0xfe && bytes[1] == 0xff) {
      endian = Endian.big;
      start = 2;
    } else if (bytes[0] == 0xff && bytes[1] == 0xfe) {
      endian = Endian.little;
      start = 2;
    }
  }
  final data = ByteData.sublistView(Uint8List.fromList(bytes));
  return String.fromCharCodes([
    for (var i = start; i + 1 < bytes.length; i += 2) data.getUint16(i, endian),
  ]);
}

typedef _Atom = ({String type, int start, int end});

/// The atoms between [start] and [end]; each range is that of its contents.
Stream<_Atom> _atoms(RandomAccessFile file, int start, int end) async* {
  var at = start;
  while (at + 8 <= end) {
    await file.setPosition(at);
    final head = await file.read(8);
    if (head.length < 8) return;
    var size = _uint(head, 0, 4);
    var header = 8;
    if (size == 1) {
      final large = await file.read(8);
      if (large.length < 8) return;
      size = _uint(large, 0, 8);
      header = 16;
    } else if (size == 0) {
      size = end - at;
    }
    if (size < header) return;
    final next = size > end - at ? end : at + size;
    yield (type: _ascii(head, 4, 8), start: at + header, end: next);
    at = next;
  }
}

Future<_Atom?> _atom(
  RandomAccessFile file,
  int start,
  int end,
  String type,
) async {
  await for (final atom in _atoms(file, start, end)) {
    if (atom.type == type) return atom;
  }
  return null;
}

Future<Uint8List> _contents(
  RandomAccessFile file,
  _Atom atom,
  int skip,
  int limit,
) async {
  final length = atom.end - atom.start - skip;
  if (length <= 0 || length > limit) return Uint8List(0);
  await file.setPosition(atom.start + skip);
  return file.read(length);
}

Future<void> _readMp4(
  RandomAccessFile file,
  int length,
  AudioTags tags,
  bool picture,
) async {
  final moov = await _atom(file, 0, length, 'moov');
  if (moov == null) return;
  var listed = const <ChapterMark>[];
  await for (final atom in _atoms(file, moov.start, moov.end)) {
    switch (atom.type) {
      case 'mvhd':
        tags.duration = _mvhdDuration(await _contents(file, atom, 0, 256));
      case 'udta':
        final meta = await _atom(file, atom.start, atom.end, 'meta');
        if (meta != null) await _readMeta(file, meta, tags, picture);
        final list = await _atom(file, atom.start, atom.end, 'chpl');
        if (list != null) {
          listed = _chpl(await _contents(file, list, 0, _maxText));
        }
      case 'meta':
        await _readMeta(file, atom, tags, picture);
    }
  }
  // Apple's chapter track first: the other list holds 255 at most.
  final track = await _chapterTrack(file, moov);
  tags.chapters = track.isEmpty ? listed : track;
}

/// Nero's list: each start in units of 100 ns, then its title.
List<ChapterMark> _chpl(Uint8List box) {
  if (box.length < 5) return const [];
  var at = box[0] == 0 ? 4 : 8;
  if (at >= box.length) return const [];
  final count = box[at++];
  final marks = <ChapterMark>[];
  for (var i = 0; i < count && at + 9 <= box.length; i++) {
    final start = _uint(box, at, 8) ~/ 10000;
    final end = at + 9 + box[at + 8];
    if (end > box.length) break;
    final title = utf8.decode(box.sublist(at + 9, end), allowMalformed: true);
    marks.add((_clean(title) ?? '', start));
    at = end;
  }
  return marks..sort((a, b) => a.$2.compareTo(b.$2));
}

Future<_Atom?> _path(RandomAccessFile file, _Atom from, String path) async {
  _Atom? atom = from;
  for (final type in path.split('/')) {
    atom = await _atom(file, atom!.start, atom.end, type);
    if (atom == null) return null;
  }
  return atom;
}

/// The chapters of a track of text that another track names as its chapters.
Future<List<ChapterMark>> _chapterTrack(
  RandomAccessFile file,
  _Atom moov,
) async {
  final tracks = <int, _Atom>{};
  int? named;
  await for (final atom in _atoms(file, moov.start, moov.end)) {
    if (atom.type != 'trak') continue;
    final header = await _atom(file, atom.start, atom.end, 'tkhd');
    if (header == null) continue;
    final bytes = await _contents(file, header, 0, 128);
    if (bytes.length < 24) continue;
    tracks[_uint(bytes, bytes[0] == 1 ? 20 : 12, 4)] = atom;
    final chapters = await _path(file, atom, 'tref/chap');
    if (chapters != null) {
      final ids = await _contents(file, chapters, 0, 64);
      if (ids.length >= 4) named ??= _uint(ids, 0, 4);
    }
  }
  final track = tracks[named];
  if (track == null) return const [];
  Future<Uint8List> box(String path) async {
    final atom = await _path(file, track, path);
    return atom == null ? Uint8List(0) : _contents(file, atom, 0, _maxText);
  }

  final head = await box('mdia/mdhd');
  if (head.length < 24) return const [];
  final scale = _uint(head, head[0] == 1 ? 20 : 12, 4);
  final times = await box('mdia/minf/stbl/stts');
  final sizes = await box('mdia/minf/stbl/stsz');
  final chunks = await box('mdia/minf/stbl/stsc');
  var offsets = await box('mdia/minf/stbl/stco');
  var wide = 4;
  if (offsets.isEmpty) {
    offsets = await box('mdia/minf/stbl/co64');
    wide = 8;
  }
  if (scale <= 0 ||
      times.length < 8 ||
      sizes.length < 12 ||
      chunks.length < 8 ||
      offsets.length < 8) {
    return const [];
  }

  final starts = <int>[];
  var units = 0;
  for (var at = 8; at + 8 <= times.length; at += 8) {
    for (var i = _uint(times, at, 4); i > 0 && starts.length < 10000; i--) {
      starts.add(units * 1000 ~/ scale);
      units += _uint(times, at + 4, 4);
    }
  }
  final same = _uint(sizes, 4, 4);
  final count = min(_uint(sizes, 8, 4), starts.length);
  if (same == 0 && sizes.length < 12 + count * 4) return const [];

  final marks = <ChapterMark>[];
  final chunkCount = min(_uint(offsets, 4, 4), (offsets.length - 8) ~/ wide);
  var rule = 8;
  var perChunk = 1;
  for (var chunk = 0; chunk < chunkCount && marks.length < count; chunk++) {
    while (rule + 12 <= chunks.length && _uint(chunks, rule, 4) <= chunk + 1) {
      perChunk = _uint(chunks, rule + 4, 4);
      rule += 12;
    }
    var at = _uint(offsets, 8 + chunk * wide, wide);
    for (var i = 0; i < perChunk && marks.length < count; i++) {
      final size = same != 0 ? same : _uint(sizes, 12 + marks.length * 4, 4);
      await file.setPosition(at);
      final sample = await file.read(min(size, 1024));
      var title = '';
      if (sample.length >= 2) {
        final text = sample.sublist(
          2,
          min(sample.length, 2 + _uint(sample, 0, 2)),
        );
        title =
            _clean(
              text.length >= 2 && text[0] + text[1] == 0xfe + 0xff
                  ? _utf16(text)
                  : utf8.decode(text, allowMalformed: true),
            ) ??
            '';
      }
      marks.add((title, starts[marks.length]));
      at += size;
    }
  }
  return marks;
}

Duration? _mvhdDuration(Uint8List box) {
  if (box.length < 20) return null;
  final long = box[0] == 1;
  if (long && box.length < 32) return null;
  final scale = _uint(box, long ? 20 : 12, 4);
  final units = _uint(box, long ? 24 : 16, long ? 8 : 4);
  if (scale <= 0 || units <= 0 || (!long && units == 0xffffffff)) return null;
  return Duration(milliseconds: (units / scale * 1000).round());
}

Future<void> _readMeta(
  RandomAccessFile file,
  _Atom meta,
  AudioTags tags,
  bool picture,
) async {
  // ISO files put a version before the children, QuickTime files none.
  await file.setPosition(meta.start);
  final head = await file.read(8);
  if (head.length < 8) return;
  final skip = _ascii(head, 4, 8) == 'hdlr' ? 0 : 4;
  final list = await _atom(file, meta.start + skip, meta.end, 'ilst');
  if (list == null) return;
  String? long;
  String? short;
  await for (final item in _atoms(file, list.start, list.end)) {
    final data = await _atom(file, item.start, item.end, 'data');
    if (data == null || data.end - data.start < 8) continue;
    await file.setPosition(data.start);
    final kind = _uint(await file.read(4), 0, 4) & 0xffffff;
    Future<String?> text() async {
      final bytes = await _contents(file, data, 8, _maxText);
      return _clean(
        kind == 2 ? _utf16(bytes) : utf8.decode(bytes, allowMalformed: true),
      );
    }

    Future<int?> number() async {
      final bytes = await _contents(file, data, 8, 64);
      final value = bytes.length < 4 ? 0 : _uint(bytes, 2, 2);
      return value > 0 ? value : null;
    }

    switch (item.type) {
      case '\u00a9nam':
        tags.title = await text();
      case '\u00a9alb':
        tags.album = await text();
      case '\u00a9ART':
        tags.artist = await text();
      case 'aART':
        tags.albumArtist = await text();
      case 'desc':
        short = await text();
      case 'ldes':
        long = await text();
      case 'trkn':
        tags.track = await number();
      case 'disk':
        tags.disc = await number();
      case 'covr' when picture:
        final bytes = await _contents(file, data, 8, _maxPicture);
        if (bytes.isNotEmpty) tags.picture = bytes;
    }
  }
  tags.description = long ?? short;
}

/// Undoes the zero an unsynchronised tag puts after every 0xFF.
Uint8List _resync(Uint8List bytes) {
  final out = BytesBuilder(copy: false);
  var from = 0;
  for (var i = 0; i + 1 < bytes.length; i++) {
    if (bytes[i] == 0xff && bytes[i + 1] == 0) {
      out.add(Uint8List.sublistView(bytes, from, i + 1));
      from = i + 2;
      i++;
    }
  }
  if (from == 0) return bytes;
  out.add(Uint8List.sublistView(bytes, from));
  return out.takeBytes();
}

/// Where the string starting at [start] ends, and where what follows begins.
(int, int) _terminated(Uint8List bytes, int start, int encoding) {
  if (encoding == 1 || encoding == 2) {
    for (var i = start; i + 1 < bytes.length; i += 2) {
      if (bytes[i] == 0 && bytes[i + 1] == 0) return (i, i + 2);
    }
  } else {
    final end = bytes.indexOf(0, start);
    if (end >= 0) return (end, end + 1);
  }
  return (bytes.length, bytes.length);
}

String? _id3Text(Uint8List bytes, int encoding) {
  final end = _terminated(bytes, 0, encoding).$1;
  final value = Uint8List.sublistView(bytes, 0, end);
  switch (encoding) {
    case 1 || 2:
      return _clean(_utf16(value));
    case 3:
      return _clean(utf8.decode(value, allowMalformed: true));
    default:
      // Many taggers write UTF-8 and call it Latin-1.
      try {
        return _clean(utf8.decode(value));
      } on FormatException {
        return _clean(latin1.decode(value));
      }
  }
}

void _readId3(
  int version,
  int flags,
  Uint8List body,
  AudioTags tags,
  bool picture,
) {
  if (version < 2 || version > 4) return;
  final unsynchronised = flags & 0x80 != 0;
  if (unsynchronised && version < 4) body = _resync(body);
  var at = 0;
  if (flags & 0x40 != 0 && version > 2 && body.length >= 4) {
    at = version == 3 ? 4 + _uint(body, 0, 4) : _synchsafe(body, 0);
  }
  final idLength = version == 2 ? 3 : 4;
  final headerLength = version == 2 ? 6 : 10;
  var cover = false;
  String? otherComment;
  final chapters = <ChapterMark>[];
  while (at + headerLength <= body.length && body[at] != 0) {
    final id = _ascii(body, at, at + idLength);
    var size = version == 2 ? _uint(body, at + 3, 3) : _uint(body, at + 4, 4);
    // Some taggers write plain sizes into version 4.
    if (version == 4 && size & 0x80808080 == 0) {
      size = _synchsafe(body, at + 4);
    }
    final format = version == 2 ? 0 : body[at + 9];
    final start = at + headerLength;
    at = start + size;
    if (size <= 0 || at > body.length) break;
    var frame = Uint8List.sublistView(body, start, at);
    var skip = 0;
    if (version == 3) {
      if (format & 0xc0 != 0) continue;
      if (format & 0x20 != 0) skip = 1;
    } else if (version == 4) {
      if (format & 0x0c != 0) continue;
      if (format & 0x40 != 0) skip += 1;
      if (format & 0x01 != 0) skip += 4;
    }
    if (skip >= frame.length) continue;
    frame = Uint8List.sublistView(frame, skip);
    if (version == 4 && (unsynchronised || format & 0x02 != 0)) {
      frame = _resync(frame);
    }
    if (frame.length < 2) continue;
    final encoding = frame[0];
    final rest = Uint8List.sublistView(frame, 1);
    int? number() => switch (int.tryParse(
      _id3Text(rest, encoding)?.split('/').first.trim() ?? '',
    )) {
      final n? when n > 0 => n,
      _ => null,
    };
    switch (id) {
      case 'CHAP':
        final at = _terminated(frame, 0, 0).$2;
        if (at + 16 <= frame.length) {
          final within = Uint8List.sublistView(frame, at + 16);
          chapters.add((_chapterTitle(version, within), _uint(frame, at, 4)));
        }
      case 'TIT2' || 'TT2':
        tags.title = _id3Text(rest, encoding);
      case 'TALB' || 'TAL':
        tags.album = _id3Text(rest, encoding);
      case 'TPE1' || 'TP1':
        tags.artist = _id3Text(rest, encoding);
      case 'TRCK' || 'TRK':
        tags.track = number();
      case 'TPOS' || 'TPA':
        tags.disc = number();
      case 'COMM' || 'COM' when rest.length > 3:
        final said = Uint8List.sublistView(rest, 3);
        final (end, next) = _terminated(said, 0, encoding);
        final about = _id3Text(Uint8List.sublistView(said, 0, end), encoding);
        final text = _id3Text(Uint8List.sublistView(said, next), encoding);
        if (about == null) {
          tags.description ??= text;
        } else if (!about.startsWith('iTun')) {
          otherComment ??= text;
        }
      case 'APIC' || 'PIC' when picture && !cover:
        // The image format or MIME type, the kind, a description, the image.
        final kindAt = version == 2 ? 3 : _terminated(rest, 0, 0).$2;
        if (kindAt >= rest.length) break;
        final data = _terminated(rest, kindAt + 1, encoding).$2;
        if (data >= rest.length) break;
        final front = rest[kindAt] == 3;
        if (front || tags.picture == null) {
          tags.picture = rest.sublist(data);
          cover = front;
        }
    }
  }
  tags.description ??= otherComment;
  tags.chapters = chapters..sort((a, b) => a.$2.compareTo(b.$2));
}

/// The title among the frames inside a chapter's.
String _chapterTitle(int version, Uint8List frames) {
  var at = 0;
  while (at + 10 <= frames.length) {
    final size = version == 4
        ? _synchsafe(frames, at + 4)
        : _uint(frames, at + 4, 4);
    final end = at + 10 + size;
    if (size <= 0 || end > frames.length) break;
    if (_ascii(frames, at, at + 4) == 'TIT2' && size > 1) {
      final text = Uint8List.sublistView(frames, at + 11, end);
      return _id3Text(text, frames[at + 10]) ?? '';
    }
    at = end;
  }
  return '';
}

const _bitrates = {
  // MPEG 1: layers I, II, III.
  (true, 1): [
    0,
    32,
    64,
    96,
    128,
    160,
    192,
    224,
    256,
    288,
    320,
    352,
    384,
    416,
    448,
  ],
  (true, 2): [
    0,
    32,
    48,
    56,
    64,
    80,
    96,
    112,
    128,
    160,
    192,
    224,
    256,
    320,
    384,
  ],
  (true, 3): [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320],
  // MPEG 2 and 2.5.
  (false, 1): [
    0,
    32,
    48,
    56,
    64,
    80,
    96,
    112,
    128,
    144,
    160,
    176,
    192,
    224,
    256,
  ],
  (false, 2): [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160],
  (false, 3): [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160],
};

/// From the frame count a variable bitrate file states, else from the size
/// and the first frame's bitrate.
Future<Duration?> _mp3Duration(
  RandomAccessFile file,
  int start,
  int length,
) async {
  await file.setPosition(start);
  final bytes = await file.read(1 << 16);
  for (var i = 0; i + 4 <= bytes.length; i++) {
    if (bytes[i] != 0xff || bytes[i + 1] & 0xe0 != 0xe0) continue;
    final versionBits = bytes[i + 1] >> 3 & 3;
    final layer = 4 - (bytes[i + 1] >> 1 & 3);
    final rateIndex = bytes[i + 2] >> 2 & 3;
    final bitrateIndex = bytes[i + 2] >> 4;
    if (versionBits == 1 || layer == 4 || rateIndex == 3) continue;
    if (bitrateIndex == 0 || bitrateIndex == 15) continue;
    final first = versionBits == 3;
    final sampleRate =
        const [44100, 48000, 32000][rateIndex] >>
        (first ? 0 : (versionBits == 2 ? 1 : 2));
    final samples = layer == 1 ? 384 : (layer == 3 && !first ? 576 : 1152);
    final mono = bytes[i + 3] >> 6 == 3;
    int? frames;
    final xing = i + 4 + (first ? (mono ? 17 : 32) : (mono ? 9 : 17));
    if (xing + 12 <= bytes.length) {
      final mark = _ascii(bytes, xing, xing + 4);
      if ((mark == 'Xing' || mark == 'Info') && bytes[xing + 7] & 1 != 0) {
        frames = _uint(bytes, xing + 8, 4);
      }
    }
    if (frames == null &&
        i + 54 <= bytes.length &&
        _ascii(bytes, i + 36, i + 40) == 'VBRI') {
      frames = _uint(bytes, i + 50, 4);
    }
    final seconds = frames != null && frames > 0
        ? frames * samples / sampleRate
        : (length - start - i) *
              8 /
              (_bitrates[(first, layer)]![bitrateIndex] * 1000);
    return seconds > 0
        ? Duration(milliseconds: (seconds * 1000).round())
        : null;
  }
  return null;
}
