import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/download/providers/convert_to_cbz.dart';

void main() {
  test('pages are stored uncompressed beside ComicInfo.xml', () async {
    final root = Directory.systemTemp.createTempSync('cbz');
    addTearDown(() => root.deleteSync(recursive: true));
    final chapter = Directory('${root.path}/chapter')..createSync();
    final pages = <String>[];
    for (var i = 1; i <= 3; i++) {
      final name = '${chapter.path}/00$i.jpg';
      File(name).writeAsBytesSync(List.filled(500, i));
      pages.add(name);
    }
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(
      convertToCBZProvider(
        chapter.path,
        root.path,
        'ch',
        pages,
        comicInfo: const ComicInfoData(title: 'T'),
      ).future,
    );

    final archive = ZipDecoder().decodeBytes(
      File('${root.path}/ch.cbz').readAsBytesSync(),
    );
    expect(archive.map((f) => f.name), [
      '001.jpg',
      '002.jpg',
      '003.jpg',
      'ComicInfo.xml',
    ]);
    expect(archive.first.content, List.filled(500, 1));
    expect(
      archive.where((f) => f.name.endsWith('.jpg')).map((f) => f.compression),
      everyElement(CompressionType.none),
    );
    expect(File('${root.path}/ch.cbz.part').existsSync(), isFalse);
    expect(chapter.existsSync(), isFalse);
  });
}
