import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:test/test.dart';

void main() {
  Map<String, dynamic> manga({
    String link = '/title',
    String? imageUrl,
    String? description,
    List<String> genre = const [],
  }) => {
    'clientId': 1,
    'source': 'Demo',
    'link': link,
    'itemType': 'MANGA',
    'name': 'Title',
    'imageUrl': imageUrl,
    'description': description,
    'genre': genre,
    'updatedAt': 10,
  };

  Map<String, dynamic> request(Map<String, dynamic> row) => {
    'since': 0,
    'manga': [row],
  };

  group('validateSyncRequest', () {
    test('takes a manga whose link a source filled with its own data', () {
      // What the sync server refused in the field: one link over 2000
      // characters stopped every sync of the device.
      final link = '/manga?data=${'x' * 5000}';
      final valid = validateSyncRequest(request(manga(link: link)));
      expect(valid.rows['manga']!.single['link'], link);
    });

    test('still refuses a link past its limit, naming the row', () {
      expect(
        () => validateSyncRequest(request(manga(link: 'x' * 70000))),
        throwsA(
          isA<SyncRequestInvalid>().having(
            (e) => e.message,
            'message',
            'manga[0].link',
          ),
        ),
      );
    });

    test('still refuses a description past its limit', () {
      expect(
        () => validateSyncRequest(request(manga(description: 'x' * 10001))),
        throwsA(isA<SyncRequestInvalid>()),
      );
    });
  });

  group('chapters', () {
    Map<String, dynamic> chapter({String? annotations}) => {
      'clientId': 2,
      'mangaClientId': 1,
      'url': 'ch1',
      'isRead': false,
      'isBookmarked': false,
      'position': '{"cfi":"epubcfi(/6/2!/4/2/1:0)","f":0.1}',
      'annotations': annotations,
      'updatedAt': 10,
    };

    test('carry the book reader\'s place and highlights', () {
      final valid = validateSyncRequest({
        'since': 0,
        'chapters': [chapter(annotations: '[]')],
      });
      final row = valid.rows['chapters']!.single;
      expect(row['position'], contains('epubcfi'));
      expect(row['annotations'], '[]');
    });

    test('carry the list number and the extra mark', () {
      final valid = validateSyncRequest({
        'since': 0,
        'chapters': [
          {...chapter(), 'number': 3.5, 'isExtra': true},
        ],
      });
      final row = valid.rows['chapters']!.single;
      expect(row['number'], 3.5);
      expect(row['isExtra'], true);
    });

    test('carry a local book\'s path, and leave out one too long', () {
      final valid = validateSyncRequest({
        'since': 0,
        'chapters': [
          {...chapter(), 'archivePath': 'Books/Title/Vol 1.epub'},
        ],
      });
      expect(
        valid.rows['chapters']!.single['archivePath'],
        'Books/Title/Vol 1.epub',
      );
      final fitted = fitSyncRow('chapters', {
        ...chapter(),
        'archivePath': 'x' * 70000,
      });
      expect(fitted.tooLong, isNull);
      expect(fitted.row!.containsKey('archivePath'), isFalse);
    });

    test('leave out highlights too long to send, rather than empty them', () {
      final fitted = fitSyncRow('chapters', chapter(annotations: 'x' * 300000));
      expect(fitted.tooLong, isNull);
      expect(fitted.row!.containsKey('annotations'), isFalse);
      expect(fitted.row!['position'], isNotNull);
      final valid = validateSyncRequest({
        'since': 0,
        'chapters': [fitted.row!],
      });
      expect(valid.rows['chapters']!.single.containsKey('annotations'), false);
    });
  });

  group('words', () {
    test(
      'a saved word is kept, a long meaning shortened, a long link left out',
      () {
        final fitted = fitSyncRow('words', {
          'clientId': 3,
          'word': 'walk',
          'meaning': 'x' * 5000,
          'link': 'x' * 70000,
          'updatedAt': 10,
        });
        expect(fitted.tooLong, isNull);
        expect((fitted.row!['meaning'] as String).length, 4000);
        expect(fitted.row!['link'], isNull);
        final valid = validateSyncRequest({
          'since': 0,
          'words': [fitted.row!],
        });
        expect(valid.rows['words']!.single['word'], 'walk');
      },
    );

    test('a word without its text is refused', () {
      expect(
        () => validateSyncRequest({
          'since': 0,
          'words': [
            {'clientId': 3, 'updatedAt': 10},
          ],
        }),
        throwsA(isA<SyncRequestInvalid>()),
      );
    });
  });

  group('the request schema', () {
    Map<String, dynamic> base() => {
      'since': 0,
      'categories': [
        {
          'clientId': 1,
          'name': 'Reading',
          'forItemType': 'MANGA',
          'updatedAt': 10,
        },
      ],
      'manga': [manga()],
      'chapters': [
        {
          'clientId': 2,
          'mangaClientId': 1,
          'url': 'ch1',
          'isRead': false,
          'updatedAt': 10,
        },
      ],
      'deleted': {
        'manga': [5],
      },
      'settings': {
        'data': {'a': 1},
        'updatedAt': 10,
      },
    };

    final mutations = <String, (void Function(Map<String, dynamic>), String)>{
      'a negative since': ((r) => r['since'] = -1, 'since'),
      'a fractional since': ((r) => r['since'] = 1.5, 'since'),
      'a string since': ((r) => r['since'] = '0', 'since'),
      'rows past the cap': (
        (r) => r['chapters'] = List.filled(5001, <String, dynamic>{}),
        'chapters',
      ),
      'a list that is not a list': ((r) => r['manga'] = {}, 'manga'),
      'deleted ids past the cap': (
        (r) => r['deleted'] = {'manga': List.filled(5001, 1)},
        'deleted.manga',
      ),
      'a deleted id of zero': (
        (r) => r['deleted'] = {
          'manga': [0],
        },
        'deleted.manga',
      ),
      'a string deleted id': (
        (r) => r['deleted'] = {
          'manga': ['1'],
        },
        'deleted.manga',
      ),
      'deleted that is not an object': ((r) => r['deleted'] = [], 'deleted'),
      'a client id past the safe integer': (
        (r) => r['categories'][0]['clientId'] = 9007199254740992,
        'categories[0].clientId',
      ),
      'a client id given as 1.0': (
        (r) => r['categories'][0]['clientId'] = 1.0,
        'categories[0].clientId',
      ),
      'a missing required field': (
        (r) => r['categories'][0].remove('name'),
        'categories[0].name',
      ),
      'a null in a field that is not nullable': (
        (r) => r['manga'][0]['status'] = null,
        'manga[0].status',
      ),
      'a string for a boolean': (
        (r) => r['chapters'][0]['isRead'] = 'false',
        'chapters[0].isRead',
      ),
      'a NaN time': (
        (r) => r['manga'][0]['updatedAt'] = double.nan,
        'manga[0].updatedAt',
      ),
      'a time past the safe integer': (
        (r) => r['manga'][0]['updatedAt'] = 1e19,
        'manga[0].updatedAt',
      ),
      'an unknown item type': (
        (r) => r['manga'][0]['itemType'] = 'COMIC',
        'manga[0].itemType',
      ),
      'an unknown status': (
        (r) => r['manga'][0]['status'] = 'LOST',
        'manga[0].status',
      ),
      'more genres than the cap': (
        (r) => r['manga'][0]['genre'] = List.filled(201, 'g'),
        'manga[0].genre',
      ),
      'a genre over its length': (
        (r) => r['manga'][0]['genre'] = ['g' * 101],
        'manga[0].genre',
      ),
      'more category ids than the cap': (
        (r) => r['manga'][0]['categoryClientIds'] = List.filled(201, 1),
        'manga[0].categoryClientIds',
      ),
      'a row that is not an object': ((r) => r['manga'] = [1], 'manga[0]'),
      'settings that are not an object': (
        (r) => r['settings'] = {'data': 1, 'updatedAt': 10},
        'settings',
      ),
      'settings without a time': (
        (r) => r['settings'] = {'data': {}},
        'settings',
      ),
      'settings over their size': (
        (r) => r['settings'] = {
          'data': {'x': 'x' * 1048576},
          'updatedAt': 10,
        },
        'settings',
      ),
    };

    for (final MapEntry(key: name, value: (mutate, at)) in mutations.entries) {
      test('refuses $name', () {
        final request = base();
        mutate(request);
        expect(
          () => validateSyncRequest(request),
          throwsA(
            isA<SyncRequestInvalid>().having(
              (e) => e.message,
              'message',
              startsWith(at),
            ),
          ),
        );
      });
    }

    test('a request that is not an object', () {
      expect(() => validateSyncRequest([]), throwsA(isA<SyncRequestInvalid>()));
    });

    test('takes the base request, and drops fields it does not know', () {
      final request = base();
      request['manga'][0]['surprise'] = 'x';
      final valid = validateSyncRequest(request);
      expect(valid.rows['manga']!.single.containsKey('surprise'), isFalse);
      expect(valid.settings!['updatedAt'], 10);
    });

    test('fitSyncRow shortens a genre list to the cap', () {
      final fitted = fitSyncRow('manga', manga(genre: List.filled(300, 'g')));
      expect(fitted.row!['genre'], hasLength(200));
      expect(() => validateSyncRequest(request(fitted.row!)), returnsNormally);
    });
  });

  group('fitSyncRow', () {
    test('leaves a row that fits as it is', () {
      final row = manga(description: 'Short');
      final fitted = fitSyncRow('manga', row);
      expect(fitted.tooLong, isNull);
      expect(identical(fitted.row, row), isTrue);
    });

    test('shortens text that is only shown, and the request then passes', () {
      final row = manga(description: 'x' * 12000, genre: ['g' * 150, 'ok']);
      final fitted = fitSyncRow('manga', row);
      expect(fitted.tooLong, isNull);
      expect((fitted.row!['description'] as String).length, 10000);
      expect(fitted.row!['genre'], ['g' * 100, 'ok']);
      // The device's own row is not changed.
      expect((row['description'] as String).length, 12000);
      expect(() => validateSyncRequest(request(fitted.row!)), returnsNormally);
    });

    test('never cuts a character in two', () {
      final text = '${'x' * 9999}😀';
      final fitted = fitSyncRow('manga', manga(description: '${text}more'));
      expect(fitted.row!['description'], 'x' * 9999);
    });

    test('leaves out a cover address over its limit', () {
      final fitted = fitSyncRow('manga', manga(imageUrl: 'x' * 70000));
      expect(fitted.tooLong, isNull);
      expect(fitted.row!['imageUrl'], isNull);
      expect(fitted.row!['link'], '/title');
    });

    test('leaves out a tracking address that is not a web address', () {
      final fitted = fitSyncRow('tracks', {
        'clientId': 1,
        'mangaClientId': 2,
        'status': 'READING',
        'itemType': 'MANGA',
        'trackingUrl': 'javascript:alert(1)',
        'updatedAt': 10,
      });
      expect(fitted.row!['trackingUrl'], isNull);
    });

    test('cannot fit a link: it names the field instead', () {
      final fitted = fitSyncRow('manga', manga(link: 'x' * 70000));
      expect(fitted.row, isNull);
      expect(fitted.tooLong, 'link');
    });

    test('cannot fit a chapter url either', () {
      final fitted = fitSyncRow('chapters', {
        'clientId': 1,
        'mangaClientId': 2,
        'url': 'x' * 70000,
        'updatedAt': 10,
      });
      expect(fitted.tooLong, 'url');
    });
  });
}
