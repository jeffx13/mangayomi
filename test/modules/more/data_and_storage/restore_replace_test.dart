import 'dart:io';
import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:fixnum/fixnum.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/lnreader/preferences.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/reading_day.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupManga.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupMihon.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/proto/BackupSource.pb.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/restore.dart';
import 'package:mangayomi/modules/settings/general/providers/doh_provider_notifier.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/providers/downloads_state_provider.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/utils/platform_utils.dart';

import '../../../support/test_db.dart';
import '../../../support/test_paths.dart';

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

/// The backup at [path] with only [sections], as older apps wrote one with
/// the others unticked.
String _only(String path, List<String> sections) {
  final entry = ZipDecoder()
      .decodeBytes(File(path).readAsBytesSync())
      .files
      .single;
  final data = jsonDecode(
    utf8.decode(entry.content as List<int>),
  ) as Map<String, dynamic>;
  data.removeWhere((key, _) => key != 'version' && !sections.contains(key));
  File(path).writeAsBytesSync(
    ZipEncoder().encode(
      Archive()..addFile(ArchiveFile.string(entry.name, jsonEncode(data))),
    ),
  );
  return path;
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

  setUp(() async {
    directory = testFolder();
    await openTestDb();
    await isar.writeTxn(() async {
      await isar.settings.put(Settings());
      await isar.mangas.put(_manga('Old'));
    });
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

  testWidgets("a title's player choices do not go to the one that takes its "
      'number', (tester) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.mangas.putAll([
          _manga('Theirs')..id = 5,
          _manga('Both')..id = 6,
        ]);
      });
      final path = await writeMangayomiBackupZip(
        directory: directory.path,
        encrypt: false,
      );
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.mangas.putAll([
          _manga('Mine')..id = 5,
          _manga('Both')..id = 6,
        ]);
      });
      await SeriesPicks.load(File('${directory.path}/series_picks.json'));
      SeriesPicks.of(5).speed = 2;
      SeriesPicks.of(6).speed = 1.5;

      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect((SeriesPicks.of(5).speed, SeriesPicks.of(6).speed), (null, 1.5));
  });

  testWidgets("a merge gives a title's choices to the same title here", (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      await SeriesPicks.load(File('${directory.path}/picks_there.json'));
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.mangas.put(_manga('Both')..id = 5);
      });
      SeriesPicks.of(5).speed = 2;
      final path = await writeMangayomiBackupZip(
        directory: directory.path,
        encrypt: false,
      );
      await SeriesPicks.flush();
      await SeriesPicks.load(File('${directory.path}/picks_here.json'));
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.mangas.put(_manga('Both')..id = 9);
      });

      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: true).future,
      );
      await SeriesPicks.flush();
    });

    expect((SeriesPicks.of(9).speed, SeriesPicks.of(5).speed), (2, null));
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

  testWidgets('a restore brings the lookup setup, not the look of the page', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);
    final options = ref.listenManual(bookReaderOptionsProvider, (_, _) {});
    Settings page(void Function(BookReaderOptions o) change) {
      final options = BookReaderOptions();
      change(options);
      return Settings()..bookReaderOptions = jsonEncode(options.toJson());
    }

    await tester.runAsync(() async {
      // A backup from before the setup was kept apart.
      await isar.writeTxn(
        () => isar.settings.put(
          page(
            (o) => o
              ..translator = 'deepl'
              ..fontSize = 30,
          ),
        ),
      );
      final path = await writeMangayomiBackupZip(
        directory: directory.path,
        encrypt: false,
      );
      await isar.writeTxn(
        () => isar.settings.put(page((o) => o.fontSize = 12)),
      );

      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect((options.read().translator, options.read().fontSize), ('deepl', 12));
  });

  testWidgets('after a new install a restore brings what was set up on the '
      'device; what is set there already stays', (tester) async {
    final (ctx, ref) = await _pumpShell(tester);
    addTearDown(() => debugPlatformOverride = null);
    (double?, int?, String?) here() {
      final settings = settingsRepository.current;
      return (
        settings.appUiScale,
        settings.backupFrequency,
        settings.downloadLocation,
      );
    }

    await tester.runAsync(() async {
      Future<String> backUp({bool safetyCopy = false}) =>
          writeMangayomiBackupZip(
            directory: directory.path,
            encrypt: false,
            safetyCopy: safetyCopy,
          );
      Future<void> restore(String path) =>
          ref.read(doRestoreProvider(path: path, context: ctx).future);

      await isar.writeTxn(
        () => isar.settings.put(
          Settings()
            ..appUiScale = 1.2
            ..backupFrequency = 3
            ..downloadLocation = '/before',
        ),
      );
      final path = await backUp();
      debugPlatformOverride = TargetPlatform.iOS;
      final phones = await backUp();
      debugPlatformOverride = null;

      await isar.writeTxn(
        () => isar.settings.put(Settings()..backupFrequency = 1),
      );
      final before = await backUp(safetyCopy: true);
      await restore(phones);
      expect(here(), (1.0, 1, ''), reason: 'from another kind of device');
      await restore(path);
      expect(here(), (1.2, 1, ''));
      await restore(before);
      expect(here(), (1.0, 1, ''), reason: 'the copy takes it back');
    });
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
      final path = _only(
        await writeMangayomiBackupZip(
          directory: directory.path,
          encrypt: false,
        ),
        ['words'],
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

  testWidgets('restored days are sent on by a device that syncs', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      await isar.writeTxn(() async {
        await isar.syncPreferences.put(
          SyncPreference(syncId: 1, server: SyncPreference.thisDeviceHost),
        );
        await isar.readingDays.put(
          ReadingDay(clientId: 7, day: 20260101, seconds: 60, updatedAt: 5),
        );
      });
      final path = _only(
        await writeMangayomiBackupZip(
          directory: directory.path,
          encrypt: false,
        ),
        ['readingDays'],
      );
      await isar.writeTxn(() => isar.readingDays.clear());
      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: true).future,
      );
    });

    final day = isar.readingDays.where().findAllSync().single;
    expect(day.seconds, 60);
    expect(day.updatedAt, greaterThan(5));
  });

  testWidgets('a backup made without the library leaves it in place', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.mangas.put(_manga('Old'));
      });
      final path = _only(
        await writeMangayomiBackupZip(
          directory: directory.path,
          encrypt: false,
        ),
        ['categories'],
      );

      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect(_library(), ['Old']);
  });

  testWidgets('a backup without a password holds no account typed into the '
      "settings, and leaves this device's alone", (tester) async {
    final (ctx, ref) = await _pumpShell(tester);
    SourcePreference typed(String name, String value) => SourcePreference(
      sourceId: 5,
      key: name,
      editTextPreference: EditTextPreference(title: name, value: value),
    );
    Map<String?, String?> settings() => {
      for (final p in isar.sourcePreferences.where().findAllSync())
        p.key: p.editTextPreference?.value,
      for (final p in isar.sourcePreferenceStringValues.where().findAllSync())
        p.key: p.value,
      'proxy': isar.settings.where().findFirstSync()!.cfProxyUrl,
    };
    String contents(String path) => utf8.decode(
      ZipDecoder().decodeBytes(File(path).readAsBytesSync()).single.content
          as List<int>,
    );

    await tester.runAsync(() async {
      await isar.writeTxn(() async {
        await isar.sourcePreferences.putAll([
          typed('Password', 'geheim'),
          typed('Page size', '40'),
        ]);
        await isar.sources.put(Source(id: 5, name: 'Novels', lang: 'en'));
        await isar.sourcePreferenceStringValues.putAll([
          SourcePreferenceStringValue(
            sourceId: 5,
            key: 'session',
            value: 'geheim',
          ),
          SourcePreferenceStringValue(
            sourceId: 5,
            key: LnReaderPreferences.webStorage.first,
            value: '{"token":"geheim"}',
          ),
        ]);
        final app = await isar.settings.where().findFirst();
        await isar.settings.put(
          app!..cfProxyUrl = 'https://me:geheim@relay.example',
        );
      });
      final kept = settings();
      final path = await writeMangayomiBackupZip(directory: directory.path);
      expect(contents(path), isNot(contains('geheim')));
      await isar.writeTxn(() async {
        final size = await isar.sourcePreferences
            .filter()
            .keyEqualTo('Page size')
            .findFirst();
        await isar.sourcePreferences.put(
          size!..editTextPreference!.value = '10',
        );
      });
      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
      expect(settings(), kept);

      final copy = await writeMangayomiBackupZip(
        directory: directory.path,
        safetyCopy: true,
      );
      expect(contents(copy), contains('geheim'), reason: 'to roll back to');
    });
  });

  // A backup without chapters and history puts none back: those here have to
  // stay.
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
        final path = _only(
          await writeMangayomiBackupZip(
            directory: directory.path,
            encrypt: false,
          ),
          ['manga'],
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

  // The restored titles keep their backup ids: a row the backup lacks would
  // show under the title that takes over its id.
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
        final path = _only(
          await writeMangayomiBackupZip(
            directory: directory.path,
            encrypt: false,
          ),
          ['manga'],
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

  testWidgets('a backup keeps the marks and seasons of a link', (tester) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.tracks.clear();
        await isar.mangas.put(_manga('Kept')..id = 1);
        for (final season in [null, 2]) {
          await isar.tracks.put(
            Track(
              mangaId: 1,
              syncId: 2,
              mediaId: season ?? 1,
              status: TrackStatus.watching,
              season: season,
              unlisted: season == null ? null : true,
            ),
          );
        }
      });
      final path = await writeMangayomiBackupZip(
        directory: directory.path,
        encrypt: false,
      );
      await isar.writeTxn(() => isar.tracks.clear());
      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect(
      {
        for (final t in isar.tracks.where().findAllSync())
          t.season: (t.mediaId, t.unlisted),
      },
      {null: (1, null), 2: (2, true)},
    );
  });

  // A title's id on one device is another title's on the next.
  testWidgets('rows a backup holds without their titles hang on none here', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      Future<void> put(String name, {required bool read}) => isar.writeTxn(
        () async {
          await isar.mangas.clear();
          await isar.chapters.clear();
          await isar.historys.clear();
          await isar.categorys.clear();
          await isar.tracks.clear();
          // Kept by title id.
          await isar.settings.put(Settings()..longStripTitles = [name.length]);
          await isar.categorys.put(
            Category(id: 1, name: name, forItemType: ItemType.manga),
          );
          await isar.mangas.put(
            _manga(name)
              ..id = 1
              ..categories = [1],
          );
          await isar.chapters.put(
            Chapter(id: 1, mangaId: 1, name: '$name 1', isRead: read),
          );
          await isar.historys.put(
            History(
              id: 1,
              itemType: ItemType.manga,
              chapterId: 1,
              mangaId: 1,
              date: name,
            ),
          );
          await isar.tracks.put(
            Track(
              id: 1,
              mangaId: 1,
              syncId: 1,
              title: name,
              status: TrackStatus.reading,
            ),
          );
        },
      );
      await put('Theirs', read: true);
      final path = _only(
        await writeMangayomiBackupZip(
          directory: directory.path,
          encrypt: false,
        ),
        [
          'categories',
          'chapters',
          'downloads',
          'history',
          'settings',
          'tracks',
          'updates',
        ],
      );
      await put('Mine', read: false);
      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect(_library(), ['Mine']);
    expect(settingsRepository.current.longStripTitles, ['Mine'.length]);
    final chapter = isar.chapters.where().findAllSync().single;
    expect((chapter.name, chapter.isRead), ('Mine 1', false));
    expect(isar.historys.where().findAllSync().single.date, 'Mine');
    expect(isar.tracks.where().findAllSync().single.title, 'Mine');
    final categories = {
      for (final c in isar.categorys.where().findAllSync()) c.id: c.name,
    };
    expect(
      categories[mangaRepository.getAll().single.categories!.single],
      'Mine',
    );
    expect(categories.values, unorderedEquals(['Mine', 'Theirs']));
  });

  testWidgets('a backup without categories puts no title into another one', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.mangas.putAll([
          _manga('New')..categories = [1],
          _manga('Same'),
        ]);
      });
      final path = _only(
        await writeMangayomiBackupZip(
          directory: directory.path,
          encrypt: false,
        ),
        ['manga'],
      );
      await isar.writeTxn(() async {
        await isar.mangas.clear();
        await isar.categorys.put(
          Category(id: 1, name: 'Unrelated', forItemType: ItemType.manga),
        );
        await isar.categorys.put(
          Category(id: 2, name: 'Kept', forItemType: ItemType.manga),
        );
        await isar.mangas.put(_manga('Same')..categories = [2]);
      });
      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect(
      {for (final m in mangaRepository.getAll()) m.name: m.categories},
      {
        'New': <int>[],
        'Same': [2],
      },
    );
  });

  // The categories here stay, so what is kept by their ids still means them.
  testWidgets('a backup without categories keeps the category settings', (
    tester,
  ) async {
    final (ctx, ref) = await _pumpShell(tester);

    await tester.runAsync(() async {
      void categoryOf(int id) => isar.writeTxnSync(
        () => settingsRepository.putSync(
          settingsRepository.current..defaultMangaCategory = id,
        ),
      );
      categoryOf(1);
      final path = _only(
        await writeMangayomiBackupZip(
          directory: directory.path,
          encrypt: false,
        ),
        ['manga', 'settings'],
      );
      categoryOf(2);
      await ref.read(
        doRestoreProvider(path: path, context: ctx, merge: false).future,
      );
    });

    expect(settingsRepository.current.defaultMangaCategory, 2);
  });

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
      final path = _only(
        await writeMangayomiBackupZip(
          directory: directory.path,
          encrypt: false,
        ),
        ['manga'],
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
    // The restore flows announce success once doRestore returns: a failure has
    // to be thrown.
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
