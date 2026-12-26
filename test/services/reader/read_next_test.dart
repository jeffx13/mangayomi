import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/reader/read_next.dart';

Manga _title(
  String name, {
  int lastRead = 0,
  List<String> genre = const [],
  ItemType itemType = ItemType.manga,
  bool favorite = true,
  bool local = true,
}) => Manga(
  source: 'Demo',
  author: '',
  artist: '',
  genre: genre,
  imageUrl: null,
  lang: 'en',
  link: '/$name',
  name: name,
  status: Status.ongoing,
  description: '',
  sourceId: null,
  itemType: itemType,
  favorite: favorite,
  isLocalArchive: local,
  lastRead: lastRead,
);

void main() {
  group('ranking', () {
    final titles = [
      _title('unrelated', lastRead: 1)..id = 1,
      _title('shares one', genre: ['Comedy'])..id = 2,
      _title('shares two', genre: ['comedy', 'Mystery '])..id = 3,
      _title('read last', lastRead: 9)..id = 4,
    ];

    List<String?> ranked({Set<int>? onDevice}) => [
      for (final title in rankReadNext(
        titles,
        genres: const ['Comedy', 'mystery'],
        onDevice: onDevice,
      ))
        title.name,
    ];

    test('the one read last, then by the genres shared', () {
      expect(ranked(), ['read last', 'shares two', 'shares one', 'unrelated']);
    });

    test('offline, what is on the device comes first, ranked the same way', () {
      expect(ranked(onDevice: {1, 2}), [
        'unrelated',
        'shares one',
        'read last',
        'shares two',
      ]);
    });
  });

  group('from the library', () {
    late Directory dir;
    late Isar db;

    setUpAll(() async => Isar.initializeIsarCore(download: true));

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('mangayomi-read-next-');
      db = await StorageProvider().initDB(dir.path);
      app.isar = db;
    });

    tearDown(() async {
      await db.close(deleteFromDisk: true);
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    /// Saves [manga] with four chapters, the first [read] of them read.
    Future<Manga> save(Manga manga, {int read = 0}) async {
      await db.writeTxn(() async {
        await db.mangas.put(manga);
        for (var i = 1; i <= 4; i++) {
          final chapter = Chapter(
            mangaId: manga.id,
            name: 'Chapter $i',
            isRead: i <= read,
          )..manga.value = manga;
          await db.chapters.put(chapter);
          await chapter.manga.save();
        }
      });
      return manga;
    }

    Future<List<String>> offered(Manga after, {bool offline = false}) async => [
      for (final next in await findReadNext(
        after,
        incognito: false,
        offline: offline,
        leftOf: (m) => m.chapters.where((c) => !(c.isRead ?? false)).length,
      ))
        '${next.manga.name}: ${next.chapter.name}, ${next.left} left',
    ];

    test('offers titles of the same kind with something left, at their next '
        'chapter', () async {
      final after = await save(_title('finished'), read: 2);
      await save(_title('started', lastRead: 5), read: 1);
      await save(_title('new'));
      await save(_title('caught up'), read: 4);
      await save(_title('not in the library', favorite: false));
      await save(_title('a show', itemType: ItemType.anime));
      // Its source is not installed and nothing of it is downloaded.
      await save(_title('out of reach', local: false));
      final hidden = Category(name: 'hidden', forItemType: ItemType.manga)
        ..hide = true;
      await db.writeTxn(() => db.categorys.put(hidden));
      await save(_title('in a hidden category')..categories = [hidden.id!]);
      await save(_title('in a removed folder')..link = 'Gone/title');
      await settingsRepository.update((s) => s.removedLocalFolders = ['Gone']);

      expect(await offered(after), [
        'started: Chapter 2, 3 left',
        'new: Chapter 1, 4 left',
      ]);
    });

    test(
      'offline, a downloaded title comes before the one read last',
      () async {
        await db.writeTxn(
          () => db.sources.put(
            Source(name: 'Demo', lang: 'en', itemType: ItemType.manga)
              ..isAdded = true,
          ),
        );
        final after = await save(_title('finished'), read: 4);
        await save(_title('on the source', lastRead: 9, local: false));
        final downloaded = await save(_title('downloaded', local: false));
        final chapters = downloaded.chapters.toList();
        await db.writeTxn(() async {
          for (final chapter in chapters) {
            await db.downloads.put(
              Download(
                id: chapter.id,
                succeeded: 1,
                failed: 0,
                total: 1,
                isDownload: true,
                isStartDownload: false,
              ),
            );
          }
        });

        expect(await offered(after, offline: true), [
          'downloaded: Chapter 1, 4 left',
          'on the source: Chapter 1, 4 left',
        ]);
        expect((await offered(after)).first, startsWith('on the source'));
      },
    );
  });
}
