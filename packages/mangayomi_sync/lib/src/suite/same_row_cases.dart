import 'package:matcher/expect.dart';

import 'sync_suite.dart';

/// What two devices added apart and the host makes one.
extension SameRowCases on SyncSuite {
  void sameRowCases() {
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

    // A source of several languages gives each the same links.
    test('a title in two languages stays two', () {
      Map<String, dynamic> in_(int id, String? lang) => {
        ...manga(id),
        'lang': ?lang,
      };
      engine.handle({
        'manga': [in_(1, 'en')],
      });
      final fromB = engine.handle({
        'manga': [in_(2, 'fr')],
        'chapters': [chapter(22, 2)],
      });
      expect(fromB['mangaClientIdRemap'], isNull);

      // Each is met again by its own language.
      expect(
        engine.handle({
          'manga': [in_(3, 'fr'), in_(4, 'en')],
        })['mangaClientIdRemap'],
        {'3': 2, '4': 1},
      );
      final all = engine.handle({});
      expect(ids(all, 'manga'), unorderedEquals([1, 2]));
      expect((all['chapters'] as List).single['mangaClientId'], 2);

      // A title sent without one is taken for any.
      expect(
        engine.handle({
          'manga': [in_(5, null)],
        })['mangaClientIdRemap'],
        {'5': anyOf(1, 2)},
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

    test('a title has one link with each tracker', () {
      Map<String, dynamic> link(
        int id, {
        int tracker = 2,
        int updatedAt = 10,
      }) => {
        'clientId': id,
        'mangaClientId': 1,
        'syncId': tracker,
        'status': 'READING',
        'itemType': 'MANGA',
        'updatedAt': updatedAt,
      };
      engine.handle({
        'manga': [manga(1)],
        'tracks': [link(41), link(42, tracker: 1)],
      });
      // Linked on another device, or matched anew by an app that drew a new id.
      final fromB = engine.handle({
        'tracks': [link(43, updatedAt: 20)],
      });
      expect(fromB['trackClientIdRemap'], {'43': 41});
      expect(ids(engine.handle({}), 'tracks'), [42, 41]);

      // Taken off under the id that device still calls it by.
      engine.handle({
        'deleted': {
          'tracks': [43],
        },
      });
      expect(ids(engine.handle({}), 'tracks'), [42]);

      // Taken off and linked again before the next sync: the new one stays.
      final anew = engine.handle({
        'tracks': [link(44, tracker: 1, updatedAt: 30)],
        'deleted': {
          'tracks': [42],
        },
      });
      expect(anew['trackClientIdRemap'], {'44': 42});
      final kept = engine.handle({})['tracks'] as List;
      expect((kept.single['clientId'], kept.single['updatedAt']), (42, 30));

      // Matched anew where neither is on the list: the later one holds.
      engine.handle({
        'tracks': [
          {...link(45, tracker: 3), 'mediaId': 7, 'unlisted': true},
        ],
      });
      engine.handle({
        'tracks': [
          {
            ...link(46, tracker: 3, updatedAt: 40),
            'mediaId': 8,
            'unlisted': true,
          },
        ],
      });
      final matched = (engine.handle({})['tracks'] as List).firstWhere(
        (row) => row['syncId'] == 3,
      );
      expect(matched['mediaId'], 8);
    });

    test('a category two devices made apart becomes one, with its titles', () {
      Map<String, dynamic> category(int id, int at, {String kind = 'MANGA'}) =>
          {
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
      Map<String, dynamic> word(
        int id,
        int at, {
        String sentence = 'He ran.',
      }) => {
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

      // Older hosts know a local title by its folder too.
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
  }
}
