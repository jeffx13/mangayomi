import 'dart:io';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:fixnum/fixnum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/backup_password_fallback.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/tracker_library_cache.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupManga.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupMihon.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupSource.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/modules/more/settings/general/providers/doh_provider_notifier.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';

Manga _manga(String name) => Manga(
  source: 'src',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: '/$name',
  name: name,
  status: Status.unknown,
  description: '',
  sourceId: 1,
  favorite: true,
);

/// The real one subscribes to the app's router, which these tests don't
/// build; restore only asks it to refresh.
class _NoRouterLocation extends RouterCurrentLocationState {
  @override
  String? build() => null;

  @override
  void refresh() {}
}

Iterable<String?> _library() => mangaRepository.getAll().map((m) => m.name);

/// How often a restore had the local folders scanned.
var _scans = 0;

/// Pumps an app shell and hands back the context and ref doRestore needs,
/// as the restore screens pass them.
Future<(BuildContext, WidgetRef)> _pumpShell(WidgetTester tester) async {
  late BuildContext ctx;
  late WidgetRef widgetRef;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routerCurrentLocationStateProvider.overrideWith(_NoRouterLocation.new),
        localScanProvider.overrideWithValue(({bool asked = false}) async {
          _scans++;
          return const [];
        }),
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

void main() {
  late Directory directory;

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
    directory = Directory.systemTemp.createTempSync('restore_replace');
    isar = await Isar.open(
      [
        MangaSchema,
        ChangedPartSchema,
        ChapterSchema,
        CategorySchema,
        CustomButtonSchema,
        UpdateSchema,
        HistorySchema,
        DownloadSchema,
        SourceSchema,
        SettingsSchema,
        TrackPreferenceSchema,
        TrackSchema,
        SyncPreferenceSchema,
        SourcePreferenceSchema,
        SourcePreferenceStringValueSchema,
        BackupPasswordFallbackSchema,
        TrackerLibraryCacheSchema,
        VocabularyWordSchema,
      ],
      directory: directory.path,
      name: 'restore_replace_${directory.path.hashCode}',
    );
    await isar.writeTxn(() async {
      await isar.settings.put(Settings());
      await isar.mangas.put(_manga('Old'));
    });
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  testWidgets(
    'local archive backup restores parents, links and reading state',
    (tester) async {
      final (ctx, ref) = await _pumpShell(tester);
      await tester.runAsync(() async {
        final localFile = File('${directory.path}/fixture.cbz');
        final originalBytes = ZipEncoder().encode(
          Archive()
            ..addFile(ArchiveFile('fixture.txt', 4, [116, 101, 115, 116])),
        );
        await localFile.writeAsBytes(originalBytes);
        await isar.writeTxn(() async {
          await isar.mangas.clear();
          final local = _manga('Local fixture')
            ..id = 10
            ..source = 'archive'
            ..isLocalArchive = true
            ..link = localFile.path;
          await isar.mangas.putAll([
            local,
            _manga('Online fixture')..id = 11,
            _manga('Unfavorited local fixture')
              ..id = 12
              ..isLocalArchive = true
              ..favorite = false,
          ]);
          final chapter = Chapter(
            id: 20,
            mangaId: 10,
            name: 'Chapter 1',
            url: localFile.path,
            isRead: true,
            isBookmarked: true,
            lastPageRead: '7',
          )..manga.value = local;
          await isar.chapters.put(chapter);
          await chapter.manga.save();
          final history = History(
            id: 30,
            mangaId: 10,
            chapterId: 20,
            itemType: ItemType.manga,
            date: '1000',
          )..chapter.value = chapter;
          await isar.historys.put(history);
          await history.chapter.save();
          final download = Download(
            id: 20,
            succeeded: 1,
            failed: 0,
            total: 1,
            isDownload: true,
            isStartDownload: false,
          )..chapter.value = chapter;
          await isar.downloads.put(download);
          await download.chapter.save();
          await isar.settings.put(Settings());
        });
        final path = await writeMangayomiBackupZip(
          list: const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
          directory: directory.path,
          encrypt: false,
        );
        final archive = ZipDecoder().decodeBytes(
          await File(path).readAsBytes(),
        );
        final data = jsonDecode(
          utf8.decode(archive.files.single.content as List<int>),
        ) as Map<String, dynamic>;
        expect(
          (data['manga'] as List).map((m) => m['id']),
          unorderedEquals([10, 11]),
        );

        // Restore through the real replace entry point, not a fixture-only decoder.
        await isar.writeTxn(() async {
          await isar.mangas.clear();
          await isar.mangas.put(_manga('Unrelated fixture'));
        });
        await ref.read(
          doRestoreProvider(path: path, context: ctx, merge: false).future,
        );
        expect(
          _library(),
          unorderedEquals(['Local fixture', 'Online fixture']),
        );
        final local = isar.mangas.getSync(10)!;
        expect(local.isLocalArchive, true);
        expect(local.link, localFile.path);
        final chapter = isar.chapters.getSync(20)!;
        chapter.manga.loadSync();
        expect(chapter.manga.value?.id, 10);
        expect(chapter.isRead, true);
        expect(chapter.isBookmarked, true);
        expect(chapter.lastPageRead, '7');
        final history = isar.historys.getSync(30)!;
        history.chapter.loadSync();
        expect(history.chapter.value?.id, 20);
        final download = isar.downloads.getSync(20)!;
        download.chapter.loadSync();
        expect(download.chapter.value?.id, 20);
        expect(download.isDownload, true);
        expect(await localFile.readAsBytes(), originalBytes);
      });
    },
  );

  testWidgets('replace with a mangayomi backup swaps the library and scans the '
      'local folders', (tester) async {
    final (ctx, ref) = await _pumpShell(tester);
    _scans = 0;

    await tester.runAsync(() async {
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.mangas.put(_manga('New'));
      });
      final path = await writeMangayomiBackupZip(
        list: const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
        directory: directory.path,
        encrypt: false,
      );
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.mangas.put(_manga('Old'));
      });

      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect(_library(), ['New']);
    expect(_scans, 1);
  });

  testWidgets("a backup's connection settings count at once", (tester) async {
    final (ctx, ref) = await _pumpShell(tester);
    // As a running download and the settings screen hold them.
    final wifi = ref.listenManual(onlyOnWifiStateProvider, (_, _) {});
    final dns = ref.listenManual(doHProviderStateProvider, (_, _) {});
    expect((wifi.read(), dns.read().enabled), (false, false));

    await tester.runAsync(() async {
      await isar.writeTxn(
        () => isar.settings.put(
          Settings()
            ..downloadOnlyOnWifi = true
            ..doHEnabled = true,
        ),
      );
      final path = await writeMangayomiBackupZip(
        list: const [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
        directory: directory.path,
        encrypt: false,
      );
      await isar.writeTxn(() => isar.settings.put(Settings()));

      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect((wifi.read(), dns.read().enabled), (true, true));
  });

  testWidgets('saved words come back once, whichever way they are restored', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      await isar.writeTxn(() async {
        await isar.vocabularyWords.put(
          VocabularyWord(
            clientId: 7,
            word: 'walk',
            sentence: 'We walk.',
            updatedAt: 5,
          ),
        );
      });
      final path = await writeMangayomiBackupZip(
        list: const [11],
        directory: directory.path,
        encrypt: false,
      );
      await isar.writeTxn(() async {
        await isar.vocabularyWords.clear();
        await isar.vocabularyWords.put(
          VocabularyWord(word: 'new', sentence: 'A new word.', clientId: 8),
        );
      });

      for (final merge in [false, true]) {
        await ref.read(
          doRestoreProvider(path: path, context: ctx, merge: merge).future,
        );
      }
    });

    expect(
      isar.vocabularyWords.where().findAllSync().map((w) => w.word),
      unorderedEquals(['walk', 'new']),
    );
  });

  // Replace used to clear the library before looking at what the backup held.
  testWidgets('a backup made without the library leaves it in place', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.mangas.put(_manga('Old'));
      });
      final path = await writeMangayomiBackupZip(
        list: const [1],
        directory: directory.path,
        encrypt: false,
      );

      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect(_library(), ['Old']);
  });

  // Replacing the library cleared the chapters and history too, and a backup
  // without them put none back: every read mark and history row was lost.
  testWidgets(
    'a backup of the library alone keeps its read marks and history',
    (tester) async {
      final (ctx, ref) = await _pumpShell(tester);

      await tester.runAsync(() async {
        await isar.writeTxn(() async {
          final manga = await isar.mangas.where().findFirst();
          final chapter = Chapter(
            mangaId: manga!.id,
            name: 'Chapter 1',
            url: '/old/1',
            isRead: true,
          );
          await isar.chapters.put(chapter);
          await isar.historys.put(
            History(
              itemType: ItemType.manga,
              chapterId: chapter.id,
              mangaId: manga.id,
              date: '1',
            ),
          );
        });
        final path = await writeMangayomiBackupZip(
          list: const [0],
          directory: directory.path,
          encrypt: false,
        );

        await ref.read(
          doRestoreProvider(path: path, context: ctx, merge: false).future,
        );
      });

      expect(_library(), ['Old']);
      expect(isar.chapters.where().findAllSync().single.isRead, isTrue);
      expect(isar.historys.countSync(), 1);
    },
  );

  // The restored titles keep their backup ids. Rows the backup lacks that
  // were tied to the ids of other titles would have shown under them.
  testWidgets(
    'a backup of the library alone drops rows of titles it replaces',
    (tester) async {
      final (ctx, ref) = await _pumpShell(tester);

      await tester.runAsync(() async {
        await isar.writeTxn(() async {
          await isar.mangas.clear();
          await isar.mangas.putAll([
            _manga('New')..id = 1,
            _manga('Same')..id = 2,
          ]);
        });
        final path = await writeMangayomiBackupZip(
          list: const [0],
          directory: directory.path,
          encrypt: false,
        );
        await isar.writeTxn(() async {
          await isar.mangas.clear();
          await isar.mangas.putAll([
            _manga('Other')..id = 1,
            _manga('Same')..id = 2,
          ]);
          await isar.chapters.putAll([
            Chapter(id: 10, mangaId: 1, name: 'Other 1', isRead: true),
            Chapter(id: 11, mangaId: 2, name: 'Same 1', isRead: true),
          ]);
          await isar.historys.putAll([
            History(
              id: 20,
              itemType: ItemType.manga,
              chapterId: 10,
              mangaId: 1,
              date: '1',
            ),
            History(
              id: 21,
              itemType: ItemType.manga,
              chapterId: 11,
              mangaId: 2,
              date: '1',
            ),
          ]);
          await isar.tracks.put(
            Track(mangaId: 1, syncId: 1, status: TrackStatus.reading),
          );
        });
        await ref.read(
          doRestoreProvider(path: path, context: ctx, merge: false).future,
        );
      });

      expect(_library(), unorderedEquals(['New', 'Same']));
      expect(isar.chapters.where().findAllSync().map((c) => c.id), [11]);
      expect(isar.historys.where().findAllSync().map((h) => h.id), [21]);
      expect(isar.tracks.countSync(), 0);
    },
  );

  testWidgets('replace binds a title to the source the user picked', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.mangas.put(_manga('New')..source = 'Gone');
        await isar.sources.put(Source(id: 77, name: 'Chosen', isAdded: true));
      });
      final path = await writeMangayomiBackupZip(
        list: const [0],
        directory: directory.path,
        encrypt: false,
      );

      await ref.read(
        doRestoreProvider(
          path: path,
          context: ctx,
          merge: false,
          sourceDecisions: const {'Gone': 77},
        ).future,
      );
    });

    final restored = mangaRepository.getAll().single;
    expect(restored.sourceId, 77);
    expect(restored.source, 'Chosen');
  });

  testWidgets('replace with a Mihon backup swaps the library and keeps the '
      'tracker logins, which it never holds', (tester) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      await isar.writeTxn(
        () => isar.trackPreferences.put(TrackPreference(syncId: 1)),
      );
      final backup = BackupMihon(
        backupManga: [
          BackupManga()
            ..source = Int64(7)
            ..url = '/new'
            ..title = 'New'
            ..favorite = true,
        ],
        backupSources: [
          BackupSource()
            ..sourceId = Int64(7)
            ..name = 'Src',
        ],
      );
      final path = '${directory.path}/mihon_test.tachibk';
      File(path)
          .writeAsBytesSync(GZipEncoder().encodeBytes(backup.writeToBuffer()));

      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect(_library(), ['New']);
    expect(isar.trackPreferences.countSync(), 1);
  });

  testWidgets('a restore that fails says so, and keeps the library', (
    tester,
  ) async {
    // The restore flows announce success once doRestore returns. A failure
    // it swallowed used to be followed by "Replaced your library with N
    // series" while nothing had changed.
    final (ctx, ref) = await _pumpShell(tester);

    final error = await tester.runAsync(() async {
      final path = '${directory.path}/mangayomi_broken.backup';
      final archive = Archive()
        ..addFile(
          ArchiveFile.string(
            'mangayomi_broken.backup.db',
            '{"version": "99", "manga": []}',
          ),
        );
      File(path).writeAsBytesSync(ZipEncoder().encode(archive));
      try {
        await ref.read(
          doRestoreProvider(path: path, context: ctx, merge: false).future,
        );
        return null;
      } catch (e) {
        return e;
      }
    });

    expect(error, isNotNull);
    expect(_library(), ['Old']);
  });
}
