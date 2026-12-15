// The suite every SyncStore runs: the engine's rules end to end on that
// store, then what the engine relies on the store for. Test functions come
// from the caller, so a Flutter test and a plain Dart test can both run it.
import 'dart:async';

import 'package:matcher/expect.dart';

import 'mangayomi_sync.dart';

typedef TestBody = FutureOr<void> Function();

/// Registers the suite with the caller's test functions. [openStore] gives
/// a new, empty store before each test; [closeStore] disposes of it after.
void syncStoreSuite({
  required void Function(String description, TestBody body) test,
  required void Function(TestBody body) setUp,
  required void Function(TestBody body) tearDown,
  required FutureOr<SyncStore> Function() openStore,
  FutureOr<void> Function(SyncStore store)? closeStore,
}) {
  late SyncStore store;
  late int now;
  late SyncEngine engine;

  setUp(() async {
    store = await openStore();
    now = 1000000;
    engine = SyncEngine(store, clock: () => now);
  });

  tearDown(() async {
    await closeStore?.call(store);
  });

  Map<String, dynamic> manga(
    int clientId, {
    String link = '/title',
    int updatedAt = 10,
    String name = 'Title',
  }) => {
    'clientId': clientId,
    'source': 'Demo',
    'link': link,
    'itemType': 'MANGA',
    'name': name,
    'updatedAt': updatedAt,
  };

  Map<String, dynamic> chapter(
    int clientId,
    int mangaClientId, {
    String url = '/c1',
    int updatedAt = 10,
    bool isRead = false,
  }) => {
    'clientId': clientId,
    'mangaClientId': mangaClientId,
    'name': 'Chapter',
    'url': url,
    'isRead': isRead,
    'updatedAt': updatedAt,
  };

  List<int> ids(Map<String, dynamic> response, String entity) => [
    for (final row in response[entity] as List) row['clientId'] as int,
  ];

  test('what one device uploads reaches the other, not itself', () {
    final fromA = engine.handle({
      'since': 0,
      'manga': [manga(1)],
      'chapters': [chapter(11, 1)],
    });
    expect(ids(fromA, 'manga'), isEmpty);
    expect(fromA['syncedAt'], isA<int>());
    expect(fromA['hasMore'], isFalse);

    now += 10;
    final toB = engine.handle({'since': 0});
    expect(ids(toB, 'manga'), [1]);
    expect(ids(toB, 'chapters'), [11]);
    expect((toB['manga'] as List).single['name'], 'Title');
    expect(toB['totalCounts'], containsPair('manga', 1));

    // Nothing new since.
    final again = engine.handle({'since': toB['syncedAt']});
    expect(ids(again, 'manga'), isEmpty);
  });

  test('an edit made offline still reaches a device that synced since', () {
    engine.handle({
      'since': 0,
      'manga': [manga(1)],
    });
    now = 2000000;
    final b = engine.handle({'since': 0});

    // A read the title offline before B synced, and uploads it only now.
    now = 3000000;
    engine.handle({
      'since': 0,
      'manga': [manga(1, updatedAt: 1500000, name: 'Read offline')],
    });

    final toB = engine.handle({'since': b['syncedAt']});
    expect((toB['manga'] as List).single['name'], 'Read offline');
  });

  test('the newest version wins, by the uploading device clock', () {
    engine.handle({
      'manga': [manga(1, updatedAt: 50, name: 'New')],
    });
    engine.handle({
      'manga': [manga(1, updatedAt: 40, name: 'Old')],
    });
    expect((engine.handle({})['manga'] as List).single['name'], 'New');
  });

  test('a date far ahead counts as now, so later edits still win', () {
    engine.handle({
      'manga': [manga(1, updatedAt: now + 10 * 365 * 86400000, name: 'Ahead')],
    });
    now += 1000;
    engine.handle({
      'manga': [manga(1, updatedAt: now, name: 'Later')],
    });
    expect((engine.handle({})['manga'] as List).single['name'], 'Later');
  });

  test('a title two devices added apart becomes one', () {
    engine.handle({
      'manga': [manga(1)],
    });

    final fromB = engine.handle({
      'manga': [manga(2)],
      'chapters': [chapter(22, 2)],
    });
    expect(fromB['mangaClientIdRemap'], {'2': 1});

    // A later upload under the old id still lands on the one title.
    engine.handle({
      'chapters': [chapter(23, 2, url: '/c2')],
    });
    final all = engine.handle({});
    expect(ids(all, 'manga'), [1]);
    expect(
      [for (final c in all['chapters'] as List) c['mangaClientId']],
      [1, 1],
    );
  });

  test('a chapter two devices tracked apart becomes one', () {
    engine.handle({
      'manga': [manga(1)],
      'chapters': [chapter(11, 1)],
    });
    final fromB = engine.handle({
      'chapters': [chapter(12, 1, updatedAt: 20, isRead: true)],
      'histories': [
        {
          'clientId': 31,
          'mangaClientId': 1,
          'chapterClientId': 12,
          'itemType': 'MANGA',
          'updatedAt': 20,
        },
      ],
    });
    expect(fromB['chapterClientIdRemap'], {'12': 11});

    final all = engine.handle({});
    expect(ids(all, 'chapters'), [11]);
    expect((all['chapters'] as List).single['isRead'], isTrue);
    expect((all['histories'] as List).single['chapterClientId'], 11);
  });

  // A list refresh stores a chapter as unread with today's date, which says
  // nothing about the reader: as the newest row it undid reading done on a
  // device that had not synced yet.
  test('a chapter one device only listed keeps what another read', () {
    Map<String, dynamic> read(int id, String url, int at) => {
      ...chapter(id, 1, url: url, updatedAt: at, isRead: true),
      'isBookmarked': true,
      'lastPageRead': '1',
      'position': '{"f":0.5}',
    };
    engine.handle({
      'manga': [manga(1)],
      'chapters': [
        read(11, '/c1', 10),
        chapter(12, 1, url: '/c2', updatedAt: 50),
      ],
    });

    final fromB = engine.handle({
      'chapters': [
        {...chapter(21, 1, url: '/c1', updatedAt: 40), 'name': 'New name'},
        read(22, '/c2', 20),
      ],
    });

    // B gets both back, newer than its own, so it takes them.
    final back = (fromB['chapters'] as List).cast<Map<String, dynamic>>();
    expect(
      [for (final c in back) (c['clientId'], c['name'], c['updatedAt'])],
      [(11, 'New name', 41), (12, 'Chapter', 51)],
    );
    for (final c in (engine.handle({})['chapters'] as List).cast<Map>()) {
      expect(c['isRead'], isTrue);
      expect(c['isBookmarked'], isTrue);
      expect(c['position'], '{"f":0.5}');
    }
  });

  test('marking a chapter unread still reaches the other devices', () {
    engine.handle({
      'manga': [manga(1)],
      'chapters': [chapter(11, 1, isRead: true)],
    });
    engine.handle({
      'chapters': [
        {...chapter(11, 1, updatedAt: 20), 'lastPageRead': '1'},
      ],
    });
    final all = engine.handle({});
    expect((all['chapters'] as List).single['isRead'], isFalse);
  });

  // Opening a title in Browse stores a row outside the library, and the
  // newer of the two took the title out of it everywhere.
  test('a title in one library stays when another device only opened it', () {
    engine.handle({
      'manga': [
        {...manga(1), 'favorite': true, 'dateAdded': 5},
        manga(2, link: '/b', updatedAt: 50),
      ],
    });
    final fromB = engine.handle({
      'manga': [
        manga(3, updatedAt: 40),
        {...manga(4, link: '/b', updatedAt: 20), 'favorite': true},
      ],
    });
    List<(Object?, Object?, Object?)> titles(Map<String, dynamic> response) => [
      for (final m in response['manga'] as List)
        (m['clientId'], m['favorite'], m['updatedAt']),
    ];
    expect(titles(fromB), [(1, true, 41), (2, true, 51)]);

    // Once they are one title, taking it out of the library counts.
    engine.handle({
      'manga': [
        {...manga(1, updatedAt: 60), 'favorite': false},
      ],
    });
    expect(titles(engine.handle({})), [(2, true, 51), (1, false, 60)]);
  });

  test('a category two devices made apart becomes one, with its titles', () {
    Map<String, dynamic> category(int id, int at, {String kind = 'MANGA'}) => {
      'clientId': id,
      'name': 'Reading',
      'forItemType': kind,
      'updatedAt': at,
    };
    final a = engine.handle({
      'categories': [category(1, 30)],
    });
    now += 10;
    final fromB = engine.handle({
      'since': a['syncedAt'],
      'categories': [category(2, 20), category(3, 20, kind: 'ANIME')],
      'manga': [
        {
          ...manga(5),
          'categoryClientIds': [2],
        },
      ],
    });
    expect(fromB['categoryClientIdRemap'], {'2': 1});

    final all = engine.handle({});
    expect(ids(all, 'categories'), unorderedEquals([1, 3]));
    expect((all['manga'] as List).single['categoryClientIds'], [1]);

    // One renamed, its old name then given to a new one: two categories.
    engine.handle({
      'categories': [
        category(4, 50),
        {...category(1, 50), 'name': 'Finished'},
      ],
    });
    final after = (engine.handle({})['categories'] as List).cast<Map>();
    expect(
      {for (final c in after) c['clientId']: c['name']},
      {1: 'Finished', 3: 'Reading', 4: 'Reading'},
    );
  });

  test('a word saved on two devices becomes one', () {
    Map<String, dynamic> word(int id, int at, {String sentence = 'He ran.'}) =>
        {
          'clientId': id,
          'word': 'ran',
          'sentence': sentence,
          'meaning': 'from $id',
          'updatedAt': at,
        };
    engine.handle({
      'words': [word(1, 10)],
    });
    final fromB = engine.handle({
      'words': [word(2, 20), word(3, 20, sentence: 'She ran.')],
    });
    expect(fromB['wordClientIdRemap'], {'2': 1});
    final all = (engine.handle({})['words'] as List).cast<Map>();
    expect(
      {for (final w in all) w['clientId']: w['meaning']},
      {1: 'from 2', 3: 'from 3'},
    );
  });

  // An EPUB's section ids repeat from volume to volume, and each device may
  // call its folder something else.
  test('the volumes of a local title keep their chapters apart', () {
    Map<String, dynamic> series(int id, String folder) => {
      ...manga(id, link: '$folder/Series'),
      'localKey': 'Series',
      'source': 'local',
      'itemType': 'NOVEL',
      'isLocalArchive': true,
      'favorite': true,
    };
    Map<String, dynamic> section(int id, int title, String file) => {
      ...chapter(id, title, url: 'item1', isRead: true),
      'archivePath': file,
    };
    final fromA = engine.handle({
      'manga': [series(1, 'Books')],
      'chapters': [
        section(11, 1, 'Books/Series/Vol 1.epub'),
        section(12, 1, 'Books/Series/Vol 2.epub'),
      ],
    });
    expect(fromA['chapterClientIdRemap'], isNull);

    final fromB = engine.handle({
      'manga': [series(2, 'Novels')],
      'chapters': [section(22, 2, 'Novels/Series/Vol 2.epub')],
    });
    expect(fromB['mangaClientIdRemap'], {'2': 1});
    expect(fromB['chapterClientIdRemap'], {'22': 12});
    expect(ids(engine.handle({}), 'chapters'), [11, 12]);

    // From a device that has a Series in two folders.
    final other = engine.handle({
      'manga': [
        {...series(4, 'Comics'), 'localKey': ''},
      ],
    });
    expect(other['mangaClientIdRemap'], isNull);

    // Hosts used to know a local title by its folder too.
    store.transaction(
      () => store.put(
        store.get('manga', 1)!
          ..naturalKey = 'NOVEL\u001flocal\u001fBooks/Series',
      ),
    );
    final fromC = engine.handle({
      'manga': [series(3, 'Books')],
    });
    expect(fromC['mangaClientIdRemap'], {'3': 1});
  });

  test('rows whose title the host does not have are left out', () {
    final response = engine.handle({
      'chapters': [chapter(11, 99)],
    });
    expect(response['chapters'], isEmpty);
    expect(engine.handle({})['chapters'], isEmpty);
  });

  test('deleting a title deletes what belongs to it, for every device', () {
    engine.handle({
      'manga': [manga(1)],
      'chapters': [chapter(11, 1)],
      'tracks': [
        {
          'clientId': 41,
          'mangaClientId': 1,
          'itemType': 'MANGA',
          'updatedAt': 10,
        },
      ],
    });
    final before = engine.handle({});

    now += 10;
    engine.handle({
      'deleted': {
        'manga': [1],
      },
    });

    final after = engine.handle({'since': before['syncedAt']});
    final tombstones = after['tombstones'] as Map<String, dynamic>;
    expect(tombstones['manga'], [1]);
    expect(tombstones['chapters'], [11]);
    expect(tombstones['tracks'], [41]);
    expect(engine.handle({})['manga'], isEmpty);
  });

  test('a title edited offline after its deletion stays deleted', () {
    engine.handle({
      'manga': [manga(1)],
      'chapters': [chapter(11, 1)],
    });
    final before = engine.handle({});
    now += 10;
    engine.handle({
      'deleted': {
        'manga': [1],
      },
    });
    now += 10;
    final late = engine.handle({
      'since': before['syncedAt'],
      'manga': [manga(1, updatedAt: now)],
      'chapters': [chapter(11, 1, updatedAt: now, isRead: true)],
    });
    expect(engine.handle({})['manga'], isEmpty);
    expect(engine.handle({})['chapters'], isEmpty);
    final tombstones = late['tombstones'] as Map<String, dynamic>;
    expect(tombstones['manga'], [1]);
    expect(tombstones['chapters'], [11]);
  });

  test('saved words reach the other devices, newest wins, deletes too', () {
    Map<String, dynamic> word({required int updatedAt, String meaning = 'm'}) =>
        {
          'clientId': 7,
          'word': 'walked',
          'base': 'walk',
          'lang': 'en',
          'meaning': meaning,
          'sentence': 'She walked home.',
          'bookTitle': 'Book',
          'createdAt': 5,
          'updatedAt': updatedAt,
        };
    engine.handle({
      'words': [word(updatedAt: 10)],
    });
    engine.handle({
      'words': [word(updatedAt: 5, meaning: 'older')],
    });
    final pulled = engine.handle({'since': 0});
    expect((pulled['words'] as List).single['meaning'], 'm');
    expect((pulled['words'] as List).single['base'], 'walk');

    now += 10;
    engine.handle({
      'deleted': {
        'words': [7],
      },
    });
    final after = engine.handle({'since': pulled['syncedAt']});
    expect((after['tombstones'] as Map<String, dynamic>)['words'], [7]);
    expect(engine.handle({})['words'], isEmpty);
  });

  test('a large library comes in pages, then the watermark', () {
    engine = SyncEngine(store, clock: () => now, pageSize: 2);
    engine.handle({
      'categories': [
        {'clientId': 1, 'name': 'c', 'forItemType': 'MANGA', 'updatedAt': 1},
      ],
      'manga': [for (var i = 1; i <= 5; i++) manga(i, link: '/t$i')],
    });

    final seen = <int>[];
    final seenCategories = <int>[];
    Map<String, dynamic>? cursors;
    for (var page = 0; ; page++) {
      final response = engine.handle({'since': 0, 'cursors': ?cursors});
      seen.addAll(ids(response, 'manga'));
      seenCategories.addAll(ids(response, 'categories'));
      expect((response['totalCounts'] as Map).containsKey('manga'), page == 0);
      if (response['hasMore'] != true) {
        expect(response['syncedAt'], isA<int>());
        break;
      }
      expect(response['syncedAt'], isNull);
      cursors = Map<String, dynamic>.from(response['cursors'] as Map);
    }
    expect(seen, [1, 2, 3, 4, 5]);
    expect(seenCategories, [1]);
  });

  test('settings: the newest wins and reaches the other devices', () {
    final fromA = engine.handle({
      'settings': {
        'data': {'theme': 'dark'},
        'updatedAt': 10,
      },
    });
    expect(fromA['settings'], isNull);

    engine.handle({
      'settings': {
        'data': {'theme': 'light'},
        'updatedAt': 5,
      },
    });
    final toB = engine.handle({'since': 0});
    expect(toB['settings'], {
      'data': {'theme': 'dark'},
      'updatedAt': 10,
    });
  });

  test('the host clock going back never reuses a stamp', () {
    final first = engine.handle({
      'manga': [manga(1)],
    });
    now -= 500000;
    engine.handle({
      'manga': [manga(2, link: '/other')],
    });
    // Still after the first sync, so the device that made it gets it.
    final next = engine.handle({'since': first['syncedAt']});
    expect(ids(next, 'manga'), [2]);
  });

  {
    for (final (name, request) in [
      ('not an object', <Object?>[]),
      (
        'a clientId of 0',
        {
          'manga': [manga(0)],
        },
      ),
      (
        'an unknown item type',
        {
          'manga': [
            {...manga(1), 'itemType': 'COMIC'},
          ],
        },
      ),
      (
        'a text too long',
        {
          'manga': [
            {...manga(1), 'name': 'x' * 501},
          ],
        },
      ),
      (
        'a tracking URL that is not web',
        {
          'tracks': [
            {
              'clientId': 1,
              'mangaClientId': 1,
              'itemType': 'MANGA',
              'trackingUrl': 'javascript:alert(1)',
              'updatedAt': 1,
            },
          ],
        },
      ),
      (
        'too many rows',
        {
          'categories': [
            for (var i = 1; i <= maxRowsPerEntity + 1; i++)
              {
                'clientId': i,
                'name': 'c',
                'forItemType': 'MANGA',
                'updatedAt': 1,
              },
          ],
        },
      ),
    ]) {
      test('a request is refused whole, before anything is stored: $name', () {
        final valid = manga(7, link: '/valid');
        expect(
          () => engine.handle(
            request is Map<String, dynamic>
                ? {
                    ...request,
                    'manga': [...?request['manga'] as List?, valid],
                  }
                : request,
          ),
          throwsA(isA<SyncRequestInvalid>()),
        );
        expect(engine.handle({})['manga'], isEmpty);
      });
    }
  }

  test('fields a device has no business sending are not kept', () {
    engine.handle({
      'manga': [
        {...manga(1), 'injected': 'x'},
      ],
    });
    final row = (engine.handle({})['manga'] as List).single as Map;
    expect(row.containsKey('injected'), isFalse);
  });

  // -----------------------------------------------------------------------
  // The store itself
  // -----------------------------------------------------------------------

  StoredRow row(
    String entity,
    int clientId, {
    int receivedAt = 1,
    bool deleted = false,
    String? key,
    int? parent,
  }) => StoredRow(
    entity: entity,
    clientId: clientId,
    receivedAt: receivedAt,
    updatedAt: 1,
    deleted: deleted,
    naturalKey: key,
    parentClientId: parent,
    data: deleted ? null : '{}',
  );

  test('store: a row is replaced under its entity and clientId', () {
    store.transaction(() {
      store.put(row('manga', 1, receivedAt: 5));
      store.put(row('manga', 1, receivedAt: 6, key: 'k'));
      store.put(row('chapters', 1, receivedAt: 7));
    });
    expect(store.get('manga', 1)!.receivedAt, 6);
    expect(store.get('manga', 1)!.naturalKey, 'k');
    expect(store.get('chapters', 1)!.receivedAt, 7);
    expect(store.get('manga', 2), isNull);
  });

  test('store: a failed transaction keeps nothing it wrote', () {
    store.transaction(() => store.put(row('manga', 1)));
    expect(
      () => store.transaction(() {
        store.put(row('manga', 2));
        store.put(row('manga', 1, receivedAt: 9));
        throw StateError('stop');
      }),
      throwsA(isA<StateError>()),
    );
    expect(store.get('manga', 2), isNull);
    expect(store.get('manga', 1)!.receivedAt, 1);
  });

  test('store: changes come oldest first, after the cursor, limited', () {
    store.transaction(() {
      for (final (id, at) in [(1, 30), (2, 10), (3, 20), (4, 40)]) {
        store.put(row('manga', id, receivedAt: at));
      }
      store.put(row('manga', 5, receivedAt: 25, deleted: true));
      store.put(row('chapters', 6, receivedAt: 15, deleted: true));
    });
    final page = store.changes(
      entity: 'manga',
      deleted: false,
      after: 10,
      limit: 2,
    );
    expect([for (final r in page) r.clientId], [3, 1]);
    expect(store.countChanges(entity: 'manga', deleted: false, after: 10), 3);
    final tombstones = store.changes(deleted: true, after: 0, limit: 10);
    expect([for (final r in tombstones) r.clientId], [6, 5]);
    expect(store.countChanges(deleted: true, after: 20), 1);
  });

  test('store: natural keys and children only find live rows', () {
    store.transaction(() {
      store.put(row('manga', 1, key: 'a', deleted: true));
      store.put(row('manga', 2, key: 'a'));
      store.put(row('chapters', 3, parent: 2));
      store.put(row('chapters', 4, parent: 2, deleted: true));
      store.put(row('tracks', 5, parent: 2));
    });
    expect(store.liveByNaturalKey('manga', 'a')!.clientId, 2);
    expect(store.liveByNaturalKey('manga', 'b'), isNull);
    expect(store.liveByNaturalKey('chapters', 'a'), isNull);
    expect(
      [for (final r in store.liveChildren('chapters', 2)) r.clientId],
      [3],
    );
  });

  test('store: text survives as stored, separators and all', () {
    const text = 'a\u001fb\u0000c é 漫画 🙂';
    store.transaction(
      () => store.put(
        StoredRow(
          entity: 'manga',
          clientId: 1,
          receivedAt: 1,
          updatedAt: 1,
          naturalKey: 'MANGA\u001fsrc\u001f/x',
          data: '{"name":"$text"}',
        ),
      ),
    );
    expect(store.get('manga', 1)!.data, '{"name":"$text"}');
    expect(
      store.liveByNaturalKey('manga', 'MANGA\u001fsrc\u001f/x')!.clientId,
      1,
    );
  });
}
