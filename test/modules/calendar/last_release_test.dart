import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/calendar/calendar_screen.dart';
import 'package:mangayomi/providers/storage_provider.dart';

void main() {
  test('the last release is the newest upload, then the last one found, then '
      'the day the title was added', () async {
    await Isar.initializeIsarCore(download: true);
    final dir = await Directory.systemTemp.createTemp('last-release-');
    final db = await StorageProvider().initDB(dir.path);
    app.isar = db;
    addTearDown(() async {
      await db.close(deleteFromDisk: true);
      await dir.delete(recursive: true);
    });
    final manga = Manga(
      id: 1,
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'en',
      link: '/series',
      name: 'Series',
      status: Status.ongoing,
      description: '',
      sourceId: null,
      favorite: true,
      dateAdded: 1600000000000,
      // Every refresh stamps this, new chapter or not.
      lastUpdate: 1900000000000,
    );
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      db.chapters.putSync(Chapter(id: 1, mangaId: 1, name: '1'));
    });
    expect(lastReleaseOf(manga), 1600000000000);

    db.writeTxnSync(() {
      for (final date in ['1650000000000', '1700000000000']) {
        db.updates.putSync(Update(mangaId: 1, chapterName: '1', date: date));
      }
    });
    expect(lastReleaseOf(manga), 1700000000000);

    db.writeTxnSync(() {
      for (final (i, date) in ['1660000000000', '1670000000000'].indexed) {
        db.chapters.putSync(
          Chapter(id: i + 2, mangaId: 1, name: '$i', dateUpload: date),
        );
      }
    });
    expect(lastReleaseOf(manga), 1670000000000);
  });
}
