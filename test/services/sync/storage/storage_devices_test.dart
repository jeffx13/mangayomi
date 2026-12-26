// Devices with a library each that sync through one storage: the app's own
// collector, loop, applier and engine store over real databases.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/reading_day.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/reading_day_repository.dart';
import 'package:mangayomi/services/sync/storage/storage_providers.dart';
import 'package:mangayomi/services/sync_host/host_row.dart';
import 'package:mangayomi/services/sync_host/isar_sync_store.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/client_id.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

import 'memory_storage.dart';

void main() {
  late Directory directory;
  late MemoryStorage storage;
  late List<_Device> devices;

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

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    directory = Directory.systemTemp.createTempSync('storage_devices');
    storage = MemoryStorage();
    devices = [];
  });

  tearDown(() async {
    for (final device in devices) {
      device.container.dispose();
      await device.db.close(deleteFromDisk: true);
    }
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  Future<_Device> device({int settingsAt = 100, int colour = 2}) async {
    final number = devices.length + 1;
    final db = await Isar.open(
      [
        MangaSchema,
        ChapterSchema,
        CategorySchema,
        DownloadSchema,
        HistorySchema,
        TrackSchema,
        UpdateSchema,
        VocabularyWordSchema,
        ReadingDaySchema,
        SettingsSchema,
        SourceSchema,
        ChangedPartSchema,
        SyncPreferenceSchema,
        HostRowSchema,
      ],
      directory: directory.path,
      name: 'device_${directory.path.hashCode}_$number',
    );
    db.writeTxnSync(() {
      db.settings.putSync(
        Settings()
          ..updatedAt = settingsAt
          ..flexSchemeColorIndex = colour,
      );
      db.syncPreferences.putSync(
        SyncPreference(
          syncId: 1,
          server: 'https://cloud.example.org',
          storage: SyncPreference.webDav,
          syncOn: true,
        ),
      );
    });
    final container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        syncStorageProvider.overrideWith((ref) async => storage),
        syncStorageDeviceProvider.overrideWith(
          (ref) async => (id: '$number' * 16, name: 'device $number'),
        ),
        syncStorageStoreProvider.overrideWith(
          (ref) async =>
              (store: IsarSyncStore(db) as SyncStore, clear: () async {}),
        ),
      ],
    );
    final added = _Device(db, container);
    devices.add(added);
    return added;
  }

  final today = DateTime.now().millisecondsSinceEpoch;

  /// Syncs all until nothing more goes up, then looks that each asks once and
  /// no more.
  Future<void> settle(List<_Device> all) async {
    for (var round = 0; round < 2; round++) {
      for (final each in all) {
        expect(await each.sync(), isTrue);
      }
    }
    final files = storage.names;
    for (final each in all) {
      storage.asked.clear();
      expect(await each.sync(), isTrue);
      expect(storage.asked, ['list sync']);
    }
    expect(storage.names, files);
  }

  test('a new device takes the library, the places and the settings, and '
      'they go on from each other', () async {
    final phone = await device(colour: 7);
    phone.add('/series', at: 100, readUpTo: 1);
    expect(await phone.sync(), isTrue);

    final tablet = await device(settingsAt: today);
    expect(await tablet.sync(), isTrue);
    expect(tablet.library(), {'/series': 1});
    expect(tablet.colour, 7);

    tablet.read('/series', 2, at: today);
    await settle([tablet, phone]);
    expect(phone.library(), {'/series': 2});
  });

  test('a title two devices added apart settles, and its removal reaches the '
      'other under its own id', () async {
    final phone = await device();
    phone.add('/both', at: 100, readUpTo: 2);
    phone.add('/a', at: 100);
    final tablet = await device();
    tablet.add('/both', at: 200);
    tablet.add('/b', at: 100);

    await settle([phone, tablet]);
    for (final each in [phone, tablet]) {
      expect(each.library(), {'/a': 0, '/b': 0, '/both': 2});
      expect(each.db.mangas.countSync(), 3);
      expect(each.db.chapters.countSync(), 9);
    }

    await phone.remove('/both');
    await settle([phone, tablet]);
    for (final each in [phone, tablet]) {
      expect(each.library().keys, unorderedEquals(['/a', '/b']));
    }
  });

  test("a day's reading and a title's choices go along", () async {
    final phone = await device();
    phone.add('/series', at: 100);
    isar = phone.db;
    await readingDayRepository.add(phone.title('/series'), seconds: 60);
    final kept = [
      for (final name in ['phone', 'tablet'])
        File('${directory.path}/$name.json'),
    ];
    await SeriesPicks.load(kept[0]);
    SeriesPicks.of(phone.title('/series').id).speed = 1.5;
    expect(await phone.sync(), isTrue);
    await SeriesPicks.flush();

    final tablet = await device();
    await SeriesPicks.load(kept[1]);
    expect(await tablet.sync(), isTrue);
    expect(SeriesPicks.of(tablet.title('/series').id).speed, 1.5);
    final day = tablet.db.readingDays.where().findAllSync().single;
    expect((day.seconds, day.own), (60, false));
    await SeriesPicks.flush();
  });

  test('a change to the storage waits for the sync that runs', () async {
    final phone = await device();
    phone.add('/a', at: 100);
    final syncing = phone.sync();
    final server = phone.container.read(syncServerProvider(syncId: 1).notifier);
    var sent = <String>[];
    await server.alone(() async => sent = storage.names);
    expect(sent, hasLength(1));
    expect(await syncing, isTrue);
  });

  test('three devices at once, one long away, one new', () async {
    final phone = await device();
    final tablet = await device();
    final pc = await device();
    phone.add('/a', at: 100);
    tablet.add('/b', at: 100);
    pc.add('/c', at: 100);
    // None has seen another's when it writes its own.
    for (final each in [phone, tablet]) {
      expect(await each.sync(), isTrue);
    }
    for (var i = 1; i <= 3; i++) {
      phone.read('/a', i, at: today + i);
      expect(await phone.sync(), isTrue);
    }
    // The one long away, with a library of its own.
    await settle([pc, tablet, phone]);
    final late = await device(settingsAt: today);
    late.add('/a', at: today);
    await settle([late, pc, tablet, phone]);
    for (final each in [phone, tablet, pc, late]) {
      expect(each.library(), {'/a': 3, '/b': 0, '/c': 0});
    }
  });
}

