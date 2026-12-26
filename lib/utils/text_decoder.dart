/// Text files in the encodings books and subtitles come in, told apart by
/// their bytes.
library;

import 'dart:convert';
import 'dart:io' show gzip;
import 'dart:typed_data';

import 'package:mangayomi/utils/cjk_tables.dart';

/// UTF-8 or UTF-16, else GB18030, Big5 or Shift_JIS, whichever reads best, and
/// Windows-1252 for what is none of them.
String decodeText(List<int> file) {
  final bytes = file is Uint8List ? file : Uint8List.fromList(file);
  bool starts(List<int> mark) =>
      bytes.length >= mark.length &&
      Iterable<int>.generate(mark.length).every((i) => bytes[i] == mark[i]);
  if (starts(const [0xEF, 0xBB, 0xBF])) {
    return utf8.decode(Uint8List.sublistView(bytes, 3), allowMalformed: true);
  }
  if (starts(const [0xFF, 0xFE])) {
    return _utf16(Uint8List.sublistView(bytes, 2), Endian.little);
  }
  if (starts(const [0xFE, 0xFF])) {
    return _utf16(Uint8List.sublistView(bytes, 2), Endian.big);
  }
  var end = bytes.length < _sample ? bytes.length : _sample;
  // Not inside one of UTF-8's characters.
  while (end < bytes.length && end > 0 && bytes[end] & 0xC0 == 0x80) {
    end--;
  }
  final sample = Uint8List.sublistView(bytes, 0, end);
  // UTF-16 has zero bytes in one half, which gives the order. A stray one in
  // a text of another encoding does not.
  var even = 0, odd = 0, high = 0;
  for (var i = 0; i < sample.length; i++) {
    if (sample[i] == 0) i.isEven ? even++ : odd++;
    if (sample[i] >= 0x80) high++;
  }
  if (even + odd > sample.length ~/ 1000 &&
      (odd >= even * 4 || even >= odd * 4)) {
    return _utf16(bytes, odd >= even ? Endian.little : Endian.big);
  }
  final broken = '\uFFFD'
      .allMatches(utf8.decode(sample, allowMalformed: true))
      .length;
  // A stray bad byte in a UTF-8 text does not make it another one.
  if (broken * 20 <= high) return utf8.decode(bytes, allowMalformed: true);
  _Encoding? best;
  var most = 0;
  for (final encoding in _Encoding.values) {
    final score = _score(encoding.decode(sample));
    if (score > most) (best, most) = (encoding, score);
  }
  // Letters with accents make few of the characters counted, and far apart.
  return best != null && most * 40 > high ? best.decode(bytes) : _latin(bytes);
}

/// [bytes] by the Chinese charset [name] says, which Dart does not know; null
/// for any other.
String? decodeChinese(String name, List<int> bytes) {
  final encoding = switch (name.trim().toLowerCase()) {
    'gbk' || 'gb2312' || 'gb18030' || 'cp936' => _Encoding.gb18030,
    'big5' || 'big5-hkscs' => _Encoding.big5,
    _ => null,
  };
  return encoding?.decode(
    bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
  );
}

const _sample = 64 * 1024;

String _utf16(Uint8List bytes, Endian order) {
  final data = ByteData.sublistView(bytes);
  final units = Uint16List(bytes.length ~/ 2);
  for (var i = 0; i < units.length; i++) {
    units[i] = data.getUint16(i * 2, order);
  }
  return String.fromCharCodes(units);
}

/// What Windows-1252 has where Latin-1 has control characters.
const _cp1252 =
    '\u20AC\uFFFD\u201A\u0192\u201E\u2026\u2020\u2021'
    '\u02C6\u2030\u0160\u2039\u0152\uFFFD\u017D\uFFFD'
    '\uFFFD\u2018\u2019\u201C\u201D\u2022\u2013\u2014'
    '\u02DC\u2122\u0161\u203A\u0153\uFFFD\u017E\u0178';

