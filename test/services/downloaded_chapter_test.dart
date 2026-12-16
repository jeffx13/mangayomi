// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/get_html_content.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;
  @override
  Future<String?> getApplicationDocumentsPath() async => path;
}

void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('downloaded'));
  tearDown(() => directory.deleteSync(recursive: true));

  void write(String name) =>
      File(p.join(directory.path, name)).writeAsStringSync('');

  group('findChapterArchive', () {
    test('finds the archive the downloader writes', () async {
      write('Chapter 1.cbz');
      expect(
        (await findChapterArchive(directory, 'Chapter 1'))?.path,
        endsWith('Chapter 1.cbz'),
      );
    });

    test(
      'finds it when the title held a colon the downloader stripped',
      () async {
        // The downloader replaces forbidden characters with spaces, so this is
        // the name on disk for a chapter called "Chapter 1: Beginnings". The
        // reader used to rebuild the raw name and never match it.
        write('Chapter 1  Beginnings.cbz');
        expect(
          (await findChapterArchive(directory, 'Chapter 1: Beginnings'))?.path,
          endsWith('Chapter 1  Beginnings.cbz'),
        );
      },
    );

    test('finds it under a name with nothing to sanitise', () async {
      write('Chapter 1 - 1_2.cbz');
      expect(
        (await findChapterArchive(directory, 'Chapter 1 - 1_2'))?.path,
        endsWith('Chapter 1 - 1_2.cbz'),
      );
    });

    test('is null when nothing was downloaded', () async {
      expect(await findChapterArchive(directory, 'Chapter 1'), isNull);
    });

    test('does not match another chapter in the same manga folder', () async {
      write('Chapter 2.cbz');
      expect(await findChapterArchive(directory, 'Chapter 1'), isNull);
    });
  });

  group('findDownloadedChapterIn', () {
    late Directory downloads;
    late Directory localFolder;

    setUp(() {
      downloads = Directory(p.join(directory.path, 'downloads', 'Manga'))
        ..createSync(recursive: true);
      localFolder = Directory(p.join(directory.path, 'local', 'Manga'))
        ..createSync(recursive: true);
    });

    Future<DownloadedChapter?> find({bool isComplete = true}) =>
        findDownloadedChapterIn(
          [downloads, localFolder],
          chapterName: 'Chapter 1',
          chapterDirectoryName: 'Chapter 1',
          isComplete: isComplete,
        );

    void writeArchive(Directory into) =>
        File(p.join(into.path, 'Chapter 1.cbz')).writeAsStringSync('');

    void writePages(Directory into, int count) {
      final pages = Directory(p.join(into.path, 'Chapter 1'))..createSync();
      for (var i = 1; i <= count; i++) {
        File(p.join(pages.path, '${i.toString().padLeft(3, '0')}.jpg'))
            .writeAsStringSync('');
      }
    }

    test('is null when nothing was downloaded anywhere', () async {
      expect(await find(), isNull);
    });

    test('finds an archive in the downloads directory', () async {
      writeArchive(downloads);
      expect((await find())?.archive?.path, startsWith(downloads.path));
    });

    test('falls back to a local folder, where older builds put it', () async {
      writeArchive(localFolder);
      expect((await find())?.archive?.path, startsWith(localFolder.path));
    });

    test('prefers the downloads directory when both hold a copy', () async {
      writeArchive(downloads);
      writeArchive(localFolder);
      expect((await find())?.archive?.path, startsWith(downloads.path));
    });

    test('finds a page folder and counts it', () async {
      writePages(downloads, 3);
      final found = await find();
      expect(found?.pagesDirectory?.path, startsWith(downloads.path));
      expect(found?.pageCount, 3);
    });

    test('finds a page folder in a local folder too', () async {
      writePages(localFolder, 2);
      expect(
        (await find())?.pagesDirectory?.path,
        startsWith(localFolder.path),
      );
    });

    test('ignores a page folder while the download is still running', () async {
      writePages(downloads, 3);
      expect((await find(isComplete: false)), isNull);
    });

    test('still takes an archive while a download is running, since an archive '
        'is only written once the download finished', () async {
      writeArchive(downloads);
      expect((await find(isComplete: false))?.archive, isNotNull);
    });

    test('prefers the archive over a page folder beside it', () async {
      writeArchive(downloads);
      writePages(downloads, 3);
      expect((await find())?.archive, isNotNull);
      expect((await find())?.pagesDirectory, isNull);
    });
  });

  group('listDownloadedPageFiles', () {
    Future<List<String>> names(Directory directory) async => [
      for (final file in await listDownloadedPageFiles(directory))
        p.basename(file.path),
    ];

    test('lists a complete chapter in reading order', () async {
      for (final name in ['003.jpg', '001.jpg', '002.jpg']) {
        write(name);
      }
      expect(await names(directory), ['001.jpg', '002.jpg', '003.jpg']);
    });

    test('keeps each page under the extension it was saved with', () async {
      write('001.jpg');
      write('002.webp');
      write('003.avif');
      expect(await names(directory), ['001.jpg', '002.webp', '003.avif']);
    });

    test(
      'takes the first known extension when a page is there twice',
      () async {
        write('001.png');
        write('001.jpg');
        expect(await names(directory), ['001.jpg']);
      },
    );

    test('is empty when a page is missing before a later one', () async {
      write('001.jpg');
      write('002.jpg');
      write('004.jpg');
      expect(await names(directory), isEmpty);
    });

    test('ignores a file named with a number too big to be a page', () async {
      write('001.jpg');
      write('99999999999999999999.jpg');
      expect(await names(directory), ['001.jpg']);
    });

    test('is empty for a folder holding no first page', () async {
      write('cover.jpg');
      Directory(p.join(directory.path, '001.jpg.d')).createSync();
      expect(await names(directory), isEmpty);
    });

    test('is empty for a folder that was never created', () async {
      expect(
        await listDownloadedPageFiles(
          Directory(p.join(directory.path, 'missing')),
        ),
        isEmpty,
      );
    });
  });

  // A Sub and a Dub "Episode 1" were saved under one name: downloading the
  // second deleted the first's video as a leftover and wrote over it.
  group('two chapters of one name', () {
    late Chapter sub;
    late Chapter dub;

    setUpAll(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      try {
        await Isar.initializeIsarCore(download: true);
      } finally {
        HttpOverrides.global = overrides;
      }
    });

    setUp(() async {
      isar = await Isar.open(
        [MangaSchema, ChapterSchema, DownloadSchema],
        directory: directory.path,
        name: 'namesakes_${directory.path.hashCode}',
      );
      final show = Manga(
        source: 'test',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '/show',
        name: 'Show',
        status: Status.ongoing,
        description: '',
        sourceId: 1,
        itemType: ItemType.anime,
      )..id = 1;
      Chapter episode(String scanlator) => Chapter(
        mangaId: 1,
        name: 'Episode 1',
        url: '/1/$scanlator',
        scanlator: scanlator,
      )..manga.value = show;
      sub = episode('Sub');
      dub = episode('Dub');
      await isar.writeTxn(() async {
        await isar.mangas.put(show);
        await isar.chapters.putAll([sub, dub]);
        await isar.downloads.put(
          Download(
            id: sub.id,
            succeeded: 1,
            failed: 0,
            total: 1,
            isDownload: true,
            isStartDownload: true,
          ),
        );
      });
      write('Episode 1.mp4');
    });

    tearDown(() => isar.close(deleteFromDisk: true));

    Future<List<String>> entities(Chapter chapter) async => [
      for (final e in await chapter.downloadedEntitiesIn(directory))
        if (e.existsSync()) p.basename(e.path),
    ];

    Future<String> pagesFolder(Chapter chapter) async => p.basename(
      (await StorageProvider().getMangaChapterDirectory(
        chapter,
        mangaMainDirectory: directory,
      ))!.path,
    );

    test('the second takes its id and each keeps its own files', () async {
      expect(downloadName(sub), 'Episode 1');
      // The plain name is the Sub's, so the Dub neither reads nor deletes it.
      expect(await entities(dub), isEmpty);
      expect(await pagesFolder(dub), 'Dub_Episode 1 [${dub.id}]');

      // What the downloader decides and stores on the Dub's record.
      expect(downloadNamedById(dub), isTrue);
      await isar.writeTxn(
        () => isar.downloads.put(
          Download(
            id: dub.id,
            succeeded: 1,
            failed: 0,
            total: 1,
            isDownload: true,
            isStartDownload: true,
          )..namedById = true,
        ),
      );
      write('${downloadName(dub)}.mp4');

      expect(downloadName(dub), 'Episode 1 [${dub.id}]');
      expect(await entities(sub), ['Episode 1.mp4']);
      expect(await entities(dub), ['Episode 1 [${dub.id}].mp4']);
      // Its pages too; otherwise a same-named chapter's folder was taken for
      // its own and deleted once the archive was made.
      expect(await pagesFolder(dub), 'Dub_Episode 1 [${dub.id}]');
    });

    test('cancelling the second before it starts deletes nothing', () async {
      await isar.writeTxn(
        () => isar.downloads.put(
          Download(
            id: dub.id,
            succeeded: 0,
            failed: 0,
            total: 100,
            isDownload: false,
            isStartDownload: true,
          ),
        ),
      );
      expect(await dub.downloadedFilesOnDisk(), isEmpty);
      expect(await entities(dub), isEmpty);
      expect(await entities(sub), ['Episode 1.mp4']);
    });
  });

  // A folder of one's own books can hold a title under the same name.
  test(
    'a download is deleted where downloads go, not in a local folder',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final overrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = overrides);
      await Isar.initializeIsarCore(download: true);
      final paths = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _Paths(directory.path);
      addTearDown(() => PathProviderPlatform.instance = paths);
      isar = await Isar.open(
        [MangaSchema, ChapterSchema, DownloadSchema, SettingsSchema],
        directory: directory.path,
        name: 'own_files_${directory.path.hashCode}',
      );
      addTearDown(() => isar.close(deleteFromDisk: true));
      final own = p.join(directory.path, 'books');
      final chapter = Chapter(id: 1, mangaId: 1, name: 'Chapter 1')
        ..manga.value = (Manga(
          source: 'test',
          author: '',
          artist: '',
          genre: const [],
          imageUrl: '',
          lang: 'en',
          link: '/work',
          name: 'Work',
          status: Status.ongoing,
          description: '',
          sourceId: 1,
        )..id = 1);
      final record = Download(
        id: 1,
        succeeded: 100,
        failed: 0,
        total: 100,
        isDownload: true,
        isStartDownload: true,
      );
      await isar.writeTxn(() async {
        await isar.settings.put(Settings()..localFolders = [own]);
        await isar.mangas.put(chapter.manga.value!);
        await isar.chapters.put(chapter);
        await isar.downloads.put(record);
      });
      final downloaded = File(
        p.join(
          (await StorageProvider().getMangaMainDirectory(chapter))!.path,
          'Chapter 1.cbz',
        ),
      )..createSync(recursive: true);
      final copy = File(p.join(own, 'Work', 'Chapter 1.cbz'))
        ..createSync(recursive: true);

      await chapter.forgetLostDownload();
      expect(isar.downloads.getSync(1), isNotNull);
      expect(await chapter.hasDownloadedFiles(), isTrue);
      await chapter.deleteDownloadedEntities(
        await chapter.downloadedFilesOnDisk(),
      );
      expect(downloaded.existsSync(), isFalse);
      expect(copy.existsSync(), isTrue);

      // Still there to read; with that gone too, nothing is downloaded.
      await chapter.forgetLostDownload();
      expect(isar.downloads.getSync(1), isNotNull);
      copy.deleteSync();
      await chapter.forgetLostDownload();
      expect(isar.downloads.getSync(1), isNull);
    },
  );

  test('earlier download folders are read and deleted from', () {
    expect(earlierLocationsAfterMove(['/a'], from: '', to: '/b'), ['/a', '']);
    expect(earlierLocationsAfterMove(['/a', ''], from: '/b', to: ''), [
      '/a',
      '/b',
    ]);
    expect(earlierLocationsAfterMove(['/a'], from: '/a', to: '/a'), isEmpty);
  });

  test('downloads in an earlier folder are found and deleted, '
      'a local folder never', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overrides);
    await Isar.initializeIsarCore(download: true);
    final paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(directory.path);
    addTearDown(() => PathProviderPlatform.instance = paths);
    isar = await Isar.open(
      [MangaSchema, ChapterSchema, DownloadSchema, SettingsSchema],
      directory: directory.path,
      name: 'earlier_${directory.path.hashCode}',
    );
    addTearDown(() => isar.close(deleteFromDisk: true));
    final books = p.join(directory.path, 'books');
    final chosen = Directory(p.join(directory.path, 'chosen'))..createSync();
    final old = Directory(p.join(directory.path, 'old'))..createSync();
    final settings = Settings()
      ..localFolders = [books]
      ..downloadLocation = chosen.path
      // The default folder, one that exists, and one that is gone.
      ..earlierDownloadLocations = [
        '',
        old.path,
        p.join(directory.path, 'gone'),
      ];
    final chapter = Chapter(id: 1, mangaId: 1, name: 'Chapter 1')
      ..manga.value = (Manga(
        source: 'test',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '/work',
        name: 'Work',
        status: Status.ongoing,
        description: '',
        sourceId: 1,
      )..id = 1);
    await isar.writeTxn(() async {
      await isar.settings.put(settings);
      await isar.mangas.put(chapter.manga.value!);
      await isar.chapters.put(chapter);
      await isar.downloads.put(
        Download(
          id: 1,
          succeeded: 100,
          failed: 0,
          total: 100,
          isDownload: true,
          isStartDownload: true,
        ),
      );
    });
    final storage = StorageProvider();
    Future<File> archiveIn(Settings where) async => File(
      p.join(
        (await storage.getMangaMainDirectory(chapter, settings: where))!.path,
        'Chapter 1.cbz',
      ),
    )..createSync(recursive: true);
    final inDefault = await archiveIn(Settings());
    final inOld = await archiveIn(Settings(downloadLocation: old.path));
    final inLocal = File(p.join(books, 'Work', 'Chapter 1.cbz'))
      ..createSync(recursive: true);

    final found = await downloadedMangaDirectories(chapter);
    final listed = found.map((d) => d.path).toList();
    expect(listed.take(3), [
      (await storage.getMangaMainDirectory(chapter))!.path,
      p.dirname(inDefault.path),
      p.dirname(inOld.path),
    ]);
    expect(listed, contains(p.join(books, 'Work')));
    expect(listed.where((f) => f.contains('gone')), isEmpty);
    expect(await chapter.hasDownloadedFiles(), isTrue);

    // A novel's text is read there too, without its source.
    final novel = Chapter(id: 2, mangaId: 2, name: 'Chapter 1')
      ..manga.value = (Manga(
        source: 'test',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '/novel',
        name: 'Novel',
        status: Status.ongoing,
        description: '',
        sourceId: 1,
        itemType: ItemType.novel,
      )..id = 2);
    final text = await storage.getMangaChapterDirectory(
      novel,
      mangaMainDirectory: await storage.getMangaMainDirectory(
        novel,
        settings: Settings(downloadLocation: old.path),
      ),
    );
    File(p.join(text!.path, 'Chapter 1.html'))
      ..createSync(recursive: true)
      ..writeAsStringSync('<p>Once upon a time</p>');
    final container = ProviderContainer(retry: (_, _) => null);
    addTearDown(container.dispose);
    final (html, _) = await container.read(
      getHtmlContentProvider(chapter: novel).future,
    );
    expect(html, contains('Once upon a time'));

    await chapter.deleteDownloadedEntities(
      await chapter.downloadedFilesOnDisk(),
    );
    expect(inDefault.existsSync(), isFalse);
    expect(inOld.existsSync(), isFalse);
    expect(inLocal.existsSync(), isTrue);
  });
}
