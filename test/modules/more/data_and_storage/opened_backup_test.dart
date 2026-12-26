import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';

void main() {
  late Directory folder;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('opened');
    addTearDown(() => folder.deleteSync(recursive: true));
  });

  String zip(String name, List<String> entries) {
    final archive = Archive();
    for (final entry in entries) {
      archive.addFile(ArchiveFile.string(entry, '{}'));
    }
    final file = File('${folder.path}/$name')
      ..writeAsBytesSync(ZipEncoder().encodeBytes(archive));
    return file.path;
  }

  test('an opened file is taken for a backup by its ending, a zip by what it '
      'holds', () {
    for (final name in ['a.backup', 'b.tachibk', 'c.proto.gz', 'D.TACHIBK']) {
      expect(isBackupFile('${folder.path}/$name'), isTrue, reason: name);
    }
    expect(
      isBackupFile(zip('kotatsu.bk.zip', ['categories', 'favourites'])),
      isTrue,
    );
    expect(isBackupFile(zip('volume.zip', ['001.jpg'])), isFalse);
    expect(isBackupFile(zip('volume.cbz', ['001.jpg'])), isFalse);
    expect(isBackupFile('${folder.path}/book.epub'), isFalse);
  });
}
