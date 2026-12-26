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
import 'package:mangayomi/models/release_plan.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/tracker_ids.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/player/utils/series_picks.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/repositories/category_repository.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_merge.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/reading_day_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/vocabulary_repository.dart';
import 'package:mangayomi/services/sync_host/sync_host_providers.dart';
import 'package:mangayomi/services/sync/pulled_places.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/utils/client_id.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';

/// Devices with a library each that sync through one host: the app's own
/// collector, loop and applier against the real engine.
void main() {
  late Directory directory;
  late SyncEngine host;
  late List<_Device> devices;
  var hostDown = false;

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
    hostDown = false;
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
        ReadingDaySchema,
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
          ..flexSchemeColorIndex = colour
          // What gathers in use, on any device.
          ..cookiesList = [MCookie(host: 'a.example', cookie: 'b=c')]
          ..savedSearchesList = [SavedSearch(sourceId: 1, name: 's')]
          ..updateErrorsList = [UpdateError(mangaId: 1, name: 'T', error: 'e')]
          ..filterScanlatorList = [
            FilterScanlator(mangaId: 1, scanlators: ['G']),
          ],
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
      // A failed host is asked again by the next sync, not behind the test.
      retry: (_, _) => null,
      overrides: [
        syncHostEngineProvider.overrideWith(
          (ref) async => hostDown ? throw const SocketException('down') : host,
        ),
      ],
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

  test('a place moved on by another device is offered with its name, and '
      'where the title went', () async {
    final phone = await device(settingsAt: 100);
    final tablet = await device(settingsAt: 100);
    phone.add('/series', at: 100, favorite: true);
    expect(await phone.sync(), isTrue);
    expect(await tablet.sync(), isTrue);

    void turn(_Device on, String name, String page) {
      isar = on.db;
      final chapter = on.db.chapters
          .filter()
          .nameEqualTo(name)
          .findFirstSync()!;
      on.db.writeTxnSync(
        () => on.db.chapters.putSync(
          chapter
            ..lastPageRead = page
            ..updatedAt = DateTime.now().millisecondsSinceEpoch,
        ),
      );
    }

    turn(tablet, 'Chapter 1', '14');
    expect(await tablet.sync(), isTrue);
    pulledPlaces.value = const [];
    expect(await phone.sync(), isTrue);
    final place = pulledPlaces.value.single;
    expect((place.lastPageRead, place.current), ('14', false));
    expect(place.device, isNotEmpty);

    // Nothing new, nothing to offer.
    pulledPlaces.value = const [];
    expect(await phone.sync(), isTrue);
    expect(pulledPlaces.value, isEmpty);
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

  test("a saved word's later review reaches the other device", () async {
    final phone = await device(settingsAt: 100);
    final tablet = await device(settingsAt: 100);
    phone.db.writeTxnSync(
      () => phone.db.vocabularyWords.putSync(
        VocabularyWord(word: 'quay', createdAt: 1, updatedAt: 100)
          ..clientId = generateClientId()
          ..archivePath = 'Emma/Vol 1.epub',
      ),
    );
    for (final each in [phone, tablet]) {
      expect(await each.sync(), isTrue);
    }
    VocabularyWord row(_Device d) =>
        d.db.vocabularyWords.where().findFirstSync()!;
    void write(_Device d, void Function(VocabularyWord w) change) {
      final word = row(d);
      change(word);
      d.db.writeTxnSync(() => d.db.vocabularyWords.putSync(word));
    }

    // Reviewed on the phone, then edited on the tablet, which hadn't heard.
    write(
      phone,
      (w) => w
        ..stability = 3.2
        ..reviews = 1
        ..due = today
        ..scheduledAt = today - 2000
        ..updatedAt = today - 2000,
    );
    expect(await phone.sync(), isTrue);
    write(
      tablet,
      (w) => w
        ..meaning = 'wharf'
        ..updatedAt = today - 1000,
    );
    for (final each in [tablet, phone]) {
      expect(await each.sync(), isTrue);
    }
    for (final each in [phone, tablet]) {
      final word = row(each);
      expect(
        (word.meaning, word.stability, word.reviews, word.due),
        ('wharf', 3.2, 1, today),
      );
      // Which file of the book it was found in.
      expect(word.archivePath, 'Emma/Vol 1.epub');
    }
  });

  test("a title's choices reach the other device, and their removal", () async {
    final phone = await device(settingsAt: 100);
    final tablet = await device(settingsAt: 100);
    phone.add('/a', at: 100, favorite: true);
    // Each keeps its own picks; the app loads them once, at its start.
    Future<SeriesPicks> picks(_Device d) async {
      await SeriesPicks.flush();
      await SeriesPicks.load(File('${directory.path}/${d.db.name}.json'));
      return SeriesPicks.of(d.title('/a').id);
    }

    Future<void> sync(_Device d) async {
      final held = d.db.mangas.countSync() == 0 ? null : await picks(d);
      if (held == null) {
        await SeriesPicks.flush();
        await SeriesPicks.load(File('${directory.path}/${d.db.name}.json'));
      }
      expect(await d.sync(), isTrue);
    }

    (await picks(phone))
      ..speed = 1.5
      ..quality = '720p';
    await sync(phone);
    await sync(tablet);
    final there = await picks(tablet);
    expect((there.speed, there.quality), (1.5, '720p'));

    await Future<void>.delayed(const Duration(milliseconds: 5));
    there.speed = null;
    await sync(tablet);
    await sync(phone);
    final back = await picks(phone);
    expect((back.speed, back.quality), (null, '720p'));
    await SeriesPicks.flush();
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

  test(
    'what was set up for lookups travels, the look of the page stays',
    () async {
      final phone = await device(settingsAt: 100);
      phone.add('/a', at: 100, favorite: true);
      await phone.page(
        (o) => o
          ..translator = 'deepl'
          ..ankiDeck = 'Words'
          ..fontSize = 30,
      );
      await phone.sync();

      final tablet = await device(settingsAt: 100);
      await tablet.page((o) => o.fontSize = 12);
      // Nothing set up there yet: it has no say over what another one did.
      expect(tablet.settings.lookupOptions, isNull);
      expect(await tablet.sync(), isTrue);
      var there = tablet.options();
      expect(
        (there.translator, there.ankiDeck, there.fontSize),
        ('deepl', 'Words', 12),
      );

      // An older app sends its settings without it.
      final data = Map<String, dynamic>.from(
        (host.handle({'since': 0})['settings'] as Map)['data'] as Map,
      )..remove('lookupOptions');
      host.handle({
        'settings': {
          'data': data,
          'updatedAt': DateTime.now().millisecondsSinceEpoch + 1000,
        },
      });
      final third = await device(settingsAt: 100);
      expect(await third.sync(), isTrue);
      there = third.options();
      expect((there.translator, there.ankiDeck), ('deepl', 'Words'));
    },
  );

  test(
    'a sync that keeps failing is remembered until one goes through',
    () async {
      hostDown = true;
      final phone = await device(settingsAt: 100);
      expect(await phone.sync(), isFalse);
      final since = phone.stored.failingSince!;
      expect(await phone.sync(), isFalse);
      expect(phone.stored.failingSince, since);
      final first = DateTime.fromMillisecondsSinceEpoch(since);
      expect(phone.stored.stuck(first.add(const Duration(hours: 23))), isFalse);
      expect(phone.stored.stuck(first.add(const Duration(hours: 25))), isTrue);

      hostDown = false;
      phone.container.invalidate(syncHostEngineProvider);
      expect(await phone.sync(), isTrue);
      expect(phone.stored.failingSince, isNull);
    },
  );

  // The mark both directions count from moves with "Download only" too.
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

  // A source of several languages gives each the same links.
  test('a title in two languages stays two, each its own', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/a', at: 100, favorite: true, readUpTo: 2);
    final french = phone.add('/a', at: 200, favorite: false, lang: 'fr');
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    await tablet.sync();
    expect(tablet.languages(), ['en', 'fr']);

    isar = phone.db;
    await mangaRepository.delete(french);
    await phone.sync();
    await tablet.sync();

    expect(tablet.languages(), ['en']);
    expect(tablet.library(), {'/a': 2});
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
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    final desktop = await device(settingsAt: 100);
    await tablet.sync();
    await desktop.sync();

    isar = phone.db;
    await mangaRepository.delete(id);
    await phone.sync();

    await desktop.prefs.leaveHost();
    await desktop.prefs.useThisDeviceAsHost();
    await desktop.sync();
    expect(desktop.library(), {'/a': 1});

    await tablet.sync();
    expect(tablet.library(), isEmpty);
  });

  test('a title deleted elsewhere goes with the sync after "Download only", '
      'and is back everywhere with "Upload only"', () async {
    for (final upload in [false, true]) {
      final phone = await device(settingsAt: 100);
      final tablet = await device(settingsAt: 100);
      final link = '/$upload';
      final id = phone.add(link, at: 100, favorite: true, readUpTo: 1);
      await phone.sync();
      await tablet.sync();

      isar = phone.db;
      await mangaRepository.delete(id);
      await phone.sync();

      await tablet.sync(download: !upload, upload: upload);
      expect(tablet.library()[link], 1);
      for (final each in [tablet, phone]) {
        await each.sync();
        expect(each.library()[link], upload ? 1 : null);
      }
    }
  });

  // More rows than a request holds: the tablet's place came with the answer to
  // the first and stood here, while the tablet got the one sent last.
  test('"Upload only" keeps what is here, in a library of any size', () async {
    final phone = await device(settingsAt: 100);
    final tablet = await device(settingsAt: 100);
    final id = phone.add(
      '/a',
      at: 100,
      favorite: true,
      chapters: maxRowsPerEntity + 1,
    );
    Future<void> read(_Device on, String chapter) {
      isar = on.db;
      return historyRepository.readNow(
        on.title('/a'),
        on.db.chapters.filter().nameEqualTo(chapter).findFirstSync()!,
      );
    }

    String? place(_Device on) {
      final row = on.db.historys.where().findAllSync().single;
      return (row.chapter..loadSync()).value?.name;
    }

    await phone.sync();
    await tablet.sync();
    await read(phone, 'Chapter 2');
    await Future<void>.delayed(const Duration(milliseconds: 2));
    // Before it met the phone's line, so the host has two.
    await read(tablet, 'Chapter 3');
    tablet.read('/a', maxRowsPerEntity + 1, at: today);
    await tablet.sync();

    await phone.sync(upload: true);
    expect(phone.db.mangas.getSync(id)!.clientId, tablet.id('/a'));
    for (final each in [phone, tablet]) {
      await each.sync();
      expect(each.library(), {'/a': 0});
      expect(place(each), 'Chapter 2');
    }
  });

  test('days set by hand and ids on trackers go along', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/series', at: 100, favorite: true);
    phone.change(
      '/series',
      at: 200,
      (m) => m
        ..releasePlan = const ReleasePlan({1, 4}, minute: 90).encode()
        ..trackerIds = withSourceIds(null, {'anilist': 7})
        ..seasons = '[{"name":"1","at":1}]',
    );
    final tablet = await device(settingsAt: 100);
    tablet.add('/series', at: 100, favorite: true);
    Future<void> arrived() async {
      expect(await tablet.sync(), isTrue);
      final title = tablet.title('/series');
      expect(title.ownReleases!.days, {1, 4});
      expect(title.ownReleases!.minute, 90);
      expect(title.idsOnTrackers, {2: 7});
      expect(title.seasons, '[{"name":"1","at":1}]');
    }

    expect(await phone.sync(), isTrue);
    await arrived();

    // An older app sends the title without them.
    final rows = host.handle({'since': 0})['manga'] as List;
    final row = {...rows.single as Map<String, dynamic>, 'updatedAt': 300}
      ..remove('releasePlan')
      ..remove('trackerIds')
      ..remove('seasons');
    host.handle({
      'since': 0,
      'manga': [row],
    });
    await arrived();
  });

  test('both seasons of a link arrive, marked as they are', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/series', at: 100, favorite: true);
    final tablet = await device(settingsAt: 100);
    tablet.add('/series', at: 100, favorite: true);
    isar = phone.db;
    final mangaId = phone.db.mangas.where().findFirstSync()!.id;
    for (final season in [null, 2]) {
      await trackRepository.save(
        Track(
          mangaId: mangaId,
          syncId: 2,
          mediaId: season ?? 1,
          status: TrackStatus.watching,
          season: season,
          unlisted: season == null ? null : true,
        ),
      );
    }
    Future<void> arrived() async {
      expect(await tablet.sync(), isTrue);
      expect(
        {
          for (final t in tablet.db.tracks.where().findAllSync())
            t.season: (t.mediaId, t.unlisted),
        },
        {null: (1, null), 2: (2, true)},
      );
    }

    expect(await phone.sync(), isTrue);
    await arrived();

    // An older app sends the rows without the marks.
    final rows = host.handle({'since': 0})['tracks'] as List;
    host.handle({
      'since': 0,
      'tracks': [
        for (final row in rows.cast<Map<String, dynamic>>())
          {...row, 'updatedAt': (row['updatedAt'] as int) + 1}
            ..remove('season')
            ..remove('unlisted'),
      ],
    });
    await arrived();
  });

  test('an entry on the list wins over a link an app made by itself', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/series', at: 100, favorite: true);
    final tablet = await device(settingsAt: 100);
    tablet.add('/series', at: 100, favorite: true);
    void link(_Device on, {required bool listed, required int at}) {
      final row = Track(
        clientId: generateClientId(),
        mangaId: on.db.mangas.where().findFirstSync()!.id,
        syncId: 1,
        mediaId: 4,
        lastChapterRead: listed ? 8 : 0,
        status: listed ? TrackStatus.reading : TrackStatus.planToRead,
        unlisted: listed ? null : true,
        updatedAt: at,
      );
      on.db.writeTxnSync(() => on.db.tracks.putSync(row));
    }

    link(phone, listed: true, at: 200);
    link(tablet, listed: false, at: 300);
    for (final on in [phone, tablet, phone, tablet]) {
      expect(await on.sync(), isTrue);
    }

    for (final on in [phone, tablet]) {
      final row = on.db.tracks.where().findAllSync().single;
      expect(row.lastChapterRead, 8);
      expect(row.unlisted, isNull);
    }

    // Taken off the list on one, it is off on the other.
    isar = tablet.db;
    final row = tablet.db.tracks.where().findFirstSync()!;
    await trackRepository.save(
      row
        ..unlisted = true
        ..lastChapterRead = 0,
    );
    expect(await tablet.sync(), isTrue);
    expect(await phone.sync(), isTrue);
    expect(phone.db.tracks.where().findFirstSync()!.unlisted, isTrue);
  });

  test('what waits for a tracker is kept through a sync', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/series', at: 100, favorite: true);
    final tablet = await device(settingsAt: 100);
    isar = phone.db;
    await trackRepository.save(
      Track(
        mangaId: phone.db.mangas.where().findFirstSync()!.id,
        syncId: 1,
        mediaId: 4,
        lastChapterRead: 5,
        status: TrackStatus.reading,
      ),
    );
    expect(await phone.sync(), isTrue);
    expect(await tablet.sync(), isTrue);

    // Rated and read on without a network, and put on hold on the tablet later.
    isar = phone.db;
    await trackRepository.change(phone.db.tracks.where().findFirstSync()!, (
      row,
    ) {
      row
        ..score = 9
        ..lastChapterRead = 6
        ..changedByHand = [TrackField.score]
        ..pendingSync = true;
      return true;
    });
    isar = tablet.db;
    // Later is by the millisecond.
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await trackRepository.save(
      tablet.db.tracks.where().findFirstSync()!..status = TrackStatus.onHold,
    );
    expect(await tablet.sync(), isTrue);
    expect(await phone.sync(), isTrue);

    final row = phone.db.tracks.where().findFirstSync()!;
    expect((row.score, row.lastChapterRead), (9, 6));
    expect(row.status, TrackStatus.onHold);
    expect(row.pendingSync, isTrue);
    expect(row.changedByHand, [TrackField.score]);
  });

  test('two devices that wait for one tracker send no rows in turns', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/series', at: 100, favorite: true);
    final tablet = await device(settingsAt: 100);
    isar = phone.db;
    await trackRepository.save(
      Track(
        mangaId: phone.db.mangas.where().findFirstSync()!.id,
        syncId: 1,
        mediaId: 4,
        status: TrackStatus.reading,
      ),
    );
    expect(await phone.sync(), isTrue);
    expect(await tablet.sync(), isTrue);

    for (final (on, score) in [(phone, 9), (tablet, 7)]) {
      isar = on.db;
      await trackRepository.change(on.db.tracks.where().findFirstSync()!, (
        row,
      ) {
        row
          ..score = score
          ..changedByHand = [TrackField.score]
          ..pendingSync = true;
        return true;
      });
    }
    Object? stored() =>
        ((host.handle({'since': 0})['tracks'] as List).single
            as Map)['updatedAt'];
    for (final on in [phone, tablet, phone]) {
      expect(await on.sync(), isTrue);
    }
    final at = stored();
    for (final on in [tablet, phone, tablet, phone]) {
      expect(await on.sync(), isTrue);
    }

    expect(stored(), at);
    for (final (on, score) in [(phone, 9), (tablet, 7)]) {
      final row = on.db.tracks.where().findFirstSync()!;
      expect((row.score, row.pendingSync), (score, true));
    }
  });

  test('a tracker taken off is off where the title was edited later', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/series', at: 100, favorite: true);
    final tablet = await device(settingsAt: 100);
    expect(await phone.sync(), isTrue);
    expect(await tablet.sync(), isTrue);

    const ids = '{"anilist":7}';
    final now = DateTime.now().millisecondsSinceEpoch;
    phone.change(
      '/series',
      at: now,
      (m) => m.trackerIds = withTrackerTakenOff(ids, 2, true, now),
    );
    tablet.change('/series', at: now + 5, (m) => m.trackerIds = ids);
    expect(await phone.sync(), isTrue);
    expect(await tablet.sync(), isTrue);

    expect(trackersTakenOff(tablet.title('/series').trackerIds), {2});
  });

  test('a link with a tracker taken off stays off', () async {
    Track link(_Device on, int mediaId) => Track(
      mangaId: on.db.mangas.where().findFirstSync()!.id,
      syncId: 2,
      mediaId: mediaId,
      status: TrackStatus.reading,
    );
    Future<void> track(_Device on, int mediaId) {
      isar = on.db;
      on.container
          .read(tracksProvider(syncId: 2).notifier)
          .updateTrackManga(link(on, mediaId), ItemType.manga);
      return dbWriteQueue.run(() {});
    }

    final phone = await device(settingsAt: 100);
    phone.add('/series', at: 100, favorite: true);
    final tablet = await device(settingsAt: 100);
    tablet.add('/series', at: 100, favorite: true);
    // Linked on each before either synced, then matched anew on the phone.
    await track(phone, 7);
    await track(tablet, 7);
    for (final each in [phone, tablet, phone]) {
      expect(await each.sync(), isTrue);
    }
    await track(phone, 8);
    expect(await phone.sync(), isTrue);
    expect(await tablet.sync(), isTrue);
    expect(tablet.db.tracks.where().findFirstSync()!.mediaId, 8);

    isar = phone.db;
    await trackRepository.delete(phone.db.tracks.where().findFirstSync()!);
    expect(await phone.sync(), isTrue);
    expect(await tablet.sync(), isTrue);
    expect(tablet.db.tracks.countSync(), 0);
    expect(host.handle({'since': 0})['tracks'], isEmpty);
  });

  test('a word keeps its book file, whichever device changes it', () async {
    final phone = await device(settingsAt: 100);
    phone.db.writeTxnSync(
      () => phone.db.vocabularyWords.putSync(
        VocabularyWord(
          word: 'ford',
          archivePath: 'Books/Series/Vol 1.epub',
          clientId: generateClientId(),
          updatedAt: today,
        ),
      ),
    );
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    await tablet.sync();
    VocabularyWord word(_Device on) =>
        on.db.vocabularyWords.where().findFirstSync()!;
    expect(word(tablet).archivePath, 'Books/Series/Vol 1.epub');

    // A device that has no path for it, as one of an older version.
    tablet.db.writeTxnSync(
      () => tablet.db.vocabularyWords.putSync(
        word(tablet)
          ..note = 'shallow water'
          ..archivePath = null
          ..updatedAt = today + 1000,
      ),
    );
    await tablet.sync();
    await phone.sync();
    expect(word(phone).note, 'shallow water');
    expect(word(phone).archivePath, 'Books/Series/Vol 1.epub');
  });

  // A library cleared and restored in one go: the host still has the old rows.
  test('what is deleted and made again before a sync stays', () async {
    final phone = await device(settingsAt: 100);
    phone.categorise(
      'Reading',
      phone.add('/a', at: 100, favorite: true, readUpTo: 2),
    );
    phone.add('/b', at: 100, favorite: true, readUpTo: 1);
    phone.save('quay', at: 100);
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    await tablet.sync();
    // Read on while the phone was busy, and not heard of there.
    tablet.read('/a', 3, at: today);
    await tablet.sync();

    await phone.clear();
    phone.categorise(
      'Reading',
      phone.add('/a', at: today + 1000, favorite: true, readUpTo: 1),
      at: today + 1000,
    );
    phone.save('quay', at: today + 1000);
    for (final each in [phone, tablet, phone]) {
      expect(await each.sync(), isTrue);
    }
    for (final each in [phone, tablet]) {
      expect(each.library(), {'/a': 3});
      expect(each.db.chapters.countSync(), 3);
      expect(each.inCategory('Reading'), {'/a'});
      expect(each.db.categorys.countSync(), 1);
      expect(each.db.vocabularyWords.countSync(), 1);
      expect(each.db.changedParts.countSync(), 0);
    }
    expect(phone.id('/a'), tablet.id('/a'));
  });

  test('a title added to the library elsewhere outlives a clean-up', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/a', at: 100, favorite: false);
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    await tablet.sync();
    tablet.change('/a', (m) => m.favorite = true, at: today);

    // The phone clears what was only looked at before it hears of it.
    isar = phone.db;
    await mangaRepository.forgetHere(phone.db.mangas.where().findAllSync());
    for (final each in [phone, tablet, phone]) {
      expect(await each.sync(), isTrue);
    }
    expect(tablet.library(), {'/a': 0});
    expect(phone.library(), {'/a': 0});
  });

  test('a deleted title restored from a backup is back everywhere', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/a', at: 100, favorite: true, readUpTo: 2);
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    await tablet.sync();
    final backup = (
      phone.db.mangas.where().findAllSync(),
      phone.db.chapters.where().findAllSync(),
    );
    await phone.clear();
    for (final each in [phone, tablet]) {
      expect(await each.sync(), isTrue);
      expect(each.library(), isEmpty);
    }

    phone.db.writeTxnSync(() {
      phone.db.mangas.putAllSync(backup.$1);
      phone.db.chapters.putAllSync(backup.$2);
    });
    await phone.prefs.sendAllNext();
    for (final each in [phone, tablet]) {
      expect(await each.sync(), isTrue);
      expect(each.library(), {'/a': 2});
    }
  });

  test('a restore that could not be sent takes the others back later, but '
      'not what was read since', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/a', at: 100, favorite: true);
    phone.add('/b', at: 100, favorite: true);
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    await tablet.sync();
    final backup = phone.db.chapters.where().findAllSync();
    phone.read('/a', 2, at: today - 3000);
    for (final each in [phone, tablet]) {
      expect(await each.sync(), isTrue);
      expect(each.library(), {'/a': 2, '/b': 0});
    }

    phone.db.writeTxnSync(() => phone.db.chapters.putAllSync(backup));
    await phone.prefs.sendAllNext(restoredAt: today - 2000);
    for (final down in [true, false]) {
      hostDown = down;
      phone.container.invalidate(syncHostEngineProvider);
      if (down) expect(await phone.sync(), isFalse);
    }
    expect(phone.stored.restoredAt, isNotNull);
    phone.read('/b', 1, at: today - 1000);
    tablet.read('/a', 1, at: today - 1000);
    for (final each in [phone, tablet, phone]) {
      expect(await each.sync(), isTrue);
    }
    for (final each in [phone, tablet]) {
      expect(each.library(), {'/a': 1, '/b': 1});
    }
    expect(phone.stored.restoredAt, isNull);
  });

  // Reading saved the title whole, dated now: the older row won.
  test('reading on takes nothing back of what was changed elsewhere', () async {
    final phone = await device(settingsAt: 100);
    phone.add('/a', at: 100, favorite: true);
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    await tablet.sync();
    tablet.categorise('Reading', tablet.title('/a').id!, at: today);
    tablet.change('/a', (m) => m.name = 'Named there', at: today);
    await tablet.sync();

    isar = phone.db;
    await historyRepository.readNow(
      phone.title('/a'),
      phone.db.chapters.where().findFirstSync()!,
    );
    final readAt = phone.title('/a').lastRead!;
    expect(readAt, greaterThan(0));
    for (final each in [phone, tablet, phone]) {
      expect(await each.sync(), isTrue);
    }
    for (final each in [phone, tablet]) {
      expect(each.title('/a').name, 'Named there');
      expect(each.inCategory('Reading'), {'/a'});
      expect(each.title('/a').lastRead, readAt);
    }
  });

  test('titles two devices put in categories apart are in both', () async {
    final phone = await device(settingsAt: 100);
    phone.categorise('Reading', phone.add('/a', at: 100, favorite: true));
    final tablet = await device(settingsAt: 100);
    tablet.categorise('Later', tablet.add('/a', at: 200, favorite: true));
    for (final each in [phone, tablet, phone]) {
      expect(await each.sync(), isTrue);
    }
    for (final each in [phone, tablet]) {
      expect(each.inCategory('Reading'), {'/a'});
      expect(each.inCategory('Later'), {'/a'});
    }
  });

  test('titles made one take their chapters along on every device', () async {
    final phone = await device(settingsAt: 100);
    final kept = phone.add('/a', at: 100, favorite: true, readUpTo: 1);
    final other = phone.add('/b', at: 100, favorite: true, readUpTo: 2);
    await phone.sync();
    final tablet = await device(settingsAt: 100);
    await tablet.sync();

    isar = phone.db;
    await mergeTitles(kept, [other]);
    for (final each in [phone, tablet]) {
      expect(await each.sync(), isTrue);
      expect(each.library(), {'/a': 3});
      expect(each.db.chapters.countSync(), 6);
    }
  });

  test('the days read on two devices add up, and nothing twice', () async {
    final phone = await device(settingsAt: 100);
    final tablet = await device(settingsAt: 100);
    final title = phone.db.mangas.getSync(
      phone.add('/series', at: 100, favorite: true),
    )!;

    Future<void> read(_Device device, int seconds) {
      isar = device.db;
      return readingDayRepository.add(title, seconds: seconds);
    }

    List<(int, bool)> days(_Device device) => [
      for (final row in device.db.readingDays.where().findAllSync())
        (row.seconds, row.own),
    ]..sort((a, b) => a.$1.compareTo(b.$1));

    await read(phone, 60);
    await read(tablet, 30);
    for (final each in [phone, tablet, phone]) {
      expect(await each.sync(), isTrue);
    }
    expect(days(phone), [(30, false), (60, true)]);
    expect(days(tablet), [(30, true), (60, false)]);

    await read(tablet, 45);
    for (final each in [tablet, phone, tablet]) {
      expect(await each.sync(), isTrue);
    }
    expect(days(phone), [(60, true), (75, false)]);
    expect(days(tablet), [(60, false), (75, true)]);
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

  Future<bool> sync({bool download = false, bool upload = false}) {
    isar = db;
    return container
        .read(syncServerProvider(syncId: 1).notifier)
        .startSync(null, true, download: download, upload: upload);
  }

  /// The book reader's options, changed and saved as its sheet does.
  Future<void> page(void Function(BookReaderOptions o) change) async {
    isar = db;
    container.read(bookReaderOptionsProvider.notifier)
      ..set(change)
      ..persist();
    await settingsRepository.update((_) {});
  }

  BookReaderOptions options() {
    isar = db;
    return container.read(bookReaderOptionsProvider);
  }

  SyncPreference get stored => db.syncPreferences.getSync(1)!;

  Synching get prefs {
    isar = db;
    return container.read(synchingProvider(syncId: 1).notifier);
  }

  /// A title, the first [readUpTo] of its [chapters] read, all last changed at
  /// [at]. Returns its id.
  int add(
    String link, {
    required int at,
    required bool favorite,
    int chapters = 3,
    int readUpTo = 0,
    String lang = 'en',
  }) => db.writeTxnSync(() {
    final manga = Manga(
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: lang,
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
    for (var i = 1; i <= chapters; i++) {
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
    final manga =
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
          ..updatedAt = at;
    final id = db.mangas.putSync(manga);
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
            )
            ..clientId = generateClientId()
            ..manga.value = manga,
        );
      }
    }
  });

  /// Everything there is, deleted as by hand: the host is to hear of it.
  Future<void> clear() async {
    isar = db;
    await mangaRepository.wipeMangas(db.mangas.where().findAllSync());
    for (final category in db.categorys.where().findAllSync()) {
      await categoryRepository.remove(category);
    }
    await vocabularyRepository.delete(db.vocabularyWords.where().findAllSync());
  }

  void save(String word, {required int at}) => db.writeTxnSync(
    () => db.vocabularyWords.putSync(
      VocabularyWord(word: word, createdAt: at, updatedAt: at)
        ..clientId = generateClientId(),
    ),
  );

  Manga title(String link) =>
      db.mangas.filter().linkEqualTo(link).findFirstSync()!;

  int? id(String link) => title(link).clientId;

  void change(String link, void Function(Manga m) edit, {required int at}) {
    final row = title(link);
    edit(row);
    db.writeTxnSync(() => db.mangas.putSync(row..updatedAt = at));
  }

  /// Chapters of [link] read up to the [last]th.
  void read(String link, int last, {required int at}) => db.writeTxnSync(() {
    final rows = db.chapters.where().mangaIdEqualToAnyIsRead(title(link).id);
    db.chapters.putAllSync([
      for (final (i, c) in rows.findAllSync().indexed)
        if (i < last)
          c
            ..isRead = true
            ..lastPageRead = '1'
            ..updatedAt = at,
    ]);
  });

  void categorise(String name, int title, {int at = 100}) =>
      db.writeTxnSync(() {
        final id = db.categorys.putSync(
          Category(name: name, forItemType: ItemType.manga)
            ..clientId = generateClientId()
            ..updatedAt = at,
        );
        db.mangas.putSync(db.mangas.getSync(title)!..categories = [id]);
      });

  /// The links of the library, with how many chapters are read.
  Map<String, int> library() => {
    for (final m in db.mangas.filter().favoriteEqualTo(true).findAllSync())
      m.link!: db.chapters.where().mangaIdIsReadEqualTo(m.id, true).countSync(),
  };

  List<String?> languages() =>
      [for (final m in db.mangas.where().findAllSync()) m.lang]..sort();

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
