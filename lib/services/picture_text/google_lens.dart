import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:http/http.dart' as http;
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/picture_text/picture_lines.dart';

/// Lets Google Lens read [picture], a PNG or JPEG of [size], as Chrome does.
/// After Mangatan's chrome_lens_ocr.dart.
Future<List<PictureLine>> readByGoogle(
  Uint8List picture,
  Size size, {
  required String language,
  http.Client? client,
}) async {
  final asked = await (client ?? _client)
      .post(
        Uri.https('lensfrontend-pa.googleapis.com', '/v1/crupload'),
        headers: const {
          'Content-Type': 'application/x-protobuf',
          'X-Goog-Api-Key': 'AIzaSyDr2UxVnv_U85AbhhY8XSHSIavUW0DC-sY',
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/139.0.0.0 Safari/537.36',
        },
        body: _question(picture, size, language),
      )
      .timeout(const Duration(seconds: 20));
  if (asked.statusCode != 200) {
    throw HttpException('Google Lens: ${asked.statusCode}');
  }
  return linesOfGoogle(asked.bodyBytes, size);
}

final http.Client _client = MClient.init(
  reqcopyWith: {'useDartHttpClient': true},
  showCloudFlareError: false,
);

/// The lines in an answer of Google Lens.
List<PictureLine> linesOfGoogle(Uint8List answer, Size size) {
  final layout = _Message(answer).at(2)?.at(3)?.at(1);
  return [
    for (final paragraph in layout?.all(1) ?? const <_Message>[])
      for (final line in paragraph.all(2)) ?_line(line, size),
  ];
}

PictureLine? _line(_Message line, Size size) {
  final box = _box(line.at(2), size);
  if (box == null) return null;
  final text = StringBuffer();
  final letters = <Rect>[];
  final vertical = box.height > box.width * 1.3;
  for (final word in line.all(1)) {
    final said = word.text(2);
    final around = _box(word.at(4), size) ?? box;
    for (var i = 0; i < said.length; i++) {
      letters.add(_part(around, i, said.length, vertical: vertical));
    }
    // What stands between this word and the next.
    final space = word.text(3);
    letters.addAll(List.filled(space.length, around));
    text
      ..write(said)
      ..write(space);
  }
  final kept = _latin(text.toString().trimRight());
  if (kept.isEmpty) return null;
  return PictureLine(
    kept,
    box,
    letters.sublist(0, kept.length),
    vertical: vertical && kept.length > 1,
  );
}

/// Capitals in an English word now and then come as Greek ones, which look the
/// same and are in no dictionary.
String _latin(String text) => !text.contains(RegExp('[A-Za-z]'))
    ? text
    : text.replaceAllMapped(
        RegExp('[$_greek]'),
        (letter) => 'ABEZHIKMNOPTYX'[_greek.indexOf(letter[0]!)],
      );

const _greek = 'ΑΒΕΖΗΙΚΜΝΟΡΤΥΧ';

Rect _part(Rect box, int i, int of, {required bool vertical}) => vertical
    ? Rect.fromLTWH(
        box.left,
        box.top + box.height * i / of,
        box.width,
        box.height / of,
      )
    : Rect.fromLTWH(
        box.left + box.width * i / of,
        box.top,
        box.width / of,
        box.height,
      );

/// The upright box around one that may be turned.
Rect? _box(_Message? geometry, Size size) {
  final box = geometry?.at(1);
  if (box == null) return null;
  final width = box.number(3) * size.width;
  final height = box.number(4) * size.height;
  if (width <= 0 || height <= 0) return null;
  final turn = box.number(5);
  final cos = math.cos(turn).abs(), sin = math.sin(turn).abs();
  return Rect.fromCenter(
    center: Offset(box.number(1) * size.width, box.number(2) * size.height),
    width: width * cos + height * sin,
    height: width * sin + height * cos,
  );
}

Uint8List _question(Uint8List picture, Size size, String language) {
  final random = math.Random.secure();
  final id = random.nextInt(1 << 32) << 30 | random.nextInt(1 << 30);
  return _written([
    (
      1,
      _written([
        (
          1,
          _written([
            (3, _written([(1, id), (2, 1), (3, 1)])),
            (
              4,
              _written([
                (1, 3),
                (2, 4),
                (4, _written([(1, language), (2, 'US')])),
              ]),
            ),
          ]),
        ),
        (
          3,
          _written([
            (1, _written([(1, picture)])),
            (3, _written([(1, size.width.round()), (2, size.height.round())])),
          ]),
        ),
      ]),
    ),
  ]);
}

/// A protobuf message of numbers, texts and other messages.
Uint8List _written(List<(int, Object)> fields) {
  final out = BytesBuilder(copy: false);
  void number(int value) {
    while (value > 0x7f) {
      out.addByte(value & 0x7f | 0x80);
      value >>= 7;
    }
    out.addByte(value);
  }

  for (final (field, value) in fields) {
    if (value is int) {
      number(field << 3);
      number(value);
    } else {
      final bytes = value is String ? utf8.encode(value) : value as Uint8List;
      number(field << 3 | 2);
      number(bytes.length);
      out.add(bytes);
    }
  }
  return out.takeBytes();
}

/// A protobuf message, read by its numbers: Google gives out no description
/// of this one.
class _Message {
  _Message(this._bytes) {
    var at = 0;
    int number() {
      var value = 0;
      for (var shift = 0; ; shift += 7) {
        final byte = _bytes[at++];
        value |= (byte & 0x7f) << shift;
        if (byte < 0x80) return value;
      }
    }

    while (at < _bytes.length) {
      final tag = number();
      final long = switch (tag & 7) {
        0 => null,
        1 => 8,
        2 => number(),
        5 => 4,
        _ => throw const FormatException('Google Lens answered otherwise'),
      };
      if (long == null) {
        number();
        continue;
      }
      if (at + long > _bytes.length) {
        throw const FormatException('Google Lens answered in part');
      }
      (_fields[tag >> 3] ??= []).add(
        Uint8List.sublistView(_bytes, at, at += long),
      );
    }
  }

  final Uint8List _bytes;
  final _fields = <int, List<Uint8List>>{};

  Iterable<_Message> all(int field) =>
      (_fields[field] ?? const []).map(_Message.new);

  _Message? at(int field) => all(field).firstOrNull;

  String text(int field) =>
      utf8.decode(_fields[field]?.first ?? const [], allowMalformed: true);

  double number(int field) {
    final bytes = _fields[field]?.first;
    return bytes == null
        ? 0
        : ByteData.sublistView(bytes).getFloat32(0, Endian.little);
  }
}
