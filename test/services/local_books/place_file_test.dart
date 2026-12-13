import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/local_books/place_file.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late String source;
  late String dir;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('place_file');
    dir = p.join(root.path, 'books');
    await Directory(dir).create();
    source = p.join(root.path, 'picked', 'Book.epub');
    await Directory(p.dirname(source)).create();
    await File(source).writeAsString('hello');
  });
  tearDown(() => root.delete(recursive: true));

  Future<({String path, bool existed})> place({
    bool temporary = true,
    Set<String>? waiting,
  }) => placeFile(
    source,
    dir,
    temporary: temporary,
    notDownloaded: waiting ?? {},
  );

  test('a temporary file is moved under its own name', () async {
    final placed = await place();
    expect(placed.path, p.join(dir, 'Book.epub'));
    expect(placed.existed, isFalse);
    expect(await File(placed.path).readAsString(), 'hello');
    expect(File(source).existsSync(), isFalse);
  });

  test('a file kept in place is copied', () async {
    await place(temporary: false);
    expect(File(source).existsSync(), isTrue);
    expect(File(p.join(dir, 'Book.epub')).existsSync(), isTrue);
  });

  test('the same name and bytes is the same book: nothing is added', () async {
    await File(p.join(dir, 'Book.epub')).writeAsString('hello');
    final placed = await place();
    expect(placed.path, p.join(dir, 'Book.epub'));
    expect(placed.existed, isTrue);
    expect(File(source).existsSync(), isFalse);
    expect(Directory(dir).listSync(), hasLength(1));
  });

  test('the same name and size with other bytes is numbered', () async {
    await File(p.join(dir, 'Book.epub')).writeAsString('world');
    final placed = await place();
    expect(placed.path, p.join(dir, 'Book (2).epub'));
    expect(placed.existed, isFalse);
    expect(await File(p.join(dir, 'Book.epub')).readAsString(), 'world');
    expect(await File(placed.path).readAsString(), 'hello');
  });

  test('the same name with another size is numbered', () async {
    await File(p.join(dir, 'Book.epub')).writeAsString('another edition');
    expect((await place()).path, p.join(dir, 'Book (2).epub'));
  });

  test('numbering goes on past a numbered name', () async {
    await File(p.join(dir, 'Book.epub')).writeAsString('one');
    await File(p.join(dir, 'Book (2).epub')).writeAsString('two two');
    expect((await place()).path, p.join(dir, 'Book (3).epub'));
  });

  test('a book already numbered with the same bytes is found again', () async {
    await File(p.join(dir, 'Book.epub')).writeAsString('one');
    await File(p.join(dir, 'Book (2).epub')).writeAsString('hello');
    final placed = await place();
    expect(placed.path, p.join(dir, 'Book (2).epub'));
    expect(placed.existed, isTrue);
    expect(Directory(dir).listSync(), hasLength(2));
  });

  test('a placeholder keeps its name: the new file is numbered', () async {
    final name = p.join(dir, 'Book.epub');
    final placed = await place(waiting: {name});
    expect(placed.path, p.join(dir, 'Book (2).epub'));
    expect(placed.existed, isFalse);
    expect(File(name).existsSync(), isFalse);
    expect(File(placed.path).existsSync(), isTrue);
  });

  test('a placeholder stub keeps its name too', () async {
    await File(p.join(dir, '.Book.epub.icloud')).writeAsString('');
    expect((await place()).path, p.join(dir, 'Book (2).epub'));
  });

  test('big files are compared past the first chunk', () async {
    final big = List.filled(300000, 7);
    await File(source).writeAsBytes(big);
    await File(p.join(dir, 'Book.epub')).writeAsBytes([...big]..[299999] = 8);
    expect((await place(temporary: false)).path, p.join(dir, 'Book (2).epub'));
  });

  test('isWithinAny sees through /private', () {
    expect(isWithinAny('/private/var/tmp/a/b.epub', ['/var/tmp']), isTrue);
    expect(isWithinAny('/var/tmp/a/b.epub', ['/private/var/tmp']), isTrue);
    expect(isWithinAny('/var/documents/b.epub', ['/var/tmp']), isFalse);
    expect(isWithinAny('/var/tmp', ['/var/tmp']), isFalse);
  });
}
