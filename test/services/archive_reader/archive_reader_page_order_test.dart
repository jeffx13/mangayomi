import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/archive_reader/providers/archive_reader_providers.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/widgets.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';

import '../../support/test_app.dart';

void main() {
  group('an archive', () {
    late Directory temp;
    late File archive;
    late Directory into;
    final png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];

    Future<void> pack(Map<String, List<int>> files) {
      final zip = Archive();
      for (final MapEntry(key: name, value: bytes) in files.entries) {
        zip.addFile(ArchiveFile(name, bytes.length, Uint8List.fromList(bytes)));
      }
      return archive.writeAsBytes(ZipEncoder().encode(zip));
    }

    setUp(() {
      temp = Directory.systemTemp.createTempSync('archive-');
      addTearDown(() => temp.deleteSync(recursive: true));
      archive = File(p.join(temp.path, 'Volume 1.cbz'));
      into = Directory(p.join(temp.path, 'pages'));
    });

    test('is unpacked once, its pages in reading order', () async {
      await pack({
        'ch/10.jpg': [...png, 10],
        'ch/2.jpg': [...png, 2],
        'ch/notes.txt': [1],
        'ch/1.jpg': [0xFF, 0xD8, 0xFF, 1],
      });

      // Opened twice at the same time, as by the reader and its preloading.
      final (pages, again) = await (
        unpackArchive(archive.path, into),
        unpackArchive(archive.path, into),
      ).wait;

      expect(pages.map(p.basename), ['001.jpg', '002.png', '003.png']);
      expect(File(pages.last).readAsBytesSync().last, 10);
      expect(again, pages);

      await archive.delete();
      expect(await unpackArchive(archive.path, into), pages);
    });

    test('that cannot be read leaves no pages behind', () async {
      await pack({
        'notes.txt': [1],
      });
      await expectLater(unpackArchive(archive.path, into), throwsException);
      expect(into.existsSync(), isFalse);

      await pack({'1.png': png});
      expect(await unpackArchive(archive.path, into), hasLength(1));
    });
  });

  testWidgets("a folder without pictures is named in the app's language", (
    tester,
  ) async {
    await tester.pumpWidget(
      testApp(
        const SizedBox(),
        locale: const Locale('zh'),
        navigatorKey: navigatorKey,
      ),
    );
    expect('${const NoImages('One', inArchive: false)}', '文件夹中没有图片：One');
  });

  test('only a file named cover is the cover', () {
    expect(isArchiveCoverName('Cover.jpg'), isTrue);
    expect(isArchiveCoverName('ch1/cover_front.png'), isTrue);
    expect(isArchiveCoverName('recovered_03.jpg'), isFalse);
    expect(isArchiveCoverName('discover/01.png'), isFalse);
  });

  test('archive pages use natural numeric filename order', () {
    final paths = [
      'pages/10.webp',
      'pages/2.webp',
      'pages/01.webp',
      'pages/1.webp',
      'pages/11.webp',
    ]..sort(compareArchiveReaderPaths);

    expect(paths, [
      'pages/1.webp',
      'pages/01.webp',
      'pages/2.webp',
      'pages/10.webp',
      'pages/11.webp',
    ]);
  });

  test('numeric runs do not overflow integers', () {
    final paths = ['100000000000000000000.webp', '9.webp', '10.webp']
      ..sort(compareArchiveReaderPaths);

    expect(paths, ['9.webp', '10.webp', '100000000000000000000.webp']);
  });

  test('comparison is stable for case and identical numeric values', () {
    final paths = ['Page02.webp', 'page2.webp', 'page001.webp', 'PAGE1.webp']
      ..sort(compareArchiveReaderPaths);

    expect(paths, ['PAGE1.webp', 'page001.webp', 'page2.webp', 'Page02.webp']);
  });
}
