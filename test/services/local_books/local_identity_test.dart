import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/local_books/local_identity.dart';

void main() {
  group('virtual paths', () {
    test('the relative key drops the folder', () {
      expect(folderOf('Books/Series/Vol 1.epub'), 'Books');
      expect(relativeKey('Books/Series/Vol 1.epub'), 'Series/Vol 1.epub');
      expect(relativeKey('Books'), '');
    });

    test('a folder is replaced only as a whole segment', () {
      expect(rebaseFolder('Books/A/1.epub', 'Books', 'Docs'), 'Docs/A/1.epub');
      expect(rebaseFolder('Books', 'Books', 'Docs'), 'Docs');
      expect(rebaseFolder('Books2/A', 'Books', 'Docs'), 'Books2/A');
    });
  });

  group('listedFile', () {
    test('a file kept off the device is found with no stamp', () {
      expect(listedFile(exists: false, offDevice: true), (
        stamp: '',
        modified: null,
      ));
      expect(listedFile(exists: true, offDevice: true, size: 5, modified: 9), (
        stamp: '',
        modified: 9,
      ));
    });

    test('a file on the device is stamped; a vanished one is gone', () {
      expect(listedFile(exists: true, offDevice: false, size: 5, modified: 9), (
        stamp: fileStamp(5, 9),
        modified: 9,
      ));
      expect(listedFile(exists: false, offDevice: false), isNull);
    });
  });

  group('planTitleFiles', () {
    FileRow row(int id, String path, String stamp) =>
        (id: id, path: path, stamp: stamp);
    SeenFile file(String path, String stamp) => (path: path, stamp: stamp);

    test('an unchanged file asks for nothing', () {
      final plan = planTitleFiles(
        [file('T/a.epub', '10:1')],
        [row(1, 'T/a.epub', '10:1'), row(2, 'T/a.epub', '10:1')],
      );
      expect(plan.added, isEmpty);
      expect(plan.changed, isEmpty);
      expect(plan.moved, isEmpty);
      expect(plan.vanished, isEmpty);
    });

    test('a replaced file is read again', () {
      final plan = planTitleFiles(
        [file('T/a.epub', '20:5')],
        [row(1, 'T/a.epub', '10:1')],
      );
      expect(plan.changed.single.path, 'T/a.epub');
      expect(plan.added, isEmpty);
    });

    test('a row without a stamp takes the first one seen, unread', () {
      final plan = planTitleFiles(
        [file('T/a.epub', '10:1')],
        [row(1, 'T/a.epub', '')],
      );
      expect(plan.unstamped, {'T/a.epub': '10:1'});
      expect(plan.changed, isEmpty);
    });

    test('a file iCloud keeps off the device is never a change', () {
      final plan = planTitleFiles(
        [file('T/a.epub', '')],
        [row(1, 'T/a.epub', '10:1')],
      );
      expect(plan.changed, isEmpty);
      expect(plan.vanished, isEmpty);
    });

    test('a renamed file keeps its rows', () {
      final plan = planTitleFiles(
        [file('T/Volume 1.epub', '10:1')],
        [row(1, 'T/Vol1.epub', '10:1'), row(2, 'T/Vol1.epub', '10:1')],
      );
      expect(plan.moved['T/Vol1.epub']?.path, 'T/Volume 1.epub');
      expect(plan.added, isEmpty);
      expect(plan.vanished, isEmpty);
    });

    test('two files with one stamp are not guessed between', () {
      final plan = planTitleFiles(
        [file('T/c.epub', '10:1'), file('T/d.epub', '10:1')],
        [row(1, 'T/a.epub', '10:1')],
      );
      expect(plan.moved, isEmpty);
      expect(plan.added.length, 2);
      expect(plan.vanished, ['T/a.epub']);
    });

    test('a new file with another stamp is added, the old one vanishes', () {
      final plan = planTitleFiles(
        [file('T/b.epub', '30:3')],
        [row(1, 'T/a.epub', '10:1')],
      );
      expect(plan.added.single.path, 'T/b.epub');
      expect(plan.vanished, ['T/a.epub']);
    });
  });

  group('reattachSource', () {
    const configured = {'local', 'Books'};
    List<TitleRef> titles(List<(String, ItemType)> list) => [
      for (final (link, type) in list) (link: link, type: type),
    ];

    test('a title of a folder that is not configured moves here', () {
      expect(
        reattachSource(
          link: 'Docs/Series',
          type: ItemType.novel,
          titles: titles([('Old/Series', ItemType.novel)]),
          configuredFolders: configured,
          missing: const {},
        ),
        'Old/Series',
      );
    });

    test('a title of a configured folder stays unless it is missing', () {
      final list = titles([('Books/Series', ItemType.novel)]);
      String? attach(Set<String> missing) => reattachSource(
        link: 'local/Series',
        type: ItemType.novel,
        titles: list,
        configuredFolders: configured,
        missing: missing,
      );
      expect(attach(const {}), isNull);
      expect(attach(const {'Books/Series'}), 'Books/Series');
    });

    test('none or several candidates make a new title', () {
      String? attach(List<(String, ItemType)> list, ItemType type) =>
          reattachSource(
            link: 'Docs/Series',
            type: type,
            titles: titles(list),
            configuredFolders: configured,
            missing: const {},
          );
      expect(attach([('Old/Other', ItemType.novel)], ItemType.novel), isNull);
      expect(attach([('Old/Series', ItemType.manga)], ItemType.novel), isNull);
      expect(
        attach([
          ('Old/Series', ItemType.novel),
          ('Older/Series', ItemType.novel),
        ], ItemType.novel),
        isNull,
      );
    });
  });

  group('renamedSource', () {
    GoneTitle gone(String link, Set<String> stamps, [ItemType? type]) =>
        (link: link, type: type ?? ItemType.novel, stamps: stamps);

    test('a file found under a new name takes its old title', () {
      expect(
        renamedSource(
          type: ItemType.novel,
          stamps: {'10:1'},
          gone: [
            gone('S/Dune.epub', {'10:1'}),
            gone('S/Other.epub', {'7:2'}),
          ],
        ),
        'S/Dune.epub',
      );
      // A title folder renamed with a volume added keeps its title too.
      expect(
        renamedSource(
          type: ItemType.novel,
          stamps: {'10:1', '11:1', '12:1'},
          gone: [
            gone('S/Series', {'10:1', '11:1'}),
          ],
        ),
        'S/Series',
      );
    });

    test('no title, two titles or another type is no match', () {
      expect(
        renamedSource(type: ItemType.novel, stamps: {'10:1'}, gone: []),
        isNull,
      );
      expect(
        renamedSource(
          type: ItemType.novel,
          stamps: {'10:1'},
          gone: [
            gone('S/A.epub', {'10:1'}),
            gone('S/B.epub', {'10:1'}),
          ],
        ),
        isNull,
      );
      expect(
        renamedSource(
          type: ItemType.anime,
          stamps: {'10:1'},
          gone: [
            gone('S/Dune.epub', {'10:1'}),
          ],
        ),
        isNull,
      );
      expect(
        renamedSource(
          type: ItemType.novel,
          stamps: {},
          gone: [gone('S/Dune.epub', {})],
        ),
        isNull,
      );
    });
  });

  group('missing titles', () {
    test('only titles of reachable folders with no files found', () {
      final missing = missingTitles(
        titles: ['A/one', 'A/two', 'A/three', 'B/four'],
        reachable: {'A'},
        seen: {'A/one'},
        unsure: {'A/three'},
      );
      expect(missing, {'A/two'});
    });

    test('a title leaves after two scans in a row, and seeing it resets', () {
      final misses = ScanMisses();
      expect(misses.record(missed: ['A/t'], seen: []), isEmpty);
      expect(misses.record(missed: [], seen: ['A/t']), isEmpty);
      expect(misses.record(missed: ['A/t'], seen: []), isEmpty);
      expect(misses.record(missed: ['A/t'], seen: []), {'A/t'});
    });

    test('progress is anything the reader did', () {
      expect(chapterHasProgress(), isFalse);
      expect(chapterHasProgress(lastPageRead: '0'), isFalse);
      expect(chapterHasProgress(annotations: '[]'), isFalse);
      expect(chapterHasProgress(isRead: true), isTrue);
      expect(chapterHasProgress(lastPageRead: '0.4'), isTrue);
      expect(chapterHasProgress(position: '{"f":0.1}'), isTrue);
    });
  });

  group('covers', () {
    test('a cover chosen in the app is never replaced', () {
      expect(
        readFolderCover(hasCover: true, coverStamp: null, folderStamp: '1:1'),
        isFalse,
      );
      expect(
        takeBookCover(hasCover: true, coverStamp: null, file: 'T/a.epub'),
        isFalse,
      );
    });

    test('the folder image is read when new or changed, not every scan', () {
      final tag = folderCoverTag('1:1');
      expect(
        readFolderCover(hasCover: false, coverStamp: null, folderStamp: '1:1'),
        isTrue,
      );
      expect(
        readFolderCover(hasCover: true, coverStamp: tag, folderStamp: '1:1'),
        isFalse,
      );
      expect(
        readFolderCover(hasCover: true, coverStamp: tag, folderStamp: '2:2'),
        isTrue,
      );
      expect(
        readFolderCover(
          hasCover: true,
          coverStamp: epubCoverTag('T/a.epub', '1:1'),
          folderStamp: '1:1',
        ),
        isTrue,
      );
    });

    test('a book cover never displaces the folder image or another book', () {
      expect(
        takeBookCover(hasCover: false, coverStamp: null, file: 'T/a.epub'),
        isTrue,
      );
      expect(
        takeBookCover(
          hasCover: true,
          coverStamp: epubCoverTag('T/a.epub', '1:1'),
          file: 'T/a.epub',
        ),
        isTrue,
      );
      expect(
        takeBookCover(
          hasCover: true,
          coverStamp: epubCoverTag('T/a.epub', '1:1'),
          file: 'T/b.epub',
        ),
        isFalse,
      );
      expect(
        takeBookCover(
          hasCover: true,
          coverStamp: folderCoverTag('1:1'),
          file: 'T/a.epub',
        ),
        isFalse,
      );
    });

    test('the first volume gives the cover, whichever is read first', () {
      bool takes(String file, String from, String stamp) => takeBookCover(
        hasCover: true,
        coverStamp: epubCoverTag(from, stamp),
        file: file,
      );
      expect(takes('T/Vol 2.epub', 'T/Vol 10.epub', '5:7'), isTrue);
      expect(takes('T/Vol 10.epub', 'T/Vol 2.epub', '5:7'), isFalse);
      expect(takes('T/Vol 1.epub', 'T/Vol 2.epub', ''), isTrue);
      expect(
        takes('Books/T/Vol 2.epub', 'Novels/T/Vol 1.epub', '5:7'),
        isFalse,
        reason: 'the cover keeps the path it had before a folder rename',
      );
      expect(epubCoverFile(epubCoverTag('T/a:b.epub', '5:7')), 'T/a:b.epub');
      expect(epubCoverFile('derived'), isNull);
    });
  });
}
