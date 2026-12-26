import 'package:matcher/expect.dart';

import '../../mangayomi_sync.dart';
import 'sync_suite.dart';

/// What passes between devices: rows, pages, settings, and what is refused.
extension ExchangeCases on SyncSuite {
  void exchangeCases() {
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

    test('a title keeps one row of choices, the newer, and goes with it', () {
      Map<String, dynamic> picks(int title, int updatedAt, String data) => {
        'clientId': title,
        'mangaClientId': title,
        'data': data,
        'updatedAt': updatedAt,
      };
      engine.handle({
        'manga': [manga(1)],
        'picks': [picks(1, 50, '{"speed":2}')],
      });
      // Added apart on another device, under an id of its own.
      engine.handle({
        'manga': [manga(2)],
        'picks': [picks(2, 40, '{"speed":3}')],
      });
      Map<String, dynamic> held() =>
          (engine.handle({})['picks'] as List).single as Map<String, dynamic>;
      expect((held()['mangaClientId'], held()['data']), (1, '{"speed":2}'));
      engine.handle({
        'picks': [picks(1, 60, '{}')],
      });
      expect(held()['data'], '{}');

      now += 10;
      final since = engine.handle({'since': 0})['syncedAt'];
      now += 10;
      engine.handle({
        'deleted': {
          'manga': [1],
        },
      });
      final after = engine.handle({'since': since});
      expect((after['tombstones'] as Map)['picks'], [1]);
      expect(engine.handle({})['picks'], isEmpty);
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
        'manga': [
          manga(1, updatedAt: now + 10 * 365 * 86400000, name: 'Ahead'),
        ],
      });
      now += 1000;
      engine.handle({
        'manga': [manga(1, updatedAt: now, name: 'Later')],
      });
      expect((engine.handle({})['manga'] as List).single['name'], 'Later');
    });

    test('rows whose title the host does not have are left out', () {
      final response = engine.handle({
        'chapters': [chapter(11, 99)],
      });
      expect(response['chapters'], isEmpty);
      expect(engine.handle({})['chapters'], isEmpty);
    });

    test('saved words reach the other devices, newest wins, deletes too', () {
      Map<String, dynamic> word({
        required int updatedAt,
        String meaning = 'm',
      }) => {
        'clientId': 7,
        'word': 'walked',
        'base': 'walk',
        'lang': 'en',
        'meaning': meaning,
        'dictionary': 'longman',
        'note': 'to go on foot',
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
      expect((pulled['words'] as List).single['dictionary'], 'longman');
      expect((pulled['words'] as List).single['note'], 'to go on foot');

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
        expect(
          (response['totalCounts'] as Map).containsKey('manga'),
          page == 0,
        );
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
        test(
          'a request is refused whole, before anything is stored: $name',
          () {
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
          },
        );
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
  }
}