class _Device {
  _Device(this.db, this.container);

  final Isar db;
  final ProviderContainer container;

  Future<bool> sync() {
    isar = db;
    return container
        .read(syncServerProvider(syncId: 1).notifier)
        .startSync(null, true);
  }

  /// A title of the library with three chapters, the first [readUpTo] read,
  /// all last changed at [at].
  void add(String link, {required int at, int readUpTo = 0}) =>
      db.writeTxnSync(() {
        final manga = Manga(
          source: 'Demo',
          author: '',
          artist: '',
          genre: const [],
          imageUrl: '',
          lang: 'en',
          link: link,
          name: link,
          status: Status.ongoing,
          description: '',
          sourceId: null,
          favorite: true,
        );
        final id = db.mangas.putSync(
          manga
            ..clientId = generateClientId()
            ..updatedAt = at,
        );
        for (var i = 1; i <= 3; i++) {
          db.chapters.putSync(
            Chapter(
                mangaId: id,
                name: 'Chapter $i',
                url: '$link/$i',
                isRead: i <= readUpTo,
                lastPageRead: i <= readUpTo ? '1' : '',
                updatedAt: at,
              )
              ..clientId = generateClientId()
              ..manga.value = manga,
          );
        }
      });

  Manga title(String link) =>
      db.mangas.filter().linkEqualTo(link).findFirstSync()!;

  void read(String link, int last, {required int at}) => db.writeTxnSync(() {
    final rows = db.chapters.where().mangaIdEqualToAnyIsRead(title(link).id);
    db.chapters.putAllSync([
      for (final c in rows.findAllSync())
        if (int.parse(c.url!.split('/').last) <= last)
          c
            ..isRead = true
            ..lastPageRead = '1'
            ..updatedAt = at,
    ]);
  });

  Future<void> remove(String link) async {
    isar = db;
    await mangaRepository.wipeMangas([title(link)]);
  }

  /// The links of the library, with how many chapters are read.
  Map<String, int> library() => {
    for (final m in db.mangas.filter().favoriteEqualTo(true).findAllSync())
      m.link!: db.chapters.where().mangaIdIsReadEqualTo(m.id, true).countSync(),
  };

  int? get colour => db.settings.getSync(227)!.flexSchemeColorIndex;
}
