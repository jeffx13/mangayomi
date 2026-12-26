import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/generated/app_localizations_en.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup_format.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/test_db.dart';
import '../../../support/test_paths.dart';

class _NoRouterLocation extends RouterCurrentLocationState {
  @override
  String? build() => null;

  @override
  void refresh() {}
}

Future<(BuildContext, WidgetRef)> _pumpShell(WidgetTester tester) async {
  late BuildContext ctx;
  late WidgetRef widgetRef;
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null, // as the app has it
      overrides: [
        routerCurrentLocationStateProvider.overrideWith(_NoRouterLocation.new),
        localScanProvider.overrideWithValue(
          ({bool asked = false}) async => const [],
        ),
      ],
      child: MaterialApp(
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Consumer(
          builder: (context, ref, _) {
            ctx = context;
            widgetRef = ref;
            return const SizedBox();
          },
        ),
      ),
    ),
  );
  return (ctx, widgetRef);
}

Manga _manga({String name = 'Series', String link = '/series'}) => Manga(
  source: 'src',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: link,
  name: name,
  status: Status.unknown,
  description: '',
  sourceId: 1,
  favorite: true,
);

void main() {
  var backupIndex = 0;

  setUp(() async {
    await openTestDb();
    await isar.writeTxn(() async {
      await isar.settings.put(Settings());
    });
  });

  Future<void> mergeBackup(
    WidgetTester tester,
    WidgetRef ref,
    BuildContext ctx,
    Map<String, dynamic> payload, {
    Map<String, bool> categoryDecisions = const {},
  }) async {
    await tester.runAsync(() async {
      backupIndex++;
      final path = '${testFolder().path}/mangayomi_merge_$backupIndex.backup';
      final archive = Archive()
        ..addFile(
          ArchiveFile.string(
            'mangayomi_merge_$backupIndex.backup.db',
            jsonEncode(payload),
          ),
        );
      File(path).writeAsBytesSync(ZipEncoder().encode(archive));
      await ref.read(
        doRestoreProvider(
          path: path,
          context: ctx,
          merge: true,
          categoryDecisions: categoryDecisions,
        ).future,
      );
    });
    BotToast.cleanAll();
    await tester.pumpAndSettle();
  }

  testWidgets('a backup of an unknown version is refused in words', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);
    await mergeBackup(tester, ref, ctx, {'version': '3'});
    expect(tester.takeException(), AppLocalizationsEn().backup_unrecognized);
  });

  // An extension chosen in its place would have taken the book over.
  test('a local book has no missing source', () {
    final preview = previewMangayomiBackup({
      'manga': [
        _manga().toJson(),
        (_manga(name: 'Book', link: 'Books/Book')
              ..source = 'local'
              ..isLocalArchive = true)
            .toJson(),
      ],
    });
    expect(preview.unmatchedSourceNames.keys, ['src']);
    expect(preview.localBooks, 1);
  });

  // Not paired yet, all goes up at first, and an old backup dated today would
  // win over what was read elsewhere since.
  for (final syncs in [true, false]) {
    testWidgets(
      syncs
          ? 'what a backup brings in goes up with the next sync'
          : 'before pairing, what a backup brings in is as old as it says',
      (tester) async {
        isar.writeTxnSync(
          () => isar.syncPreferences.putSync(
            SyncPreference(
              syncId: 1,
              server: syncs ? SyncPreference.thisDeviceHost : null,
            ),
          ),
        );
        final (ctx, ref) = await _pumpShell(tester);
        final since = DateTime.now().millisecondsSinceEpoch;
        await mergeBackup(tester, ref, ctx, {
          'version': '2',
          'manga': [((_manga()..id = 5)..updatedAt = 1000).toJson()],
          'chapters': [
            (Chapter(
              mangaId: 5,
              name: 'Ch 1',
              url: '/c1',
              updatedAt: 1000,
            )..id = 6).toJson(),
          ],
          'words': [
            VocabularyWord(
              clientId: 7,
              word: 'quay',
              createdAt: 1000,
              updatedAt: 1000,
            ).toJson(),
          ],
        });
        final dates = [
          mangaRepository.getAll().single.updatedAt,
          chapterRepository.getAll().single.updatedAt,
          vocabularyRepository.getAll().single.updatedAt,
        ];
        expect(
          dates,
          everyElement(syncs ? greaterThanOrEqualTo(since) : equals(1000)),
        );
      },
    );
  }

  testWidgets('a copy opened for a title stands for it under its new id', (
    tester,
  ) async {
    isar.writeTxnSync(
      () => isar.mangas.putSync(_manga(name: 'Here', link: '/here')..id = 5),
    );
    final (ctx, ref) = await _pumpShell(tester);
    await mergeBackup(tester, ref, ctx, {
      'version': '2',
      'manga': [
        (_manga(name: 'Copy', link: '/copy')
              ..id = 2
              ..favorite = false
              ..standsFor = 5)
            .toJson(),
        (_manga()..id = 5).toJson(),
      ],
    });
    final byName = {for (final m in mangaRepository.getAll()) m.name: m};
    expect(byName['Copy']!.standsFor, byName['Series']!.id);
  });

  testWidgets("a word's later review stays through a restore", (tester) async {
    final (ctx, ref) = await _pumpShell(tester);
    VocabularyWord quay(
      int updatedAt, {
      int? reviewedAt,
      String meaning = '',
    }) =>
        VocabularyWord(
          clientId: 7,
          word: 'quay',
          meaning: meaning,
          createdAt: 1,
          updatedAt: updatedAt,
        )..setSchedule({
          'due': reviewedAt,
          'reviews': reviewedAt == null ? null : 1,
          'scheduledAt': reviewedAt,
        });
    Future<(String, int?, int?)> restore(Map<String, dynamic> word) async {
      await mergeBackup(tester, ref, ctx, {
        'version': '2',
        'words': [word],
      });
      final row = vocabularyRepository.getAll().single;
      return (row.meaning, row.due, row.reviews);
    }

    // A word brought in is stamped now: what is newer has to say a later time.
    final later = DateTime.now().millisecondsSinceEpoch + 100000;
    // Into an empty app, with its schedule.
    expect(await restore(quay(100, reviewedAt: 50).toJson()), ('', 50, 1));
    // A newer copy an older app made, which has no schedule.
    final plain = quay(later, meaning: 'wharf').toJson()
      ..removeWhere((key, _) => quay(0).progress.containsKey(key));
    expect(await restore(plain), ('wharf', 50, 1));
    // An older copy that was reviewed later.
    expect(await restore(quay(150, reviewedAt: 90).toJson()), ('wharf', 90, 1));
  });

  testWidgets(
    'merge restore maps existing chapters by URL, preserves archivePath, adds new chapters, and restores history',
    (tester) async {
      late int existingMangaId;
      late int existingChapterId;
      isar.writeTxnSync(() {
        final existingManga = _manga()..id = 10;
        existingMangaId = isar.mangas.putSync(existingManga);
        final existingChapter = Chapter(
          id: 20,
          mangaId: existingMangaId,
          name: 'Chapter 1',
          url: '/c1',
          isRead: false,
          lastPageRead: '',
          archivePath: '/local/c1.cbz',
          updatedAt: 1000,
        )..manga.value = existingManga;
        existingChapterId = isar.chapters.putSync(existingChapter);
        existingChapter.manga.saveSync();
      });

      final (ctx, ref) = await _pumpShell(tester);
      final backupManga = _manga()..id = 900;
      final backupCh1 = Chapter(
        id: 901,
        mangaId: 900,
        name: 'Chapter 1',
        url: '/c1',
        isRead: true,
        isBookmarked: true,
        lastPageRead: '12',
        archivePath: '/remote/other.cbz',
        updatedAt: 2000,
      );
      final backupCh2 = Chapter(
        id: 902,
        mangaId: 900,
        name: 'Chapter 2',
        url: '/c2',
        isRead: false,
        updatedAt: 2000,
      );
      final backupHistory = History(
        id: 950,
        mangaId: 900,
        chapterId: 901,
        itemType: ItemType.manga,
        date: '2000',
        updatedAt: 2000,
        readingTimeSeconds: 180,
      );

      await mergeBackup(tester, ref, ctx, {
        'version': '2',
        'manga': [backupManga.toJson()],
        'chapters': [backupCh1.toJson(), backupCh2.toJson()],
        'history': [backupHistory.toJson()],
      });

      expect(mangaRepository.getAll(), hasLength(1));
      final chapters = chapterRepository.getAllByMangaId(existingMangaId);
      expect(chapters, hasLength(2));

      final mergedCh1 = chapterRepository.findByIdSync(existingChapterId)!;
      expect(mergedCh1.archivePath, '/local/c1.cbz');
      expect(mergedCh1.isRead, isTrue);
      expect(mergedCh1.isBookmarked, isTrue);
      expect(mergedCh1.lastPageRead, '12');

      final addedCh2 = chapters.singleWhere((c) => c.url == '/c2');
      expect(addedCh2.mangaId, existingMangaId);

      final histories = historyRepository.getAllByMangaId(existingMangaId);
      expect(histories, hasLength(1));
      final restoredHistory = histories.single;
      expect(restoredHistory.chapterId, existingChapterId);
      restoredHistory.chapter.loadSync();
      expect(restoredHistory.chapter.value?.id, existingChapterId);
      expect(restoredHistory.readingTimeSeconds, 180);
    },
  );

  testWidgets(
    'merge restore matches URL-less chapters by name and scanlator without colliding on empty URLs',
    (tester) async {
      late int existingMangaId;
      late int ch1Id;
      late int ch2Id;
      isar.writeTxnSync(() {
        final manga = _manga(name: 'Local', link: '/local')..id = 10;
        existingMangaId = isar.mangas.putSync(manga);
        final ch1 = Chapter(
          id: 21,
          mangaId: existingMangaId,
          name: 'Ch 1',
          url: '',
          scanlator: 'Group A',
        )..manga.value = manga;
        final ch2 = Chapter(
          id: 22,
          mangaId: existingMangaId,
          name: 'Ch 2',
          url: '',
          scanlator: 'Group A',
        )..manga.value = manga;
        ch1Id = isar.chapters.putSync(ch1);
        ch1.manga.saveSync();
        ch2Id = isar.chapters.putSync(ch2);
        ch2.manga.saveSync();
      });

      final (ctx, ref) = await _pumpShell(tester);
      final backupManga = _manga(name: 'Local', link: '/local')..id = 500;
      final backupCh1 = Chapter(
        id: 501,
        mangaId: 500,
        name: 'Ch 1',
        url: null,
        scanlator: 'Group A',
      );
      final backupCh2 = Chapter(
        id: 502,
        mangaId: 500,
        name: 'Ch 2',
        url: '',
        scanlator: 'Group A',
      );
      final backupCh1AltScanlator = Chapter(
        id: 503,
        mangaId: 500,
        name: 'Ch 1',
        url: '',
        scanlator: 'Group B',
      );
      final backupHistory = History(
        id: 550,
        mangaId: 500,
        chapterId: 502,
        itemType: ItemType.manga,
        date: '3000',
        updatedAt: 3000,
      );

      await mergeBackup(tester, ref, ctx, {
        'version': '2',
        'manga': [backupManga.toJson()],
        'chapters': [
          backupCh1.toJson(),
          backupCh2.toJson(),
          backupCh1AltScanlator.toJson(),
        ],
        'history': [backupHistory.toJson()],
      });

      final chapters = chapterRepository.getAllByMangaId(existingMangaId);
      expect(chapters, hasLength(3));
      expect(chapters.map((c) => c.id), containsAll([ch1Id, ch2Id]));
      expect(
        chapters.where((c) => c.name == 'Ch 1' && c.scanlator == 'Group B'),
        hasLength(1),
      );

      final histories = historyRepository.getAllByMangaId(existingMangaId);
      expect(histories, hasLength(1));
      expect(histories.single.chapterId, ch2Id);
    },
  );

  testWidgets(
    'merge restore deduplicates history by newest timestamp, preserves max readingTimeSeconds, and is idempotent',
    (tester) async {
      late int existingMangaId;
      late int ch1Id;
      late int ch2Id;
      isar.writeTxnSync(() {
        final manga = _manga()..id = 10;
        existingMangaId = isar.mangas.putSync(manga);
        final ch1 = Chapter(
          id: 21,
          mangaId: existingMangaId,
          name: 'Ch 1',
          url: '/c1',
        )..manga.value = manga;
        final ch2 = Chapter(
          id: 22,
          mangaId: existingMangaId,
          name: 'Ch 2',
          url: '/c2',
        )..manga.value = manga;
        ch1Id = isar.chapters.putSync(ch1);
        ch1.manga.saveSync();
        ch2Id = isar.chapters.putSync(ch2);
        ch2.manga.saveSync();
        final existingHistory = History(
          id: 30,
          mangaId: existingMangaId,
          chapterId: ch1Id,
          itemType: ItemType.manga,
          date: '2000',
          updatedAt: 2000,
          readingTimeSeconds: 300,
        )..chapter.value = ch1;
        isar.historys.putSync(existingHistory);
        existingHistory.chapter.saveSync();
      });

      final (ctx, ref) = await _pumpShell(tester);
      final backupManga = _manga()..id = 700;
      final backupCh1 = Chapter(
        id: 701,
        mangaId: 700,
        name: 'Ch 1',
        url: '/c1',
      );
      final backupCh2 = Chapter(
        id: 702,
        mangaId: 700,
        name: 'Ch 2',
        url: '/c2',
      );

      // Older backup history does not overwrite newer local chapter/date,
      // while still retaining the larger readingTimeSeconds.
      await mergeBackup(tester, ref, ctx, {
        'version': '2',
        'manga': [backupManga.toJson()],
        'chapters': [backupCh1.toJson(), backupCh2.toJson()],
        'history': [
          History(
            id: 750,
            mangaId: 700,
            chapterId: 702,
            itemType: ItemType.manga,
            date: '1000',
            updatedAt: 1000,
            readingTimeSeconds: 500,
          ).toJson(),
        ],
      });

      var histories = historyRepository.getAllByMangaId(existingMangaId);
      expect(histories, hasLength(1));
      expect(histories.single.chapterId, ch1Id);
      expect(histories.single.date, '2000');
      expect(histories.single.readingTimeSeconds, 500);

      // Newer backup history updates chapter/date in place and keeps max time.
      final newerPayload = {
        'version': '2',
        'manga': [backupManga.toJson()],
        'chapters': [backupCh1.toJson(), backupCh2.toJson()],
        'history': [
          History(
            id: 751,
            mangaId: 700,
            chapterId: 702,
            itemType: ItemType.manga,
            date: '3000',
            updatedAt: 3000,
            readingTimeSeconds: 120,
          ).toJson(),
        ],
      };
      await mergeBackup(tester, ref, ctx, newerPayload);
      await mergeBackup(tester, ref, ctx, newerPayload);

      histories = historyRepository.getAllByMangaId(existingMangaId);
      expect(histories, hasLength(1));
      expect(histories.single.chapterId, ch2Id);
      expect(histories.single.date, '3000');
      expect(histories.single.updatedAt, greaterThan(3000));
      expect(histories.single.readingTimeSeconds, 500);
    },
  );

  testWidgets(
    'merge restore falls back to History.date when updatedAt is zero',
    (tester) async {
      late int existingMangaId;
      late int ch1Id;
      late int ch2Id;
      isar.writeTxnSync(() {
        final manga = _manga()..id = 10;
        existingMangaId = isar.mangas.putSync(manga);
        final ch1 = Chapter(
          id: 21,
          mangaId: existingMangaId,
          name: 'Ch 1',
          url: '/c1',
        )..manga.value = manga;
        final ch2 = Chapter(
          id: 22,
          mangaId: existingMangaId,
          name: 'Ch 2',
          url: '/c2',
        )..manga.value = manga;
        ch1Id = isar.chapters.putSync(ch1);
        ch1.manga.saveSync();
        ch2Id = isar.chapters.putSync(ch2);
        ch2.manga.saveSync();
        final existingHistory = History(
          id: 30,
          mangaId: existingMangaId,
          chapterId: ch1Id,
          itemType: ItemType.manga,
          date: '2000',
          updatedAt: 0,
        )..chapter.value = ch1;
        isar.historys.putSync(existingHistory);
        existingHistory.chapter.saveSync();
      });

      final (ctx, ref) = await _pumpShell(tester);
      final backupManga = _manga()..id = 710;
      final backupCh1 = Chapter(
        id: 711,
        mangaId: 710,
        name: 'Ch 1',
        url: '/c1',
      );
      final backupCh2 = Chapter(
        id: 712,
        mangaId: 710,
        name: 'Ch 2',
        url: '/c2',
      );

      await mergeBackup(tester, ref, ctx, {
        'version': '2',
        'manga': [backupManga.toJson()],
        'chapters': [backupCh1.toJson(), backupCh2.toJson()],
        'history': [
          History(
            id: 760,
            mangaId: 710,
            chapterId: 712,
            itemType: ItemType.manga,
            date: '3000',
            updatedAt: 0,
          ).toJson(),
        ],
      });

      final histories = historyRepository.getAllByMangaId(existingMangaId);
      expect(histories, hasLength(1));
      expect(histories.single.chapterId, ch2Id);
      expect(histories.single.date, '3000');
    },
  );

  testWidgets(
    'merge restore restores and deduplicates updates for existing manga',
    (tester) async {
      late int existingMangaId;
      isar.writeTxnSync(() {
        final manga = _manga()..id = 10;
        existingMangaId = isar.mangas.putSync(manga);
        final ch1 = Chapter(
          id: 21,
          mangaId: existingMangaId,
          name: 'Ch 1',
          url: '/c1',
        )..manga.value = manga;
        final ch2 = Chapter(
          id: 22,
          mangaId: existingMangaId,
          name: 'Ch 2',
          url: '/c2',
        )..manga.value = manga;
        isar.chapters.putAllSync([ch1, ch2]);
        ch1.manga.saveSync();
        ch2.manga.saveSync();

        final existingUpdate = Update(
          id: 40,
          mangaId: existingMangaId,
          chapterName: 'Ch 1',
          date: '1000',
          updatedAt: 1000,
        )..chapter.value = ch1;
        isar.updates.putSync(existingUpdate);
        existingUpdate.chapter.saveSync();
      });

      final (ctx, ref) = await _pumpShell(tester);
      final backupManga = _manga()..id = 800;
      final backupCh1 = Chapter(
        id: 801,
        mangaId: 800,
        name: 'Ch 1',
        url: '/c1',
      );
      final backupCh2 = Chapter(
        id: 802,
        mangaId: 800,
        name: 'Ch 2',
        url: '/c2',
      );
      final payload = {
        'version': '2',
        'manga': [backupManga.toJson()],
        'chapters': [backupCh1.toJson(), backupCh2.toJson()],
        'updates': [
          Update(
            id: 850,
            mangaId: 800,
            chapterName: 'Ch 1',
            date: '2000',
            updatedAt: 2000,
          ).toJson(),
          Update(
            id: 851,
            mangaId: 800,
            chapterName: 'Ch 2',
            date: '2000',
            updatedAt: 2000,
          ).toJson(),
          Update(
            id: 852,
            mangaId: 800,
            chapterName: null,
            date: '2000',
            updatedAt: 2000,
          ).toJson(),
        ],
      };

      await mergeBackup(tester, ref, ctx, payload);
      await mergeBackup(tester, ref, ctx, payload);

      final updates = updateRepository.getAllByMangaId(existingMangaId);
      expect(updates, hasLength(2));
      final ch1Update = updates.singleWhere((u) => u.chapterName == 'Ch 1');
      expect(ch1Update.date, '2000');
      expect(ch1Update.updatedAt, greaterThan(2000));
      final ch2Update = updates.singleWhere((u) => u.chapterName == 'Ch 2');
      ch2Update.chapter.loadSync();
      expect(ch2Update.chapter.value?.url, '/c2');
    },
  );

  testWidgets('merge restore takes a newer book position and keeps both '
      'devices\' highlights', (tester) async {
    BookAnnotation note(String id) =>
        BookAnnotation(id: id, cfi: 'epubcfi(/6/2)', created: 1, updated: 1);
    late int chapterId;
    isar.writeTxnSync(() {
      final manga = _manga()..id = 10;
      isar.mangas.putSync(manga);
      chapterId = isar.chapters.putSync(
        Chapter(mangaId: 10, name: 'Ch 1', url: '/c1', updatedAt: 1000)
          ..position = '{"cfi":"old"}'
          ..annotations = encodeAnnotations([note('mine')])
          ..manga.value = manga,
      );
    });

    final (ctx, ref) = await _pumpShell(tester);
    await mergeBackup(tester, ref, ctx, {
      'version': '2',
      'manga': [(_manga()..id = 900).toJson()],
      'chapters': [
        (Chapter(mangaId: 900, name: 'Ch 1', url: '/c1', updatedAt: 2000)
              ..position = '{"cfi":"new"}'
              ..annotations = encodeAnnotations([note('theirs')]))
            .toJson(),
      ],
    });

    final chapter = chapterRepository.findByIdSync(chapterId)!;
    expect(chapter.position, '{"cfi":"new"}');
    expect(decodeAnnotations(chapter.annotations).map((a) => a.id), [
      'mine',
      'theirs',
    ]);
  });

  testWidgets('merge restore leaves an unticked category alone, even one that '
      'exists here', (tester) async {
    isar.writeTxnSync(() {
      isar.categorys.putSync(
        Category(id: 5, name: 'Reading', forItemType: ItemType.manga),
      );
    });

    final (ctx, ref) = await _pumpShell(tester);
    await mergeBackup(
      tester,
      ref,
      ctx,
      {
        'version': '2',
        'categories': [
          Category(
            id: 70,
            name: 'Reading',
            forItemType: ItemType.manga,
          ).toJson(),
        ],
        'manga': [
          (_manga()
                ..id = 900
                ..categories = [70])
              .toJson(),
        ],
      },
      categoryDecisions: const {'Reading': false},
    );

    expect(mangaRepository.getAll().single.categories, isEmpty);
  });

  testWidgets('merge restore keeps a title outside the library out of it', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);
    await mergeBackup(tester, ref, ctx, {
      'version': '2',
      'manga': [
        (_manga()
              ..id = 900
              ..favorite = false)
            .toJson(),
      ],
    });

    expect(mangaRepository.getAll().single.favorite, isFalse);
  });
  Manga localBook(String link) => Manga(
    source: 'local',
    author: '',
    artist: '',
    genre: const [],
    imageUrl: '',
    lang: '',
    link: link,
    name: 'Series',
    status: Status.unknown,
    description: '',
    sourceId: null,
    isLocalArchive: true,
    itemType: ItemType.novel,
    favorite: true,
  );

  // Volumes of one title repeat their section ids, and the folder has
  // another name here than on the device that made the backup.
  testWidgets('merge restore matches a local volume by its file, whatever '
      'the folder is called', (tester) async {
    isar.writeTxnSync(() {
      final manga = localBook('Novels/Series')..id = 10;
      isar.mangas.putSync(manga);
      for (final n in [1, 2]) {
        isar.chapters.putSync(
          Chapter(
            mangaId: 10,
            name: 'Chapter 1',
            url: 'item1',
            archivePath: 'Novels/Series/Vol $n.epub',
            updatedAt: 1000,
          )..manga.value = manga,
        );
      }
    });

    final (ctx, ref) = await _pumpShell(tester);
    await mergeBackup(tester, ref, ctx, {
      'version': '2',
      'manga': [(localBook('Books/Series')..id = 900).toJson()],
      'chapters': [
        (Chapter(
          mangaId: 900,
          name: 'Chapter 1',
          url: 'item1',
          archivePath: 'Books/Series/Vol 2.epub',
          isRead: true,
          updatedAt: 2000,
        )).toJson(),
      ],
    });

    expect(mangaRepository.getAll(), hasLength(1));
    final read = {
      for (final c in chapterRepository.getAllByMangaId(10))
        c.archivePath: c.isRead,
    };
    expect(read, {
      'Novels/Series/Vol 1.epub': false,
      'Novels/Series/Vol 2.epub': true,
    });
  });

  testWidgets('merge restore does not bring back a title the user removed', (
    tester,
  ) async {
    isar.writeTxnSync(() {
      isar.mangas.putSync(
        _manga()
          ..id = 10
          ..favorite = false
          ..dateAdded = 500
          ..updatedAt = 5000,
      );
    });

    final (ctx, ref) = await _pumpShell(tester);
    await mergeBackup(tester, ref, ctx, {
      'version': '2',
      'manga': [
        (_manga()
              ..id = 900
              ..updatedAt = 1000)
            .toJson(),
      ],
    });

    expect(mangaRepository.getAll().single.favorite, isFalse);
  });

  testWidgets('merge restore adds a title only opened since the backup', (
    tester,
  ) async {
    isar.writeTxnSync(() {
      isar.mangas.putSync(
        _manga()
          ..id = 10
          ..favorite = false
          ..updatedAt = 5000,
      );
    });

    final (ctx, ref) = await _pumpShell(tester);
    await mergeBackup(tester, ref, ctx, {
      'version': '2',
      'manga': [
        (_manga()
              ..id = 900
              ..dateAdded = 700
              ..updatedAt = 1000)
            .toJson(),
      ],
    });

    final manga = mangaRepository.getAll().single;
    expect((manga.favorite, manga.dateAdded), (true, 700));
  });
}
