// ignore_for_file: depend_on_referenced_packages
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/interface.dart';
import 'package:mangayomi/eval/lib.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/modules/downloads/providers/convert_to_cbz.dart';
import 'package:mangayomi/modules/downloads/providers/download_provider.dart';
import 'package:mangayomi/modules/downloads/providers/download_queue.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/headers.dart';
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:path/path.dart' as p;

import '../support/test_db.dart';
import '../support/test_paths.dart';

void main() {
  // The pages come from a server of the test's own.
  setUpAll(() => HttpOverrides.global = null);

  testWidgets(
    'a cold download does not wait for a stalled optional cover, which '
    'replaces the page standing in for it once it comes',
    (tester) => _runDownloadTest(tester, 0, stalledCover: true),
  );
  testWidgets(
    'partial resume packs cached and newly fetched pages',
    (tester) => _runDownloadTest(tester, 1),
  );
  testWidgets(
    'an entirely cached chapter packs every page without image HTTP',
    (tester) => _runDownloadTest(tester, 2),
  );
  testWidgets(
    'the download stays active until asynchronous packing finishes',
    (tester) => _runDownloadTest(tester, 0, holdPacking: true),
  );
  testWidgets(
    'a failed page leaves cached files and reading progress intact',
    (tester) => _runDownloadTest(tester, 1, failPages: true),
  );
  testWidgets(
    'a download that loses the connection waits for it and has not failed',
    (tester) => _runDownloadTest(tester, 1, failPages: true, goesOffline: true),
  );
  testWidgets(
    'a download stopped by a pause that is over at once starts again',
    (tester) => _runDownloadTest(tester, 1, pausedBriefly: true),
  );
  testWidgets(
    'a pause that comes while the requests are made ready is not lost',
    (tester) => _runDownloadTest(tester, 0, pausedLate: true),
  );
  testWidgets('a novel paused while its text comes writes nothing', (
    tester,
  ) async {
    await tester.runAsync(_checkPausedNovel);
  });
  for (final alone in [true, false]) {
    testWidgets('cancelled while its text comes, a novel asked for again '
        '${alone ? 'by itself' : 'with others'} is downloaded', (tester) async {
      await tester.pumpWidget(
        MaterialApp(builder: BotToastInit(), home: const SizedBox()),
      );
      await tester.runAsync(() => _checkCancelledNovel(alone: alone));
      BotToast.cleanAll();
      await tester.pumpAndSettle();
    });
  }
}

Future<void> _runDownloadTest(
  WidgetTester tester,
  int cachedPages, {
  bool stalledCover = false,
  bool holdPacking = false,
  bool failPages = false,
  bool goesOffline = false,
  bool pausedBriefly = false,
  bool pausedLate = false,
}) async {
  await tester.pumpWidget(
    MaterialApp(builder: BotToastInit(), home: const SizedBox()),
  );
  try {
    // Real loopback HTTP, isolates and filesystem I/O need real async time.
    await tester.runAsync(
      () => _checkDownload(
        cachedPages,
        stalledCover: stalledCover,
        holdPacking: holdPacking,
        failPages: failPages,
        goesOffline: goesOffline,
        pausedBriefly: pausedBriefly,
        pausedLate: pausedLate,
      ),
    );
  } finally {
    BotToast.cleanAll();
    await tester.pumpAndSettle();
  }
}

