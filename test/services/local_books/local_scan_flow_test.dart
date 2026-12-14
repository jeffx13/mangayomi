// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/services/local_books/local_directory_access.dart';
import 'package:mangayomi/services/local_books/scan_rules.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// The scanner against a real database and real folders: what Jeff saw on
/// his iPhone (books gone "missing" after a folder came back, titles joining
/// the library on their own) and what the iOS simulator's Open in checks.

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

/// A two-chapter EPUB titled [title] at [path].
File writeEpub(String path, String title) {
  const chapters = [1, 2];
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
${chapters.map((i) => '<li><a href="c$i.xhtml">Chapter $i</a></li>').join()}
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
    ..updatedAt = localNovelsAskedFrom;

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

  test('a local novel an older build put in the library leaves it', () async {
    addFolder('Shelf');
    writeEpub(p.join(root.path, 'Shelf', 'Old.epub'), 'Old');
    await scanLocalFolders(ref);
    final id = titles().single.id!;
    Manga row() => db.mangas.getSync(id)!;
    // As an older build leaves it, or sync brings it from one.
    db.writeTxnSync(
      () => db.mangas.putSync(
        row()
          ..favorite = true
          ..updatedAt = localNovelsAskedFrom - 1,
      ),
    );

    await scanLocalFolders(ref);
    expect(row().favorite, isNot(true));
    expect(
      row().updatedAt,
      localNovelsAskedFrom,
      reason: 'a book added again on another device since wins in sync',
    );

    db.writeTxnSync(() => db.mangas.putSync(added(row())));
    await scanLocalFolders(ref);
    expect(row().favorite, isTrue, reason: 'added again, it stays');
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

    file.deleteSync();
    await scanLocalFolders(ref);
    expect(titles(), hasLength(1), reason: 'one miss is not enough');
    await scanLocalFolders(ref);
    expect(titles(), isEmpty);
  });

  test('Open in puts the book in the books folder and adds it', () async {
    // What iOS hands over: a copy in the app's temporary folder.
    final opened = writeEpub(
      p.join(root.path, 'tmp', 'Opened', 'x', 'Epsilon.epub'),
      'Epsilon',
    );

    final result = await importIntoBooksFolder(ref, [opened.path]);

    expect(result.unreadable, isEmpty);
    expect(result.titles, hasLength(1));
    final title = result.titles.single;
    expect(title.favorite, isTrue);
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
}
