import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:mangayomi/models/learning_options.dart';
import 'package:mangayomi/services/picture_text/google_lens.dart';
import 'package:mangayomi/services/picture_text/picture_lines.dart';

/// What was read in a picture of [size] pixels.
typedef PictureReading = ({Size size, List<PictureBubble> bubbles});

const _channel = MethodChannel('com.kodjodevf.mangayomi.picture_text');

/// Whether this device reads pictures by itself: iPhones, iPads and Macs do.
Future<bool> deviceReadsPictures() async {
  try {
    final languages = await _channel.invokeListMethod<String>('languages');
    return languages?.isNotEmpty ?? false;
  } on MissingPluginException {
    return false;
  }
}

/// Reads the encoded [picture] in [language], the source's or the subtitle's
/// code. With [at], a point in parts of the picture, only the stretch around
/// it of a long strip.
Future<PictureReading> readPicture(
  Uint8List picture, {
  required PictureReader by,
  required String language,
  Offset? at,
}) async {
  final buffer = await ImmutableBuffer.fromUint8List(picture);
  final descriptor = await ImageDescriptor.encoded(buffer);
  final size = Size(descriptor.width.toDouble(), descriptor.height.toDouble());
  try {
    final lines = <PictureLine>[];
    for (final part in partsOf(size, at: at)) {
      final read = by == PictureReader.device
          ? await _byDevice(picture, size, part, language)
          : await _byGoogle(descriptor, picture, size, part, language);
      // Parts overlap, so that a bubble at the edge of one is whole in the
      // next.
      lines.addAll(
        read.where((line) => !lines.any((seen) => _same(seen.box, line.box))),
      );
    }
    return (size: size, bubbles: joinLines(lines));
  } finally {
    descriptor.dispose();
    buffer.dispose();
  }
}

/// The stretches a long strip is read in, or the one around [at]; others are
/// read whole.
List<Rect> partsOf(Size size, {Offset? at}) {
  final height = math.min(size.height, size.width * 2.5);
  if (size.height <= height * 1.3) return [Offset.zero & size];
  if (at != null) {
    // One of few places, so that a second point nearby needs no second read.
    final step = height / 2;
    final top = ((at.dy * size.height - height / 2) / step).round() * step;
    return [
      Rect.fromLTWH(0, top.clamp(0, size.height - height), size.width, height),
    ];
  }
  final count = (size.height / (height * 0.85)).ceil();
  return [
    for (var i = 0; i < count; i++)
      Rect.fromLTWH(
        0,
        (size.height - height) * i / (count - 1),
        size.width,
        height,
      ),
  ];
}

bool _same(Rect a, Rect b) {
  final both = a.intersect(b);
  if (both.width <= 0 || both.height <= 0) return false;
  final smaller = math.min(a.width * a.height, b.width * b.height);
  return both.width * both.height > smaller * 0.5;
}

Future<List<PictureLine>> _byDevice(
  Uint8List picture,
  Size size,
  Rect part,
  String language,
) async {
  final answer = await _channel.invokeMapMethod<String, dynamic>('read', {
    'bytes': picture,
    'languages': _appleLanguages(language),
    if (part.size != size)
      'part': [
        part.left / size.width,
        part.top / size.height,
        part.width / size.width,
        part.height / size.height,
      ],
  });
  Rect box(dynamic values) => switch ((values as List).cast<double>()) {
    [final left, final top, final width, final height] => Rect.fromLTWH(
      left * size.width,
      top * size.height,
      width * size.width,
      height * size.height,
    ),
    _ => Rect.zero,
  };
  return [
    for (final line in (answer?['lines'] as List? ?? const []).cast<Map>())
      PictureLine(line['text'] as String, box(line['box']), [
        // Apple counts characters, Dart the units they are made of.
        for (final (i, letter) in (line['text'] as String).characters.indexed)
          ...List.filled(
            letter.length,
            box((line['letters'] as List).elementAtOrNull(i) ?? line['box']),
          ),
      ], vertical: line['vertical'] as bool),
  ];
}

/// What Apple's reader expects, the likeliest first.
List<String> _appleLanguages(String language) {
  final own = switch (language.toLowerCase().replaceAll('_', '-')) {
    'zh-hant' || 'zh-tw' || 'zh-hk' => ['zh-Hant', 'zh-Hans'],
    final l when l.startsWith('zh') => ['zh-Hans', 'zh-Hant'],
    final l when l.startsWith('ja') => ['ja-JP'],
    final l when l.startsWith('ko') => ['ko-KR'],
    _ => ['en-US'],
  };
  return {...own, 'en-US', 'ja-JP', 'zh-Hans', 'zh-Hant', 'ko-KR'}.toList();
}

/// Larger pictures take longer to send and are read no better.
const _googleSide = 1500.0;

Future<List<PictureLine>> _byGoogle(
  ImageDescriptor descriptor,
  Uint8List picture,
  Size size,
  Rect part,
  String language,
) async {
  final scale = math.min(1.0, _googleSide / part.longestSide);
  final as = Size(
    (part.width * scale).roundToDouble(),
    (part.height * scale).roundToDouble(),
  );
  final jpegOrPng =
      picture.length > 3 &&
      (picture[0] == 0xff && picture[1] == 0xd8 ||
          picture[0] == 0x89 && picture[1] == 0x50);
  final sent = scale == 1 && part.size == size && jpegOrPng
      ? picture
      : await _cut(descriptor, part, as);
  final lines = await readByGoogle(sent, as, language: language);
  Rect back(Rect r) => Rect.fromLTRB(
    part.left + r.left / scale,
    part.top + r.top / scale,
    part.left + r.right / scale,
    part.top + r.bottom / scale,
  );
  return [
    for (final line in lines)
      PictureLine(line.text, back(line.box), [
        for (final letter in line.letters) back(letter),
      ], vertical: line.vertical),
  ];
}

Future<Uint8List> _cut(ImageDescriptor descriptor, Rect part, Size as) async {
  final codec = await descriptor.instantiateCodec();
  final whole = (await codec.getNextFrame()).image;
  final recorder = PictureRecorder();
  Canvas(recorder).drawImageRect(
    whole,
    part,
    Offset.zero & as,
    Paint()..filterQuality = FilterQuality.medium,
  );
  final drawn = recorder.endRecording();
  final image = await drawn.toImage(as.width.round(), as.height.round());
  final png = await image.toByteData(format: ImageByteFormat.png);
  for (final used in [whole, image]) {
    used.dispose();
  }
  drawn.dispose();
  codec.dispose();
  return png!.buffer.asUint8List();
}
