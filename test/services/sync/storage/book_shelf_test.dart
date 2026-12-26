// Book files in a storage two devices share.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/sync/storage/book_shelf.dart';
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

import 'memory_storage.dart';

void main() {
  late MemoryStorage storage;
  late Directory dir;

  setUp(() {
    storage = MemoryStorage();
    dir = Directory.systemTemp.createTempSync('books');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  File book(String path, String text) => File('${dir.path}/$path')
    ..createSync(recursive: true)
    ..writeAsStringSync(text);

  test('a book goes up once, again when it changes, and comes down on another '
      'device without going back up', () async {
    final phone = BookShelf(storage, MemorySyncStore());
    final tablet = BookShelf(storage, MemorySyncStore());
    final here = {'Dune/Dune.epub': book('phone/Dune.epub', 'one')};
    expect(await phone.putUp(here), isTrue);
    storage.asked.clear();
    expect(await phone.putUp(here), isFalse);
    expect(storage.asked, isEmpty);

    await tablet.look();
    expect(tablet.lying, {'Dune/Dune.epub': 3});
    final to = File('${dir.path}/tablet/Dune/Dune.epub');
    await tablet.fetch('Dune/Dune.epub', to);
    expect(to.readAsStringSync(), 'one');
    storage.asked.clear();
    expect(await tablet.putUp({'Dune/Dune.epub': to}), isFalse);
    expect(storage.asked, isEmpty);

    here['Dune/Dune.epub']!.writeAsStringSync('second');
    expect(await phone.putUp(here), isTrue);
    await tablet.look();
    expect(tablet.lying, {'Dune/Dune.epub': 6});
  });

  test('a device that has the same file already sends nothing, and a removed '
      'book stays removed', () async {
    final phone = BookShelf(storage, MemorySyncStore());
    final pc = BookShelf(storage, MemorySyncStore());
    await phone.putUp({'a.txt': book('phone/a.txt', 'text')});
    final there = {'a.txt': book('pc/a.txt', 'text')};
    expect(await pc.putUp(there), isFalse);

    await pc.remove('a.txt');
    expect(pc.lying, isEmpty);
    expect(await pc.putUp(there), isFalse);
    await phone.look();
    expect(phone.lying, isEmpty);
  });

  test('a book the storage turns down keeps none of the others back', () async {
    final shelf = BookShelf(storage, MemorySyncStore());
    final here = {
      for (final name in ['a', 'large', 'z'])
        '$name.epub': book('$name.epub', name),
    };
    final refused = <int?>[];
    Future<bool> putUp() =>
        shelf.putUp(here, onRefused: (one) => refused.add(one.status));
    storage.refuse = (path) => path.endsWith('large.epub')
        ? const StorageRefused(StorageProblem.other, 413)
        : null;
    expect(await putUp(), isTrue);
    expect(shelf.lying.keys, ['a.epub', 'z.epub']);
    expect(refused, [413]);

    storage.refuse = (_) => const StorageRefused(StorageProblem.full, 507);
    await expectLater(putUp(), throwsA(isA<StorageRefused>()));
  });

  test('a path that would leave the folder is not taken', () async {
    storage.files['Books/../../evil.epub'] = book('x', 'x').readAsBytesSync();
    final shelf = BookShelf(storage, MemorySyncStore());
    await shelf.look();
    expect(shelf.lying, isEmpty);
  });
}
