import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/local_books/local_sync.dart';

void main() {
  group('which local rows go up', () {
    test('a title outside the library stays, one taken out goes once', () {
      expect(sendsTitle(isLocal: true, favorite: true, updatedAt: 0), isTrue);
      expect(sendsTitle(isLocal: true, favorite: false, updatedAt: 0), isFalse);
      expect(sendsTitle(isLocal: true, favorite: false, updatedAt: 5), isTrue);
      expect(sendsTitle(isLocal: false, favorite: false, updatedAt: 0), isTrue);
    });

    test('only a library title brings its chapters, history and tracks', () {
      expect(sendsTitleRows(isLocal: true, favorite: false), isFalse);
      expect(sendsTitleRows(isLocal: true, favorite: true), isTrue);
      expect(sendsTitleRows(isLocal: false, favorite: false), isTrue);
    });
  });

  group('matchLocalTitle', () {
    test('finds a title under another folder name by its path inside', () {
      expect(
        matchLocalTitle('Books/Series', ['Novels/Series', 'Novels/Other']),
        'Novels/Series',
      );
    });

    test('prefers the same link, and refuses when several fit', () {
      expect(
        matchLocalTitle('Books/Series', ['Novels/Series', 'Books/Series']),
        'Books/Series',
      );
      expect(
        matchLocalTitle('Books/Series', ['Novels/Series', 'Docs/Series']),
        isNull,
      );
    });

    test('never matches a path outside the folders by its tail', () {
      expect(matchLocalTitle('/a/Series', ['/b/Series']), isNull);
      expect(matchLocalTitle('', ['Books/Series']), isNull);
    });
  });

  group('matchLocalChapter', () {
    LocalChapterRow row(int id, String path, String url, [String name = '']) =>
        (id: id, path: path, url: url, name: name);

    test('volumes that repeat a section id are told apart by their file', () {
      final rows = [
        row(1, 'Books/T/Vol 1.epub', 'item1'),
        row(2, 'Books/T/Vol 2.epub', 'item1'),
      ];
      expect(
        matchLocalChapter(
          rows,
          path: 'Novels/T/Vol 2.epub',
          url: 'item1',
          name: 'Chapter 1',
        ),
        2,
      );
      expect(
        matchLocalChapter(
          rows,
          path: 'Novels/T/Vol 3.epub',
          url: 'item1',
          name: 'Chapter 1',
        ),
        isNull,
      );
    });

    test('a row made before the file was here matches by section and name', () {
      final rows = [row(1, '', 'item1', 'One'), row(2, '', 'item1', 'Two')];
      expect(
        matchLocalChapter(
          rows,
          path: 'Books/T/Vol 1.epub',
          url: 'item1',
          name: 'Two',
        ),
        2,
      );
    });

    test('a chapter without a path needs a unique section and name', () {
      final rows = [
        row(1, 'Books/T/Vol 1.epub', 'item1', 'One'),
        row(2, 'Books/T/Vol 2.epub', 'item1', 'One'),
      ];
      expect(
        matchLocalChapter(rows, path: '', url: 'item1', name: 'One'),
        isNull,
      );
      expect(matchLocalChapter(rows, path: '', url: 'item1', name: ''), isNull);
    });
  });

  group('what a scan changed', () {
    Manga title({String name = 'T', String link = 'Books/T'}) => Manga(
      source: 'local',
      author: '',
      artist: '',
      genre: ['a'],
      imageUrl: '',
      lang: '',
      link: link,
      name: name,
      status: Status.unknown,
      description: '',
      sourceId: null,
    );

    test('only fields sync carries count', () {
      final stored = title();
      expect(
        titleSyncedFieldsChanged(
          stored,
          title(link: 'Novels/T')..lastUpdate = 99,
        ),
        isFalse,
      );
      expect(titleSyncedFieldsChanged(stored, title(name: 'U')), isTrue);
      expect(
        titleSyncedFieldsChanged(stored, title()..genre = ['a', 'b']),
        isTrue,
      );
    });

    test('a chapter moving to another folder is not a change', () {
      final stored = Chapter(mangaId: 1, name: 'One', archivePath: 'Books/a');
      final moved = Chapter(mangaId: 1, name: 'One', archivePath: 'Novels/a');
      expect(chapterSyncedFieldsChanged(stored, moved), isFalse);
      expect(
        chapterSyncedFieldsChanged(stored, Chapter(mangaId: 1, name: 'Two')),
        isTrue,
      );
    });
  });

  test('the summary counts books and names folders not set up here', () {
    final summary = summarizeLocalBooks(
      ['Books/A', 'Books/B', 'Novels/C', '/old/path/D', ''],
      {'local', 'Novels'},
    );
    expect(summary.books, 4);
    expect(summary.missingFolders, ['Books']);
  });
}
