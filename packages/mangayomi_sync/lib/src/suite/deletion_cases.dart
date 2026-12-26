import 'package:matcher/expect.dart';

import 'sync_suite.dart';

/// What is deleted, what stays deleted and what comes back.
extension DeletionCases on SyncSuite {
  void deletionCases() {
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

    test('a history line removed takes the older ones of its title', () {
      Map<String, dynamic> read(int id, int updatedAt) => {
        'clientId': id,
        'mangaClientId': 1,
        'chapterClientId': 11,
        'itemType': 'MANGA',
        'updatedAt': updatedAt,
      };
      // One row from each device that read before they met, and a later one.
      engine.handle({
        'manga': [manga(1)],
        'chapters': [chapter(11, 1)],
        'histories': [read(51, 10), read(52, 20), read(53, 30)],
      });
      engine.handle({
        'deleted': {
          'histories': [52],
        },
      });
      expect(ids(engine.handle({}), 'histories'), [53]);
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

    // An app that deletes first and adds after sends both in one request.
    test('what a request deletes and brings anew stays', () {
      Map<String, dynamic> category(int id, int updatedAt) => {
        'clientId': id,
        'name': 'Reading',
        'forItemType': 'MANGA',
        'updatedAt': updatedAt,
      };
      engine.handle({
        'categories': [category(5, 10)],
        'manga': [manga(1)],
        'chapters': [chapter(11, 1), chapter(12, 1, url: '/c2')],
      });
      final anew = engine.handle({
        'categories': [category(6, 20)],
        'manga': [manga(2, updatedAt: 20)],
        'chapters': [chapter(21, 2, updatedAt: 20, isRead: true)],
        'deleted': {
          'categories': [5],
          'manga': [1],
          'chapters': [11, 12],
        },
      });
      expect(anew['mangaClientIdRemap'], {'2': 1});
      final all = engine.handle({});
      expect(ids(all, 'categories'), [5]);
      expect(ids(all, 'manga'), [1]);
      expect(ids(all, 'chapters'), [11]);
      expect((all['chapters'] as List).single['isRead'], isTrue);
    });

    test('a device that has a deleted title again brings it back', () {
      engine.handle({
        'manga': [manga(1)],
        'chapters': [chapter(11, 1)],
      });
      now += 10;
      final deleted = engine.handle({
        'deleted': {
          'manga': [1],
        },
      });
      // From a backup, with the dates it had.
      now += 10;
      engine.handle({
        'since': deleted['syncedAt'],
        'manga': [manga(1)],
        'chapters': [chapter(11, 1, isRead: true)],
      });
      final all = engine.handle({'since': deleted['syncedAt']});
      expect(ids(all, 'manga'), [1]);
      expect(ids(all, 'chapters'), [11]);
      expect((all['tombstones'] as Map)['manga'], isEmpty);
    });

    test('an edit of a deleted title goes to the one made anew since', () {
      final before = engine.handle({
        'manga': [manga(1)],
        'chapters': [chapter(11, 1)],
      });
      now += 10;
      engine.handle({
        'deleted': {
          'manga': [1],
        },
      });
      engine.handle({
        'manga': [manga(2, updatedAt: 20)],
        'chapters': [chapter(21, 2, updatedAt: 20)],
      });
      final late = engine.handle({
        'since': before['syncedAt'],
        'manga': [manga(1)],
        'chapters': [chapter(11, 1, updatedAt: 30, isRead: true)],
      });
      expect(late['mangaClientIdRemap'], {'1': 2});
      expect(late['chapterClientIdRemap'], {'11': 21});
      final all = engine.handle({});
      expect(ids(all, 'manga'), [2]);
      expect((all['chapters'] as List).single['isRead'], isTrue);

      // Deleted on a third device too, before it heard of any of this.
      engine.handle({
        'deleted': {
          'manga': [1],
        },
      });
      expect(ids(engine.handle({}), 'manga'), [2]);
    });
  }
}
