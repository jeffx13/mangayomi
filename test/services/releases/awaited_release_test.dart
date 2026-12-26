import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/releases/airing_store.dart';
import 'package:mangayomi/services/releases/awaited_release.dart';
import 'package:mangayomi/services/releases/bangumi_store.dart';

import '../../support/test_db.dart';
import '../../support/test_paths.dart';
import '../../support/titles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a show whose source is one behind still waits for the one that '
      'aired', () async {
    final folder = useTestFolders();
    final db = await openTestDb();
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(days: 1));
    void keep(String file, Object kept) => File('${folder.path}/cache/$file')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(kept));
    Map<String, Object> bangumi(String name, DateTime day) => {
      'name': name,
      'asked': now.millisecondsSinceEpoch,
      'shows': [],
      'days': [
        [6, day.toIso8601String().substring(0, 10), ''],
      ],
    };
    keep('airing_times.json', {
      '1': {
        'name': 'Weekly',
        'asked': now.millisecondsSinceEpoch,
        'show': {
          'id': 1,
          'title': 'Weekly',
          'over': false,
          'ahead': [
            [6, yesterday.millisecondsSinceEpoch],
            [7, yesterday.millisecondsSinceEpoch],
          ],
        },
      },
    });
    keep('bangumi_episodes.json', {
      '2': bangumi('仙途', yesterday),
      '3': bangumi('长生', now),
    });
    await airingStore.load();
    await bangumiStore.load();

    for (final (id, name, episode, waited) in [
      (1, 'Weekly', 'Episode 5', 7),
      (2, '仙途', '第5集', 6),
      // Its day is not over yet.
      (3, '长生', '第5集', null),
    ]) {
      final manga = testManga(id: id, name: name, itemType: ItemType.anime);
      db.writeTxnSync(() {
        db.mangas.putSync(manga);
        // Put up on the day the next one aired.
        db.chapters.putSync(
          Chapter(
            mangaId: id,
            name: episode,
            dateUpload: '${yesterday.millisecondsSinceEpoch}',
          )..manga.value = manga,
        );
        // Its trailer, stored last, is not it.
        db.chapters.putSync(
          Chapter(
            mangaId: id,
            name: episode.replaceFirst('5', '6'),
            isTrailer: true,
            isExtra: true,
          )..manga.value = manga,
        );
      });
      expect(
        [for (final r in awaitedReleases(manga, web: true, now: now)) r.number],
        // Two on one day, a double episode, are both waited for.
        id == 1 ? [6, 7] : [?waited],
        reason: name,
      );
    }
  });
}
