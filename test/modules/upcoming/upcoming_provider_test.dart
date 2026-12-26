import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/upcoming/upcoming_provider.dart';
import 'package:mangayomi/services/releases/release_history.dart';
import 'package:mangayomi/services/releases/release_outlook.dart';

import '../../support/pump_until.dart';
import '../../support/test_db.dart';
import '../../support/test_paths.dart';
import '../../support/titles.dart';

void main() {
  // The list is worked out again as the app comes back.
  TestWidgetsFlutterBinding.ensureInitialized();
  late Isar db;
  setUp(() async {
    useTestFolders();
    db = await openTestDb();
  });

  test(
    'a day shows as it is known, while another is still asked for',
    () async {
      final today = dayNumber(DateTime.now());
      for (final (id, name) in [(1, '仙途'), (2, '旧梦')]) {
        db.writeTxnSync(() {
          final manga = testManga(id: id, name: name, itemType: ItemType.anime);
          db.mangas.putSync(manga);
          for (var n = 1; n <= 4; n++) {
            // The one asked about first came out last.
            final at = dateOfDay(today - 7 * (5 - n) - id);
            db.chapters.putSync(
              Chapter(
                mangaId: id,
                name: '第$n集',
                dateUpload: '${at.millisecondsSinceEpoch + n}',
              )..manga.value = manga,
            );
          }
        });
      }
      final held = Completer<void>();
      addTearDown(held.complete);
      final client = MockClient((request) async {
        if (request.url.host != 'api.bgm.tv') return http.Response('', 404);
        final Object answer;
        if (request.method == 'POST') {
          final name = (jsonDecode(request.body) as Map)['keyword'] as String;
          if (name == '旧梦') await held.future;
          answer = {
            'data': [
              {'id': 1, 'name': name, 'type': 2, 'platform': 'WEB'},
            ],
          };
        } else {
          answer = {
            'total': 6,
            'data': [
              for (var n = 1; n <= 6; n++)
                {
                  'sort': n,
                  'ep': n,
                  'airdate': dateOfDay(today - 7 * (5 - n) - 1)
                      .toIso8601String()
                      .substring(0, 10),
                  'name': '$n',
                },
            ],
          };
        }
        return http.Response.bytes(utf8.encode(jsonEncode(answer)), 200);
      });
      final container = ProviderContainer(retry: (_, _) => null);
      addTearDown(container.dispose);

      await http.runWithClient(() async {
        List<Upcoming> shown = const [];
        container.listen(upcomingProvider(ItemType.anime), (_, next) {
          shown = next.value ?? shown;
        });
        bool byBangumi(int id) => shown.any(
          (title) =>
              title.manga.id == id &&
              title.outlook.next?.by == ReleaseWord.bangumi,
        );
        await waitUntil(() => shown.length == 2, what: 'the titles');
        await waitUntil(() => byBangumi(1), what: 'the first one\'s day');
        expect(byBangumi(2), isFalse);
      }, () => client);
    },
  );

  test('coming back works them out again', () async {
    final container = ProviderContainer(retry: (_, _) => null);
    addTearDown(container.dispose);
    var shown = 0;
    container.listen(upcomingProvider(ItemType.manga), (_, next) {
      if (next case AsyncData()) shown++;
    });
    await waitUntil(() => shown == 1, what: 'the first look');
    TestWidgetsFlutterBinding.instance
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await waitUntil(() => shown > 1, what: 'another look');
  });
}
