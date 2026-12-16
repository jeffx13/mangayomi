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
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/sync_host/sync_host_providers.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/client_id.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

/// Devices with a library each that sync through one host: the app's own
/// collector, loop and applier against the real engine.
void main() {
  late Directory directory;
  late SyncEngine host;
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
    directory = Directory.systemTemp.createTempSync('two_devices');
    host = SyncEngine(MemorySyncStore());
    devices = [];
  });

  tearDown(() async {
    for (final device in devices) {
      device.container.dispose();
      await device.db.close(deleteFromDisk: true);
    }
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  /// A device whose settings were last changed at [settingsAt]; a fresh
  /// install's are its defaults, dated today.
  Future<_Device> device({required int settingsAt, int colour = 2}) async {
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
        SettingsSchema,
        SourceSchema,
        ChangedPartSchema,
        SyncPreferenceSchema,
      ],
      directory: directory.path,
      name: 'device_${directory.path.hashCode}_${devices.length}',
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
          server: SyncPreference.thisDeviceHost,
          syncOn: true,
        ),
      );
    });
    final container = ProviderContainer(
      overrides: [syncHostEngineProvider.overrideWith((ref) async => host)],
    );
    final added = _Device(db, container);
    devices.add(added);
    return added;
  }

  final today = DateTime.now().millisecondsSinceEpoch;

  test('a new device takes the library, the places and the settings', () async {
    final phone = await device(settingsAt: 100, colour: 7);
    phone.add('/series', at: 100, favorite: true, readUpTo: 2);
    expect(await phone.sync(), isTrue);

    // Installed today, and only looked at the series so far.
    final tablet = await device(settingsAt: today);
    tablet.add('/series', at: today, favorite: false, readUpTo: 0);
    expect(await tablet.sync(), isTrue);
    expect(tablet.library(), {'/series': 2});
    expect(tablet.colour, 7);

    expect(await phone.sync(), isTrue);
    expect(phone.library(), {'/series': 2});
    expect(phone.colour, 7);
  });

  test('two used devices end up with both libraries', () async {
    final phone = await device(settingsAt: 100, colour: 7);
    phone.categorise('Reading', phone.add('/a', at: 100, favorite: true));
    phone.add('/both', at: 100, favorite: true, readUpTo: 3);
    final tablet = await device(settingsAt: 200, colour: 8);
    tablet.categorise('Reading', tablet.add('/b', at: 100, favorite: true));
    tablet.add('/both', at: today, favorite: true);

    for (final each in [phone, tablet, phone, tablet]) {
      expect(await each.sync(), isTrue);
    }
    for (final each in [phone, tablet]) {
      expect(each.library(), {'/a': 0, '/b': 0, '/both': 3});
      expect(each.colour, 8);
      expect(each.inCategory('Reading'), {'/a', '/b'});
      expect(each.db.categorys.countSync(), 1);
    }
    final [one, other] = [
      for (final each in [phone, tablet])
        each.db.categorys.where().findFirstSync()!.clientId,
    ];
    expect(one, other);
  });

  test('each device keeps its own connection and download limits', () async {
    final phone = await device(settingsAt: 100, colour: 7);
    phone.add('/a', at: 100, favorite: true);
    phone.set((s) => s.downloadOnlyOnWifi = true);
    final desktop = await device(settingsAt: 200, colour: 8);
    desktop.add('/b', at: 100, favorite: true);
    desktop.set(
      (s) => s
        ..concurrentDownloads = 9
        ..autoLibraryUpdateInterval = 6,
    );

    for (final each in [phone, desktop, phone, desktop]) {
      expect(await each.sync(), isTrue);
    }
    expect(phone.colour, 8);
    expect(phone.settings.downloadOnlyOnWifi, isTrue);
    expect(phone.settings.concurrentDownloads, 2);
    expect(phone.settings.autoLibraryUpdateInterval, 0);
    expect(desktop.settings.downloadOnlyOnWifi, isFalse);
    expect(desktop.settings.concurrentDownloads, 9);
    expect(desktop.settings.autoLibraryUpdateInterval, 6);
  });

  // It takes a setting that is missing as its default.
  test('an older app keeps its settings, and leaves newer ones be', () async {
    final phone = await device(settingsAt: 100, colour: 7);
    phone.add('/a', at: 100, favorite: true);
    phone.set(
      (s) => s
        ..downloadOnlyOnWifi = true
        ..fullScreenReader = false
        ..downloadVideoQuality = 2,
    );
    await phone.sync();
    final taken = host.handle({'since': 0})['settings'] as Map;
    final data = Map<String, dynamic>.from(taken['data'] as Map);
    expect(data['downloadOnlyOnWifi'], isTrue);
    expect(data['fullScreenReader'], isFalse);
    expect(data.containsKey('hwdecMode'), isFalse);

    data
      ..remove('downloadVideoQuality')
      ..['downloadOnlyOnWifi'] = false
      ..['flexSchemeColorIndex'] = 8;
    host.handle({
      'settings': {'data': data, 'updatedAt': 200},
    });
    await phone.sync();
    expect(phone.colour, 8);
    expect(phone.settings.downloadVideoQuality, 2);
    expect(phone.settings.downloadOnlyOnWifi, isTrue);
  });

  // "Download only" moved the mark both directions count from, and what the
  // device had before was never sent.
  test('"Download only" first does not keep the rest from going up', () async {
    final phone = await device(settingsAt: 100);
    phone.categorise('Reading', phone.add('/a', at: 100, favorite: true));
    phone.add('/both', at: 100, favorite: true, readUpTo: 2);
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    tablet.categorise(
      'Reading',
      tablet.add('/b', at: 50, favorite: true, readUpTo: 1),
    );
    tablet.add('/both', at: today, favorite: true);

    expect(await tablet.sync(download: true), isTrue);
    final both = {'/a': 0, '/b': 1, '/both': 2};
    expect(tablet.library(), both);
    expect(tablet.inCategory('Reading'), {'/a', '/b'});
    await tablet.sync();
    await phone.sync();
    expect(phone.library(), both);
    expect(phone.inCategory('Reading'), {'/a', '/b'});
  });

  // The iPhone calls the folder Books, Windows calls it Novels.
  test(
    'a book is one on both devices, whatever its folder is called',
    () async {
      final phone = await device(settingsAt: 100);
      phone.addBook('Books/Series', at: 100, favorite: true, readUpTo: 2);
      phone.addBook('Books/Other', at: 100, favorite: true);
      final desktop = await device(settingsAt: 100);
      desktop.addBook('Novels/Series', at: 200, favorite: true);
      // Two of one name here: nothing tells which of them the phone's is.
      desktop.addBook('Novels/Other', at: 200, favorite: true, readUpTo: 1);
      desktop.addBook('Comics/Other', at: 200, favorite: true, readUpTo: 2);

      for (final each in [phone, desktop, phone, desktop]) {
        expect(await each.sync(), isTrue);
      }
      expect(phone.library()['Books/Series'], 2);
      expect(phone.library()['Books/Other'], 0);
      final there = desktop.library();
      expect(there['Novels/Series'], 2);
      expect(there['Novels/Other'], 1);
      expect(there['Comics/Other'], 2);
    },
  );

  test('only a device that syncs already learns of deletions', () async {
    final phone = await device(settingsAt: 100);
    final id = phone.add('/a', at: 100, favorite: true, readUpTo: 1);
    final clientId = phone.db.mangas.getSync(id)!.clientId;
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    final desktop = await device(settingsAt: 100);
    await tablet.sync();
    await desktop.sync();

    isar = phone.db;
    await changedPartRepository.addAsync(
      ActionType.removeItem,
      id,
      '{}',
      true,
      clientId: clientId,
    );
    await mangaRepository.writeTransaction(
      () => mangaRepository.deleteWithChildrenSync(id),
    );
    await phone.sync();

    await desktop.prefs.leaveHost();
    await desktop.prefs.useThisDeviceAsHost();
    await desktop.sync();
    expect(desktop.library(), {'/a': 1});

    await tablet.sync();
    expect(tablet.library(), isEmpty);
  });

  // Its certificate outlives a reinstall of the host, its rows do not.
  test('paired again with the same host, a device sends all it has', () async {
    final phone = await device(settingsAt: 100);
    await phone.prefs.useHost('https://10.0.0.2:53319', 'F');
    await phone.prefs.setSynced(since: 900, lastSync: 900, uploadedFrom: 800);

    await phone.prefs.useHost('https://10.0.0.3:53319', 'F');
    var prefs = phone.db.syncPreferences.getSync(1)!;
    expect((prefs.since, prefs.lastSync), (900, 900));
    expect(prefs.uploadedFrom, 0);

    await phone.prefs.useHost('https://10.0.0.3:53319', 'OTHER');
    prefs = phone.db.syncPreferences.getSync(1)!;
    expect((prefs.since, prefs.lastSync), (0, null));
  });
}

