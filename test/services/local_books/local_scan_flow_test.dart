// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as image;
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/default_category.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/local_folder_providers.dart';
import 'package:mangayomi/services/local_books/local_titles.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'audio_files.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final String root;
  @override
  Future<String?> getApplicationDocumentsPath() async => p.join(root, 'docs');
  @override
  Future<String?> getTemporaryPath() async => p.join(root, 'tmp');
  @override
  Future<String?> getApplicationSupportPath() async => p.join(root, 'support');
  @override
  Future<String?> getApplicationCachePath() async => p.join(root, 'cache');
}

/// An EPUB of the [chapters], titled [title], at [path], its contents naming
/// those [listed].
File writeEpub(
  String path,
  String title, {
  List<int> chapters = const [1, 2],
  List<int>? listed,
}) {
  final archive = Archive()
    ..addFile(ArchiveFile.string('mimetype', 'application/epub+zip'))
    ..addFile(
      ArchiveFile.string('META-INF/container.xml', '''
<?xml version="1.0"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
<rootfiles><rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/></rootfiles>
</container>'''),
    )
    ..addFile(
      ArchiveFile.string('OEBPS/content.opf', '''
<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="id">
<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">
<dc:identifier id="id">$title</dc:identifier><dc:title>$title</dc:title><dc:language>en</dc:language>
</metadata>
<manifest>
<item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>
${chapters.map((i) => '<item id="c$i" href="c$i.xhtml" media-type="application/xhtml+xml"/>').join()}
</manifest>
<spine>${chapters.map((i) => '<itemref idref="c$i"/>').join()}</spine>
</package>'''),
    )
    ..addFile(
      ArchiveFile.string('OEBPS/nav.xhtml', '''
<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops"><head><title>Contents</title></head>
<body><nav epub:type="toc"><ol>
${(listed ?? chapters).map((i) => '<li><a href="c$i.xhtml">Chapter $i</a></li>').join()}
</ol></nav></body></html>'''),
    );
  for (final i in chapters) {
    archive.addFile(
      ArchiveFile.string('OEBPS/c$i.xhtml', '''
<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml"><head><title>Chapter $i</title></head>
<body><h1>Chapter $i</h1><p>Text of chapter $i.</p></body></html>'''),
    );
  }
  return File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(ZipEncoder().encode(archive));
}

/// A one-page CBZ at [path] whose page holds [page].
File writeCbz(String path, List<int> page) => File(path)
  ..createSync(recursive: true)
  ..writeAsBytesSync(
    ZipEncoder().encode(Archive()..addFile(ArchiveFile.bytes('p1.png', page))),
  );

