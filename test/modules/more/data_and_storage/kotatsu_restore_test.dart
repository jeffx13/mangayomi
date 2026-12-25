import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/sync_host/sync_host_providers.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/pump_until.dart';
import '../../../support/test_db.dart';
import '../../../support/test_paths.dart';

class _NoRouterLocation extends RouterCurrentLocationState {
  @override
  String? build() => null;

  @override
  void refresh() {}
}

Future<(BuildContext, WidgetRef)> _pumpShell(
  WidgetTester tester, {
  SyncEngine? host,
}) async {
  late BuildContext ctx;
  late WidgetRef widgetRef;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        routerCurrentLocationStateProvider.overrideWith(_NoRouterLocation.new),
        localScanProvider.overrideWithValue(
          ({bool asked = false}) async => const [],
        ),
        if (host != null)
          syncHostEngineProvider.overrideWith((ref) async => host),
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

/// A backup of one favorite manga, in one category.
String _writeBackup(Directory directory) {
  final path = '${directory.path}/of_a_fork_2026-11-27.zip';
  final archive = Archive()
    ..addFile(
      ArchiveFile.string(
        'history',
        jsonEncode([
          {'manga_id': 9001, 'updated_at': 1710000000000},
        ]),
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'categories',
        jsonEncode([
          {'category_id': 42, 'title': 'Reading', 'sort_key': 1},
        ]),
      ),
    )
    ..addFile(
      ArchiveFile.string(
        'favourites',
        jsonEncode([
          {
            'manga_id': 9001,
            'category_id': 42,
            'created_at': 1700000000000,
            'manga': {
              'id': 9001,
              'title': 'Kotatsu Alpha',
              'url': '/kotatsu-alpha',
              'source': 'MANGADEX',
              'author': 'Author A',
              'cover_url': 'https://example.com/cover.jpg',
              'state': 'FINISHED',
              'tags': [
                {'title': 'Action'},
              ],
            },
          },
        ]),
      ),
    );
  File(path).writeAsBytesSync(ZipEncoder().encode(archive));
  return path;
}

void main() {
  late Directory directory;

  setUp(() async {
    directory = testFolder();
    await openTestDb();
    await isar.writeTxn(() async {
      await isar.settings.put(Settings());
    });
  });

  testWidgets(
    'Kotatsu restore replaces the manga and keeps trackers and other kinds',
    (tester) async {
      isar.writeTxnSync(() {
        isar.mangas.putSync(
          Manga(
            id: 11,
            source: 'OldSrc',
            author: '',
            artist: '',
            genre: const [],
            imageUrl: '',
            lang: 'en',
            link: '/show',
            name: 'Old Anime',
            status: Status.unknown,
            description: '',
            sourceId: 1,
            itemType: ItemType.anime,
            favorite: true,
          ),
        );
        isar.chapters.putSync(Chapter(id: 21, mangaId: 11, name: 'Ep 1'));

        isar.trackPreferences.putAllSync([
          TrackPreference(
            syncId: 2,
            username: '12345',
            displayName: 'AniListUser',
            oAuth: 'secret-oauth-token',
            prefs: '{"scoreFormat":"POINT_10"}',
          ),
          TrackPreference(syncId: -1),
        ]);

        final oldCategory = Category(
          id: 5,
          name: 'Old Category',
          forItemType: ItemType.manga,
        );
        isar.categorys.putSync(oldCategory);

        final oldManga = Manga(
          id: 10,
          source: 'OldSrc',
          author: '',
          artist: '',
          genre: const [],
          imageUrl: '',
          lang: 'en',
          link: '/old',
          name: 'Old Manga',
          status: Status.unknown,
          description: '',
          sourceId: 1,
          favorite: true,
        );
        isar.mangas.putSync(oldManga);

        final oldChapter = Chapter(
          id: 20,
          mangaId: 10,
          name: 'Old Ch 1',
          url: '/old-ch1',
        )..manga.value = oldManga;
        isar.chapters.putSync(oldChapter);
        oldChapter.manga.saveSync();

        isar.downloads.putSync(
          Download(
            id: 20,
            succeeded: 1,
            failed: 0,
            total: 1,
            isDownload: true,
            isStartDownload: false,
          )..chapter.value = oldChapter,
        );
        isar.historys.putSync(
          History(
            id: 30,
            mangaId: 10,
            chapterId: 20,
            itemType: ItemType.manga,
            date: '1000',
          )..chapter.value = oldChapter,
        );
        isar.updates.putSync(
          Update(id: 40, mangaId: 10, chapterName: 'Old Ch 1', date: '1000')
            ..chapter.value = oldChapter,
        );
        isar.tracks.putSync(
          Track(
            id: 50,
            mangaId: 10,
            syncId: 2,
            mediaId: 999,
            status: TrackStatus.reading,
          ),
        );
      });

      final (ctx, ref) = await _pumpShell(tester);
      await tester.runAsync(() async {
        final path = _writeBackup(directory);
        await ref.read(
          doRestoreProvider(path: path, context: ctx, merge: false).future,
        );
      });
      BotToast.cleanAll();
      await tester.pumpAndSettle();

      final prefs = trackRepository.getAllPreferences();
      expect(prefs, hasLength(2));
      final anilistPref = trackRepository.getPreferenceById(2)!;
      expect(anilistPref.oAuth, 'secret-oauth-token');
      expect(anilistPref.displayName, 'AniListUser');
      expect(trackRepository.getPreferenceById(-1), isNotNull);

      final categories = categoryRepository.getAll();
      expect(categories.map((c) => c.name), ['Reading']);
      final mangas = {for (final m in mangaRepository.getAll()) m.name: m};
      expect(mangas.keys, unorderedEquals(['Kotatsu Alpha', 'Old Anime']));
      expect(mangas['Kotatsu Alpha']!.categories, [categories.single.id]);
      expect(mangas['Kotatsu Alpha']!.status, Status.completed);
      expect(
        mangas['Kotatsu Alpha']!.imageUrl,
        'https://example.com/cover.jpg',
      );
      expect(mangas['Kotatsu Alpha']!.dateAdded, 1700000000000);
      expect(mangas['Kotatsu Alpha']!.lastRead, 1710000000000);

      expect(chapterRepository.getAll().map((c) => c.id), [21]);
      expect(downloadRepository.getAll(), isEmpty);
      expect(historyRepository.getAll(), isEmpty);
      expect(updateRepository.getAll(), isEmpty);
      expect(trackRepository.getAll(), isEmpty);
    },
  );

  testWidgets('the upload after a Kotatsu restore leaves what it did not '
      'replace to the newer copy', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});
    final host = SyncEngine(MemorySyncStore());
    isar.writeTxnSync(() {
      isar.syncPreferences.putSync(
        SyncPreference(
          syncId: 1,
          server: SyncPreference.thisDeviceHost,
          syncOn: true,
        ),
      );
      isar.mangas.putSync(
        Manga(
          id: 11,
          source: 'Src',
          author: '',
          artist: '',
          genre: const [],
          imageUrl: '',
          lang: 'en',
          link: '/show',
          name: 'Anime',
          status: Status.unknown,
          description: '',
          sourceId: 1,
          itemType: ItemType.anime,
          favorite: true,
          updatedAt: 1,
        ),
      );
      isar.chapters.putSync(
        Chapter(
          id: 21,
          mangaId: 11,
          name: 'Ep 1',
          url: '/e1',
          isRead: true,
          updatedAt: 1,
        ),
      );
    });
    final (ctx, ref) = await _pumpShell(tester, host: host);
    bool watched() =>
        ((host.handle({})['chapters'] as List).single as Map)['isRead'] as bool;

    await tester.runAsync(() async {
      await ref
          .read(syncServerProvider(syncId: 1).notifier)
          .startSync(null, true);
      // This device is behind the host: what it holds of the anime is old.
      isar.writeTxnSync(
        () => isar.chapters.putSync(
          isar.chapters.getSync(21)!
            ..isRead = false
            ..updatedAt = 1,
        ),
      );
      final path = _writeBackup(directory);
      await ref.read(
        doRestoreProvider(
          path: path,
          context: ctx,
          syncAfterRestore: true,
        ).future,
      );
      await waitUntil(
        () => !ref.read(restoreSyncGuardProvider),
        what: 'the upload to end',
      );
    });
    BotToast.cleanAll();
    await tester.pumpAndSettle();

    expect([
      for (final m in host.handle({})['manga'] as List) (m as Map)['name'],
    ], contains('Kotatsu Alpha'));
    expect(watched(), isTrue);
  });
}