Future<void> _checkDownload(
  int cachedPages, {
  bool stalledCover = false,
  bool holdPacking = false,
  bool failPages = false,
  bool goesOffline = false,
  bool pausedBriefly = false,
  bool pausedLate = false,
}) async {
  final directory = useTestFolders();
  ChapterCache().customCacheDir = Directory(p.join(directory.path, 'cache'));
  addTearDown(() => ChapterCache().customCacheDir = null);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const connectivity = MethodChannel('dev.fluttercommunity.plus/connectivity');
  var connection = 'wifi';
  var asked = 0;
  messenger.setMockMethodCallHandler(connectivity, (_) async {
    // The third question follows the last look at the pause.
    if (pausedLate && ++asked == 3) pauseDownloads(remember: false);
    return [connection];
  });
  addTearDown(() => downloadsPaused.value = false);
  addTearDown(() => messenger.setMockMethodCallHandler(connectivity, null));
  const changes = MethodChannel(
    'dev.fluttercommunity.plus/connectivity_status',
  );
  messenger.setMockMethodCallHandler(changes, (_) async => null);
  addTearDown(() => messenger.setMockMethodCallHandler(changes, null));
  addTearDown(() => downloadWait.value = null);
  final db = await openTestDb();
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  final releaseCover = Completer<void>();
  final releasePacking = Completer<void>();
  final packingStarted = Completer<void>();
  var imageRequests = 0;
  var coverRequests = 0;
  late final ProviderContainer container;
  final image = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAI0lEQVR4nGP8//8/AymAiSTVDKMaiANMRKqDg1ENxACSQwkAVW0DHeN02ZEAAAAASUVORK5CYII=',
  );
  // Told apart from the pages by a trailing byte, still a PNG.
  final coverImage = [...image, 0];
  server.listen((request) async {
    if (request.uri.path == '/cover') {
      coverRequests++;
      await releaseCover.future;
    } else {
      imageRequests++;
      if (goesOffline) connection = 'none';
      if (pausedBriefly && imageRequests == 1) {
        pauseDownloads(remember: false);
        resumeDownloads(container);
      }
      if (failPages) {
        request.response.statusCode = HttpStatus.internalServerError;
        await request.response.close();
        return;
      }
    }
    request.response.headers.contentType = ContentType('image', 'png');
    request.response.add(request.uri.path == '/cover' ? coverImage : image);
    await request.response.close();
  });
  db.writeTxnSync(() {
    db.settings.putSync(
      Settings()
        ..downloadLocation = directory.path
        ..saveAsCBZArchive = true,
    );
    final manga = Manga(
      id: 1,
      name: 'Fixture',
      source: 'test',
      sourceId: 1,
      lang: 'en',
      favorite: true,
      genre: [],
      author: '',
      artist: '',
      description: '',
      link: '/work',
      status: Status.ongoing,
      imageUrl: stalledCover ? 'http://127.0.0.1:${server.port}/cover' : '',
    );
    db.mangas.putSync(manga);
    final chapter = Chapter(
      id: 1,
      mangaId: 1,
      name: 'Chapter 1',
      url: '/chapter/1',
      lastPageRead: '7',
      isBookmarked: true,
    )..manga.value = manga;
    db.chapters.putSync(chapter);
    chapter.manga.saveSync();
    final update = Update(mangaId: 1, chapterName: chapter.name, date: '1')
      ..chapter.value = chapter;
    db.updates.putSync(update);
    update.chapter.saveSync();
  });
  // The list as a reader cached it, a while before this download.
  final listed = DateTime.now().subtract(const Duration(hours: 1));
  final chapterCache = ChapterCache()..now = () => listed;
  await chapterCache.putPageListToCache(db.chapters.getSync(1)!, [
    PageUrl('http://127.0.0.1:${server.port}/page/0'),
  ]);
  chapterCache.now = DateTime.now;
  // Start from the lazy chapter link used by an Updates row, without detail.
  final update = db.updates.where().findFirstSync()!;
  update.chapter.loadSync();
  final chapter = update.chapter.value!;
  expect(chapter.manga.isLoaded, false);
  final mangaDirectory = Directory(
    p.join(
      directory.path,
      'Tabiyomi',
      'downloads',
      'Manga',
      'test (EN)',
      'Fixture',
    ),
  );
  final pagesDirectory = Directory(p.join(mangaDirectory.path, 'Chapter 1'));
  await pagesDirectory.create(recursive: true);
  for (var i = 0; i < cachedPages; i++) {
    await File(p.join(pagesDirectory.path, '${padIndex(i)}.png'))
        .writeAsBytes(image);
  }
  final cbz = File(p.join(mangaDirectory.path, 'Chapter 1.cbz'));
  DownloadIsolatePool.configureForTesting();
  addTearDown(() => DownloadIsolatePool.instance.dispose());
  container = ProviderContainer(
    overrides: [
      headersProvider.overrideWith((ref, args) => {}),
      localScanProvider.overrideWithValue(({asked = false}) async => const []),
      getChapterPagesProvider.overrideWith(
        (ref, args) => GetChapterPagesModel(
          path: pagesDirectory,
          pageUrls: [
            for (var i = 0; i < 2; i++)
              PageUrl('http://127.0.0.1:${server.port}/page/$i'),
          ],
          isLocaleList: [false, false],
          uChapDataPreload: [],
          localImagePaths: [null, null],
        ),
      ),
      if (holdPacking)
        convertToCBZProvider.overrideWith((ref, args) async {
          packingStarted.complete();
          await releasePacking.future;
          return <String>[];
        }),
    ],
  );
  addTearDown(container.dispose);
  final download = container.read(
    downloadChapterProvider(chapter: chapter).future,
  );
  // Before any assertion, or a failed test leaves the database open for the
  // next.
  addTearDown(() async {
    if (!releaseCover.isCompleted) releaseCover.complete();
    if (!releasePacking.isCompleted) releasePacking.complete();
    await download
        .timeout(const Duration(seconds: 10))
        .catchError((Object _) {});
    await dbWriteQueue.run(() {});
  });
  if (holdPacking) {
    await packingStarted.future.timeout(const Duration(seconds: 10));
    final state = await Future.any([
      download.then((_) => 'finished'),
      Future.delayed(const Duration(milliseconds: 150), () => 'packing'),
    ]);
    expect(state, 'packing');
    expect(db.downloads.getSync(1)?.isDownload, isNot(true));
    releasePacking.complete();
  }
  await download.timeout(const Duration(seconds: 10));
  if (pausedLate) {
    expect(imageRequests, 0);
    final record = db.downloads.getSync(1)!;
    expect(
      (record.isDownload, record.isStartDownload, record.failed),
      (false, true, 0),
    );
    return;
  }
  if (pausedBriefly) {
    await downloadRepository
        .watchDownloaded()
        .firstWhere((done) => done.isNotEmpty)
        .timeout(const Duration(seconds: 10));
  }
  // Completion must include packing and persistence; no post-download polling.
  expect(db.downloads.getSync(1)?.isDownload, !failPages);
  if (stalledCover) {
    // Done while the cover still hangs: a page stands in for it...
    final cover = File(p.join(mangaDirectory.path, 'cover.png'));
    expect(await cover.readAsBytes(), image);
    // ...until the series' own cover comes, fetched after the download. Told
    // by the mark, which goes last: Windows replaces no file while it is read.
    releaseCover.complete();
    final mark = File(p.join(mangaDirectory.path, '.cover-from-page'));
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (await mark.exists()) {
      if (DateTime.now().isAfter(deadline)) fail('the cover was not replaced');
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(await cover.readAsBytes(), coverImage);
    expect(coverRequests, 1);
  } else {
    expect(coverRequests, 0);
  }
  if (failPages) {
    final record = db.downloads.getSync(1)!;
    expect(record.failed, goesOffline ? 0 : 1);
    expect(record.isStartDownload, goesOffline);
    expect(downloadWait.value, goesOffline ? DownloadWait.network : isNull);
    expect(imageRequests, greaterThan(0));
    expect(await cbz.exists(), false);
    expect(
      await File(p.join(pagesDirectory.path, '${padIndex(0)}.png'))
          .readAsBytes(),
      image,
    );
  } else {
    expect(imageRequests, pausedBriefly ? 2 : 2 - cachedPages);
  }
  if (!holdPacking && !failPages) {
    final archive = ZipDecoder().decodeBytes(
      await cbz.readAsBytes(),
      verify: true,
    );
    final pages = archive.files.where((f) => f.name.endsWith('.png')).toList();
    expect(pages, hasLength(2));
    for (final page in pages) {
      expect(page.content, image);
    }
    expect(
      await File(p.join(mangaDirectory.path, 'cover.png')).readAsBytes(),
      stalledCover ? coverImage : image,
    );
  }
  // A failed download has the next one ask the source for links anew; a list
  // that only came from the cache is not dated as new by a download.
  final listedAt = await chapterCache.listedAt(chapter);
  expect(
    listedAt!.millisecondsSinceEpoch,
    failPages && !goesOffline ? 0 : listed.millisecondsSinceEpoch,
  );
  expect(db.chapters.getSync(1)!.lastPageRead, '7');
  expect(db.chapters.getSync(1)!.isBookmarked, true);
}

