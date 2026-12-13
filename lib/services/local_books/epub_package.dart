import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive.dart' show Archive, ArchiveFile, ZipEncoder;
import 'package:path/path.dart' as p;

/// Packs a book stored unpacked, as Apple Books does (a folder named
/// Book.epub), into an EPUB file in a `packed` folder next to it, with the
/// mimetype first and uncompressed, as EPUB readers expect. Returns its
/// path. Runs on its own isolate: a big book would freeze the UI.
Future<String> packEpubFolder(String dir) => Isolate.run(() => _pack(dir));

Future<String> _pack(String dir) async {
  if (!await File(p.join(dir, 'META-INF', 'container.xml')).exists()) {
    throw FileSystemException('A folder, not a book', dir);
  }
  final book = Archive();
  final mimetype = File(p.join(dir, 'mimetype'));
  if (await mimetype.exists()) {
    final bytes = await mimetype.readAsBytes();
    book.add(ArchiveFile.noCompress('mimetype', bytes.length, bytes));
  }
  await for (final entity in Directory(dir).list(recursive: true)) {
    final name = p.posix.joinAll(p.split(p.relative(entity.path, from: dir)));
    if (entity is! File || name == 'mimetype') continue;
    book.add(ArchiveFile.bytes(name, await entity.readAsBytes()));
  }
  final packed = File(
    p.join(p.dirname(dir), 'packed', p.setExtension(p.basename(dir), '.epub')),
  );
  await packed.parent.create(recursive: true);
  await packed.writeAsBytes(ZipEncoder().encodeBytes(book));
  return packed.path;
}
