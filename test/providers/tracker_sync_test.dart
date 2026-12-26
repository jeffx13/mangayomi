import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/models/tracker_ids.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/providers/track_providers.dart';
import 'package:mangayomi/services/trackers/seasons.dart';
import 'package:mangayomi/services/trackers/source_links.dart';
import 'package:mangayomi/modules/title/add_to_library.dart';
import 'package:mangayomi/modules/title/counting.dart';
import 'package:mangayomi/modules/title/mark_read_offer.dart';
import 'package:mangayomi/modules/title/widgets/tracker_search_widget.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/providers/tracker_links.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../support/test_app.dart';
import '../support/pump_until.dart';
import '../support/test_db.dart';

/// Stands for the reader or player: a provider gone as soon as it is left.
final _screen = Provider.autoDispose<TrackerSync>(
  (ref) => ref.read(trackerSyncProvider.notifier),
);

/// Answers every request the trackers make.
void _answer(http.Response Function(http.Request) body) {
  MClient.rhttpPool.clear();
  MClient.rhttpPool[(
    'dart',
    false,
    MClient.defaultRequestTimeout,
    MClient.defaultConnectTimeout,
    true,
    null,
  )] = MockClient(
    (request) async => body(request),
  );
}

void _answerLater(Future<http.Response> Function(http.Request) body) {
  MClient.rhttpPool.clear();
  MClient.rhttpPool[(
    'dart',
    false,
    MClient.defaultRequestTimeout,
    MClient.defaultConnectTimeout,
    true,
    null,
  )] = MockClient(
    body,
  );
}

/// Answers as before where [first] has no answer of its own.
void _answerFirst(http.Response? Function(http.Request) first) {
  final before = MClient.rhttpPool.values.single as MockClient;
  _answerLater((request) async {
    final again = http.Request(request.method, request.url)
      ..headers.addAll(request.headers)
      ..body = request.body;
    return first(request) ??
        await http.Response.fromStream(await before.send(again));
  });
}

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

