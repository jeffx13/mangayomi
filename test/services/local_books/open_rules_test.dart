import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';

void main() {
  LocalFileProblem? problem({
    bool setUp = true,
    bool reachable = true,
    bool there = true,
    bool offloaded = false,
    DownloadResult? download,
  }) => localFileProblem(
    folderSetUp: setUp,
    folderReachable: reachable,
    fileThere: there,
    offloaded: offloaded,
    download: download,
  );

  group('localFileProblem', () {
    test('a file that is there opens', () {
      expect(problem(), isNull);
      expect(problem(download: DownloadResult.ready), isNull);
    });

    test('a folder that is not set up wins over everything', () {
      expect(
        problem(setUp: false, reachable: false, there: false),
        LocalFileProblem.folderNotSetUp,
      );
    });

    test('a lost folder is not a missing file', () {
      expect(
        problem(reachable: false, there: false),
        LocalFileProblem.folderUnreachable,
      );
    });

    test('a file gone from a reachable folder is missing', () {
      expect(problem(there: false), LocalFileProblem.missing);
      expect(
        problem(there: false, download: DownloadResult.failed),
        LocalFileProblem.missing,
      );
    });

    test('a file iCloud keeps off the device is not missing', () {
      expect(
        problem(there: false, offloaded: true),
        LocalFileProblem.notDownloaded,
      );
      expect(
        problem(offloaded: true, download: DownloadResult.failed),
        LocalFileProblem.notDownloaded,
      );
    });

    test('a download that ran out of time says iCloud is still at it', () {
      expect(
        problem(there: false, download: DownloadResult.timedOut),
        LocalFileProblem.stillDownloading,
      );
    });
  });

  test('a file is changed when both stamps are known and differ', () {
    expect(fileChangedSinceScan('10:1', '10:2'), isTrue);
    expect(fileChangedSinceScan('10:1', '10:1'), isFalse);
    expect(fileChangedSinceScan(null, '10:1'), isFalse);
    expect(fileChangedSinceScan('', '10:1'), isFalse);
    expect(fileChangedSinceScan('10:1', ''), isFalse);
  });

  test('a stored absolute path is outside the folders', () {
    expect(isOutsideFolders('/var/mobile/imports/3/a.epub'), isTrue);
    expect(isOutsideFolders(r'C:\Users\a\imports\3\a.epub'), isTrue);
    expect(isOutsideFolders('Books/Title/a.epub'), isFalse);
  });

  test('Kindle and FB2 books are named as unsupported', () {
    expect(unsupportedBookFormat('Books/a.MOBI'), 'MOBI');
    expect(unsupportedBookFormat('Books/a.azw3'), 'AZW3');
    expect(unsupportedBookFormat('Books/a.epub'), isNull);
    expect(unsupportedBookFormat('Books/a'), isNull);
  });

  test('names are summarized with how many more', () {
    expect(summarizeNames(['a.epub', 'b.epub']), 'a.epub, b.epub');
    expect(summarizeNames(['a', 'b', 'c', 'd', 'e']), 'a, b, c +2');
    expect(summarizeNames(['a', 'a']), 'a');
  });
}
