import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/local_books/folder_rules.dart';

LocalFolder folder(String name, String path) =>
    LocalFolder(name: name, path: path);

void main() {
  group('names', () {
    test('a folder is named after itself, iCloud Drive for its root', () {
      expect(defaultFolderName('/Users/j/Books'), 'Books');
      expect(defaultFolderName(r'D:\Novels\'), 'Novels');
      expect(
        defaultFolderName(
          '/private/var/mobile/Library/Mobile Documents/com~apple~CloudDocs',
        ),
        'iCloud Drive',
      );
    });

    test('a name must be new, plain and not empty', () {
      expect(checkFolderName(' ', ['Books']), NameProblem.empty);
      expect(checkFolderName('A/B', ['Books']), NameProblem.invalid);
      expect(checkFolderName('books', ['Books']), NameProblem.used);
      expect(checkFolderName('Novels', ['Books']), isNull);
    });
  });

  group('overlap', () {
    final books = folder('Books', '/Users/j/Books');
    test('equal, inside and around are found whatever the spelling', () {
      for (final (path, relation) in [
        ('/Users/j/Books/', PathRelation.same),
        ('/private/Users/j/Books', PathRelation.same),
        ('/Users/j/Books/Manga', PathRelation.inside),
        ('/Users/j', PathRelation.around),
      ]) {
        final found = overlappingFolder(path, [books], ignoreCase: false);
        expect(found?.folder, books, reason: path);
        expect(found?.relation, relation, reason: path);
      }
      expect(
        overlappingFolder('/Users/j/Books2', [books], ignoreCase: false),
        isNull,
      );
    });

    test('case matters only where the file system ignores it', () {
      expect(
        overlappingFolder('/users/j/books', [books], ignoreCase: false),
        isNull,
      );
      expect(
        overlappingFolder('/users/j/books', [books], ignoreCase: true),
        isNotNull,
      );
      final drive = folder('D', r'D:\Books');
      expect(
        overlappingFolder('d:/books/x', [drive], ignoreCase: true)?.relation,
        PathRelation.inside,
      );
    });

    test('picking the path of a folder that lost access reconnects it', () {
      final lost = {'Books'};
      expect(
        planFolderPick(
          '/Users/j/Books',
          [books],
          unreachable: lost,
          ignoreCase: false,
        ).kind,
        FolderPick.reconnect,
      );
      expect(
        planFolderPick('/Users/j/Books', [books], ignoreCase: false).kind,
        FolderPick.overlap,
      );
      expect(
        planFolderPick(
          '/Users/j/Books/Manga',
          [books],
          unreachable: lost,
          ignoreCase: false,
        ).kind,
        FolderPick.overlap,
      );
      expect(
        planFolderPick('/Users/j/Other', [books], ignoreCase: false).kind,
        FolderPick.add,
      );
    });
  });

  group('removed folders', () {
    test('a folder added again takes its name off the list', () {
      expect(
        removedFolderNames(['Old'], removing: 'Books', configured: ['Docs']),
        ['Old', 'Books'],
      );
      expect(
        removedFolderNames(['Old', 'Books'], configured: ['Books', 'Docs']),
        ['Old'],
      );
    });

    test('only titles under a removed name are hidden', () {
      const removed = {'Books'};
      expect(inRemovedFolder('Books/Title', removed), isTrue);
      expect(inRemovedFolder('Books', removed), isTrue);
      expect(inRemovedFolder('Books2/Title', removed), isFalse);
      expect(inRemovedFolder('/manga/Books/x', removed), isFalse);
      expect(inRemovedFolder(null, removed), isFalse);
    });
  });

  test('a folder row shows a short place', () {
    expect(
      shortLocation(
        '/private/var/mobile/Library/Mobile Documents/com~apple~CloudDocs/Books',
      ),
      'iCloud Drive/Books',
    );
    expect(
      shortLocation(r'C:\Users\ann\Books', home: r'C:\Users\ann'),
      '~/Books',
    );
    expect(shortLocation('/mnt/x/Books', home: '/home/j'), '/mnt/x/Books');
  });

  test('a folder of an iPhone is told as Files shows it', () {
    const apps = '/var/mobile/Containers/Data/Application';
    List<String>? way(String path) => wayInFiles(
      path,
      phone: 'On My iPhone',
      ours: '/private$apps/1A2B/Documents',
    );
    expect(way('$apps/1A2B/Documents/local'), [
      'On My iPhone',
      'Tabiyomi',
      'local',
    ]);
    expect(way('/private$apps/9Z/Documents/Books/'), [
      'On My iPhone',
      '…',
      'Books',
    ]);
    expect(
      way(
        '/private/var/mobile/Containers/Shared/AppGroup/77/File Provider '
        'Storage/Books/Manga',
      ),
      ['On My iPhone', 'Books', 'Manga'],
    );
    expect(
      way('/private/var/mobile/Library/Mobile Documents/com~apple~CloudDocs'),
      ['iCloud Drive'],
    );
    expect(way('/var/somewhere/else'), isNull);
  });

  test('an Android volume is found by its path below the volume only', () {
    expect(storageRelativeSuffixes('/storage/ABCD-1234/Books/Manga'), [
      'Books/Manga',
    ]);
    expect(storageRelativeSuffixes('/mnt/media_rw/ABCD-1234/Books'), ['Books']);
    expect(storageRelativeSuffixes('/data/Books'), isEmpty);
  });
}