void main() {
  late Directory root;
  late Isar db;
  late ProviderContainer container;
  late Ref ref;
  final refProvider = Provider<Ref>((ref) => ref);

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    root = Directory.systemTemp.createTempSync('local-scan-');
    PathProviderPlatform.instance = _Paths(root.path);
    final dbDir = Directory(p.join(root.path, 'db'))..createSync();
    db = await StorageProvider().initDB(dbDir.path);
    app.isar = db;
    container = ProviderContainer();
    // Kept alive as the folder settings screen keeps it.
    container.listen(localFoldersStateProvider, (_, _) {});
    ref = container.read(refProvider);
  });

  tearDown(() async {
    container.dispose();
    await db.close(deleteFromDisk: true);
    root.deleteSync(recursive: true);
  });

  /// A folder of the user's at `root/<dir>`, added as Settings does.
  String addFolder(String dir) {
    final path = Directory(p.join(root.path, dir))..createSync(recursive: true);
    return container.read(localFoldersStateProvider.notifier).add(path.path);
  }

  List<Manga> titles() =>
      db.mangas.filter().isLocalArchiveEqualTo(true).findAllSync();

  List<Chapter> chaptersOf(Manga manga) =>
      db.chapters.filter().mangaIdEqualTo(manga.id).findAllSync();

  /// [manga] put in the library as the app does it, stamped with the time.
  Manga added(Manga manga) => manga
    ..favorite = true
    ..updatedAt = DateTime.now().millisecondsSinceEpoch;

  test('a book is listed, not added, and a second scan adds nothing', () async {
    final folder = addFolder('Shelf');
    writeEpub(p.join(root.path, 'Shelf', 'Alpha.epub'), 'Alpha');

    await scanLocalFolders(ref);

    final found = titles();
    expect(found, hasLength(1), reason: 'the scan saves the title it finds');
    final alpha = found.single;
    expect(alpha.favorite, isNot(true), reason: 'it joins only when added');
    expect(alpha.itemType, ItemType.novel);
    expect(alpha.link, startsWith('$folder/'));
    final chapters = chaptersOf(alpha);
    expect(chapters, isNotEmpty);

    await scanLocalFolders(ref);

    expect(titles().map((m) => m.id), [alpha.id]);
    expect(chaptersOf(alpha), hasLength(chapters.length));
  });

  test('a book a restored library holds stays in it', () async {
    addFolder('Shelf');
    writeEpub(p.join(root.path, 'Shelf', 'Old.epub'), 'Old');
    await scanLocalFolders(ref);
    final id = titles().single.id!;
    // As a restore brings it: added long ago.
    db.writeTxnSync(
      () => db.mangas.putSync(
        db.mangas.getSync(id)!
          ..favorite = true
          ..updatedAt = 1,
      ),
    );

    await scanLocalFolders(ref);

    final kept = db.mangas.getSync(id)!;
    expect((kept.favorite, kept.updatedAt), (true, 1));
  });

  test('a replaced book keeps what was made on a chapter it dropped, on the '
      'chapter that now covers its place', () async {
    addFolder('Shelf');
    final path = p.join(root.path, 'Shelf', 'Gamma.epub');
    writeEpub(path, 'Gamma', chapters: const [1, 2, 3]);
    await scanLocalFolders(ref);
    final gamma = titles().single;
    final [_, second, third] = chaptersOf(gamma)
      ..sort((a, b) => a.number!.compareTo(b.number!));
    const highlight =
        '[{"id":"h","cfi":"epubcfi(/6/6!/4/2,/1:0,/1:4)","created":1,'
        '"updated":1}]';
    db.writeTxnSync(() {
      db.chapters.putSync(
        third
          ..annotations = highlight
          ..isBookmarked = true
          ..position = '{"cfi":"epubcfi(/6/6!/4/2)"}',
      );
      db.historys.putSync(
        History(
          mangaId: gamma.id,
          chapterId: third.id,
          itemType: gamma.itemType,
          date: '1',
        )..chapter.value = third,
      );
    });

    writeEpub(path, 'Gamma', chapters: const [1, 2, 3], listed: const [1, 2]);
    await scanLocalFolders(ref);

    expect(chaptersOf(gamma), hasLength(2));
    final kept = db.chapters.getSync(second.id!)!;
    expect(decodeAnnotations(kept.annotations).single.id, 'h');
    expect(kept.isBookmarked, isTrue);
    expect(kept.position, '{"cfi":"epubcfi(/6/6!/4/2)"}');
    final history = db.historys.where().findAllSync().single;
    history.chapter.loadSync();
    expect(
      (history.chapterId, history.chapter.value?.id),
      (second.id, second.id),
    );
  });

  test('a folder removed and added back under another name keeps its '
      'books, their place in the library and their progress', () async {
    final folder = addFolder('Books');
    writeEpub(p.join(root.path, 'Books', 'Beta.epub'), 'Beta');
    await scanLocalFolders(ref);
    final beta = titles().single;
    final first = chaptersOf(beta).first;
    db.writeTxnSync(() {
      db.mangas.putSync(added(beta));
      db.chapters.putSync(
        first
          ..isRead = true
          ..lastPageRead = '0.5',
      );
    });

    final folders = container.read(localFoldersStateProvider.notifier);
    folders.remove(folder);
    await scanLocalFolders(ref);

    expect(titles().map((m) => m.id), [beta.id], reason: 'its rows stay');

    // Picked again: it comes back under its own name, as it left.
    expect(folders.add(p.join(root.path, 'Books')), folder);
    await scanLocalFolders(ref);

    expect(titles().map((m) => m.id), [beta.id], reason: 'the same title');
    expect(titles().single.link, startsWith('$folder/'));

    // Known here under another name (renamed in Files, or on another
    // device): the scan moves the title over instead of making a new one.
    folders.set([
      LocalFolder(name: 'Novels', path: p.join(root.path, 'Books')),
    ]);
    await scanLocalFolders(ref);

    final kept = titles();
    expect(kept.map((m) => m.id), [beta.id], reason: 're-attached, not new');
    expect(kept.single.link, startsWith('Novels/'));
    expect(kept.single.favorite, isTrue);
    final read = db.chapters.getSync(first.id!)!;
    expect(read.isRead, isTrue);
    expect(read.lastPageRead, '0.5');
    expect(read.archivePath, startsWith('Novels/'));
  });

  test("a book moved in Files into the app's own folder keeps its title, and "
      'one copied there is another', () async {
    addFolder('Shelf');
    final own = (await getDefaultLocalFolder())!.path!;
    final dune = writeEpub(p.join(root.path, 'Shelf', 'Dune.epub'), 'Dune');
    final emma = writeEpub(p.join(root.path, 'Shelf', 'Emma.epub'), 'Emma');
    await scanLocalFolders(ref);
    Manga at(String link) => titles().singleWhere((m) => m.link == link);
    final id = at('Shelf/Dune.epub').id;
    final first = chaptersOf(at('Shelf/Dune.epub')).first;
    db.writeTxnSync(() => db.chapters.putSync(first..isRead = true));

    Directory(own).createSync(recursive: true);
    dune.renameSync(p.join(own, 'Dune.epub'));
    emma.copySync(p.join(own, 'Emma.epub'));
    await scanLocalFolders(ref);

    expect(titles(), hasLength(3));
    expect(at('local/Dune.epub').id, id);
    final read = db.chapters.getSync(first.id!)!;
    expect((read.isRead, read.archivePath), (true, 'local/Dune.epub'));
    expect(at('Shelf/Emma.epub').id, isNot(at('local/Emma.epub').id));
  });

  test('a book renamed in Files keeps its title and progress', () async {
    addFolder('Shelf');
    final file = writeEpub(p.join(root.path, 'Shelf', 'Dune.epub'), 'Dune');
    await scanLocalFolders(ref);
    final dune = titles().single;
    final first = chaptersOf(dune).first;
    db.writeTxnSync(() => db.chapters.putSync(first..isRead = true));

    file.renameSync(p.join(root.path, 'Shelf', 'Dune (2021).epub'));
    await scanLocalFolders(ref);

    expect(titles().map((m) => m.id), [dune.id]);
    expect(titles().single.link, 'Shelf/Dune (2021).epub');
    final read = db.chapters.getSync(first.id!)!;
    expect(read.isRead, isTrue);
    expect(read.archivePath, 'Shelf/Dune (2021).epub');
  });

  test(
    'a title folder renamed in Files keeps its title and progress',
    () async {
      addFolder('Shelf');
      for (final v in [1, 2]) {
        writeEpub(
          p.join(root.path, 'Shelf', 'Series', 'Volume $v.epub'),
          'V$v',
        );
      }
      await scanLocalFolders(ref);
      final series = titles().single;
      final first = chaptersOf(series).first;
      db.writeTxnSync(() => db.chapters.putSync(first..isRead = true));

      Directory(p.join(root.path, 'Shelf', 'Series'))
          .renameSync(p.join(root.path, 'Shelf', 'The Series'));
      await scanLocalFolders(ref);

      expect(titles().map((m) => m.id), [series.id]);
      expect(titles().single.link, 'Shelf/The Series');
      expect(titles().single.name, 'The Series');
      final read = db.chapters.getSync(first.id!)!;
      expect(read.isRead, isTrue);
      expect(read.archivePath, startsWith('Shelf/The Series/'));
    },
  );

  /// A second row of [manga]'s book, as a sync that met a scan leaves one.
  Manga secondRow(Manga manga) => Manga(
    source: 'local',
    author: '',
    artist: '',
    genre: [],
    imageUrl: '',
    lang: '',
    link: manga.link,
    name: manga.name,
    status: Status.unknown,
    description: '',
    isLocalArchive: true,
    itemType: manga.itemType,
    sourceId: null,
  );

  test('two rows of one book become the one in the library', () async {
    addFolder('Shelf');
    writeEpub(p.join(root.path, 'Shelf', 'Dune.epub'), 'Dune');
    await scanLocalFolders(ref);
    final synced = added(secondRow(titles().single));
    db.writeTxnSync(() => db.mangas.putSync(synced));

    await scanLocalFolders(ref);

    final kept = titles().single;
    expect(kept.id, synced.id, reason: 'the row nobody used goes');
    expect(chaptersOf(kept), hasLength(2), reason: 'the book is read into it');
  });

  test('a second row someone read stays, off the Local page', () async {
    addFolder('Shelf');
    writeEpub(p.join(root.path, 'Shelf', 'Dune.epub'), 'Dune');
    await scanLocalFolders(ref);
    final read = titles().single..lastRead = 1;
    final synced = added(secondRow(read));
    db.writeTxnSync(() => db.mangas.putAllSync([read, synced]));

    await scanLocalFolders(ref);

    expect(titles(), hasLength(2), reason: 'its progress is kept');
    final report = container.read(localScanReportStateProvider);
    expect(report.unlistedIds, {read.id});
  });

  test('a manga waits for volume 1 in iCloud to take its cover', () async {
    addFolder('Comics');
    final saga = p.join(root.path, 'Comics', 'Saga');
    final one = writeCbz(p.join(saga, 'Vol 1.cbz'), [1, 1, 1]);
    writeCbz(p.join(saga, 'Vol 2.cbz'), [2, 2, 2]);
    LocalDirectoryAccess.notDownloaded.add(one.path);
    addTearDown(() => LocalDirectoryAccess.notDownloaded.remove(one.path));

    await scanLocalFolders(ref);
    final title = titles().single;
    expect(title.customCoverImage, isNull, reason: 'not the page of volume 2');

    LocalDirectoryAccess.notDownloaded.remove(one.path);
    await scanLocalFolders(ref);
    expect(db.mangas.getSync(title.id!)!.customCoverImage, [1, 1, 1]);
  });

  test('a copy of a book is a title of its own', () async {
    addFolder('Shelf');
    final file = writeEpub(p.join(root.path, 'Shelf', 'Dune.epub'), 'Dune');
    await scanLocalFolders(ref);

    file
        .copySync(p.join(root.path, 'Shelf', 'Dune copy.epub'))
        .setLastModifiedSync(file.lastModifiedSync());
    await scanLocalFolders(ref);

    expect(titles(), hasLength(2));
  });

  test('a book renamed with a copy made alongside starts over', () async {
    addFolder('Shelf');
    final file = writeEpub(p.join(root.path, 'Shelf', 'Dune.epub'), 'Dune');
    await scanLocalFolders(ref);
    final dune = titles().single;

    final modified = file.lastModifiedSync();
    file
        .renameSync(p.join(root.path, 'Shelf', 'Dune (2021).epub'))
        .copySync(p.join(root.path, 'Shelf', 'Dune copy.epub'))
        .setLastModifiedSync(modified);
    await scanLocalFolders(ref);

    expect(titles(), hasLength(3), reason: 'which one was renamed is unclear');
    expect(db.mangas.getSync(dune.id!)!.link, 'Shelf/Dune.epub');
  });

  test('a copy of a book a scan missed does not take its place', () async {
    addFolder('Shelf');
    final file = writeEpub(p.join(root.path, 'Shelf', 'Dune.epub'), 'Dune');
    await scanLocalFolders(ref);
    final dune = titles().single;

    final modified = file.lastModifiedSync();
    final away = file.renameSync(p.join(root.path, 'Dune.epub'));
    await scanLocalFolders(ref);
    away
        .renameSync(p.join(root.path, 'Shelf', 'Dune.epub'))
        .copySync(p.join(root.path, 'Shelf', 'Dune copy.epub'))
        .setLastModifiedSync(modified);
    await scanLocalFolders(ref);

    expect(titles(), hasLength(2));
    expect(db.mangas.getSync(dune.id!)!.link, 'Shelf/Dune.epub');
  });

  test(
    'a manga whose chapter folder was emptied is reported missing',
    () async {
      addFolder('Comics');
      final page = File(p.join(root.path, 'Comics', 'Saga', 'One', 'p1.png'))
        ..createSync(recursive: true)
        ..writeAsBytesSync(image.encodePng(image.Image(width: 4, height: 4)));
      await scanLocalFolders(ref);
      final id = db.mangas.where().findFirstSync()!.id!;

      page.deleteSync();
      await scanLocalFolders(ref);
      expect(container.read(localScanReportStateProvider).missingIds, {id});
    },
  );

  test('a library book whose file is gone stays, reported missing', () async {
    addFolder('Library');
    final file = writeEpub(p.join(root.path, 'Library', 'Gamma.epub'), 'Gamma');
    await scanLocalFolders(ref);
    final gamma = titles().single;
    db.writeTxnSync(() => db.mangas.putSync(added(gamma)));

    file.deleteSync();
    await scanLocalFolders(ref);
    await scanLocalFolders(ref);

    expect(titles().map((m) => m.id), [gamma.id]);
    expect(chaptersOf(gamma), isNotEmpty, reason: 'progress is kept');
    expect(
      container.read(localScanReportStateProvider).missingIds,
      contains(gamma.id),
    );
  });

  test('a book outside the library that two scans miss leaves', () async {
    addFolder('Pile');
    final file = writeEpub(p.join(root.path, 'Pile', 'Delta.epub'), 'Delta');
    await scanLocalFolders(ref);
    expect(titles(), hasLength(1));

    final listed = container.listen(
      localListedProvider(ItemType.novel),
      (_, _) {},
    );
    Future<List<String?>> onPage() async {
      await container.read(localTitlesProvider(ItemType.novel).future);
      return [for (final m in listed.read().requireValue) m.name];
    }

    file.deleteSync();
    await scanLocalFolders(ref);
    expect(titles(), hasLength(1), reason: 'one miss is not enough');
    expect(await onPage(), ['Delta'], reason: 'nor to leave the Local page');
    await scanLocalFolders(ref);
    expect(titles(), isEmpty);
  });

  test('Open in puts the book in the books folder and adds it', () async {
    // What iOS hands over: a copy in the app's temporary folder.
    final opened = writeEpub(
      p.join(root.path, 'tmp', 'Opened', 'x', 'Epsilon.epub'),
      'Epsilon',
    );
    final shelf = Category(name: 'Shelf', forItemType: ItemType.novel);
    db.writeTxnSync(() => db.categorys.putSync(shelf));
    await settingsRepository.update(
      (s) => setDefaultCategoryId(s, ItemType.novel, shelf.id),
    );

    final result = await importIntoBooksFolder(ref, [opened.path]);

    expect(result.unreadable, isEmpty);
    expect(result.titles, hasLength(1));
    final title = result.titles.single;
    expect(title.favorite, isTrue);
    expect(title.categories, [shelf.id], reason: 'the one chosen for books');
    final books = (await getDefaultLocalFolder())!.path!;
    expect(File(p.join(books, 'Epsilon.epub')).existsSync(), isTrue);
    expect(titles().map((m) => m.id), [title.id]);
    expect(chaptersOf(title), isNotEmpty);
  });

  test('Open in of a book a folder holds adds that title, no copy', () async {
    addFolder('Shelf');
    final book = writeEpub(p.join(root.path, 'Shelf', 'Dune.epub'), 'Dune');
    await scanLocalFolders(ref);
    final dune = titles().single;
    final inbox = Directory(p.join(root.path, 'tmp', 'Opened'))
      ..createSync(recursive: true);
    final opened = book.copySync(p.join(inbox.path, 'Dune.epub'));

    final result = await importIntoBooksFolder(ref, [opened.path]);

    expect(result.titles.map((m) => m.id), [dune.id]);
    expect(result.alreadyThere, ['Dune.epub']);
    expect(db.mangas.getSync(dune.id!)!.favorite, isTrue);
    final books = (await getDefaultLocalFolder())!.path!;
    expect(File(p.join(books, 'Dune.epub')).existsSync(), isFalse);
    expect(opened.existsSync(), isFalse, reason: "iOS's copy is let go");
    expect(titles(), hasLength(1));
  });

  /// An mp3 at [path] under the test folder, tagged with [frames].
  File writeMp3(String path, [List<List<int>> frames = const []]) =>
      File(p.join(root.path, path))
        ..createSync(recursive: true)
        ..writeAsBytesSync([
          if (frames.isNotEmpty) ...id3(frames),
          ...mp3Frames(),
        ]);

  List<int> track(int number) => frame('TRCK', latinText('$number'));

  List<String?> inOrder(Manga manga) => [
    for (final c in db.mangas.getSync(manga.id!)!.getChapterListForReading())
      c.name,
  ];

  test('a folder of audio is one title, in the order of its tracks', () async {
    addFolder('Audio');
    writeMp3('Audio/Tagged/Outro.mp3', [track(3)]);
    writeMp3('Audio/Tagged/Zebra.mp3', [track(1)]);
    writeMp3('Audio/Tagged/Apple.mp3', [track(2)]);
    // Not every file says its number: the names decide.
    writeMp3('Audio/Untagged/Part 10.mp3', [track(1)]);
    writeMp3('Audio/Untagged/Part 2.mp3');
    File(p.join(root.path, 'Audio', 'Solo.m4b'))
        .writeAsBytesSync(m4a(title: 'Solo'));

    await scanLocalFolders(ref);

    final byName = {for (final m in titles()) m.name: m};
    expect(byName.keys, unorderedEquals(['Tagged', 'Untagged', 'Solo']));
    expect(byName.values.map((m) => m.itemType).toSet(), {ItemType.anime});
    expect(inOrder(byName['Tagged']!), ['Zebra', 'Apple', 'Outro']);
    expect(inOrder(byName['Untagged']!), ['Part 2', 'Part 10']);
    expect(chaptersOf(byName['Solo']!), hasLength(1));

    // A file added later takes its place among the others.
    writeMp3('Audio/Tagged/Encore.mp3', [track(4)]);
    writeMp3('Audio/Untagged/Part 1.mp3');
    await scanLocalFolders(ref);

    expect(inOrder(byName['Tagged']!), ['Zebra', 'Apple', 'Outro', 'Encore']);
    expect(inOrder(byName['Untagged']!), ['Part 1', 'Part 2', 'Part 10']);
    expect(titles(), hasLength(3));
  });

  /// A small picture, red or blue.
  List<int> picture(int red, int blue) => image.encodePng(
    image.Image(width: 8, height: 12)..clear(image.ColorRgb8(red, 0, blue)),
  );

  test('an audiobook takes its title, author, cover and more from the file, '
      'a cover.jpg of its folder first', () async {
    addFolder('Audio');
    File file(String path) =>
        File(p.join(root.path, 'Audio', path))..createSync(recursive: true);
    file('file_01.m4b').writeAsBytesSync(
      m4a(
        title: 'The Voyage',
        artist: 'A Narrator',
        albumArtist: 'Ada Reader',
        description: 'A long way round.',
        cover: picture(255, 0),
        seconds: 4000,
      ),
    );
    file('Folder/1.m4b').writeAsBytesSync(
      m4a(album: 'The Return', artist: 'Ada Reader', cover: picture(255, 0)),
    );
    file('Folder/cover.png').writeAsBytesSync(picture(0, 255));

    await scanLocalFolders(ref);

    final byName = {for (final m in titles()) m.name: m};
    final voyage = byName['The Voyage']!;
    expect(voyage.author, 'Ada Reader');
    expect(voyage.description, 'A long way round.');
    expect(voyage.coverStamp, startsWith('epub:'));
    expect(chaptersOf(voyage).single.duration, '4000000');
    expect(chaptersOf(voyage).single.name, 'file_01');
    expect(byName['The Return']!.coverStamp, startsWith('folder:'));

    // A name given in the app stays.
    db.writeTxnSync(
      () => db.mangas.putSync(db.mangas.getSync(voyage.id!)!..name = 'Mine'),
    );
    file('file_01.m4b').writeAsBytesSync(m4a(title: 'Retagged', sound: 64));
    await scanLocalFolders(ref);
    expect(db.mangas.getSync(voyage.id!)!.name, 'Mine');
  });

  test('audio files opened at once can be one title', () async {
    final paths = [
      for (final number in [2, 1])
        writeMp3('tmp/Opened/x$number/0$number.mp3', [track(number)]).path,
    ];

    final result = await importIntoBooksFolder(ref, paths, series: 'The Sea');

    expect(result.unreadable, isEmpty);
    final title = result.titles.single;
    expect((title.name, title.itemType), ('The Sea', ItemType.anime));
    expect(inOrder(title), ['01', '02']);
  });
}