/// A novel's chapter to download from a source that runs [whenAsked] as its
/// text is asked for.
Future<(Isar, ProviderContainer, Chapter, Directory)> _novel(
  FutureOr<void> Function() whenAsked,
) async {
  final directory = useTestFolders();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const connectivity = MethodChannel('dev.fluttercommunity.plus/connectivity');
  messenger.setMockMethodCallHandler(connectivity, (_) async => ['wifi']);
  addTearDown(() => messenger.setMockMethodCallHandler(connectivity, null));
  const changes = MethodChannel(
    'dev.fluttercommunity.plus/connectivity_status',
  );
  messenger.setMockMethodCallHandler(changes, (_) async => null);
  addTearDown(() => messenger.setMockMethodCallHandler(changes, null));
  addTearDown(() => downloadsPaused.value = false);
  createExtensionService = (_, _) => _Text(whenAsked);
  addTearDown(() => createExtensionService = getExtensionService);
  final db = await openTestDb();
  final chapter = Chapter(id: 1, mangaId: 1, name: 'Chapter 1', url: '/c/1');
  db.writeTxnSync(() {
    db.settings.putSync(Settings()..downloadLocation = directory.path);
    db.sources.putSync(
      Source(
        id: 1,
        name: 'test',
        lang: 'en',
        isAdded: true,
        itemType: ItemType.novel,
        sourceCode: 'none',
      ),
    );
    final manga = Manga(
      id: 1,
      name: 'Fixture',
      source: 'test',
      sourceId: 1,
      lang: 'en',
      itemType: ItemType.novel,
      genre: [],
      author: '',
      artist: '',
      description: '',
      link: '/work',
      status: Status.ongoing,
      imageUrl: '',
    );
    db.mangas.putSync(manga);
    db.chapters.putSync(chapter..manga.value = manga);
    chapter.manga.saveSync();
  });
  final container = ProviderContainer(
    overrides: [
      headersProvider.overrideWith((ref, args) => {}),
      localScanProvider.overrideWithValue(({asked = false}) async => const []),
    ],
  );
  addTearDown(container.dispose);
  return (db, container, chapter, directory);
}

