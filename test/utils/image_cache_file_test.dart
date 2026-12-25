import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:path/path.dart' as p;

final _png = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0, //
]);
final _html = Uint8List.fromList('<html>Just a moment...</html>'.codeUnits);

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('image_cache_'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('an error page is not written to the cache', () async {
    final file = File(p.join(dir.path, 'page'));
    expect(await writeImageCacheFile(file, _html), isFalse);
    expect(dir.listSync(), isEmpty);
  });

  test(
    'an image is written whole under its name, with no partial left',
    () async {
      final file = File(p.join(dir.path, 'page'));
      expect(await writeImageCacheFile(file, _png), isTrue);
      expect(file.readAsBytesSync(), _png);
      expect(dir.listSync().map((e) => p.basename(e.path)), ['page']);
    },
  );

  test(
    'a cached file that is not an image is deleted when looked up',
    () async {
      final bad = File(p.join(dir.path, 'bad'))..writeAsBytesSync(_html);
      final good = File(p.join(dir.path, 'good'))..writeAsBytesSync(_png);
      expect(await isValidImageCacheFile(good), isTrue);
      expect(await isValidImageCacheFile(bad), isFalse);
      expect(bad.existsSync(), isFalse);
      expect(good.existsSync(), isTrue);
    },
  );

  test('an empty body or a text page is not a page image', () {
    expect(isNotPageImage(Uint8List(0)), isTrue);
    expect(
      isNotPageImage(
        Uint8List.fromList(utf8.encode('<html>Just a moment...</html>')),
      ),
      isTrue,
    );
  });

  test('images, known or not, are kept', () {
    final jpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0x10]);
    final bmp = Uint8List.fromList([0x42, 0x4D, 0x36, 0, 0x0C, 0, 0, 0]);
    expect(isNotPageImage(jpeg), isFalse);
    expect(isNotPageImage(bmp), isFalse);
  });

  test('a GIF and an animated WebP move, other pictures do not', () {
    Uint8List webp(String chunk, int flags) => Uint8List.fromList([
      ...ascii.encode('RIFF'),
      0,
      0,
      0,
      0,
      ...ascii.encode('WEBP$chunk'),
      10,
      0,
      0,
      0,
      flags,
    ]);
    expect(isAnimatedImage(Uint8List.fromList(ascii.encode('GIF89a'))), isTrue);
    expect(isAnimatedImage(webp('VP8X', 0x12)), isTrue);
    expect(isAnimatedImage(webp('VP8X', 0x10)), isFalse);
    expect(isAnimatedImage(webp('VP8 ', 0x02)), isFalse);
  });
}
