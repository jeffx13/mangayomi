import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/vocabulary/saved_word_actions.dart';
import 'package:mangayomi/modules/reader_common/word_place.dart';

import '../../support/test_db.dart';

void main() {
  test(
    'a saved word is found in its own file, whatever the folder is called',
    () async {
      final db = await openTestDb();
      Future<Chapter> add(Manga book, String url, String file) async {
        final chapter = Chapter(
          mangaId: book.id,
          name: '$file $url',
          url: url,
          archivePath: file,
        )..manga.value = book;
        db.writeTxnSync(() => db.chapters.putSync(chapter));
        return chapter;
      }

      Future<Manga> novel(
        String source,
        String link, {
        String lang = '',
        ItemType kind = ItemType.novel,
      }) async {
        final book = Manga(
          source: source,
          sourceId: null,
          author: '',
          artist: '',
          genre: [],
          imageUrl: '',
          lang: lang,
          link: link,
          name: link,
          status: Status.unknown,
          description: '',
          isLocalArchive: source == 'local',
          itemType: kind,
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
      // Another source's title under the same link, stored before it.
      final other = await novel('Other', '/shared');
      final mine = await novel('Site', '/shared');
      VocabularyWord saved(String source) =>
          VocabularyWord(word: 'w', source: source, link: '/shared');
      expect(at(saved('Site')).$1, mine.id);
      expect(at(saved('Gone')).$1, other.id, reason: 'its source was renamed');
      // A page and a time say what kind of title it was.
      final manga = await novel('Site', '/shared', kind: ItemType.manga);
      final heard = await novel('Site', '/heard');
      expect(at(saved('Site')..cfi = placeOfPage(3)).$1, manga.id);
      expect(
        at(
          VocabularyWord(
            word: 'w',
            source: 'Site',
            link: '/heard',
            cfi: placeOfTime(const Duration(seconds: 9)),
          ),
        ).$1,
        heard.id,
        reason: 'an audiobook',
      );
      // One site in two Spanishes: the word's own, not the shorter code's.
      final spain = await novel('Two', '/es', lang: 'es');
      final latin = await novel('Two', '/es', lang: 'es-419');
      int? foundIn(String lang) =>
          at(VocabularyWord(word: 'w', lang: lang, source: 'Two', link: '/es'))
              .$1;
      expect(foundIn('es-419'), latin.id);
      expect(foundIn('es-ES'), spain.id, reason: "a book's label may say more");
      expect(at(VocabularyWord(word: 'w', source: 'Site', link: '/gone')), (
        null,
        null,
      ));
    },
  );
}
