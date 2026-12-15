import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/installed_sources_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/source_repository.dart';

Manga _manga({String source = 'Foo', String lang = 'en', int? sourceId}) =>
    Manga(
      source: source,
      author: null,
      artist: null,
      genre: null,
      imageUrl: null,
      lang: lang,
      link: null,
      name: 'Title',
      status: Status.unknown,
      description: null,
      sourceId: sourceId,
    );

void main() {
  late Isar db;
  late Directory dir;

  setUp(() async {
    await Isar.initializeIsarCore(download: true);
    dir = await Directory.systemTemp.createTemp('sources-');
    db = app.isar = await StorageProvider().initDB(dir.path);
  });

  tearDown(() async {
    await db.close(deleteFromDisk: true);
    await dir.delete(recursive: true);
  });

  void install(List<Source> sources) => db.writeTxnSync(() {
    db.sources.clearSync();
    for (final source in sources) {
      db.sources.putSync(source..isAdded = source.isAdded! || source.id! < 90);
    }
  });

  test('a title opens with the source it came from, hidden or not', () {
    final cases = [
      ('its id', Source(id: 1, name: 'Bar', lang: 'ja'), true),
      ('its name, the id gone', Source(id: 9, name: 'foo', lang: 'en'), true),
      (
        'hidden in Browse',
        Source(id: 1, name: 'Foo', lang: 'en', isActive: false),
        true,
      ),
      ('a longer name', Source(id: 2, name: 'Foo Plus', lang: 'en'), false),
      ('another language', Source(id: 2, name: 'Foo', lang: 'ja'), false),
      (
        'another media',
        Source(id: 1, name: 'Foo', lang: 'en', itemType: ItemType.novel),
        false,
      ),
      ('only offered', Source(id: 90, name: 'Foo', lang: 'en'), false),
    ];
    for (final (what, source, found) in cases) {
      install([source]);
      final manga = _manga(sourceId: 1);
      expect(sourceRepository.hasSourceOf(manga), found, reason: what);
      expect(
        hasInstalledSource(db.sources.where().findAllSync(), manga) &&
            source.isAdded!,
        found,
        reason: 'a list: $what',
      );
    }
  });

  test('a search asks the pinned sources first, then the last used', () {
    install([
      Source(id: 1, name: 'beta', lang: 'en'),
      Source(id: 2, name: 'Zeta', lang: 'en', isPinned: true),
      Source(id: 3, name: 'Alpha', lang: 'en'),
      Source(id: 4, name: 'Omega', lang: 'en', lastUsed: true),
      Source(id: 5, name: 'Hidden', lang: 'en', isActive: false),
    ]);
    expect(
      [
        for (final s in sourceRepository.getUsableByItemType(ItemType.manga))
          s.name,
      ],
      ['Zeta', 'Omega', 'Alpha', 'beta'],
    );
  });
}
