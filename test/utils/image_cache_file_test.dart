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
}
