// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/get_html_content.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../support/test_db.dart';
import '../support/test_paths.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;
  @override
  Future<String?> getApplicationDocumentsPath() async => path;
  @override
  Future<String?> getApplicationSupportPath() async => path;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a kept chapter opens without its source', () async {
    final directory = testFolder();
    addTearDown(() => directory.deleteSync(recursive: true));
    final paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(directory.path);
    addTearDown(() => PathProviderPlatform.instance = paths);

    await openTestDb();
    addTearDown(() => app.isar.close(deleteFromDisk: true));
    ChapterCache().customCacheDir = Directory('${directory.path}/cache');
    addTearDown(() => ChapterCache().customCacheDir = null);

    final chapter = Chapter(id: 1, mangaId: 1, name: 'Chapter 1', url: '/1')
      ..manga.value = (Manga(
        source: 'Gone',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '/novel',
        name: 'Novel',
        status: Status.ongoing,
        description: '',
        sourceId: null,
        itemType: ItemType.novel,
      )..id = 1);
    await ChapterCache().keepText(chapter, '<p>Once upon a time</p>');

    final container = ProviderContainer(retry: (_, _) => null);
    addTearDown(container.dispose);
    final (html, _) = await container.read(
      getHtmlContentProvider(chapter: chapter).future,
    );
    expect(html, '<p>Once upon a time</p>');
  });
}
