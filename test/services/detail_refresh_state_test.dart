// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:io';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/m_chapter.dart';
import 'package:mangayomi/eval/model/m_manga.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/page.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/get_detail.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/modules/downloads/providers/download_provider.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/modules/manga_reader/providers/reader_controller_provider.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/reader_common/mixins/chapter_controller_mixin.dart';
import 'package:mangayomi/services/chapter_cache.dart';
import 'package:mangayomi/services/get_chapter_pages.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/utils/extensions/others.dart';
import 'package:mangayomi/utils/reg_exp_matcher.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../support/test_db.dart';
import '../support/test_paths.dart';

class _FixturePaths extends PathProviderPlatform {
  _FixturePaths(this.path);
  final String path;
  @override
  Future<String?> getApplicationDocumentsPath() async => path;
  @override
  Future<String?> getTemporaryPath() async => p.join(path, 'tmp');
  @override
  Future<String?> getApplicationCachePath() async => p.join(path, 'cache');
}

final _image = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAIAAACQkWg2AAAAI0lEQVR4nGP8//8/AymAiSTVDKMaiANMRKqDg1ENxACSQwkAVW0DHeN02ZEAAAAASUVORK5CYII=',
);

Future<File> _archive(Directory root, String name) async {
  final file = File(
    p.join(
      root.path,
      'Tabiyomi',
      'downloads',
      'Manga',
      'Fixture (EN)',
      'Fixture',
      '$name.cbz',
    ),
  );
  await file.parent.create(recursive: true);
  await file.writeAsBytes(
    ZipEncoder().encode(
      Archive()..addFile(ArchiveFile('001.png', _image.length, _image)),
    ),
  );
  return file;
}

Future<File> _page(Directory root, String name) async {
  final file = File(
    p.join(
      root.path,
      'Tabiyomi',
      'downloads',
      'Manga',
      'Fixture (EN)',
      'Fixture',
      name,
      '${padIndex(0)}.png',
    ),
  );
  await file.parent.create(recursive: true);
  await file.writeAsBytes(_image);
  return file;
}

MManga _catalog() => MManga(
  name: 'Updated fixture',
  link: '/work',
  chapters: [
    MChapter(name: 'Chapter 2', url: '/chapter/2'),
    MChapter(name: 'Chapter 1', url: '/chapter/1'),
  ],
);

