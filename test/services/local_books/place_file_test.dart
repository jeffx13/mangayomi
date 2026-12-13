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

  Future<String> place({bool temporary = true, Set<String>? waiting}) =>
      placeFile(
        source,
        dir,
        temporary: temporary,
        notDownloaded: waiting ?? {},
      );

  test('a temporary file is moved under its own name', () async {
    final target = await place();
    expect(target, p.join(dir, 'Book.epub'));
    expect(await File(target).readAsString(), 'hello');
    expect(File(source).existsSync(), isFalse);
  });

  test('a file kept in place is copied', () async {
    await place(temporary: false);
    expect(File(source).existsSync(), isTrue);
    expect(File(p.join(dir, 'Book.epub')).existsSync(), isTrue);
  });

  test('the same name and size is the same file: nothing is added', () async {
    await File(p.join(dir, 'Book.epub')).writeAsString('world');
    final target = await place();
    expect(target, p.join(dir, 'Book.epub'));
    expect(await File(target).readAsString(), 'world');
    expect(File(source).existsSync(), isFalse);
    expect(Directory(dir).listSync(), hasLength(1));
  });

  test('the same name with another size is numbered', () async {
    await File(p.join(dir, 'Book.epub')).writeAsString('another edition');
    final target = await place();
    expect(target, p.join(dir, 'Book 2.epub'));
    expect(await File(target).readAsString(), 'hello');
  });

  test('numbering goes on past a numbered name', () async {
    await File(p.join(dir, 'Book.epub')).writeAsString('one');
    await File(p.join(dir, 'Book 2.epub')).writeAsString('two two');
    expect(await place(), p.join(dir, 'Book 3.epub'));
  });

  test('a book already numbered with the same size is found again', () async {
    await File(p.join(dir, 'Book.epub')).writeAsString('one');
    await File(p.join(dir, 'Book 2.epub')).writeAsString('hello');
    expect(await place(), p.join(dir, 'Book 2.epub'));
    expect(Directory(dir).listSync(), hasLength(2));
  });

  test('a placeholder counts as the same file', () async {
    final name = p.join(dir, 'Book.epub');
    expect(await place(waiting: {name}), name);
    expect(File(name).existsSync(), isFalse);
    expect(File(source).existsSync(), isFalse);
  });

  test('isWithinAny sees through /private', () {
    expect(isWithinAny('/private/var/tmp/a/b.epub', ['/var/tmp']), isTrue);
    expect(isWithinAny('/var/tmp/a/b.epub', ['/private/var/tmp']), isTrue);
    expect(isWithinAny('/var/documents/b.epub', ['/var/tmp']), isFalse);
    expect(isWithinAny('/var/tmp', ['/var/tmp']), isFalse);
  });
}
