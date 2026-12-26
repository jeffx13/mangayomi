import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/modules/title/widgets/tracker_widget.dart';
import 'package:mangayomi/modules/title/widgets/tracking_menu.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/titles.dart';

void main() {
  late Isar db;
  setUp(() async => db = await openTestDb());

  testWidgets('the menu acts on the row as it is at the tap', (tester) async {
    Track entry(int mediaId) => Track(
      id: 1,
      mangaId: 1,
      syncId: TrackerProviders.local.syncId,
      mediaId: mediaId,
      title: 'Entry $mediaId',
      status: TrackStatus.reading,
    );
    db.writeTxnSync(() {
      db.mangas.putSync(testManga(id: 1, name: 'Series'));
      db.tracks.putSync(entry(7));
    });
    final row = ValueNotifier(entry(7));
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: ValueListenableBuilder(
              valueListenable: row,
              builder: (_, track, _) => TrackerWidget(
                mangaId: 1,
                syncId: TrackerProviders.local.syncId,
                trackRes: track,
                itemType: ItemType.manga,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(Symbols.more_vert_rounded));
    await tester.pumpAndSettle();

    // Given another entry while the menu is open. Not a sync write: the card's
    // own may be open, and ends only while pumping.
    var written = false;
    db.writeTxn(() => db.tracks.put(entry(9))).then((_) => written = true);
    await pumpUntil(tester, () => written, what: 'the new entry');
    row.value = entry(9);
    await tester.pump();
    await tester.tap(find.text('Stop tracking here'));
    await pumpUntil(tester, () => db.tracks.countSync() == 0, what: 'no link');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await pumpUntil(tester, () => db.tracks.countSync() == 1, what: 'the link');
    expect(db.tracks.getSync(1)!.mediaId, 9);

    // The message's own time, or its timer outlives the test.
    await tester.pump(const Duration(seconds: 30));
    await unmountAndClose(tester, db);
  });

  /// A show of three seasons of three episodes each, five watched, all linked.
  Future<Manga> pumpShow(WidgetTester tester) async {
    final manga = testManga(id: 1, name: 'Show', itemType: ItemType.anime)
      ..seasons = ListedSeason.encode([
        for (var i = 0; i < 3; i++)
          ListedSeason(
            aniListId: 101 + i,
            name: '${i + 1}',
            season: i + 1,
            begins: 3 * i + 1,
            episodes: 3,
          ),
      ]);
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      for (var i = 1; i <= 9; i++) {
        final episode = Chapter(mangaId: 1, name: 'Episode $i', isRead: i <= 5)
          ..manga.value = manga;
        db.chapters.putSync(episode);
        episode.manga.saveSync();
      }
      db.trackPreferences.putSync(
        TrackPreference(
          syncId: 2,
          username: '7',
          oAuth: jsonEncode(
            OAuth(
              accessToken: 't',
              expiresIn: DateTime(2100).millisecondsSinceEpoch,
            ).toJson(),
          ),
        ),
      );
      db.tracks.putAllSync([
        for (final (i, season) in manga.listedSeasons.indexed)
          seasonRow(manga, season, i, 2),
      ]);
    });
    MClient.rhttpPool.clear();
    addTearDown(MClient.rhttpPool.clear);
    MClient.rhttpPool[(
      'dart',
      false,
      MClient.defaultRequestTimeout,
      MClient.defaultConnectTimeout,
      true,
      null,
    )] = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'data': {
            'Page': {
              'mediaList': [
                for (final (id, status) in [
                  (101, 'COMPLETED'),
                  (102, 'CURRENT'),
                ])
                  {
                    'id': 1000 + id,
                    'status': status,
                    'progress': 2,
                    'media': {'id': id, 'title': {}, 'episodes': 3},
                  },
              ],
            },
            'all': {
              'media': [
                for (var id = 101; id <= 103; id++) {'id': id, 'episodes': 3},
              ],
            },
          },
        }),
        200,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => openTrackingMenu(
                  context: context,
                  manga: manga,
                  entries: [TrackPreference(syncId: 2)],
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    return manga;
  }

  testWidgets('Tracking shows the season one is in, the rest behind a line', (
    tester,
  ) async {
    await pumpShow(tester);
    await tester.tap(find.text('open'));
    await pumpUntil(
      tester,
      () => find.text('Watching').evaluate().isNotEmpty,
      what: 'the list',
    );
    await tester.pumpAndSettle();
    expect(find.text('AniList · Season 2'), findsOneWidget);
    expect(find.text('Your episode 5 is episode 2 there'), findsOneWidget);
    expect(find.text('Season 1'), findsNothing);
    await tester.tap(find.text('2 other seasons'));
    await tester.pumpAndSettle();
    expect(find.text('1 to 3'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Not on your list'), findsOneWidget);

    await tester.tap(find.byIcon(Symbols.more_vert_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Begins at episode 4'), findsOneWidget);
    await tester.tap(find.text('Stop tracking here'));
    await pumpUntil(tester, () => db.tracks.countSync() == 0, what: 'no rows');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await pumpUntil(tester, () => db.tracks.countSync() == 3, what: 'the rows');

    await tester.pump(const Duration(seconds: 30));
    await unmountAndClose(tester, db);
  });

  testWidgets("a season's card stays with its season, and goes with it", (
    tester,
  ) async {
    await pumpShow(tester);
    await tester.tap(find.text('open'));
    await pumpUntil(
      tester,
      () => find.text('Watching').evaluate().isNotEmpty,
      what: 'the list',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('2 other seasons'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Season 1'));
    await tester.pumpAndSettle();
    expect(find.text('AniList · Season 1'), findsOneWidget);

    // Another entry picked for it, as "Link another entry" does.
    final rows = db.tracks.where().findAllSync()..[0].mediaId = 201;
    final seasons = db.mangas.getSync(1)!.listedSeasons;
    seasons[0] = seasons[0].withEntry(2, 201, 3);
    final title = db.mangas.getSync(1)!..seasons = ListedSeason.encode(seasons);
    var written = false;
    db
        .writeTxn(() async {
          await db.mangas.put(title);
          await db.tracks.delete(rows[0].id!);
          await db.tracks.put(rows[0]..id = 99);
        })
        .then((_) => written = true);
    await pumpUntil(tester, () => written, what: 'the other entry');
    await pumpUntil(
      tester,
      () => find.text('AniList · Season 1').evaluate().isNotEmpty,
      what: 'the card of the other entry',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Symbols.more_vert_rounded).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stop tracking here'));
    await pumpUntil(tester, () => db.tracks.countSync() == 0, what: 'no rows');
    await pumpUntil(
      tester,
      () => find.text('Add tracking').evaluate().isNotEmpty,
      what: 'the list',
    );
    await tester.pumpAndSettle();
    // The card of the season that is gone went with its line.
    expect(find.text('Season 1'), findsNothing);

    await tester.pump(const Duration(seconds: 30));
    await unmountAndClose(tester, db);
  });

  testWidgets('an entry that is none of the lined seasons can be lined up', (
    tester,
  ) async {
    final manga = await pumpShow(tester);
    db.writeTxnSync(() {
      db.tracks.clearSync();
      db.tracks.putSync(
        seasonRow(manga, manga.listedSeasons.first, 0, 2)
          ..mediaId = 999
          ..season = null,
      );
    });
    await tester.tap(find.text('open'));
    await pumpUntil(
      tester,
      () => find.text('Link all seasons').evaluate().isNotEmpty,
      what: 'the card',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Symbols.more_vert_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Stop tracking here'), findsOneWidget);
    // It has no place among them to move.
    expect(find.textContaining('Begins at'), findsNothing);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    await unmountAndClose(tester, db);
  });

  testWidgets("moving a season leaves the other tracker's own link", (
    tester,
  ) async {
    final manga = await pumpShow(tester);
    db.writeTxnSync(
      () => db.tracks.putSync(
        seasonRow(manga, manga.listedSeasons.first, 0, 2)
          ..syncId = TrackerProviders.myAnimeList.syncId
          ..mediaId = 555
          ..season = null,
      ),
    );
    await tester.tap(find.text('open'));
    await pumpUntil(
      tester,
      () => find.text('Watching').evaluate().isNotEmpty,
      what: 'the list',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Symbols.more_vert_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begins at episode 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await pumpUntil(
      tester,
      () => db.mangas.getSync(1)!.listedSeasons[1].byHand,
      what: 'the number set',
    );
    // What follows for each tracker is written a step at a time.
    for (var i = 0; i < 20; i++) {
      await handOverQueue(tester);
      await tester.pump();
    }
    expect(
      db.tracks.where().findAllSync().map((row) => row.mediaId),
      contains(555),
    );
    await tester.pump(const Duration(seconds: 30));
    await unmountAndClose(tester, db);
  });
}