void main() {
  late final Isar db;
  setUpAll(() async {
    db = await openTestDb();
  });
  setUp(
    () => db.writeTxnSync(() {
      db.tracks.clearSync();
      db.trackPreferences.clearSync();
    }),
  );
  tearDown(MClient.rhttpPool.clear);

  void signIn(int syncId) => db.writeTxnSync(
    () => db.trackPreferences.putSync(
      TrackPreference(
        syncId: syncId,
        username: '7',
        oAuth: jsonEncode(
          OAuth(
            accessToken: 't',
            expiresIn: DateTime(2100).millisecondsSinceEpoch,
          ).toJson(),
        ),
      ),
    ),
  );

  Track store(int syncId, int read) {
    final track = Track(
      mangaId: 1,
      syncId: syncId,
      mediaId: 4,
      libraryId: 9,
      lastChapterRead: read,
      totalChapter: 0,
      status: TrackStatus.reading,
    );
    db.writeTxnSync(() => db.tracks.putSync(track));
    return track;
  }

  TrackerSync sync() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container.read(trackerSyncProvider.notifier);
  }

  test('a counted one is shown at once and taken back by Undo', () async {
    signIn(2);
    final row = store(2, 40);
    var asked = 0;
    _answer((request) {
      asked++;
      return _json({});
    });

    final undo = await sync().countOne([row], ItemType.manga);
    expect(db.tracks.getSync(row.id!)!.lastChapterRead, 41);
    expect(countedFigure([db.tracks.getSync(row.id!)!]), '41');

    undo();
    await dbWriteQueue.run(() {});
    expect(db.tracks.getSync(row.id!)!.lastChapterRead, 40);
    expect(db.tracks.getSync(row.id!)!.pendingSync ?? false, isFalse);
    expect(asked, 0);
  });

  test('tracker updates outlive the reader or player that sent them', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final subscription = container.listen(_screen, (_, _) {});
    final sync = subscription.read();
    // The screen is left while the tracker is still answering.
    subscription.close();
    await container.pump();

    expect(container.exists(_screen), isFalse);
    expect(container.exists(trackerSyncProvider), isTrue);
    // The answer is written through the sync's own Ref, still usable.
    expect(
      identical(container.read(trackerSyncProvider.notifier), sync),
      isTrue,
    );
  });

  Track only() => db.tracks.where().findFirstSync()!;

  test('linking writes nothing and says what the list holds', () async {
    final sent = <String>[];
    Map<String, Object>? held;
    _answer((request) {
      sent.add(request.method);
      return _json({'num_chapters': 20, 'my_list_status': ?held});
    });
    signIn(1);
    final found = TrackSearch(syncId: 1, mediaId: 4, title: 'Found');

    await sync().link(found, 1, ItemType.manga, 1);

    expect(only().unlisted, isTrue);
    expect(only().totalChapter, 20);

    held = {'status': 'on_hold', 'num_chapters_read': 7, 'score': 8};
    await sync().link(found, 1, ItemType.manga, 1);

    expect(only().unlisted, isNull);
    expect(only().status, TrackStatus.onHold);
    expect(only().lastChapterRead, 7);
    expect(sent, ['GET', 'GET']);
  });

  test('the first chapter read puts a linked title on the list', () async {
    Map<String, String>? sent;
    _answer((request) {
      if (request.method != 'PUT') return _json({'num_chapters': 20});
      sent = request.bodyFields;
      return _json({
        'status': 'reading',
        'num_chapters_read': 1,
        'score': 0,
        'start_date': request.bodyFields['start_date'],
      });
    });
    signIn(1);
    final row = store(1, 0)
      ..status = TrackStatus.planToRead
      ..unlisted = true;
    db.writeTxnSync(() => db.tracks.putSync(row));

    await sync().advance(row, ItemType.manga, to: 1);

    expect(sent!['status'], 'reading');
    expect(sent!['num_chapters_read'], '1');
    expect(sent!['start_date'], isNotNull);
    expect(sent, isNot(contains('score')));
    expect(only().unlisted, isNull);
  });

  test('a look-up that fails is not a title that is not listed', () async {
    _answer((request) => _json({'message': 'down'}, 500));
    signIn(1);
    final row = store(1, 5);

    await expectLater(sync().look(row, ItemType.manga), throwsA(anything));
    expect(only().unlisted, isNull);
    expect(only().lastChapterRead, 5);

    db.writeTxnSync(() => db.tracks.clearSync());
    await expectLater(
      sync().link(TrackSearch(mediaId: 4), 1, ItemType.manga, 1),
      throwsA(anything),
    );
    expect(db.tracks.countSync(), 0);
  });

  test('an entry deleted on the site is dropped, or added anew', () async {
    Map<String, dynamic>? sent;
    _answer((request) {
      final asked = jsonDecode(request.body) as Map<String, dynamic>;
      if (!'${asked['query']}'.contains('mutation')) {
        return _json({
          'data': {
            'Page': {'mediaList': []},
          },
        });
      }
      sent = asked['variables'] as Map<String, dynamic>;
      return _json({
        'data': {
          'SaveMediaListEntry': {'id': 12},
        },
      });
    });
    signIn(2);

    await sync().look(store(2, 5), ItemType.manga);

    expect(only().unlisted, isTrue);
    expect(only().lastChapterRead, 0);
    expect(only().libraryId, isNull);
    expect(sent, isNull);

    db.writeTxnSync(() => db.tracks.clearSync());
    await sync().advance(store(2, 5), ItemType.manga, to: 6);

    expect(sent!['mediaId'], 4);
    expect(sent!['progress'], 6);
    expect(sent!['status'], 'CURRENT');
    expect(only().libraryId, 12);
  });

  /// MyAnimeList with the entry [held], or none where that is empty; out of
  /// reach while [offline]; [meanwhile] runs as it is sent something. Returns
  /// what it was sent.
  List<Map<String, String>> myAnimeList(
    Map<String, Object> held, {
    int total = 20,
    bool Function()? offline,
    void Function()? meanwhile,
  }) {
    final sent = <Map<String, String>>[];
    _answer((request) {
      if (offline?.call() ?? false) throw http.ClientException('offline');
      if (request.method != 'PUT') {
        return _json({
          'num_chapters': total,
          if (held.isNotEmpty) 'my_list_status': held,
        });
      }
      meanwhile?.call();
      final fields = {...request.bodyFields}..remove('is_rereading');
      sent.add(fields);
      held.addAll({
        if (held.isEmpty) 'score': 0,
        for (final MapEntry(:key, :value) in fields.entries)
          key: int.tryParse(value) ?? value,
      });
      return _json(held);
    });
    signIn(1);
    return sent;
  }

  Map<String, Object> onSite(int read, {String status = 'reading'}) => {
    'status': status,
    'num_chapters_read': read,
    'score': 8,
  };

  test('one counted while the one before is on its way waits for its own '
      'Undo', () async {
    final sent = myAnimeList(onSite(4));
    final row = store(1, 4);
    final counting = sync();
    await counting.countOne([row], ItemType.manga);
    final undo = await counting.countOne([row], ItemType.manga);
    expect(only().lastChapterRead, 6);
    await pumpEventQueue(times: 200);
    expect(sent.map((fields) => fields['num_chapters_read']), ['5']);

    undo();
    await pumpEventQueue(times: 200);
    expect(only().lastChapterRead, 5);
    expect(only().pendingSync, isFalse);
    expect(sent, hasLength(1));
  });

  test('what is sent never takes a tracker backwards', () async {
    final held = onSite(10);
    final sent = myAnimeList(held);

    await sync().advance(store(1, 4), ItemType.manga, to: 5);

    expect(sent, isEmpty);
    expect(only().lastChapterRead, 10);
    expect(only().pendingSync, isFalse);

    held['num_chapters_read'] = 3;
    await sync().advance(only(), ItemType.manga, to: 11);

    expect(sent.single['num_chapters_read'], '11');

    // Finished there, it stays so.
    held.addAll(onSite(20, status: 'completed'));
    await sync().advance(only(), ItemType.manga, to: 12);

    expect(sent, hasLength(1));
    expect(only().status, TrackStatus.completed);
    expect(only().lastChapterRead, 20);
  });

  test('what waited is laid over what the site has by then', () async {
    var offline = true;
    final held = onSite(9);
    final sent = myAnimeList(held, offline: () => offline);
    final tracker = sync();

    await tracker.change(store(1, 9), ItemType.manga, (t) => t.score = 6);
    expect(only().score, 6);
    expect(only().pendingSync, isTrue);
    expect(tracker.state, isNot(contains(only().id)));

    // Read on elsewhere meanwhile, and put on hold there.
    held.addAll(onSite(12, status: 'on_hold'));
    offline = false;
    await tracker.retryPending();

    expect(sent.single, {
      'status': 'on_hold',
      'num_chapters_read': '12',
      'score': '6',
    });
    expect(only().status, TrackStatus.onHold);
    expect(only().lastChapterRead, 12);
    expect(only().pendingSync, isFalse);
  });

  test('of quick changes each arrives, the last one as it is', () async {
    final held = onSite(5);
    final sent = myAnimeList(held);
    final tracker = sync();
    final row = store(1, 5);

    await Future.wait([
      tracker.advance(row, ItemType.manga, to: 6),
      tracker.advance(row, ItemType.manga),
      tracker.change(row, ItemType.manga, (t) => t.status = TrackStatus.onHold),
      tracker.change(row, ItemType.manga, (t) => t.score = 3),
    ]);

    expect(only().lastChapterRead, 7);
    expect(only().status, TrackStatus.onHold);
    expect(only().score, 3);
    expect(only().pendingSync, isFalse);
    expect(sent.last, {
      'status': 'on_hold',
      'num_chapters_read': '7',
      'score': '3',
    });
  });

  test('an addition that waits goes on with what is read', () async {
    var offline = true;
    final held = <String, Object>{};
    final sent = <Map<String, String>>[];
    _answer((request) {
      if (offline) throw http.ClientException('offline');
      if (request.method != 'PUT') {
        return _json({
          'num_chapters': 9,
          if (held.isNotEmpty) 'my_list_status': held,
        });
      }
      sent.add(request.bodyFields);
      return _json(onSite(9, status: 'completed'));
    });
    signIn(1);
    final tracker = sync();
    final row = store(1, 0)..unlisted = true;
    db.writeTxnSync(() => db.tracks.putSync(row));

    await tracker.add(row, ItemType.manga, TrackStatus.reading, 8);
    expect(only().onList, isTrue);
    await tracker.advance(only(), ItemType.manga, to: 9);
    // Added on the site, too, by then.
    held.addAll(onSite(5));
    offline = false;
    await tracker.retryPending();

    // The length was not known here before.
    expect(sent.single['num_chapters_read'], '9');
    expect(sent.single['status'], 'completed');
    expect(only().unlisted, isNull);
    expect(only().status, TrackStatus.completed);
  });

  /// A link that is on no list, of a length nobody asked for yet.
  Track unlisted() {
    final row = store(1, 0)
      ..libraryId = null
      ..unlisted = true
      ..status = TrackStatus.planToRead;
    db.writeTxnSync(() => db.tracks.putSync(row));
    return row;
  }

  test('a rating given while the title is being added follows it', () async {
    final row = unlisted();
    final tracker = sync();
    Future<void>? rated;
    final sent = myAnimeList(
      {},
      meanwhile: () => rated ??= tracker.change(
        row,
        ItemType.manga,
        (track) => track.score = 9,
      ),
    );

    await tracker.add(row, ItemType.manga, TrackStatus.reading, 3);
    await rated;

    expect(sent.last['num_chapters_read'], '3');
    expect(sent.last['score'], '9');
    expect(only().score, 9);
    expect(only().pendingSync, isFalse);
  });

  test('a title added as completed has all its chapters', () async {
    final row = unlisted();
    final sent = myAnimeList({}, total: 12);

    await sync().add(row, ItemType.manga, TrackStatus.completed, 0);

    expect(sent.single['status'], 'completed');
    expect(sent.single['num_chapters_read'], '12');
    expect(only().lastChapterRead, 12);
  });

  test('a look at a title that is not listed learns its length', () async {
    final row = unlisted();
    myAnimeList({}, total: 12);

    await sync().look(row, ItemType.manga);

    expect(only().totalChapter, 12);
    expect(only().onList, isFalse);
  });

  test('a row that a sync changes while it is sent waits no longer', () async {
    final held = onSite(5);
    var synced = false;
    final sent = myAnimeList(
      held,
      meanwhile: () {
        if (synced) return;
        synced = true;
        unawaited(
          trackRepository.change(only(), (row) {
            row.lastChapterRead = 7;
            return true;
          }),
        );
      },
    );

    await sync().advance(store(1, 5), ItemType.manga, to: 6);

    expect([for (final each in sent) each['num_chapters_read']], ['6', '7']);
    expect(only().lastChapterRead, 7);
    expect(only().pendingSync, isFalse);
  });

  test('set back and read to its end offline, a title is finished', () async {
    var offline = true;
    final held = onSite(8);
    final sent = myAnimeList(held, total: 12, offline: () => offline);
    final row = store(1, 8)..totalChapter = 12;
    db.writeTxnSync(() => db.tracks.putSync(row));
    final tracker = sync();

    await tracker.setProgress(row, ItemType.manga, 5);
    await tracker.advance(only(), ItemType.manga, to: 12);
    // Weeks before it can be sent.
    final day = DateTime(2026, 1, 2).millisecondsSinceEpoch;
    db.writeTxnSync(() => db.tracks.putSync(only()..updatedAt = day));
    offline = false;
    await tracker.retryPending();

    expect(sent.single['status'], 'completed');
    expect(sent.single['num_chapters_read'], '12');
    expect(sent.single['finish_date'], '2026-01-02');
  });

  test('a change AniList refuses is taken back, too', () async {
    var asked = 0;
    _answer((request) {
      asked++;
      if (request.body.contains('mutation')) {
        return _json({
          'errors': [
            {'message': 'validation', 'status': 400},
          ],
          'data': {'SaveMediaListEntry': null},
        }, 400);
      }
      return _json({
        'data': {
          'Page': {
            'mediaList': [
              {
                'id': 9,
                'status': 'CURRENT',
                'scoreRaw': 80,
                'progress': 5,
                'media': {
                  'id': 4,
                  'title': {'userPreferred': 'T'},
                  'chapters': 20,
                },
              },
            ],
          },
        },
      });
    });
    signIn(2);
    final tracker = sync();

    await tracker.change(store(2, 5), ItemType.manga, (t) => t.score = 30);
    await tracker.retryPending();

    expect(asked, 2);
    expect(only().score, 80);
    expect(only().pendingSync, isFalse);
  });

  test('a change the site refuses is taken back', () async {
    _answer(
      (request) => request.method == 'PUT'
          ? _json({'error': 'invalid_content'}, 400)
          : _json({'num_chapters': 20, 'my_list_status': onSite(5)}),
    );
    signIn(1);

    await sync().change(store(1, 5), ItemType.manga, (t) => t.score = 3);

    expect(only().score, 8);
    expect(only().pendingSync, isFalse);
    expect(only().changedByHand, isNull);
  });

  test('a finished entry set back is being read again', () async {
    final sent = myAnimeList(onSite(20, status: 'completed'));
    final row = store(1, 20)
      ..totalChapter = 20
      ..status = TrackStatus.completed;
    db.writeTxnSync(() => db.tracks.putSync(row));

    await sync().setProgress(row, ItemType.manga, 7);

    expect(sent.single['num_chapters_read'], '7');
    expect(sent.single['status'], 'reading');
  });

  test('a rating given without a network reaches Trakt', () async {
    var offline = true;
    final sent = <String, Object?>{};
    _answer((request) {
      if (offline) throw http.ClientException('offline');
      if (request.method == 'GET') return _json([]);
      sent[request.url.path] = jsonDecode(request.body);
      return _json({});
    });
    signIn(5);
    final row = store(5, 0)
      ..trackingUrl = 'https://trakt.tv/movies/x'
      ..itemType = ItemType.anime
      ..status = TrackStatus.completed;
    db.writeTxnSync(() => db.tracks.putSync(row));
    final tracker = sync();

    await tracker.change(row, ItemType.anime, (t) => t.score = 8);
    offline = false;
    await tracker.retryPending();

    expect(sent.keys, contains('/sync/ratings'));
  });

  test('progress is kept while the sign-in has run out', () async {
    var requests = 0;
    _answer((request) {
      requests++;
      return _json({
        'errors': [
          {'message': 'Invalid token', 'status': 400},
        ],
        'data': null,
      }, 400);
    });
    signIn(2);

    final tracker = sync();
    await tracker.advance(store(2, 4), ItemType.manga, to: 5);

    expect(db.trackPreferences.getSync(2), isNull);
    expect(db.tracks.where().findFirstSync()!.pendingSync, isTrue);

    await tracker.retryPending();
    expect(requests, 1);
  });

  test(
    'progress that had to wait leaves the rest of the entry alone',
    () async {
      Map<String, dynamic>? sent;
      _answer((request) {
        final asked = jsonDecode(request.body) as Map<String, dynamic>;
        if ('${asked['query']}'.contains('mutation')) {
          sent = asked['variables'] as Map<String, dynamic>;
          return _json({
            'data': {
              'SaveMediaListEntry': {'id': 9},
            },
          });
        }
        return _json({
          'data': {
            'Page': {
              'mediaList': [
                {
                  'id': 9,
                  'status': 'CURRENT',
                  'scoreRaw': 75,
                  'progress': 3,
                  // AniList takes a date of only a year.
                  'startedAt': {'year': 2015},
                  'media': {
                    'id': 4,
                    'title': {'userPreferred': 'T'},
                  },
                },
              ],
            },
          },
        });
      });
      signIn(2);
      final waiting = store(2, 5)
        ..score = 70
        ..startedReadingDate = 0
        ..finishedReadingDate = 0
        ..pendingSync = true;
      db.writeTxnSync(() => db.tracks.putSync(waiting));

      await sync().retryPending();

      expect(sent, {'id': 9, 'progress': 5, 'status': 'CURRENT'});
      expect(db.tracks.where().findFirstSync()!.pendingSync, isFalse);
    },
  );

  Manga named(String name, Map<String, int> ids, {ItemType? itemType}) => Manga(
    source: 's',
    author: '',
    artist: '',
    genre: const [],
    imageUrl: '',
    lang: 'en',
    link: '/$name',
    name: name,
    status: Status.ongoing,
    description: '',
    sourceId: 1,
    itemType: itemType ?? ItemType.manga,
    favorite: true,
  )..trackerIds = withSourceIds(null, ids);

  test(
    'a source\'s ids link without asking, but not where taken off',
    () async {
      var requests = 0;
      _answer((request) {
        requests++;
        return _json({});
      });
      signIn(1);
      signIn(4);
      final manga = named('Pluto', {'mal': 4, 'anilist': 5, 'simkl': 6});
      db.writeTxnSync(() => db.mangas.putSync(manga));

      await linkBySourceIds([manga]);
      await linkBySourceIds([manga]);

      // AniList is not signed in to, and Simkl files a manga as a film.
      expect(only().syncId, 1);
      expect(only().mediaId, 4);
      expect(only().title, 'Pluto');
      expect(only().trackingUrl, 'https://myanimelist.net/manga/4');
      expect(only().unlisted, isTrue);
      expect(requests, 0);

      final tracker = sync();
      tracker.stopTracking(only());
      await dbWriteQueue.run(() {});
      final stored = db.mangas.getSync(manga.id!)!;
      expect(trackersTakenOff(stored.trackerIds), {1});

      // A refresh names the ids again.
      stored.trackerIds = withSourceIds(stored.trackerIds, {'mal': 4});
      expect(trackersTakenOff(stored.trackerIds), {1});
      await linkBySourceIds([stored]);
      expect(db.tracks.countSync(), 0);
    },
  );

  test('a sign-in links the titles whose source named an id', () async {
    final manga = named('Monster', {'mal': 4});
    db.writeTxnSync(() => db.mangas.putSync(manga));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.listen(tracksProvider(syncId: 1), (_, _) {});

    await container
        .read(tracksProvider(syncId: 1).notifier)
        .login(TrackPreference(syncId: 1, username: '7', oAuth: '{}'));

    expect(only().mangaId, manga.id);
  });

  test('a second season waits for an entry of its own', () async {
    final sent = <Map<String, dynamic>>[];
    http.Response anilist(http.Request request) {
      final asked = jsonDecode(request.body) as Map<String, dynamic>;
      final query = '${asked['query']}';
      if (query.contains('mutation')) {
        sent.add(asked['variables'] as Map<String, dynamic>);
        return _json({
          'data': {
            'SaveMediaListEntry': {'id': 20 + sent.length},
          },
        });
      }
      return _json({
        'data': {
          'Page': {'mediaList': []},
        },
      });
    }

    _answer(anilist);
    signIn(2);
    final manga = named('Show', {}, itemType: ItemType.anime);
    final episodes = <Chapter>[];
    db.writeTxnSync(() {
      db.chapters.clearSync();
      db.mangas.putSync(manga);
      for (final (season, count) in [(1, 12), (2, 6)]) {
        for (var i = 1; i <= count; i++) {
          final episode = Chapter(
            mangaId: manga.id,
            name: 'Season $season Episode $i',
          )..manga.value = manga;
          db.chapters.putSync(episode);
          episode.manga.saveSync();
          episodes.add(episode);
        }
      }
      db.tracks.putSync(
        Track(
          mangaId: manga.id,
          syncId: 2,
          mediaId: 4,
          itemType: ItemType.anime,
          status: TrackStatus.planToWatch,
          unlisted: true,
        ),
      );
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    Future<void> settled() async {
      for (var i = 0; i < 20; i++) {
        await dbWriteQueue.run(() {});
        await pumpEventQueue();
      }
    }

    // S2 E5: nothing for season 1's entry, and the other one is offered.
    db.writeTxnSync(() => db.chapters.putSync(episodes[16]..isRead = true));
    episodes[16].updateTrackChapterRead(container);
    await settled();
    expect(sent, isEmpty);
    expect(only().lastChapterRead, isNull);
    expect(seasonAsked(db.mangas.getSync(manga.id!)!.trackerIds, 2), isTrue);

    await http.runWithClient(
      () => container.read(trackerLinksProvider).linkSeason(manga.id!, 2, [2]),
      () => MockClient(
        (_) async => _json({
          'data': {
            'q0': {
              'media': [
                {
                  'id': 9,
                  'idMal': 9,
                  'title': {'romaji': 'Show Season 2'},
                  'synonyms': [],
                },
              ],
            },
          },
        }),
      ),
    );
    await settled();
    expect(sent.single['mediaId'], 9);
    expect(sent.single['progress'], 5);

    // S1 E3 then goes to the first.
    episodes[2].updateTrackChapterRead(container);
    await settled();
    expect((sent.last['mediaId'], sent.last['progress']), (4, 3));
    expect(
      {
        for (final t in db.tracks.where().findAllSync())
          t.season: (t.mediaId, t.lastChapterRead),
      },
      {null: (4, 3), 2: (9, 5)},
    );
  });

  test(
    'a change on the card without a network is sent later, as set',
    () async {
      var offline = true;
      final sent = <String>[];
      _answer((request) {
        if (offline) throw http.ClientException('offline');
        final entry = {'status': 'reading', 'num_chapters_read': 9, 'score': 0};
        if (request.method != 'PUT') {
          return _json({'num_chapters': 20, 'my_list_status': entry});
        }
        sent.add(request.bodyFields['num_chapters_read']!);
        return _json({...entry, 'num_chapters_read': 4});
      });
      signIn(1);
      final tracker = sync();

      await tracker.change(
        store(1, 9),
        ItemType.manga,
        (t) => t.lastChapterRead = 4,
      );
      expect(only().pendingSync, isTrue);
      expect(only().lastChapterRead, 4);

      offline = false;
      await tracker.retryPending();

      expect(sent, ['4']);
      expect(only().pendingSync, isFalse);
      expect(only().changedByHand, isNull);
    },
  );

  test('a link stopped while an update is under way stays stopped', () async {
    final asked = Completer<void>();
    final answer = Completer<void>();
    MClient.rhttpPool.clear();
    MClient.rhttpPool[(
      'dart',
      false,
      MClient.defaultRequestTimeout,
      MClient.defaultConnectTimeout,
      true,
      null,
    )] = MockClient((request) async {
      if (!asked.isCompleted) asked.complete();
      await answer.future;
      return _json({
        'num_chapters': 20,
        'num_chapters_read': 6,
        'score': 0,
        'status': 'reading',
      });
    });
    signIn(1);
    final tracker = sync();

    final sending = tracker.advance(store(1, 5), ItemType.manga, to: 6);
    await asked.future;
    tracker.stopTracking(only());
    await dbWriteQueue.run(() {});
    answer.complete();
    await sending;

    expect(db.tracks.countSync(), 0);
  });

  // Before the tests with an app: the message has nothing to show in.
  testWidgets('a tracker further on than what is read offers to mark it', (
    tester,
  ) async {
    final manga = Manga(
      id: 1,
      source: 's',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'en',
      link: '/1',
      name: 'Pluto',
      status: Status.ongoing,
      description: '',
      sourceId: 1,
    );
    db.writeTxnSync(() {
      db.chapters.clearSync();
      db.mangas.putSync(manga);
      for (var i = 1; i <= 5; i++) {
        final chapter = Chapter(
          id: i,
          mangaId: 1,
          name: 'Chapter $i',
          isRead: i <= 2,
        )..manga.value = manga;
        db.chapters.putSync(chapter);
        chapter.manga.saveSync();
      }
    });
    // With somewhere for the message with its Undo.
    await tester.pumpWidget(testApp(const SizedBox()));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    ShioriToastAction? offer(int at) => markReadOffer(
      container,
      manga,
      Track(syncId: 1, lastChapterRead: at, status: TrackStatus.reading),
    );
    List<int?> read() => [
      for (final c in db.chapters.where().findAllSync())
        if (c.isRead ?? false) c.id,
    ];

    expect(offer(2), isNull);
    final further = offer(4)!;
    expect(further.label, 'Mark 3–4 as read');
    further.onPressed();
    await tester.pumpAndSettle();
    await handOverQueue(tester);
    expect(read(), [1, 2, 3, 4]);
    // The trackers are told once it can no longer be undone.
    await tester.pump(const Duration(seconds: 11));
    await tester.pumpAndSettle();
    await handOverQueue(tester);
  });

  testWidgets(
    'a title found in a list is linked once added, without listing it',
    (tester) async {
      final sent = <String>[];
      _answer((request) {
        if (request.method != 'GET') sent.add(request.url.path);
        return _json({'num_chapters': 0});
      });
      signIn(1);
      final titles = [
        for (final name in ['Kept', 'Unlinked', 'Busy'])
          Manga(
            source: 'Demo',
            author: '',
            artist: '',
            genre: const [],
            imageUrl: '',
            lang: 'en',
            link: '/$name',
            name: name,
            status: Status.ongoing,
            description: '',
            sourceId: null,
          ),
      ];
      db.writeTxnSync(() => db.mangas.putAllSync(titles));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      var next = 0;
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            builder: BotToastInit(),
            navigatorObservers: [BotToastNavigatorObserver()],
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => TextButton(
                  onPressed: () => addToLibraryFlow(context, ref, titles[next]),
                  child: const Text('add'),
                ),
              ),
            ),
          ),
        ),
      );

      /// Lets the database answer, which it does in real time, until [done].
      Future<void> answers(bool Function() done) async {
        for (var i = 0; i < 300 && !done(); i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      Future<void> add(int index) async {
        next = index;
        container
            .read(trackerLinksProvider)
            .found(
              titles[index].id!,
              TrackSearch(syncId: 1, mediaId: 4 + index, title: 'Found'),
            );
        await tester.tap(find.text('add'));
        await answers(() => find.text('Unlink').evaluate().isNotEmpty);
        // The message has come to rest.
        await tester.pump(const Duration(seconds: 1));
      }

      List<int?> linked() => [
        for (final track in db.tracks.where().findAllSync()) track.mediaId,
      ];

      await add(0);
      expect(linked(), [4]);
      expect(find.text('Linked to MyAnimeList'), findsOneWidget);
      expect(db.tracks.where().findFirstSync()!.unlisted, isTrue);
      await tester.pump(const Duration(seconds: 11));
      // The first message goes before the next comes.
      await answers(() => find.text('Unlink').evaluate().isEmpty);

      await add(1);
      expect(linked(), unorderedEquals([4, 5]));
      await tester.tap(find.text('Unlink'));
      await answers(() => linked().length == 1);
      await tester.pump(const Duration(seconds: 11));
      expect(linked(), [4]);
      expect(sent, isEmpty);

      // A tracker's refusal to answer is said in the app's words.
      _answer((_) => _json({'message': 'slow down'}, 429));
      next = 2;
      container
          .read(trackerLinksProvider)
          .found(titles[2].id!, TrackSearch(syncId: 1, mediaId: 6));
      await tester.tap(find.text('add'));
      final busy = find.text('Asked too often: wait a while');
      await answers(() => busy.evaluate().isNotEmpty);
      expect(busy, findsOneWidget);
      await tester.pump(const Duration(seconds: 11));
      await handOverQueue(tester);
    },
  );

  testWidgets('a title linked by itself counts on from what its list holds', (
    tester,
  ) async {
    final held = onSite(12);
    final sent = myAnimeList(held);
    final row = store(1, 0)
      ..status = TrackStatus.planToRead
      ..unlisted = true;
    db.writeTxnSync(() => db.tracks.putSync(row));
    await tester.pumpWidget(
      MaterialApp(
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        home: const SizedBox(),
      ),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);

    unawaited(countOneMore(container, ItemType.manga, [row]));
    await pumpUntil(
      tester,
      () => find.text('Chapter 13 counted').evaluate().isNotEmpty,
      what: 'the message',
    );
    expect(only().lastChapterRead, 13);
    // Sent once its Undo is gone.
    await tester.pump(const Duration(seconds: 11));
    await pumpUntil(tester, () => sent.isNotEmpty, what: 'the count');
    expect(sent.single['num_chapters_read'], '13');
    await tester.pumpAndSettle();
    await handOverQueue(tester);
  });

  testWidgets('a removal waits for its Undo, and comes back where it fails', (
    tester,
  ) async {
    var status = 200;
    final sent = <String>[];
    _answer((request) {
      sent.add(request.method);
      if (request.method == 'DELETE') return _json({}, status);
      return _json({
        'num_chapters': 20,
        'my_list_status': {
          'status': 'reading',
          'num_chapters_read': 5,
          'score': 8,
        },
      });
    });
    signIn(1);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final tracker = container.read(trackerSyncProvider.notifier);
    final row = store(1, 5);
    // What a failed removal says needs somewhere to say it.
    await tester.pumpWidget(
      MaterialApp(
        builder: BotToastInit(),
        navigatorObservers: [BotToastNavigatorObserver()],
        home: const SizedBox(),
      ),
    );

    Future<void> settle(bool Function() done) async {
      for (var i = 0; i < 300 && !done(); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
    }

    Track now() => db.tracks.where().findFirstSync()!;

    final undo = tracker.removeFromList(row, ItemType.manga);
    await settle(() => !now().onList);
    expect(now().lastChapterRead, 0);
    undo();
    await settle(() => now().onList);
    await tester.pump(const Duration(seconds: 11));
    await settle(() => false);
    expect(sent, isEmpty);
    expect(now().lastChapterRead, 5);

    tracker.removeFromList(now(), ItemType.manga);
    await settle(() => !now().onList);
    await tester.pump(const Duration(seconds: 11));
    await settle(() => sent.contains('DELETE'));
    await settle(() => false);
    expect(sent, ['GET', 'DELETE']);
    expect(now().onList, isFalse);

    db.writeTxnSync(() => db.tracks.putSync(now()..unlisted = null));
    status = 500;
    tracker.removeFromList(now()..lastChapterRead = 5, ItemType.manga);
    await settle(() => !now().onList);
    await tester.pump(const Duration(seconds: 11));
    await settle(() => now().onList);
    expect(now().onList, isTrue);
    // The message about it goes.
    await tester.pump(const Duration(seconds: 30));
    await handOverQueue(tester);
  });

  testWidgets('one good match is asked about, several are listed', (
    tester,
  ) async {
    signIn(1);
    var titles = ['Pluto', 'Pluto Season 2'];
    _answer(
      (request) => _json({
        'data': [
          for (final (i, title) in titles.indexed)
            {
              'node': {'id': i + 1, 'title': title, 'media_type': 'tv'},
            },
        ],
      }),
    );
    var sure = false;
    Future<void> search(Key key) async {
      await tester.pumpWidget(
        ProviderScope(
          child: testApp(
            Scaffold(
              body: TrackerWidgetSearch(
                key: key,
                itemType: ItemType.anime,
                track: Track(
                  syncId: 1,
                  title: 'Pluto',
                  status: TrackStatus.planToRead,
                ),
                onSure: () => sure = true,
              ),
            ),
            theme: testTheme(brightness: Brightness.dark),
          ),
        ),
      );
      for (
        var i = 0;
        i < 100 && find.text('Pluto').evaluate().length < 2;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
    }

    // A second season is another show: only the first is a match.
    await search(const Key('one'));
    expect(find.text('Is this it?'), findsOneWidget);
    await tester.tap(find.text('Search for another'));
    await tester.pump();
    expect(find.text('Pluto Season 2'), findsOneWidget);
    expect(sure, isFalse);

    titles = ['Pluto', 'PLUTO'];
    await search(const Key('two'));
    expect(find.text('Is this it?'), findsNothing);
    expect(find.text('PLUTO'), findsOneWidget);
  });

  testWidgets("a tracker search falls back to the source's name and puts the "
      'found show first', (tester) async {
    signIn(1);
    final asked = <String?>[];
    _answer((request) {
      final query = request.url.queryParameters['q'];
      asked.add(query);
      return _json({
        'data': [
          if (query == 'Source name')
            for (final id in [1, 2])
              {
                'node': {'id': id, 'title': 'Entry $id', 'media_type': 'tv'},
              },
        ],
      });
    });
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: TrackerWidgetSearch(
              itemType: ItemType.anime,
              track: Track(
                syncId: 1,
                title: 'Show name',
                status: TrackStatus.planToRead,
              ),
              fallback: 'Source name',
              firstId: 2,
            ),
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    for (var i = 0; i < 100 && find.text('Entry 1').evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(asked, ['Show name', 'Source name']);
    expect(
      tester.getTopLeft(find.text('Entry 2')).dy,
      lessThan(tester.getTopLeft(find.text('Entry 1')).dy),
    );
  });

  group('a show of several entries', () {
    /// AniList's list, by entry: what it holds, and what was saved to it.
    ({Map<int, Map<String, dynamic>> held, List<Map<String, dynamic>> sent})
    aniList(Map<int, int> episodes) {
      final held = <int, Map<String, dynamic>>{};
      final sent = <Map<String, dynamic>>[];
      Map<String, Object?> media(int id) => {
        'id': id,
        'title': {'romaji': 'Show $id'},
        'synonyms': [],
        'episodes': episodes[id],
      };
      _answer((request) {
        final asked = jsonDecode(request.body) as Map<String, dynamic>;
        final vars = asked['variables'] as Map<String, dynamic>;
        if ('${asked['query']}'.contains('mutation')) {
          final saved = <String, Object?>{};
          // Several in one request: mediaId, mediaId1, mediaId2.
          for (var i = 0; ; i++) {
            final n = i == 0 ? '' : '$i';
            if (!vars.containsKey('mediaId$n') && !vars.containsKey('id$n')) {
              break;
            }
            final one = {
              for (final MapEntry(:key, :value) in vars.entries)
                if (key.replaceAll(RegExp(r'\d+$'), '') case final name
                    when key == '$name$n')
                  name: value,
            };
            sent.add(one);
            final id = (one['mediaId'] ?? (one['id'] as int) - 1000) as int;
            held[id] = {
              ...?held[id],
              'id': 1000 + id,
              'status': one['status'],
              'progress': one['progress'],
            };
            saved[i == 0 ? 'SaveMediaListEntry' : 'e$i'] = held[id];
          }
          return _json({'data': saved});
        }
        final ids = (vars['ids'] as List?) ?? [vars['anime_id']];
        return _json({
          'data': {
            'Page': {
              'mediaList': [
                for (final id in ids)
                  if (held[id] case final entry?)
                    {...entry, 'media': media(id as int)},
              ],
            },
            'Media': {'episodes': episodes[vars['anime_id']]},
            'all': {
              'media': [for (final id in ids) media(id as int)],
            },
          },
        });
      });
      signIn(2);
      return (held: held, sent: sent);
    }

    const seasons = [
      ListedSeason(
        aniListId: 101,
        name: '1',
        season: 1,
        begins: 1,
        episodes: 3,
      ),
      ListedSeason(
        aniListId: 102,
        name: '2',
        season: 2,
        begins: 4,
        episodes: 3,
      ),
      ListedSeason(
        aniListId: 103,
        name: '3',
        season: 3,
        begins: 7,
        episodes: 3,
      ),
    ];

    (Manga, List<Chapter>) show(int count, {List<ListedSeason>? listed}) {
      final manga = named('Show', {}, itemType: ItemType.anime)
        ..seasons = ListedSeason.encode(listed ?? seasons);
      final episodes = <Chapter>[];
      db.writeTxnSync(() {
        db.chapters.clearSync();
        db.mangas.putSync(manga);
        for (var i = 1; i <= count; i++) {
          final episode = Chapter(mangaId: manga.id, name: 'Episode $i')
            ..manga.value = manga;
          db.chapters.putSync(episode);
          episode.manga.saveSync();
          episodes.add(episode);
        }
      });
      return (manga, episodes);
    }

    Map<int?, (int?, TrackStatus)> rows() => {
      for (final row in db.tracks.where().findAllSync())
        row.mediaId: (row.lastChapterRead, row.status),
    };

    test('linking them takes the single link along', () async {
      final site = aniList({101: 3, 102: 3, 103: 3});
      site.held[102] = {'id': 1102, 'status': 'PAUSED', 'progress': 1};
      final (manga, _) = show(8);
      db.writeTxnSync(
        () => db.tracks.putSync(
          Track(
            mangaId: manga.id,
            syncId: 2,
            mediaId: 4,
            itemType: ItemType.anime,
            status: TrackStatus.planToWatch,
          ),
        ),
      );

      await sync().linkSeasons(manga, seasons, 2, watched: 1);

      expect(db.mangas.getSync(manga.id!)!.listedSeasons, hasLength(3));
      expect(rows(), {
        101: (3, TrackStatus.completed),
        102: (1, TrackStatus.onHold),
        103: (0, TrackStatus.planToWatch),
      });
      expect(
        {for (final row in db.tracks.where().findAllSync()) row.season},
        {1, 2, 3},
      );
      // Watched at some time: no day is made up.
      expect(site.sent.single, {
        'mediaId': 101,
        'progress': 3,
        'status': 'COMPLETED',
      });
      final third = db.tracks.where().findAllSync().last;
      expect(third.unlisted, isTrue);
      expect(third.totalChapter, 3);
    });

    group('eight entries marked as watched before the one linked', () {
      // As AniList lists 凡人修仙传: its episode 203 is the last one's 27.
      const lengths = [17, 4, 25, 14, 12, 4, 48, 52, 52];
      final eight = [
        for (final (i, length) in lengths.indexed)
          ListedSeason(
            aniListId: 301 + i,
            name: '${i + 1}',
            begins: 1 + lengths.take(i).sum,
            episodes: length,
          ),
      ];
      final all = {for (final (i, length) in lengths.indexed) 301 + i: length};
      final completed = {
        for (final (i, length) in lengths.take(8).indexed)
          301 + i: (length, TrackStatus.completed),
        309: (0, TrackStatus.planToWatch),
      };

      test('go in one request', () async {
        final site = aniList(all);
        site.held[302] = {'id': 1302, 'status': 'DROPPED', 'progress': 2};
        site.held[303] = {'id': 1303, 'status': 'COMPLETED', 'progress': 25};
        var requests = 0;
        _answerFirst((_) {
          requests++;
          return null;
        });
        final (manga, _) = show(203, listed: const []);

        await sync().linkSeasons(manga, eight, 2, watched: 8);

        expect(rows(), completed);
        expect(
          {for (final row in db.tracks.where().findAllSync()) row.pendingSync},
          {false, null},
        );
        // Watched at some time: no day is made up, also for those on the list.
        expect(
          {for (final one in site.sent) ...one.keys},
          {'mediaId', 'id', 'progress', 'status'},
        );
        expect({for (final one in site.sent) one['status']}, {'COMPLETED'});
        // The third was completed there already.
        expect(site.sent, hasLength(7));
        expect(requests, 3);
      });

      for (final let in [0, 1]) {
        test('are kept where the line breaks after $let requests', () async {
          final site = aniList(all);
          final (manga, _) = show(203, listed: const []);
          var left = let;
          _answerFirst(
            (_) => left-- > 0 ? null : throw const SocketException('offline'),
          );
          final linking = sync();
          // The sheet is open, whose cards say it.
          linking.cardsShown.add(2);
          await expectLater(
            linking.linkSeasons(manga, eight, 2, watched: 8),
            throwsA(anything),
          );

          expect(rows(), completed);
          expect(site.held, isEmpty);
          left = 1000;
          // The next launch.
          await sync().retryPending();

          expect(rows(), completed);
          expect(
            {
              for (final MapEntry(:key, :value) in site.held.entries)
                key: (value['progress'], value['status']),
            },
            {
              for (final (i, length) in lengths.take(8).indexed)
                301 + i: (length, 'COMPLETED'),
            },
          );
        });
      }

      test('go one by one where one of them is refused', () async {
        final site = aniList(all);
        final (manga, _) = show(203, listed: const []);
        _answerFirst(
          (request) =>
              request.body.contains('mutation') && request.body.contains('e1')
              ? _json({
                  'errors': [
                    {'message': 'validation'},
                  ],
                  'data': {'SaveMediaListEntry': null},
                }, 400)
              : null,
        );

        await sync().linkSeasons(manga, eight, 2, watched: 8);

        expect(rows(), completed);
        expect(site.held, hasLength(8));
      });

      test('are completed whose length only the list knows', () async {
        final site = aniList(all);
        site.held[302] = {'id': 1302, 'status': 'CURRENT', 'progress': 2};
        final (manga, _) = show(203, listed: const []);

        await sync().linkSeasons(
          manga,
          [
            for (final season in eight)
              ListedSeason(
                aniListId: season.aniListId,
                name: season.name,
                begins: season.begins,
              ),
          ],
          2,
          watched: 8,
        );

        expect(rows(), completed);
        expect(site.held[302]!['progress'], 4);
      });
    });

    test('two titles of one entry do not set each other back', () async {
      final site = aniList({101: 12});
      site.held[101] = {'id': 1101, 'status': 'CURRENT', 'progress': 3};
      db.writeTxnSync(() {
        for (final (i, read) in [10, 5].indexed) {
          final manga = named('Show $i', {}, itemType: ItemType.anime);
          db.mangas.putSync(manga);
          db.tracks.putSync(
            Track(
              mangaId: manga.id,
              syncId: 2,
              mediaId: 101,
              libraryId: 1101,
              totalChapter: 12,
              lastChapterRead: read,
              itemType: ItemType.anime,
              status: TrackStatus.watching,
            )..pendingSync = true,
          );
        }
      });

      await sync().retryPending();

      expect(site.held[101]!['progress'], 10);
    });

    test('what the list has of all of them is offered here at once', () async {
      final site = aniList({101: 3, 102: 3, 103: 3});
      for (final (id, seen) in [(101, 3), (102, 3), (103, 1)]) {
        site.held[id] = {
          'id': 1000 + id,
          'status': 'CURRENT',
          'progress': seen,
        };
      }
      final (manga, episodes) = show(8);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await sync().linkSeasons(manga, seasons, 2);
      final furthest = db.tracks.where().findAllSync().last;

      expect(
        markReadOffer(container, manga, furthest)?.label,
        'Mark 1–7 as watched',
      );
      // Read further here than the list has it: nothing to catch up on.
      db.writeTxnSync(() => db.chapters.putSync(episodes[7]..isRead = true));
      expect(markReadOffer(container, manga, furthest), isNull);
    });

    test('each episode goes to its entry, and the next one begins', () async {
      final site = aniList({101: 3, 102: 3, 103: 3});
      final (manga, episodes) = show(8);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      Future<void> watch(int number) async {
        final episode = episodes[number - 1];
        db.writeTxnSync(() => db.chapters.putSync(episode..isRead = true));
        await container.read(trackerLinksProvider).watched(
          manga,
          episode,
          TitleSeasons.of(manga),
          {2},
        );
      }

      await watch(1);
      await watch(2);
      expect(rows()[101], (2, TrackStatus.watching));
      // The third was skipped: watched again later, it completes nothing
      // backwards.
      await watch(3);
      expect(rows()[101], (3, TrackStatus.completed));
      await watch(4);
      expect(rows()[102], (1, TrackStatus.watching));
      final saved = site.sent.length;
      await watch(2);
      expect(rows()[101], (3, TrackStatus.completed));
      expect(rows()[102], (1, TrackStatus.watching));
      expect(site.sent, hasLength(saved));
    });

    test('one gone on from is completed once all of it is watched', () async {
      aniList({101: 3, 102: 3, 103: 3});
      final (manga, episodes) = show(8);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final links = container.read(trackerLinksProvider);
      db.writeTxnSync(
        () => db.chapters.putAllSync([
          for (final i in [0, 1, 3]) episodes[i]..isRead = true,
        ]),
      );
      await links.watched(manga, episodes[1], TitleSeasons.of(manga), {2});
      // The third, watched elsewhere, is read here without the entry hearing.
      db.writeTxnSync(() => db.chapters.putSync(episodes[2]..isRead = true));
      expect(rows()[101], (2, TrackStatus.watching));

      await links.watched(manga, episodes[3], TitleSeasons.of(manga), {2});

      expect(rows()[101], (3, TrackStatus.completed));
    });

    test('one past the last entry known lines the show up again', () async {
      final site = aniList({201: 3, 202: 3});
      final (manga, episodes) = show(
        5,
        listed: const [
          ListedSeason(aniListId: 201, name: '1', begins: 1, episodes: 3),
        ],
      );
      Map<String, Object?> entry(int id, int? next, int? before) => {
        'id': id,
        'title': {'native': id == 201 ? 'Show' : 'Show 2'},
        'episodes': 3,
        'format': 'TV',
        'startDate': {'year': 1800 + id, 'month': 1, 'day': 1},
        'relations': {
          'edges': [
            for (final (type, other) in [('SEQUEL', next), ('PREQUEL', before)])
              if (other != null)
                {
                  'relationType': type,
                  'node': {'id': other, 'type': 'ANIME', 'title': {}},
                },
          ],
        },
      };
      final container = ProviderContainer();
      addTearDown(container.dispose);
      db.writeTxnSync(() => db.chapters.putSync(episodes[3]..isRead = true));

      await http.runWithClient(
        () => container.read(trackerLinksProvider).watched(
          manga,
          episodes[3],
          TitleSeasons.of(manga),
          {2},
        ),
        () => MockClient((request) async {
          final query = (jsonDecode(request.body) as Map)['query'] as String;
          return _json({
            'data': query.contains('Media(id:')
                ? {'Media': entry(201, 202, null)}
                : {
                    'Page': {
                      'media': [entry(202, null, 201)],
                    },
                  },
          });
        }),
      );

      expect(db.mangas.getSync(manga.id!)!.listedSeasons, hasLength(2));
      expect(site.sent.single['mediaId'], 202);
      expect(site.sent.single['progress'], 1);
    });

    test('the length its link learns since lines the show up again', () async {
      final site = aniList({201: 3, 202: 3});
      final (manga, episodes) = show(
        5,
        listed: const [ListedSeason(aniListId: 201, name: '1', begins: 1)],
      );
      db.writeTxnSync(() {
        db.chapters.putSync(episodes[3]..isRead = true);
        db.tracks.putSync(
          seasonRow(manga, manga.listedSeasons.single, 0, 2)..totalChapter = 3,
        );
      });
      final container = ProviderContainer();
      addTearDown(container.dispose);
      Map<String, Object?> entry(int id, int? next, int? before) => {
        'id': id,
        'title': {'native': id == 201 ? 'Show' : 'Show 2'},
        'episodes': 3,
        'format': 'TV',
        'startDate': {'year': 1800 + id, 'month': 1, 'day': 1},
        'relations': {
          'edges': [
            for (final (type, other) in [('SEQUEL', next), ('PREQUEL', before)])
              if (other != null)
                {
                  'relationType': type,
                  'node': {'id': other, 'type': 'ANIME', 'title': {}},
                },
          ],
        },
      };

      await http.runWithClient(
        () => container.read(trackerLinksProvider).watched(
          manga,
          episodes[3],
          TitleSeasons.of(manga),
          {2},
        ),
        () => MockClient((request) async {
          final query = (jsonDecode(request.body) as Map)['query'] as String;
          return _json({
            'data': query.contains('Media(id')
                ? {'Media': entry(201, 202, null)}
                : {
                    'Page': {
                      'media': [entry(202, null, 201)],
                    },
                  },
          });
        }),
      );

      expect(db.mangas.getSync(manga.id!)!.listedSeasons, hasLength(2));
      expect(site.sent.single['mediaId'], 202);
    });

    test('one more is counted where the list is, though nothing is watched '
        'here', () async {
      aniList({101: 3, 102: 3, 103: 3});
      final (manga, _) = show(8);
      final linked = [
        for (final (i, season) in seasons.indexed)
          seasonRow(manga, season, i, 2)
            ..totalChapter = 3
            ..lastChapterRead = season.aniListId == 103 ? 1 : 0,
      ];
      expect(countedEntries(manga, linked).single.mediaId, 103);
    });

    test('a season changed by hand stays so beside another tracker', () async {
      signIn(7);
      final both = [
        for (final season in seasons)
          season.withEntry(7, season.aniListId! + 100, null),
      ];
      final (manga, _) = show(8, listed: both);
      await sync().keepSeasons(
        manga,
        [both[0], both[1].withEntry(7, 999, null), both[2]],
        7,
        edited: true,
      );
      expect(
        db.mangas
            .getSync(manga.id!)!
            .listedSeasons
            .map((season) => (season.aniListId, season.bangumiId)),
        [(101, 201), (102, 999), (103, 203)],
      );
      await sync().keepSeasons(manga, both.beginningAt(1, 5), 7, edited: true);
      expect(db.mangas.getSync(manga.id!)!.listedSeasons.map((s) => s.begins), [
        1,
        5,
        8,
      ]);
    });

    test('what changes while all are asked about is not undone', () async {
      final site = aniList({101: 3, 102: 3, 103: 3});
      site.held[101] = {'id': 1101, 'status': 'CURRENT', 'progress': 1};
      final (manga, _) = show(8);
      await sync().linkSeasons(manga, seasons, 2);
      final row = db.tracks.where().findAllSync().first;
      final answer = Completer<void>();
      final asked = Completer<void>();
      final client = MClient.rhttpPool.values.single as MockClient;
      _answerLater((request) async {
        final now = await client.send(
          http.Request('POST', request.url)
            ..headers.addAll(request.headers)
            ..body = request.body,
        );
        final response = await http.Response.fromStream(now);
        if (request.body.contains('mediaId_in') && !answer.isCompleted) {
          asked.complete();
          await answer.future;
        }
        return response;
      });

      final looking = sync().lookAll(db.tracks.where().findAllSync());
      await asked.future;
      await sync().advance(row, ItemType.anime, to: 2);
      answer.complete();
      await looking;

      expect(rows()[101], (2, TrackStatus.watching));
    });

    /// The sheet that offers a show of three entries, [first] and the two after
    /// it, of [length] episodes each, open while [body] runs. A search finds the
    /// [found] ones, still airing; without them it is asked for [first] alone.
    Future<void> offering(
      WidgetTester tester,
      Manga manga, {
      required int first,
      required int length,
      List<int> found = const [],
      bool Function()? offline,
      void Function(List<ListedSeason> seasons, int watched)? onAll,
      required Future<void> Function() body,
    }) {
      Map<String, Object?> entry(int id) => {
        'id': id,
        'title': {'romaji': id == first ? 'Show' : 'Show ${id - first + 1}'},
        'episodes': length,
        'format': 'TV',
        'startDate': {'year': 1700 + id, 'month': 1, 'day': 1},
        'relations': {
          'edges': [
            for (final (type, other) in [
              ('SEQUEL', id + 1),
              ('PREQUEL', id - 1),
            ])
              if (other >= first && other <= first + 2)
                {
                  'relationType': type,
                  'node': {'id': other, 'type': 'ANIME', 'title': {}},
                },
          ],
        },
      };
      if (found.isNotEmpty) {
        signIn(2);
        _answer(
          (_) => _json({
            'data': {
              'Page': {
                'media': [
                  for (final id in found)
                    entry(id)..addAll({
                      'title': {'romaji': 'Show'},
                      'episodes': null,
                      'coverImage': {'large': ''},
                    }),
                ],
              },
            },
          }),
        );
      }
      return http.runWithClient(
        () async {
          await tester.pumpWidget(
            ProviderScope(
              child: testApp(
                Scaffold(
                  body: Builder(
                    builder: (context) => TextButton(
                      onPressed: () => trackersSearchDraggableMenu(
                        context,
                        itemType: ItemType.anime,
                        track: Track(
                          syncId: 2,
                          title: 'Show',
                          status: TrackStatus.planToWatch,
                        ),
                        manga: manga,
                        onSure: () {},
                        onAll: onAll ?? (_, _) => fail('nothing to link'),
                        entry: found.isNotEmpty
                            ? null
                            : TrackSearch(
                                syncId: 2,
                                mediaId: first,
                                title: 'Show',
                                totalChapter: length,
                              ),
                      ),
                      child: const Text('open'),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.tap(find.text('open'));
          await body();
        },
        () => MockClient((request) async {
          if (offline?.call() ?? false) throw const SocketException('offline');
          final query = (jsonDecode(request.body) as Map)['query'] as String;
          return _json({
            'data': query.contains('Media(id:')
                ? {'Media': entry(first)}
                : {
                    'Page': {
                      'media': [entry(first + 1), entry(first + 2)],
                    },
                  },
          });
        }),
      );
    }

    testWidgets('a show of several entries is offered whole', (tester) async {
      final (manga, episodes) = show(12, listed: const []);
      // The first ones were watched elsewhere.
      db.writeTxnSync(
        () => db.chapters.putAllSync([
          for (final episode in episodes.take(8).skip(5))
            episode..isRead = true,
        ]),
      );
      ({int seasons, int watched})? linked;
      await offering(
        tester,
        manga,
        first: 301,
        length: 4,
        onAll: (seasons, watched) =>
            linked = (seasons: seasons.length, watched: watched),
        body: () async {
          await pumpUntil(
            tester,
            () => find.text('Yes, link them all').evaluate().isNotEmpty,
            what: 'the seasons',
          );
          await tester.pumpAndSettle();
          expect(find.text('AniList · 3 entries, 12 episodes'), findsOneWidget);
          expect(
            find.text('Your episode 9 is episode 1 of Season 3'),
            findsOneWidget,
          );
          expect(find.text('You have watched up to 8 here'), findsOneWidget);
          // A remote's OK links, though the button could not be pressed at first.
          expect(
            Focus.of(tester.element(find.text('Yes, link them all')))
                .hasPrimaryFocus,
            isTrue,
          );
          await tester.tap(find.text('Mark the 2 before it as completed'));
          await tester.pump();
          await tester.tap(find.text('Yes, link them all'));
          await tester.pumpAndSettle();
        },
      );
      expect(linked, (seasons: 3, watched: 2));
      await handOverQueue(tester);
    });

    testWidgets('a match whose seasons did not load says so', (tester) async {
      final (manga, _) = show(12, listed: const []);
      var offline = true;
      Future<void> says(String words) => pumpUntil(
        tester,
        () => find.textContaining(words).evaluate().isNotEmpty,
        what: words,
      );
      await offering(
        tester,
        manga,
        first: 501,
        length: 4,
        found: [503],
        offline: () => offline,
        body: () async {
          await says("The seasons on AniList didn't load");
          await tester.pumpAndSettle();
          expect(find.text('Yes, link it'), findsOneWidget);
          offline = false;
          await tester.tap(find.text('Retry'));
          await says('Yes, link them all');
          expect(find.text('AniList · 3 entries, 12 episodes'), findsOneWidget);
        },
      );
      await handOverQueue(tester);
    });

    testWidgets('one still airing, picked from the list, is asked about its '
        'seasons', (tester) async {
      final (manga, _) = show(12, listed: const []);
      await offering(
        tester,
        manga,
        first: 601,
        length: 4,
        found: [603, 602],
        body: () async {
          // Beside the one in the search field.
          final rows = find.text('Show');
          await pumpUntil(
            tester,
            () => rows.evaluate().length > 2,
            what: 'the list',
          );
          await tester.pumpAndSettle();
          await tester.tap(rows.last);
          await pumpUntil(
            tester,
            () => find.text('Yes, link them all').evaluate().isNotEmpty,
            what: 'the seasons',
          );
        },
      );
      await handOverQueue(tester);
    });

    testWidgets('seasons that do not add up are not offered, nor what is '
        'linked already', (tester) async {
      final (manga, _) = show(12, listed: const []);
      var offline = true;
      Future<void> says(String words) => pumpUntil(
        tester,
        () => find.text(words).evaluate().isNotEmpty,
        what: words,
      );
      await offering(
        tester,
        manga,
        first: 401,
        length: 3,
        offline: () => offline,
        body: () async {
          await says('Retry');
          await tester.pumpAndSettle();
          expect(find.text('Yes, link it'), findsNothing);
          offline = false;
          await tester.tap(find.text('Retry'));
          await says(
            'The seasons on AniList do not add up to the episodes here',
          );
          expect(find.text('Retry'), findsNothing);
          expect(find.text('Yes, link it'), findsNothing);
          expect(find.text('Search for another'), findsOneWidget);
        },
      );
      await handOverQueue(tester);
    });
  });
}
