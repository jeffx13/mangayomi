import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/local_books/local_page_rules.dart';
import 'package:mangayomi/services/local_books/scan_report.dart';

LocalRow row(int id, String name, String link, [int updated = 0]) =>
    (id: id, name: name, link: link, lastUpdate: updated);

void main() {
  final rows = [
    row(1, 'zen', 'local/zen', 10),
    row(2, 'Vol 10', 'iCloud Drive/Vol 10', 30),
    row(3, 'Vol 2', 'iCloud Drive/Vol 2', 20),
    row(4, 'A Tale', 'local/A Tale', 20),
  ];

  group('arrangeLocalTitles', () {
    test('A-Z ignores case and counts numbers by value', () {
      expect(arrangeLocalTitles(rows), [4, 3, 2, 1]);
    });

    test('Latest puts the newest file first, ties by name', () {
      expect(arrangeLocalTitles(rows, latest: true), [2, 4, 3, 1]);
    });

    test('a folder and a search narrow the list', () {
      expect(arrangeLocalTitles(rows, folder: 'iCloud Drive'), [3, 2]);
      expect(arrangeLocalTitles(rows, query: ' TALE '), [4]);
      expect(arrangeLocalTitles(rows, folder: 'local', query: 'vol'), isEmpty);
    });
  });

  test('a title is listed only in a folder set up here and not leaving', () {
    bool listed(String link, {Set<int> leaving = const {}}) =>
        listedOnLocalPage(
          id: 1,
          link: link,
          folders: {'local', 'Books'},
          leaving: leaving,
        );
    expect(listed('Books/Title'), isTrue);
    expect(listed('Old/Title'), isFalse);
    expect(listed('Books/Title', leaving: {1}), isFalse);
  });

  test('chips are the folders that hold a title, in folder order', () {
    expect(
      foldersWithTitles(
        ['Books/a', 'local/b', 'Books/c'],
        ['local', 'Away', 'Books'],
      ),
      ['local', 'Books'],
    );
  });

  group('unreadableToShow', () {
    UnreadableFile file(String title, {String? path}) => UnreadableFile(
      path: path ?? '$title/x.epub',
      title: title,
      reason: UnreadableReason.notDownloaded,
    );

    test('skips titles that have a row, repeats and folders not set up', () {
      final shown = unreadableToShow(
        [
          file('Books/Saved'),
          file('Books/New'),
          file('Books/New'),
          file('Gone/Other'),
          file('Books/Book.epub', path: 'Books/Book.epub'),
          file('Books/Dr. Stone'),
        ],
        titleLinks: {'Books/Saved'},
        folders: {'local', 'Books'},
      );
      expect(
        [for (final f in shown) unreadableName(f)],
        ['New', 'Book', 'Dr. Stone'],
        reason: "a folder's name keeps what follows a dot",
      );
    });

    test('follows the chip and the search', () {
      final files = [file('Books/New'), file('local/Other')];
      expect(
        unreadableToShow(
          files,
          titleLinks: {},
          folders: {'local', 'Books'},
          folder: 'local',
        ),
        hasLength(1),
      );
      expect(
        unreadableToShow(
          files,
          titleLinks: {},
          folders: {'local', 'Books'},
          query: 'nope',
        ),
        isEmpty,
      );
    });
  });

  group('localEmpty', () {
    const ok = FolderReport('Books', FolderReach.reachable, 0);
    const lost = FolderReport('Away', FolderReach.cantReach, 0);

    test('a search or chip that finds nothing says so', () {
      expect(
        localEmpty(searching: true, customFolders: 0, reports: [lost]),
        LocalEmpty.noMatch,
      );
    });

    test('a folder that cannot be reached comes before the rest', () {
      expect(
        localEmpty(searching: false, customFolders: 1, reports: [ok, lost]),
        LocalEmpty.cantReach,
      );
      expect(unreachableFolders([ok, lost]), ['Away']);
    });

    test('no folder added, or folders without titles', () {
      expect(
        localEmpty(searching: false, customFolders: 0, reports: [ok]),
        LocalEmpty.noFolder,
      );
      expect(
        localEmpty(searching: false, customFolders: 2, reports: [ok]),
        LocalEmpty.noTitles,
      );
    });
  });
}
