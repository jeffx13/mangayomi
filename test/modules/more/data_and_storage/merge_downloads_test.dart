// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/delete_source.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../../support/test_db.dart';
import '../../../support/test_paths.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;
  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

void main() {
  test('a merge takes the downloads of the moved chapters along', () async {
    final dir = testFolder();
    final paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(dir.path);
    final db = await openTestDb();
    addTearDown(() async {
      PathProviderPlatform.instance = paths;
    });
    Manga title(int id, String name, String source) => Manga(
      id: id,
      source: source,
      author: '',
      artist: '',
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: '/$id',
      name: name,
      status: Status.ongoing,
      description: '',
      sourceId: null,
      favorite: true,
    );
    final primary = title(1, 'Re:Zero', 'A');
    final other = title(2, 'Re Zero', 'B');
    // Both sources have a "Chapter 1"; only the second has a "Chapter 2".
    final chapters = [
      Chapter(id: 10, mangaId: 1, name: 'Chapter 1', url: '/a/1')
        ..manga.value = primary,
      Chapter(id: 20, mangaId: 2, name: 'Chapter 1', url: '/b/1')
        ..manga.value = other,
      Chapter(id: 21, mangaId: 2, name: 'Chapter 2', url: '/b/2')
        ..manga.value = other,
    ];
    db.writeTxnSync(() {
      db.mangas.putAllSync([primary, other]);
      for (final chapter in chapters) {
        db.chapters.putSync(chapter);
        chapter.manga.saveSync();
        db.downloads.putSync(
          Download(
            id: chapter.id,
            succeeded: 1,
            failed: 0,
            total: 1,
            isDownload: true,
            isStartDownload: true,
          ),
        );
      }
    });
    for (final chapter in chapters) {
      final folder = await StorageProvider().getMangaMainDirectory(chapter);
      File(p.join(folder!.path, '${chapter.name}.cbz'))
        ..createSync(recursive: true)
        ..writeAsStringSync('${chapter.id}');
    }

    await mergeMangaGroup(primary, [other]);

    for (final id in [10, 20, 21]) {
      final chapter = db.chapters.getSync(id)!;
      chapter.manga.loadSync();
      final found = await findDownloadedChapter(chapter);
      expect(found?.archive?.readAsStringSync(), '$id', reason: '$id');
      expect(p.split(found!.archive!.path), contains('A (EN)'));
    }
  });
}
