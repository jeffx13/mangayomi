import 'dart:convert';

import 'package:matcher/expect.dart';

import 'sync_suite.dart';

/// What of an older row outlasts a newer one.
extension MergeCases on SyncSuite {
  void mergeCases() {
    test('what devices know of a title\'s trackers is put together', () {
      Map<String, dynamic> stored() =>
          (engine.handle({})['manga'] as List).single as Map<String, dynamic>;
      void send(int updatedAt, Map<String, Object?> known) => engine.handle({
        'manga': [
          {...manga(1, updatedAt: updatedAt), ...known},
        ],
      });
      send(10, {
        'trackerIds': '{"mal":1,"off":{"mal":5}}',
        'releasePlan': '{}',
        'seasons': '[1]',
      });

      // Edited later on a device that had not heard of it, and by an older app.
      send(20, {'trackerIds': '{"anilist":2}', 'releasePlan': null});
      expect(jsonDecode(stored()['trackerIds'] as String), {
        'mal': 1,
        'anilist': 2,
        'off': {'mal': 5},
      });
      expect(stored()['releasePlan'], isNull);
      expect(stored()['seasons'], '[1]');
      send(30, {'releasePlan': '{"days":[1]}'});
      send(40, {});
      expect(stored()['releasePlan'], '{"days":[1]}');
      expect(stored()['trackerIds'], contains('anilist'));

      // An older edit that comes late still tells what it knows.
      send(15, {'trackerIds': '{"off":{"mal":-9}}', 'releasePlan': null});
      expect(jsonDecode(stored()['trackerIds'] as String)['off'], {'mal': -9});
      expect(stored()['releasePlan'], '{"days":[1]}');

      // Nothing new, or nothing that can be read, is no change.
      final at = stored()['updatedAt'];
      send(16, {'trackerIds': '{"off":{"mal":5}}'});
      send(17, {'trackerIds': 'x'});
      expect(stored()['updatedAt'], at);
    });

    // A list refresh stores a chapter unread with today's date: the newest row.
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

    // Opening a title in Browse stores a row outside the library: newer, it
    // must not take the title out of it everywhere.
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
      List<(Object?, Object?, Object?)> titles(Map<String, dynamic> response) =>
          [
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

    test('a title two libraries had apart is in the categories of both', () {
      Map<String, dynamic> category(int id, String name) => {
        'clientId': id,
        'name': name,
        'forItemType': 'MANGA',
        'updatedAt': 10,
      };
      List<Object?> categories() =>
          ((engine.handle({})['manga'] as List).single
                  as Map)['categoryClientIds']
              as List;
      engine.handle({
        'categories': [category(1, 'Reading')],
        'manga': [
          {
            ...manga(5),
            'favorite': true,
            'categoryClientIds': [1],
          },
        ],
      });
      engine.handle({
        'categories': [category(2, 'Classics')],
        'manga': [
          {
            ...manga(6, updatedAt: 30),
            'favorite': true,
            'categoryClientIds': [2],
          },
        ],
      });
      expect(categories(), unorderedEquals([1, 2]));

      // Taken out of one of them later, it stays out.
      engine.handle({
        'manga': [
          {
            ...manga(5, updatedAt: 60),
            'favorite': true,
            'categoryClientIds': [2],
          },
        ],
      });
      expect(categories(), [2]);
    });

    test("a word's later review stays beside a newer edit of it", () {
      Map<String, dynamic> word(int updatedAt, Map<String, dynamic> more) => {
        'clientId': 7,
        'word': 'walked',
        'sentence': 'She walked home.',
        'updatedAt': updatedAt,
        ...more,
      };
      engine.handle({
        'words': [
          word(20, {'scheduledAt': 20, 'due': 99, 'stability': 3.5}),
        ],
      });
      // Edited later on a device that reviewed it earlier, then by an app
      // that knows no review at all.
      for (final row in [
        word(30, {
          'meaning': 'went',
          'scheduledAt': 10,
          'due': 50,
          'ankiSent': 'card',
        }),
        word(40, {'meaning': 'went home'}),
      ]) {
        engine.handle({
          'words': [row],
        });
      }
      final stored =
          (engine.handle({'since': 0})['words'] as List).single as Map;
      expect(
        [
          for (final key in ['meaning', 'due', 'stability', 'ankiSent'])
            stored[key],
        ],
        ['went home', 99, 3.5, 'card'],
      );
      // An older review uploaded late changes nothing.
      engine.handle({
        'words': [
          word(5, {'scheduledAt': 5, 'due': 1}),
        ],
      });
      expect((engine.handle({'since': 0})['words'] as List).single['due'], 99);
    });
  }
}