class _Device {
  _Device(this.db, this.container);

  final Isar db;
  final ProviderContainer container;

  Future<bool> sync({bool download = false}) {
    isar = db;
    return container
        .read(syncServerProvider(syncId: 1).notifier)
        .startSync(null, true, download: download);
  }

  Synching get prefs {
    isar = db;
    return container.read(synchingProvider(syncId: 1).notifier);
  }

  /// A title with three chapters, the first [readUpTo] of them read, all
  /// last changed at [at]. Returns its id.
  int add(
    String link, {
    required int at,
    required bool favorite,
    int readUpTo = 0,
  }) => db.writeTxnSync(() {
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
      favorite: favorite,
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
        )..clientId = generateClientId(),
      );
    }
    return id;
  });

  /// A local title of two volumes whose sections share their ids, the first
  /// [readUpTo] sections of the second volume read.
  void addBook(
    String link, {
    required int at,
    required bool favorite,
    int readUpTo = 0,
  }) => db.writeTxnSync(() {
    final id = db.mangas.putSync(
      Manga(
          source: 'local',
          author: '',
          artist: '',
          genre: const [],
          imageUrl: '',
          lang: '',
          link: link,
          name: link.split('/').last,
          status: Status.unknown,
          description: '',
          sourceId: null,
          isLocalArchive: true,
          itemType: ItemType.novel,
          favorite: favorite,
        )
        ..clientId = generateClientId()
        ..updatedAt = at,
    );
    for (final volume in [1, 2]) {
      for (var i = 1; i <= 3; i++) {
        final read = volume == 2 && i <= readUpTo;
        db.chapters.putSync(
          Chapter(
            mangaId: id,
            name: 'Section $i',
            url: 'item$i',
            archivePath: '$link/Vol $volume.epub',
            isRead: read,
            lastPageRead: read ? '1' : '',
            updatedAt: at,
          )..clientId = generateClientId(),
        );
      }
    }
  });

  void categorise(String name, int title) => db.writeTxnSync(() {
    final id = db.categorys.putSync(
      Category(name: name, forItemType: ItemType.manga)
        ..clientId = generateClientId()
        ..updatedAt = 100,
    );
    db.mangas.putSync(db.mangas.getSync(title)!..categories = [id]);
  });

  /// The links of the library, with how many chapters are read.
  Map<String, int> library() => {
    for (final m in db.mangas.filter().favoriteEqualTo(true).findAllSync())
      m.link!: db.chapters.where().mangaIdIsReadEqualTo(m.id, true).countSync(),
  };

  Set<String?> inCategory(String name) {
    final id = db.categorys.filter().nameEqualTo(name).findFirstSync()!.id;
    return {
      for (final m in db.mangas.where().findAllSync())
        if (m.categories?.contains(id) ?? false) m.link,
    };
  }

  Settings get settings => db.settings.getSync(227)!;

  int? get colour => settings.flexSchemeColorIndex;

  void set(void Function(Settings s) change) => db.writeTxnSync(() {
    final changed = settings;
    change(changed);
    db.settings.putSync(changed);
  });
}