String _latin(Uint8List bytes) => String.fromCharCodes([
  for (final b in bytes)
    b >= 0x80 && b < 0xA0 ? _cp1252.codeUnitAt(b - 0x80) : b,
]);

/// The commonest characters of Chinese, simplified and traditional.
final _common =
    ('的一是在不了有和人这中大为上个国我以要他时来们生到作地于出就分对成会可主发年动同工也能下过子说'
            '道她你那着里得看天自之后然没心想吗呢啊吧這開個國們來說時為會過對發動學經麼後還沒裡著話嗎')
        .codeUnits
        .toSet();

/// How much [text] looks like Chinese or Japanese prose: its common
/// characters and kana, against what could not be read.
int _score(String text) {
  var score = 0;
  for (final c in text.codeUnits) {
    if (c == 0xFFFD) {
      score -= 20;
    } else if (c >= 0x3041 && c <= 0x30FF || _common.contains(c)) {
      score++;
    }
  }
  return score;
}

enum _Encoding {
  gb18030,
  big5,
  shiftJis;

  static final _tables = <_Encoding, Uint16List>{};

  Uint16List get _table => _tables[this] ??= Uint8List.fromList(
    gzip.decode(
      base64.decode(switch (this) {
        gb18030 => gbPairs,
        big5 => big5Pairs,
        shiftJis => sjisPairs,
      }),
    ),
  ).buffer.asUint16List();

  String decode(Uint8List bytes) {
    final table = _table;
    // Never more units than bytes.
    final out = Uint16List(bytes.length);
    var n = 0, i = 0;
    while (i < bytes.length) {
      final a = bytes[i];
      if (a < 0x80) {
        out[n++] = a;
        i++;
        continue;
      }
      if (this == shiftJis && a >= 0xA1 && a <= 0xDF) {
        out[n++] = 0xFF61 + a - 0xA1;
        i++;
        continue;
      }
      if (this == gb18030 && a == 0x80) {
        out[n++] = 0x20AC;
        i++;
        continue;
      }
      final b = i + 1 < bytes.length ? bytes[i + 1] : 0;
      if (this == gb18030 && b >= 0x30 && b <= 0x39 && i + 3 < bytes.length) {
        final c = bytes[i + 2], d = bytes[i + 3];
        final point = _fourBytes(a, b, c, d);
        if (point != null) {
          if (point > 0xFFFF) {
            out[n++] = 0xD800 + ((point - 0x10000) >> 10);
            out[n++] = 0xDC00 + ((point - 0x10000) & 0x3FF);
          } else {
            out[n++] = point;
          }
          i += 4;
          continue;
        }
      }
      final paired = a >= 0x81 && a <= 0xFE && b >= 0x40 && b <= 0xFE
          ? table[(a - 0x81) * 191 + b - 0x40]
          : 0;
      out[n++] = paired == 0 ? 0xFFFD : paired;
      // A byte that begins nothing doesn't take the next with it.
      i += paired == 0 && b < 0x80 ? 1 : 2;
    }
    return String.fromCharCodes(out, 0, n);
  }

  static int? _fourBytes(int a, int b, int c, int d) {
    if (a < 0x81 || c < 0x81 || c > 0xFE || d < 0x30 || d > 0x39) return null;
    final pointer =
        (a - 0x81) * 12600 + (b - 0x30) * 1260 + (c - 0x81) * 10 + d - 0x30;
    if (pointer >= 189000) {
      final point = 0x10000 + pointer - 189000;
      return point <= 0x10FFFF ? point : null;
    }
    if (pointer >= 39420) return null;
    var low = 0, high = gbRuns.length ~/ 2 - 1;
    while (low < high) {
      final middle = (low + high + 1) >> 1;
      gbRuns[middle * 2] <= pointer ? low = middle : high = middle - 1;
    }
    return gbRuns[low * 2 + 1] + pointer - gbRuns[low * 2];
  }
}
