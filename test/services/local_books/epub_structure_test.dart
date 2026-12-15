import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/local_books/epub_structure.dart';

void main() {
  test('a missing section has no text; a book that cannot be read fails', () {
    final dir = Directory.systemTemp.createTempSync('epub_structure_test');
    addTearDown(() => dir.deleteSync(recursive: true));
    final book = File('${dir.path}/book.epub');
    final zip = Archive()
      ..addFile(ArchiveFile.string('ch1.xhtml', '<p>One.</p>'));
    book.writeAsBytesSync(ZipEncoder().encode(zip));
    expect(readEpubEntryText(book.path, 'ch1.xhtml'), '<p>One.</p>');
    expect(readEpubEntryText(book.path, 'ch2.xhtml'), isNull);

    // Cut short, as while iCloud still brings it.
    book.writeAsBytesSync(book.readAsBytesSync().sublist(0, 40));
    expect(
      () => readEpubEntryText(book.path, 'ch1.xhtml'),
      throwsFormatException,
    );
    book.deleteSync();
    expect(
      () => readEpubEntryText(book.path, 'ch1.xhtml'),
      throwsA(isA<FileSystemException>()),
    );
  });
}
