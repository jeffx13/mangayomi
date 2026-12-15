import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/services/local_books/local_folders.dart';
import 'package:mangayomi/services/local_books/open_messages.dart';
import 'package:mangayomi/services/local_books/open_rules.dart';

void main() {
  const documents =
      '/var/mobile/Containers/Data/Application/AB11BCC2/Documents';
  final local = LocalFolder(name: 'local', path: '$documents/local');

  test(
    'a chapter that is a folder of pictures opens, and one gone says so',
    () async {
      final folder = Directory.systemTemp.createTempSync('chapter-');
      final chapter = Chapter(
        mangaId: 1,
        name: 'Chapter 1',
        archivePath: folder.path,
      );
      expect(await bringLocalFile(chapter), folder.path);

      folder.deleteSync();
      await expectLater(
        bringLocalFile(chapter),
        throwsA(
          isA<LocalFileUnavailable>().having(
            (e) => e.problem,
            'problem',
            LocalFileProblem.missing,
          ),
        ),
      );
    },
  );

  test('a file in the folder is stored under the folder', () {
    expect(
      getLocalVirtualPath(local, '$documents/local/Title/Chapter 1.cbz'),
      'local/Title/Chapter 1.cbz',
    );
  });

  test('the same file given through /private stays in the folder (#1029)', () {
    expect(
      getLocalVirtualPath(
        local,
        '/private$documents/local/Title/Chapter 1.cbz',
      ),
      'local/Title/Chapter 1.cbz',
    );
  });

  test('and the folder given through /private, the file not', () {
    final private = LocalFolder(
      name: 'local',
      path: '/private$documents/local',
    );
    expect(
      getLocalVirtualPath(private, '$documents/local/Title'),
      'local/Title',
    );
  });

  test('a file outside the folder keeps where it really is', () {
    expect(
      getLocalVirtualPath(local, '$documents/elsewhere/Title'),
      'local/../elsewhere/Title',
    );
  });

  test('folders saved before they had names get one from their path', () {
    final folders = storedLocalFolders(Settings()..localFolders = ['/a/Books']);
    expect(folders.single.name, 'Books');
    expect(folders.single.path, '/a/Books');
  });

  test('a stored absolute path maps into its folder', () {
    expect(
      localVirtualPathFromStoredPath('$documents/local/Title/Ch 1.cbz', [
        local,
      ]),
      'local/Title/Ch 1.cbz',
    );
  });

  test('a stored virtual path is kept', () {
    expect(
      localVirtualPathFromStoredPath('local/Title/Ch 1.cbz', [local]),
      'local/Title/Ch 1.cbz',
    );
  });

  test('a path outside every folder only has its separators fixed', () {
    expect(
      localVirtualPathFromStoredPath(r'D:\Other\Title', [local]),
      isNot(contains(r'\')),
    );
    expect(localVirtualPathFromStoredPath('  ', [local]), '');
    expect(localVirtualPathFromStoredPath(null, [local]), '');
  });

  test('folder names are made unique and "local" is reserved', () {
    final folders = normalizeLocalFolders([
      LocalFolder(name: 'Books', path: '/a/Books'),
      LocalFolder(name: 'Books', path: '/b/Books'),
      LocalFolder(name: 'local', path: '/c'),
      LocalFolder(name: 'Empty', path: ' '),
    ]);
    expect(folders.map((f) => f.name), ['Books', 'Books 2', 'Local']);
  });
}
