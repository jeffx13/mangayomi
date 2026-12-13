import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/local_books/epub_package.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory temp;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('epub_package_test');
  });

  tearDown(() => temp.delete(recursive: true));

  Future<String> unpackedBook(String name) async {
    final dir = p.join(temp.path, name);
    final files = {
      'OEBPS/content.opf': '<package/>',
      'META-INF/container.xml': '<container/>',
      'mimetype': 'application/epub+zip',
      'OEBPS/text/ch1.xhtml': '<html/>',
    };
    for (final MapEntry(:key, :value) in files.entries) {
      final file = File(p.joinAll([dir, ...key.split('/')]));
      await file.parent.create(recursive: true);
      await file.writeAsString(value);
    }
    return dir;
  }

  test(
    'packs an unpacked book as an EPUB, mimetype first and stored',
    () async {
      final packed = await packEpubFolder(await unpackedBook('Book.epub'));

      expect(packed, p.join(temp.path, 'packed', 'Book.epub'));
      final zip = ZipDecoder().decodeBytes(await File(packed).readAsBytes());
      final first = zip.files.first;
      expect(first.name, 'mimetype');
      expect(first.compression, CompressionType.none);
      expect(utf8.decode(first.content), 'application/epub+zip');
      expect(zip.files.map((f) => f.name).toSet(), {
        'mimetype',
        'META-INF/container.xml',
        'OEBPS/content.opf',
        'OEBPS/text/ch1.xhtml',
      });
    },
  );

  test('a folder without a container is not taken for a book', () async {
    final dir = p.join(temp.path, 'Photos');
    await Directory(dir).create();

    await expectLater(packEpubFolder(dir), throwsA(isA<FileSystemException>()));
  });
}
