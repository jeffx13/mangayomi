import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/vocabulary_screen.dart';
import 'package:mangayomi/providers/storage_provider.dart';

void main() {
  test(
    'a saved word is found in its own file, whatever the folder is called',
    () async {
      await Isar.initializeIsarCore(download: true);
      final dir = await Directory.systemTemp.createTemp('mangayomi-words-');
      final db = app.isar = await StorageProvider().initDB(dir.path);
      Future<Chapter> add(Manga book, String url, String file) async {
        final chapter = Chapter(
          mangaId: book.id,
          name: '$file $url',
          url: url,
          archivePath: file,
        );
        await db.writeTxn(() => db.chapters.put(chapter));
        return chapter;
      }

      Future<Manga> novel(String source, String link) async {
        final book = Manga(
          source: source,
          sourceId: null,
          author: '',
          artist: '',
          genre: [],
          imageUrl: '',
          lang: '',
          link: link,
          name: link,
          status: Status.unknown,
          description: '',
          isLocalArchive: source == 'local',
          itemType: ItemType.novel,
        );
        await db.writeTxn(() => db.mangas.put(book));
        return book;
      }

      final series = await novel('local', 'Shelf/Series');
      final first = await add(series, 'c1', 'Shelf/Series/1.epub');
      final second = await add(series, 'c1', 'Shelf/Series/2.epub');
      final web = await novel('Site', '/series');
      final page = await add(web, '/series/1', '');

      VocabularyWord word(
        String url, {
        String? file,
        String folder = 'Shelf',
      }) => VocabularyWord(
        word: 'w',
        source: 'local',
        link: '$folder/Series',
        chapterUrl: url,
        archivePath: file == null ? null : '$folder/Series/$file',
      );
      (int?, int?) at(VocabularyWord w) {
        final (book, chapter) = whereFound(w);
        return (book?.id, chapter?.id);
      }

      expect(at(word('c1', file: '2.epub')), (series.id, second.id));
      expect(at(word('c1', file: '2.epub', folder: 'Books')), (
        series.id,
        second.id,
      ), reason: 'the folder was renamed since');
      expect(at(word('c1')), (
        series.id,
        first.id,
      ), reason: 'saved before words kept their file');
      expect(at(word('c9', file: '2.epub')), (series.id, null));
      expect(
        at(
          VocabularyWord(
            word: 'w',
            source: 'Site',
            link: '/series',
            chapterUrl: '/series/1',
          ),
        ),
        (web.id, page.id),
      );
      expect(at(VocabularyWord(word: 'w', source: 'Site', link: '/gone')), (
        null,
        null,
      ));
      await db.close(deleteFromDisk: true);
      await dir.delete(recursive: true);
    },
  );
}