Future<void> _checkCancelledNovel({required bool alone}) async {
  final asked = Completer<void>(), answer = Completer<void>();
  var times = 0;
  final (db, container, chapter, _) = await _novel(() {
    if (++times > 1) return null;
    asked.complete();
    return answer.future;
  });
  await startDownload(container, chapter);
  await asked.future;

  chapter.cancelDownloads(chapter.id);
  // As its row says once it is gone.
  while (db.downloads.getSync(1) != null) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  await (alone
      ? startDownload(container, chapter)
      : queueDownloads(container, [chapter]));
  expect(db.downloads.getSync(1), isNotNull);
  answer.complete();

  await downloadRepository
      .watchDownloaded()
      .firstWhere((done) => done.isNotEmpty)
      .timeout(const Duration(seconds: 10));
  expect(times, 2);
}

Future<void> _checkPausedNovel() async {
  final (db, container, chapter, directory) = await _novel(
    () => pauseDownloads(remember: false),
  );

  await container
      .read(downloadChapterProvider(chapter: chapter).future)
      .timeout(const Duration(seconds: 10));
  await dbWriteQueue.run(() {});

  expect(
    directory
        .listSync(recursive: true)
        .where((entry) => entry.path.endsWith('.html')),
    isEmpty,
  );
  final record = db.downloads.getSync(1)!;
  expect(
    (record.isDownload, record.isStartDownload, record.failed),
    (false, true, 0),
  );
}

/// A novel source, [whenAsked] run as its text is asked for.
class _Text implements ExtensionService {
  _Text(this.whenAsked);

  final FutureOr<void> Function() whenAsked;

  @override
  Future<String> getHtmlContent(String name, String url) async {
    await whenAsked();
    return '<p>Text</p>';
  }

  @override
  Future<String> cleanHtmlContent(String html) async => html;

  @override
  void dispose() {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
