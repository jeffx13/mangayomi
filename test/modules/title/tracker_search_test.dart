import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/oauth.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/modules/title/widgets/tracker_search_widget.dart';
import 'package:mangayomi/services/discovery/anilist_limit.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';
import '../../support/test_db.dart';

Map<String, Object?> _media(
  int id, {
  String? english,
  required String romaji,
  required String native,
  List<String> synonyms = const [],
  String format = 'ONA',
  required String status,
  required int episodes,
  required int year,
  String? about,
  int? next,
}) => {
  'id': id,
  'title': {'romaji': romaji, 'english': english, 'native': native},
  'synonyms': synonyms,
  'coverImage': {'large': ''},
  'format': format,
  'status': status,
  'episodes': episodes,
  'nextAiringEpisode': next == null ? null : {'episode': next},
  'description': about,
  'startDate': {'year': year},
};

final _found = [
  _media(
    115844,
    english: "A Record Of Mortal's Journey To Immortality",
    romaji: 'Fanren Xiu Xian Zhuan',
    native: '凡人修仙传',
    status: 'FINISHED',
    episodes: 17,
    year: 2020,
  ),
  _media(
    202851,
    romaji: 'Fanren Xiu Xian Zhuan Di Wu Ji',
    native: '凡人修仙传 第五季',
    synonyms: [
      "A Record of Mortal's Journey to Immortality Season 5",
      'Fanren Xiu Xian Chuan 5th Season',
    ],
    status: 'RELEASING',
    episodes: 52,
    year: 2026,
    next: 30,
    about:
        'The fifth season of <i>Fanren Xiu Xian Zhuan</i>.<br><br>\n'
        '<i>Note: Includes Episodes 177-228.</i>',
  ),
  _media(
    195881,
    romaji: 'Fanren Xiu Xian Zhuan Movie',
    native: '凡人修仙传之瀚海迷踪',
    status: 'NOT_YET_RELEASED',
    episodes: 1,
    year: 2027,
  ),
];

void main() {
  late final Isar db;
  setUpAll(() async {
    db = await openTestDb();
    db.writeTxnSync(
      () => db.trackPreferences.putSync(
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
      ),
    );
  });
  setUp(clearAnilistLimit);
  tearDown(() {
    clearAnilistLimit();
    MClient.rhttpPool.clear();
  });

  Future<void> search(
    WidgetTester tester,
    http.Response Function() answer, {
    required Finder until,
  }) async {
    MClient.rhttpPool.clear();
    MClient.rhttpPool[(
      'dart',
      false,
      MClient.defaultRequestTimeout,
      MClient.defaultConnectTimeout,
      true,
      null,
    )] = MockClient(
      (_) async => answer(),
    );
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: TrackerWidgetSearch(
              itemType: ItemType.anime,
              track: Track(
                syncId: 2,
                title: '凡人修仙传',
                status: TrackStatus.planToWatch,
              ),
            ),
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    for (var i = 0; i < 100 && until.evaluate().isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
  }

  testWidgets("AniList's shows by their English names, in words", (
    tester,
  ) async {
    await search(
      tester,
      () => http.Response.bytes(
        utf8.encode(
          jsonEncode({
            'data': {
              'Page': {'media': _found},
            },
          }),
        ),
        200,
        headers: {'content-type': 'application/json'},
      ),
      until: find.text('2020 · Web series · 17 episodes · Finished'),
    );
    for (final shown in [
      "A Record Of Mortal's Journey To Immortality",
      '2020 · Web series · 17 episodes · Finished',
      "A Record of Mortal's Journey to Immortality Season 5",
      '凡人修仙传 第五季',
      '2026 · Web series · 29 of 52 episodes · Airing',
      'The fifth season of Fanren Xiu Xian Zhuan. Note: Includes Episodes 177-228.',
      'Fanren Xiu Xian Zhuan Movie',
      '2027 · Film · Not out yet',
    ]) {
      expect(find.text(shown), findsOneWidget, reason: shown);
    }
  });

  testWidgets("a search held back by AniList's limit says for how long", (
    tester,
  ) async {
    final wait = find.textContaining('Goes on by itself in');
    await search(
      tester,
      () => http.Response('', 429, headers: {'retry-after': '30'}),
      until: wait,
    );
    expect(wait, findsOneWidget);
    expect(tester.widget<Text>(wait).data, contains('AniList'));
    await tester.pumpWidget(const SizedBox());
    // Lets go of what waits, then of the search after it.
    await tester.pump(const Duration(minutes: 2));
    await tester.pump(const Duration(minutes: 2));
  });
}