void main() {
  late Directory directory;
  late Isar db;
  late PathProviderPlatform previousPaths;
  setUp(() async {
    directory = testFolder();
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _FixturePaths(directory.path);
    ChapterCache().customCacheDir = Directory(p.join(directory.path, 'cache'));
    db = await openTestDb();
    db.writeTxnSync(() {
      db.settings.putSync(Settings());
      db.sources.putSync(
        Source(id: 1, name: 'Fixture', lang: 'en', isAdded: true),
      );
      final manga = Manga(
        id: 1,
        name: 'Fixture',
        sourceId: 1,
        source: 'Fixture',
        lang: 'en',
        link: '/work',
        author: '',
        artist: '',
        genre: [],
        imageUrl: '',
        status: Status.ongoing,
        description: '',
        favorite: true,
        lastUpdate: 1,
      );
      db.mangas.putSync(manga);
      final chapter = Chapter(
        id: 10,
        mangaId: 1,
        name: 'Chapter 1',
        url: '/chapter/1',
      )..manga.value = manga;
      db.chapters.putSync(chapter);
      chapter.manga.saveSync();
    });
  });
  tearDown(() async {
    for (final id in [10, 11, 12]) {
      unscheduleDownload(id);
    }
    await dbWriteQueue.run(() {});

    ChapterCache().customCacheDir = null;
    PathProviderPlatform.instance = previousPaths;
  });

  test(
    'concurrent refreshes retain in-flight state and insert each chapter once',
    () async {
      final entered = Completer<void>();
      final response = Completer<MManga>();
      var requests = 0;
      final container = ProviderContainer(
        overrides: [
          getDetailProvider.overrideWith((ref, args) {
            if (++requests == 2) entered.complete();
            return response.future;
          }),
        ],
      );
      addTearDown(container.dispose);
      final a = container.read(
        updateMangaDetailProvider(
          mangaId: 1,
          isInit: false,
          showToast: false,
        ).future,
      );
      final b = container.read(
        updateMangaDetailProvider(
          mangaId: 1,
          isInit: false,
          showToast: true,
        ).future,
      );
      await entered.future.timeout(const Duration(seconds: 5));
      db.writeTxnSync(() {
        db.chapters.putSync(
          db.chapters.getSync(10)!
            ..isRead = true
            ..lastPageRead = '17'
            ..isBookmarked = true,
        );
        db.mangas.putSync(
          db.mangas.getSync(1)!
            ..lastRead = 1234
            ..favorite = false,
        );
      });
      response.complete(_catalog());
      await Future.wait([a, b]);
      expect(db.chapters.countSync(), 2);
      expect(db.updates.countSync(), 1);
      final chapter = db.chapters.getSync(10)!;
      expect(chapter.isRead, true);
      expect(chapter.isBookmarked, true);
      expect(chapter.lastPageRead, '17');
      expect(db.mangas.getSync(1)!.lastRead, 1234);
      expect(db.mangas.getSync(1)!.favorite, false);
    },
  );

  // A client may send a show with the episodes watched there and no details.
  test('a refresh links a title by the ids its source names', () async {
    db.writeTxnSync(
      () => db.trackPreferences.putSync(TrackPreference(syncId: 2)),
    );
    final container = ProviderContainer(
      overrides: [
        getDetailProvider.overrideWith(
          (ref, args) async => _catalog()..trackerIds = {'anilist': 7},
        ),
      ],
    );
    addTearDown(container.dispose);

    await container.read(
      updateMangaDetailProvider(
        mangaId: 1,
        isInit: false,
        showToast: false,
      ).future,
    );

    final link = db.tracks.where().findFirstSync()!;
    expect((link.mangaId, link.mediaId, link.unlisted), (1, 7, true));
  });

  test('a title another device sent loads the rest on opening', () async {
    db.writeTxnSync(() {
      db.mangas.putSync(db.mangas.getSync(1)!..lastUpdate = null);
      db.chapters.putSync(
        db.chapters.getSync(10)!
          ..name = 'Episode 1'
          ..lastPageRead = '424320',
      );
    });
    var requests = 0;
    final container = ProviderContainer(
      overrides: [
        getDetailProvider.overrideWith((ref, args) async {
          requests++;
          return _catalog();
        }),
      ],
    );
    addTearDown(container.dispose);
    Future<void> open() => container.read(
      updateMangaDetailProvider(
        mangaId: 1,
        isInit: true,
        showToast: false,
      ).future,
    );
    await open();
    expect(db.chapters.countSync(), 2);
    final watched = db.chapters.getSync(10)!;
    expect((watched.name, watched.lastPageRead), ('Chapter 1', '424320'));
    // Neither new nor added today, and no cover is no address.
    expect(db.updates.countSync(), 0);
    expect(db.chapters.where().findAllSync().map((c) => c.dateUpload), [
      '',
      '',
    ]);
    expect(db.mangas.getSync(1)!.imageUrl, '');
    container.invalidate(updateMangaDetailProvider);
    await open();
    expect(requests, 1);
  });

  test('duplicate labels merge references and leave one chapter', () async {
    db.writeTxnSync(() {
      final original = db.chapters.getSync(10)!
        ..isBookmarked = true
        ..lastPageRead = '3';
      db.chapters.putSync(original);
      final duplicate = Chapter(
        id: 11,
        mangaId: 1,
        name: 'Chapter 1',
        url: '/alternate',
        isRead: true,
        lastPageRead: '8',
      )..manga.value = db.mangas.getSync(1);
      db.chapters.putSync(duplicate);
      duplicate.manga.saveSync();
      final history = History(
        id: 30,
        mangaId: 1,
        chapterId: 10,
        itemType: ItemType.manga,
        date: '1000',
      )..chapter.value = original;
      db.historys.putSync(history);
      history.chapter.saveSync();
      final download = Download(
        id: 11,
        succeeded: 100,
        failed: 0,
        total: 100,
        isDownload: true,
        isStartDownload: false,
      )..chapter.value = duplicate;
      db.downloads.putSync(download);
      download.chapter.saveSync();
    });
    final container = ProviderContainer(
      overrides: [
        getDetailProvider.overrideWith((ref, args) async => _catalog()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(
      updateMangaDetailProvider(
        mangaId: 1,
        isInit: false,
        showToast: false,
      ).future,
    );
    expect(db.chapters.getSync(10), isNull);
    expect(db.chapters.countSync(), 2); // One survivor plus the new Chapter 2.
    expect(db.chapters.getSync(11)?.isBookmarked, true);
    expect(db.chapters.getSync(11)?.isRead, true);
    expect(db.chapters.getSync(11)?.lastPageRead, '3');
    final history = db.historys.getSync(30)!;
    history.chapter.loadSync();
    expect(history.chapterId, 11);
    expect(history.chapter.value?.id, 11);
    final download = db.downloads.getSync(11)!;
    download.chapter.loadSync();
    expect(download.chapter.value?.id, 11);
    expect(download.isDownload, true);
  });

  for (final asArchive in [true, false]) {
    test(
      'downloaded ${asArchive ? 'CBZ' : 'page folder'} survives renaming and offline reading',
      () async {
        final file = await (asArchive
            ? _archive(directory, 'Chapter 1')
            : _page(directory, 'Chapter 1'));
        final bytes = await file.readAsBytes();
        db.writeTxnSync(() {
          final original = db.chapters.getSync(10)!
            ..lastPageRead = '12'
            ..isBookmarked = true;
          db.chapters.putSync(original);
          final duplicate = Chapter(
            id: 11,
            mangaId: 1,
            name: 'Chapter 1',
            url: '/alternate',
            lastPageRead: '3',
          )..manga.value = db.mangas.getSync(1);
          db.chapters.putSync(duplicate);
          duplicate.manga.saveSync();
          for (final (id, chapter, date) in [
            (30, original, '1000'),
            (31, duplicate, '2000'),
          ]) {
            final history = History(
              id: id,
              mangaId: 1,
              chapterId: chapter.id,
              itemType: ItemType.manga,
              date: date,
            )..chapter.value = chapter;
            db.historys.putSync(history);
            history.chapter.saveSync();
          }
          final update = Update(
            id: 40,
            mangaId: 1,
            chapterName: original.name,
            date: '1000',
          )..chapter.value = original;
          db.updates.putSync(update);
          update.chapter.saveSync();
          final download = Download(
            id: 11,
            succeeded: 100,
            failed: 0,
            total: 100,
            isDownload: true,
            isStartDownload: false,
          )..chapter.value = duplicate;
          db.downloads.putSync(download);
          download.chapter.saveSync();
        });
        final container = ProviderContainer(
          overrides: [
            getDetailProvider.overrideWith(
              (ref, args) async => MManga(
                name: 'Renamed work',
                link: '/work',
                chapters: [
                  MChapter(name: 'Chapter 1 revised', url: '/canonical'),
                ],
              ),
            ),
          ],
        );
        addTearDown(container.dispose);
        final refresh = updateMangaDetailProvider(
          mangaId: 1,
          isInit: false,
          showToast: false,
        );
        await container.read(refresh.future);
        await container.refresh(
          refresh.future,
        ); // Idempotent; old aliases do not reappear.
        expect(db.chapters.countSync(), 1);
        final survivor = db.chapters.getSync(11)!;
        survivor.manga.loadSync();
        expect(survivor.name, 'Chapter 1');
        expect(survivor.manga.value!.name, 'Fixture');
        expect(survivor.url, '/canonical');
        expect(
          survivor.lastPageRead,
          '3',
        ); // Newest history wins over the furthest page.
        expect(survivor.isBookmarked, true);
        expect(db.historys.countSync(), 2);
        for (final history in db.historys.where().findAllSync()) {
          history.chapter.loadSync();
          expect(history.chapterId, 11);
          expect(history.chapter.value?.id, 11);
        }
        final update = db.updates.getSync(40)!;
        update.chapter.loadSync();
        expect(update.chapter.value?.id, 11);
        expect(await file.readAsBytes(), bytes);
        db.writeTxnSync(() => db.sources.clearSync());
        final pages = await container.read(
          getChapterPagesProvider(chapter: survivor).future,
        );
        if (asArchive) {
          // Archive pages are unpacked to files rather than held in memory.
          expect(
            await File(pages.localImagePaths.single!).readAsBytes(),
            _image,
          );
        } else {
          expect(
            await File(p.join(pages.path!.path, '${padIndex(0)}.png'))
                .readAsBytes(),
            _image,
          );
        }
        expect(pages.isLocaleList, [true]);
      },
    );
  }

  test('with its source down, a chapter opens with the pages kept', () async {
    final chapter = db.chapters.getSync(10)!..manga.loadSync();
    final urls = ['https://example.test/1.png', 'https://example.test/2.png'];
    await ChapterCache().putPageListToCache(
      chapter,
      urls.map(PageUrl.new).toList(),
    );
    await ChapterCache().expire(chapter);
    Future<GetChapterPagesModel> open() async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      return await container.read(
        getChapterPagesProvider(chapter: chapter).future,
      );
    }

    // No picture of it is left: the source's failure shows. The fixture's
    // source has no code, so it always fails.
    await expectLater(open(), throwsA(anything));

    final picture = File(
      p.join(directory.path, 'cache', 'cacheimagemanga', keyToMd5(urls.last)),
    );
    await picture.create(recursive: true);
    await picture.writeAsBytes(_image);
    expect((await open()).pageUrls.map((page) => page.url), urls);
  });

  for (final complete in [false, true]) {
    test(
      '${complete ? 'completed' : 'paused'} downloads outrank failures and retain queue order/files',
      () async {
        final partial = await _page(directory, 'Chapter 1');
        final bytes = await partial.readAsBytes();
        db.writeTxnSync(() {
          final manga = db.mangas.getSync(1)!;
          final duplicate = Chapter(
            id: 11,
            mangaId: 1,
            name: 'Chapter 1',
            url: '/alternate',
          )..manga.value = manga;
          db.chapters.putSync(duplicate);
          duplicate.manga.saveSync();
          for (final (id, succeeded) in [(10, 40), (11, complete ? 100 : 70)]) {
            final record = Download(
              id: id,
              succeeded: succeeded,
              failed: complete && id == 11 ? 0 : 1,
              total: 100,
              isDownload: complete && id == 11,
              isStartDownload: false,
            )..chapter.value = db.chapters.getSync(id);
            db.downloads.putSync(record);
            record.chapter.saveSync();
          }
          db.settings.putSync(
            db.settings.getSync(227)!..downloadQueueOrder = [11, 99, 10, 88],
          );
        });
        final container = ProviderContainer(
          overrides: [
            getDetailProvider.overrideWith((ref, args) async => _catalog()),
          ],
        );
        addTearDown(container.dispose);
        await container.read(
          updateMangaDetailProvider(
            mangaId: 1,
            isInit: false,
            showToast: false,
          ).future,
        );
        final survivor = complete ? 11 : 10;
        final dropped = complete ? 10 : 11;
        expect(db.chapters.getSync(dropped), isNull);
        expect(db.downloads.getSync(dropped), isNull);
        final download = db.downloads.getSync(survivor)!;
        download.chapter.loadSync();
        expect(download.succeeded, complete ? 100 : 70);
        expect(download.isDownload, complete);
        expect(download.failed, complete ? 0 : 1);
        expect(download.chapter.value?.id, survivor);
        expect(download.isStartDownload, false);
        expect(db.settings.getSync(227)!.downloadQueueOrder, [
          survivor,
          99,
          88,
        ]);
        expect(await partial.readAsBytes(), bytes);
      },
    );
  }

  test(
    'transitive URL/label aliases and link-only history point to one survivor',
    () async {
      db.writeTxnSync(() {
        db.chapters.putSync(db.chapters.getSync(10)!..scanlator = 'A');
        for (final (id, url) in [(11, '/chapter/1'), (12, '/alias')]) {
          final chapter = Chapter(
            id: id,
            mangaId: 1,
            name: 'Chapter 1',
            url: url,
            scanlator: 'B',
            lastPageRead: '4',
          )..manga.value = db.mangas.getSync(1);
          db.chapters.putSync(chapter);
          chapter.manga.saveSync();
        }
        final history = History(
          id: 30,
          mangaId: 1,
          chapterId: null,
          itemType: ItemType.manga,
          date: '2000',
        )..chapter.value = db.chapters.getSync(12);
        db.historys.putSync(history);
        history.chapter.saveSync();
        final update = Update(
          id: 40,
          mangaId: 1,
          chapterName: 'Chapter 1',
          date: '2000',
        )..chapter.value = db.chapters.getSync(12);
        db.updates.putSync(update);
        update.chapter.saveSync();
      });
      final container = ProviderContainer(
        overrides: [
          getDetailProvider.overrideWith(
            (ref, args) async => MManga(
              name: 'Fixture',
              link: '/work',
              chapters: [
                MChapter(
                  name: 'Chapter 1 revised',
                  url: '/alias',
                  scanlator: 'B',
                ),
              ],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final refresh = updateMangaDetailProvider(
        mangaId: 1,
        isInit: false,
        showToast: false,
      );
      await container.read(refresh.future);
      await container.refresh(refresh.future);
      expect(db.chapters.countSync(), 1);
      expect(db.chapters.getSync(10)!.lastPageRead, '4');
      final history = db.historys.getSync(30)!;
      history.chapter.loadSync();
      expect((history.chapterId, history.chapter.value?.id), (10, 10));
      final update = db.updates.getSync(40)!;
      update.chapter.loadSync();
      expect(
        (update.chapterName, update.chapter.value?.id),
        ('Chapter 1 revised', 10),
      );
    },
  );

  for (final scheduled in [false, true]) {
    test(
      '${scheduled ? 'scheduled' : 'queued'} downloads defer cleanup until safe',
      () async {
        db.writeTxnSync(() {
          final duplicate = Chapter(
            id: 11,
            mangaId: 1,
            name: 'Chapter 1',
            url: '/alternate',
          )..manga.value = db.mangas.getSync(1);
          db.chapters.putSync(duplicate);
          duplicate.manga.saveSync();
          final record = Download(
            id: 11,
            succeeded: 35,
            failed: 0,
            total: 100,
            isDownload: false,
            isStartDownload: !scheduled,
          )..chapter.value = duplicate;
          db.downloads.putSync(record);
          record.chapter.saveSync();
        });
        if (scheduled) expect(scheduleDownload(11), true);
        final container = ProviderContainer(
          overrides: [
            getDetailProvider.overrideWith((ref, args) async => _catalog()),
          ],
        );
        addTearDown(container.dispose);
        final refresh = updateMangaDetailProvider(
          mangaId: 1,
          isInit: false,
          showToast: false,
        );
        await container.read(refresh.future);
        expect(db.chapters.getSync(10), isNotNull);
        expect(db.chapters.getSync(11), isNotNull);
        expect(db.downloads.getSync(11)!.succeeded, 35);
        unscheduleDownload(11);
        db.writeTxnSync(
          () => db.downloads.putSync(
            db.downloads.getSync(11)!..isStartDownload = false,
          ),
        );
        await container.refresh(refresh.future);
        expect(db.chapters.getSync(10), isNull);
        expect(db.chapters.getSync(11), isNotNull);
        expect(db.downloads.getSync(11)!.succeeded, 35);
      },
    );
  }

  test('distinct stored editions remain separately addressable with untouched files', () async {
    final a = await _archive(directory, 'Local A');
    final b = await _archive(directory, 'Local B');
    final bytesA = await a.readAsBytes(), bytesB = await b.readAsBytes();
    db.writeTxnSync(() {
      db.chapters.putSync(db.chapters.getSync(10)!..name = 'Local A');
      final duplicate = Chapter(
        id: 11,
        mangaId: 1,
        name: 'Local B',
        url: '/chapter/1',
      )..manga.value = db.mangas.getSync(1);
      db.chapters.putSync(duplicate);
      duplicate.manga.saveSync();
      for (final id in [10, 11]) {
        final record = Download(
          id: id,
          succeeded: 100,
          failed: 0,
          total: 100,
          isDownload: true,
          isStartDownload: false,
        )..chapter.value = db.chapters.getSync(id);
        db.downloads.putSync(record);
        record.chapter.saveSync();
      }
    });
    final container = ProviderContainer(
      overrides: [
        getDetailProvider.overrideWith((ref, args) async => _catalog()),
      ],
    );
    addTearDown(container.dispose);
    await container.read(
      updateMangaDetailProvider(
        mangaId: 1,
        isInit: false,
        showToast: false,
      ).future,
    );
    for (final id in [10, 11]) {
      final chapter = db.chapters.getSync(id)!;
      chapter.manga.loadSync();
      expect((await findDownloadedChapter(chapter))?.archive, isNotNull);
      expect(db.downloads.getSync(id)!.isDownload, true);
    }
    expect(await a.readAsBytes(), bytesA);
    expect(await b.readAsBytes(), bytesB);
  });

  test(
    'a failed transaction rolls back every reference transfer and deletion',
    () async {
      db.writeTxnSync(() {
        final duplicate = Chapter(
          id: 11,
          mangaId: 1,
          name: 'Chapter 1',
          url: '/alternate',
          isRead: true,
          isBookmarked: true,
          lastPageRead: '5',
        )..manga.value = db.mangas.getSync(1);
        db.chapters.putSync(duplicate);
        duplicate.manga.saveSync();
        final history = History(
          id: 30,
          mangaId: 1,
          chapterId: 11,
          itemType: ItemType.manga,
          date: '1000',
        )..chapter.value = duplicate;
        db.historys.putSync(history);
        history.chapter.saveSync();
      });
      await expectLater(
        chapterRepository.writeTransactionAsync(() async {
          await chapterRepository.consolidateDuplicatesAsync(
            await chapterRepository.getAllByMangaIds([1]),
            mangaName: 'Fixture',
            now: 5000,
            isScheduled: (_) => false,
          );
          throw StateError('fixture rollback');
        }),
        throwsStateError,
      );
      expect(db.chapters.countSync(), 2);
      expect(db.chapters.getSync(10)!.isBookmarked, false);
      expect(db.chapters.getSync(11)!.lastPageRead, '5');
      final history = db.historys.getSync(30)!;
      history.chapter.loadSync();
      expect((history.chapterId, history.chapter.value?.id), (11, 11));
    },
  );

  test(
    'a download arriving after the merge guard follows the committed survivor',
    () async {
      final stale = db.chapters.getSync(10)!;
      db.writeTxnSync(() {
        final duplicate = Chapter(
          id: 11,
          mangaId: 1,
          name: 'Chapter 1',
          url: '/alternate',
        )..manga.value = db.mangas.getSync(1);
        db.chapters.putSync(duplicate);
        duplicate.manga.saveSync();
        final record = Download(
          id: 11,
          succeeded: 100,
          failed: 0,
          total: 100,
          isDownload: true,
          isStartDownload: false,
        )..chapter.value = duplicate;
        db.downloads.putSync(record);
        record.chapter.saveSync();
      });
      final guarded = Completer<void>(), commit = Completer<void>();
      final aliases = <int, Chapter>{};
      final transaction = mangaRepository.writeTransactionAsync(() async {
        final consolidated = await chapterRepository.consolidateDuplicatesAsync(
          await chapterRepository.getAllByMangaIds([1]),
          mangaName: 'Fixture',
          now: 5000,
          isScheduled: isDownloadScheduled,
        );
        aliases.addAll(consolidated.canonicalById);
        guarded.complete();
        await commit.future; // Guard and mutations have run, but not committed.
      }, afterCommit: () => chapterRepository.publishAliases(aliases));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      Future<void>? download;
      try {
        await guarded.future;
        download = container.read(
          downloadChapterProvider(chapter: stale).future,
        );
        await Future<void>.delayed(Duration.zero);
        expect(isDownloadScheduled(10), false);
        commit.complete();
        await transaction;
        await download!.timeout(const Duration(seconds: 5));
        expect(db.chapters.getSync(10), isNull);
        expect(db.downloads.getSync(10), isNull);
        final record = db.downloads.getSync(11)!;
        record.chapter.loadSync();
        expect(record.isDownload, true);
        expect(record.chapter.value?.id, 11);
        expect(isDownloadScheduled(10), false);
      } finally {
        if (!commit.isCompleted) commit.complete();
        await transaction;
        await download?.timeout(const Duration(seconds: 5));
      }
    },
  );

  test(
    'an open reader keeps its ID until final progress and history are saved',
    () async {
      final openChapter = db.chapters.getSync(10)!;
      db.writeTxnSync(() {
        final duplicate = Chapter(
          id: 11,
          mangaId: 1,
          name: 'Chapter 1',
          url: '/alternate',
        )..manga.value = db.mangas.getSync(1);
        db.chapters.putSync(duplicate);
        duplicate.manga.saveSync();
        final download = Download(
          id: 11,
          succeeded: 100,
          failed: 0,
          total: 100,
          isDownload: true,
          isStartDownload: false,
        )..chapter.value = duplicate;
        db.downloads.putSync(download);
        download.chapter.saveSync();
      });
      final container = ProviderContainer(
        overrides: [
          getDetailProvider.overrideWith((ref, args) async => _catalog()),
        ],
      );
      final reader = container.read(
        readerControllerProvider(chapter: openChapter).notifier,
      );
      final refresh = updateMangaDetailProvider(
        mangaId: 1,
        isInit: false,
        showToast: false,
      );
      try {
        await container.read(refresh.future);
        expect(db.chapters.getSync(10), isNotNull);
        expect(db.chapters.getSync(11), isNotNull);
        reader.setPageIndex(7, true, List.filled(30, 'page'));
        await dbWriteQueue.run(() {});
        expect(db.chapters.getSync(10)!.lastPageRead, '8');
      } catch (_) {
        container.dispose();
        rethrow;
      }
      final next = ProviderContainer(
        overrides: [
          getDetailProvider.overrideWith((ref, args) async => _catalog()),
        ],
      );
      addTearDown(next.dispose);
      // A reader's dispose starts an async history save and closes its provider
      // without awaiting it. Put refresh right after that save.
      final entered = Completer<void>(), release = Completer<void>();
      final blocker = dbWriteQueue.run(() async {
        entered.complete();
        await release.future;
      });
      await entered.future;
      final historySave = reader.setHistoryUpdate();
      container.dispose();
      final duringClose = next.read(refresh.future);
      await Future<void>.delayed(Duration.zero);
      release.complete();
      await blocker;
      await duringClose;
      await historySave;
      await dbWriteQueue.run(() {});
      await next.refresh(refresh.future);
      expect(db.chapters.getSync(10), isNull);
      expect(db.chapters.getSync(11)!.lastPageRead, '8');
      expect(db.downloads.getSync(11)!.isDownload, true);
      final history = db.historys.where().findFirstSync()!;
      history.chapter.loadSync();
      expect((history.chapterId, history.chapter.value?.id), (11, 11));
    },
  );

  test('a chapter turned back to is not read by its end showing', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final reader = container.read(
      readerControllerProvider(chapter: db.chapters.getSync(10)!).notifier,
    )..onlyEndShown = true;
    Future<(bool?, String?)> shown(int page) async {
      reader.setPageIndex(page, true, List.filled(30, 'page'));
      await dbWriteQueue.run(() {});
      final stored = db.chapters.getSync(10)!;
      return (stored.isRead, stored.lastPageRead);
    }

    expect(await shown(29), (false, ''));
    reader.onlyEndShown = false;
    expect(await shown(28), (false, '29'));
    expect(await shown(29), (true, '1'));
  });

  test('the second novel reader finishing a chapter leaves no place for the '
      'other one to open at', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    db.writeTxnSync(
      () => db.chapters.putSync(
        db.chapters.getSync(10)!..position = '{"cfi":"epubcfi(/4/2)"}',
      ),
    );
    Future<(bool?, String?, String?)> read(double offset) async {
      container
          .read(
            novelReaderControllerProvider(chapter: db.chapters.getSync(10)!)
                .notifier,
          )
          .setChapterOffset(offset, 100, true);
      await dbWriteQueue.run(() {});
      final stored = db.chapters.getSync(10)!;
      return (stored.isRead, stored.lastPageRead, stored.position);
    }

    expect(await read(100), (true, '1', null));
    // Read again, left half way, then finished.
    container.invalidate(novelReaderControllerProvider);
    expect(await read(50), (true, '0.5', null));
    // The same place is not dated anew: another device may have read on.
    db.writeTxnSync(
      () => db.chapters.putSync(db.chapters.getSync(10)!..updatedAt = 5),
    );
    expect(await read(50), (true, '0.5', null));
    expect(db.chapters.getSync(10)!.updatedAt, 5);
    expect(await read(100), (true, '1', null));
  });

  for (final kind in ['manga', 'novel', 'anime']) {
    test(
      '$kind opening a stale chapter follows the survivor for history',
      () async {
        final stale = db.chapters.getSync(10)!;
        db.writeTxnSync(() {
          final duplicate = Chapter(
            id: 11,
            mangaId: 1,
            name: 'Chapter 1',
            url: '/alternate',
          )..manga.value = db.mangas.getSync(1);
          db.chapters.putSync(duplicate);
          duplicate.manga.saveSync();
          final download = Download(
            id: 11,
            succeeded: 100,
            failed: 0,
            total: 100,
            isDownload: true,
            isStartDownload: false,
          )..chapter.value = duplicate;
          db.downloads.putSync(download);
          download.chapter.saveSync();
        });
        final container = ProviderContainer(
          overrides: [
            getDetailProvider.overrideWith((ref, args) async => _catalog()),
          ],
        );
        addTearDown(container.dispose);
        await container.read(
          updateMangaDetailProvider(
            mangaId: 1,
            isInit: false,
            showToast: false,
          ).future,
        );
        expect(db.chapters.getSync(10), isNull);
        final ChapterControllerMixin controller = switch (kind) {
          'novel' => container.read(
            novelReaderControllerProvider(chapter: stale).notifier,
          ),
          'anime' => container.read(
            animeStreamControllerProvider(episode: stale).notifier,
          ),
          _ => container.read(
            readerControllerProvider(chapter: stale).notifier,
          ),
        };
        expect(controller.chapter.id, 11);
        await controller.setHistoryUpdate();
        expect(db.chapters.getSync(10), isNull);
        final history = db.historys.where().findFirstSync()!;
        history.chapter.loadSync();
        expect((history.chapterId, history.chapter.value?.id), (11, 11));
        expect(db.downloads.getSync(11)!.isDownload, true);
      },
    );
  }

  for (final markedB in [false, true]) {
    test(
      'unrecorded archives stay addressable (${markedB ? 'one marker' : 'no markers'})',
      () async {
        final a = await _archive(directory, 'Local A'),
            b = await _archive(directory, 'Local B');
        final bytesA = await a.readAsBytes(), bytesB = await b.readAsBytes();
        db.writeTxnSync(() {
          db.chapters.putSync(db.chapters.getSync(10)!..name = 'Local A');
          final other = Chapter(
            id: 11,
            mangaId: 1,
            name: 'Local B',
            url: '/chapter/1',
          )..manga.value = db.mangas.getSync(1);
          db.chapters.putSync(other);
          other.manga.saveSync();
          if (markedB) {
            final record = Download(
              id: 11,
              succeeded: 100,
              failed: 0,
              total: 100,
              isDownload: true,
              isStartDownload: false,
            )..chapter.value = other;
            db.downloads.putSync(record);
            record.chapter.saveSync();
          }
        });
        final container = ProviderContainer(
          overrides: [
            getDetailProvider.overrideWith((ref, args) async => _catalog()),
          ],
        );
        addTearDown(container.dispose);
        await container.read(
          updateMangaDetailProvider(
            mangaId: 1,
            isInit: false,
            showToast: false,
          ).future,
        );
        for (final id in [10, 11]) {
          final chapter = db.chapters.getSync(id)!;
          chapter.manga.loadSync();
          expect((await findDownloadedChapter(chapter))?.archive, isNotNull);
        }
        expect(await a.readAsBytes(), bytesA);
        expect(await b.readAsBytes(), bytesB);
      },
    );
  }

  test(
    'different raw archive names never collapse through a shared sanitized name',
    () async {
      final a = await _archive(directory, 'Chapter:1'),
          b = await _archive(directory, 'Chapter?1');
      final bytesA = await a.readAsBytes(), bytesB = await b.readAsBytes();
      db.writeTxnSync(() {
        db.chapters.putSync(db.chapters.getSync(10)!..name = 'Chapter:1');
        final other = Chapter(
          id: 11,
          mangaId: 1,
          name: 'Chapter?1',
          url: '/chapter/1',
        )..manga.value = db.mangas.getSync(1);
        db.chapters.putSync(other);
        other.manga.saveSync();
        for (final id in [10, 11]) {
          final record = Download(
            id: id,
            succeeded: 100,
            failed: 0,
            total: 100,
            isDownload: true,
            isStartDownload: false,
          )..chapter.value = db.chapters.getSync(id);
          db.downloads.putSync(record);
          record.chapter.saveSync();
        }
      });
      final container = ProviderContainer(
        overrides: [
          getDetailProvider.overrideWith((ref, args) async => _catalog()),
        ],
      );
      addTearDown(container.dispose);
      await container.read(
        updateMangaDetailProvider(
          mangaId: 1,
          isInit: false,
          showToast: false,
        ).future,
      );
      for (final id in [10, 11]) {
        final chapter = db.chapters.getSync(id)!;
        chapter.manga.loadSync();
        expect((await findDownloadedChapter(chapter))?.archive, isNotNull);
      }
      expect(await a.readAsBytes(), bytesA);
      expect(await b.readAsBytes(), bytesB);
    },
    skip: Platform.isWindows
        ? 'Raw colon/question-mark filenames cannot exist on Windows'
        : false,
  );

  for (final deleted in [false, true]) {
    test(
      'a pending refresh respects a ${deleted ? 'deleted' : 'rebound'} work',
      () async {
        final entered = Completer<void>();
        final response = Completer<MManga>();
        final container = ProviderContainer(
          overrides: [
            getDetailProvider.overrideWith((ref, args) {
              entered.complete();
              return response.future;
            }),
          ],
        );
        addTearDown(container.dispose);
        final refresh = container.read(
          updateMangaDetailProvider(
            mangaId: 1,
            isInit: false,
            showToast: false,
          ).future,
        );
        await entered.future;
        db.writeTxnSync(() {
          if (deleted) {
            db.mangas.deleteSync(1);
          } else {
            db.mangas.putSync(
              db.mangas.getSync(1)!
                ..link = '/replacement'
                ..sourceId = 2
                ..source = 'Other fixture',
            );
          }
        });
        response.complete(_catalog());
        await refresh;
        expect(db.chapters.countSync(), 1);
        expect(db.updates.countSync(), 0);
        if (deleted) {
          expect(db.mangas.getSync(1), isNull);
        } else {
          expect(db.mangas.getSync(1)!.link, '/replacement');
          expect(db.mangas.getSync(1)!.sourceId, 2);
        }
      },
    );
  }

  test('ordinary refresh still updates metadata without duplicating catalog entries', () async {
    final container = ProviderContainer(
      overrides: [
        getDetailProvider.overrideWith((ref, args) async => _catalog()),
      ],
    );
    addTearDown(container.dispose);
    final provider = updateMangaDetailProvider(
      mangaId: 1,
      isInit: false,
      showToast: false,
    );
    await container.read(provider.future);
    await container.refresh(provider.future);
    expect(db.mangas.getSync(1)!.name, 'Updated fixture');
    expect(db.chapters.countSync(), 2);
    expect(db.updates.countSync(), 1);
  });

  // Dated anew at every refresh, a row carried this device's marks and
  // categories over newer ones of another.
  test('what a site words anew at every visit is no edit to sync', () async {
    var visit = 0;
    final container = ProviderContainer(
      overrides: [
        getDetailProvider.overrideWith((ref, args) async {
          visit++;
          return MManga(
            name: 'Fixture',
            link: '/work',
            imageUrl: 'https://cdn$visit.example/cover.jpg?key=$visit',
            chapters: [
              MChapter(
                name: 'Chapter 1',
                url: '/chapter/1',
                dateUpload: '${visit * Duration.millisecondsPerDay}',
                thumbnailUrl: 'https://cdn$visit.example/1.jpg',
              ),
            ],
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    final provider = updateMangaDetailProvider(
      mangaId: 1,
      isInit: false,
      showToast: false,
    );
    await container.read(provider.future);
    db.writeTxnSync(() {
      db.mangas.putSync(db.mangas.getSync(1)!..updatedAt = 5);
      db.chapters.putSync(db.chapters.getSync(10)!..updatedAt = 5);
    });
    await container.refresh(provider.future);

    final title = db.mangas.getSync(1)!, chapter = db.chapters.getSync(10)!;
    expect((title.updatedAt, chapter.updatedAt), (5, 5));
    expect(title.imageUrl, contains('cdn2'));
    expect(
      (chapter.dateUpload, chapter.thumbnailUrl),
      ('${2 * Duration.millisecondsPerDay}', 'https://cdn2.example/1.jpg'),
    );
  });

  test(
    'a variety list renumbered around a new extra keeps every episode by url',
    () async {
      db.writeTxnSync(() {
        db.chapters.putSync(
          db.chapters.getSync(10)!
            ..name = '第1期'
            ..url = '/e/1'
            ..number = 1
            ..isRead = true,
        );
        final second = Chapter(
          id: 11,
          mangaId: 1,
          name: '第2期',
          url: '/e/2',
          number: 2,
        )..manga.value = db.mangas.getSync(1);
        db.chapters.putSync(second);
        second.manga.saveSync();
      });
      // Newest first, as sources list them; by their names, 第1期纯享 and 第1期 are
      // both episode 1.
      final container = ProviderContainer(
        overrides: [
          getDetailProvider.overrideWith(
            (ref, args) async => MManga(
              name: 'Fixture',
              link: '/work',
              chapters: [
                MChapter(name: '第2期', url: '/e/2', number: 3),
                MChapter(
                  name: '第1期纯享',
                  url: '/e/1x',
                  number: 2,
                  extra: true,
                  dateUpload: '1800000000000',
                ),
                MChapter(name: '第1期', url: '/e/1', number: 1),
              ],
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(
        updateMangaDetailProvider(
          mangaId: 1,
          isInit: false,
          showToast: false,
        ).future,
      );
      expect(db.chapters.countSync(), 3);
      final first = db.chapters.getSync(10)!;
      expect((first.url, first.number, first.isRead), ('/e/1', 1.0, true));
      final second = db.chapters.getSync(11)!;
      expect((second.url, second.number, second.isRead), ('/e/2', 3.0, false));
      final extra = db.chapters.filter().urlEqualTo('/e/1x').findFirstSync()!;
      expect(
        (extra.number, extra.isExtra, extra.isRead, extra.dateUpload),
        (2.0, true, false, '1800000000000'),
      );
      // An extra is new like its episodes, in Updates too.
      expect(db.updates.where().findAllSync().map((u) => u.chapterName), [
        '第1期纯享',
      ]);
    },
  );

  group('chapters with one number', () {
    Future<void> refresh(List<MChapter> chapters, [Object? ids]) async {
      final container = ProviderContainer(
        overrides: [
          getDetailProvider.overrideWith(
            (ref, args) async =>
                MManga.fromJson({'name': 'Fixture', 'trackerIds': ids})
                  ..link = '/work'
                  ..chapters = chapters,
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(
        updateMangaDetailProvider(
          mangaId: 1,
          isInit: false,
          showToast: false,
        ).future,
      );
    }

    void store(int id, String name, String url, {bool read = false}) =>
        db.writeTxnSync(() {
          final chapter = Chapter(
            id: id,
            mangaId: 1,
            name: name,
            url: url,
            isRead: read,
          )..manga.value = db.mangas.getSync(1);
          db.chapters.putSync(chapter);
          chapter.manga.saveSync();
        });

    /// Every stored chapter in story order, with a mark on the read ones.
    List<String> stored() => [
      for (final c
          in db.chapters.where().findAllSync()
            ..sort((a, b) => (a.place ?? -1).compareTo(b.place ?? -1)))
        '${c.id == 10 ? '10 ' : ''}${c.name}${c.isRead! ? ' ✓' : ''}',
    ];

    final story = [
      MChapter(name: 'Chapter 1: Starting Over', url: '/c/1'),
      MChapter(name: 'Chapter 2: The Request', url: '/c/2'),
      MChapter(name: 'Chapter 3: The End', url: '/c/3'),
      MChapter(name: 'After Story 1', url: '/s/1'),
      MChapter(name: 'After Story 2', url: '/s/2'),
      MChapter(name: 'Epilogue', url: '/s/3'),
    ];

    test('a load keeps the date the source gives for the next one', () async {
      final ahead = DateTime.now().add(const Duration(days: 5));
      final next = MChapter(
        name: 'Chapter 2',
        url: '/c/2',
        dateUpload: '${ahead.millisecondsSinceEpoch}',
      );
      await refresh([next]);
      expect(db.mangas.getSync(1)!.nextUpdate, ahead.millisecondsSinceEpoch);
      await refresh([MChapter(name: 'Chapter 1', url: '/c/1')]);
      expect(db.mangas.getSync(1)!.nextUpdate, isNull);
    });

    test("a load keeps the source's ids on trackers", () async {
      final chapters = [MChapter(name: 'Chapter 1', url: '/c/1')];
      await refresh(chapters, {'mal': 5, 'anilist': '7', 'elsewhere': 9});
      expect(db.mangas.getSync(1)!.idsOnTrackers, {1: 5, 2: 7});
      await refresh(chapters);
      expect(db.mangas.getSync(1)!.idsOnTrackers, {1: 5, 2: 7});
    });

    test('a novel keeps its first chapters beside its side stories', () async {
      // A library in which After Story 1 is kept as chapter 1.
      store(10, 'After Story 1', '/s/1', read: true);
      for (var refreshes = 0; refreshes < 2; refreshes++) {
        await refresh(story.reversed.toList());
        expect(stored(), [
          'Chapter 1: Starting Over',
          'Chapter 2: The Request',
          'Chapter 3: The End',
          '10 After Story 1 ✓',
          'After Story 2',
          'Epilogue',
        ]);
      }
      // A source that lists the first chapter first has the same story.
      await refresh(story);
      expect(stored().first, 'Chapter 1: Starting Over');
    });

    test('a chapter the source moved and renamed keeps its row', () async {
      store(10, 'Chapter 3', '/old/3', read: true);
      store(11, 'Epilogue', '/old/4', read: true);
      await refresh(story.reversed.toList());
      expect(stored(), [
        'Chapter 1: Starting Over',
        'Chapter 2: The Request',
        '10 Chapter 3: The End ✓',
        'After Story 1',
        'After Story 2',
        'Epilogue ✓',
      ]);
    });

    test('a row two chapters could be is given to neither', () async {
      store(10, 'Chapter 1', '/old/1', read: true);
      await refresh(story.reversed.toList());
      expect(stored(), hasLength(7));
      expect(stored().where((c) => c.contains('✓')), ['10 Chapter 1 ✓']);
    });

    test('a row listed twice is stored once', () async {
      await refresh([
        MChapter(name: 'Chapter 2', url: '/c/2b'),
        MChapter(name: 'Chapter 2', url: '/c/2'),
        MChapter(name: 'Chapter 1', url: '/chapter/1'),
      ]);
      expect(stored(), ['10 Chapter 1', 'Chapter 2']);
    });

    test('only a copy of a read chapter arrives read', () async {
      store(10, 'Chapter 1', '/chapter/1', read: true);
      await refresh([
        MChapter(name: 'Side Story 1', url: '/s/1'),
        MChapter(name: 'Chapter 1', url: '/b/1', scanlator: 'B'),
        MChapter(name: 'Chapter 1', url: '/chapter/1'),
      ]);
      expect(stored(), ['10 Chapter 1 ✓', 'Chapter 1 ✓', 'Side Story 1']);
    });
  });
}
