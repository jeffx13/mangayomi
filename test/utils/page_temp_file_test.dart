import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';

import '../support/test_paths.dart';

void main() {
  test('callers asking for one file together share a single write', () async {
    final folder = testFolder();
    var writes = 0;
    Future<File> ask() => cacheImageBytesToTempFile(
      directory: folder,
      baseName: 'page_race',
      extension: '.png',
      bytesProvider: () async {
        writes++;
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return Uint8List.fromList([1, 2, 3]);
      },
    );
    final files = await Future.wait([ask(), ask()]);
    expect(writes, 1);
    expect(files[0].readAsBytesSync(), [1, 2, 3]);
    expect(
      folder.listSync().map((e) => e.path),
      everyElement(isNot(endsWith('.part'))),
    );
  });

  test('a finished file is reused', () async {
    final folder = testFolder();
    for (var i = 0; i < 2; i++) {
      await cacheImageBytesToTempFile(
        directory: folder,
        baseName: 'page_reuse',
        extension: '.png',
        bytesProvider: () => Uint8List.fromList([i]),
      );
    }
    final file = File('${folder.path}/page_reuse.png');
    expect(file.readAsBytesSync(), [0]);
  });
}
