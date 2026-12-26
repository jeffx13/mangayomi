import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/services/title_score.dart';

import '../support/titles.dart';

void main() {
  test("a linked entry's score is asked once and kept", () async {
    final folder = await Directory.systemTemp.createTemp('scores');
    addTearDown(() => folder.delete(recursive: true));
    final manga = testManga(id: 1, name: 'Show');
    Track mal(int id) => Track(
      mediaId: id,
      syncId: TrackerProviders.myAnimeList.syncId,
      status: TrackStatus.reading,
    );
    var asked = 0;
    var now = DateTime(2026);
    Future<double?> ask(Track link) =>
        TitleScores(directory: () async => folder, now: () => now).scoreOf(
          manga,
          [link],
          meanOfMal: (id) async {
            asked++;
            return id / 10;
          },
        );

    expect(await ask(mal(84)), 8.4);
    expect(await ask(mal(84)), 8.4);
    expect(asked, 1);
    // Linked to another entry, it is that one's.
    expect(await ask(mal(70)), 7.0);
    expect(asked, 2);
    now = now.add(const Duration(days: 31));
    expect(await ask(mal(70)), 7.0);
    expect(asked, 3);
    expect(starScore(8.4), '★ 8.4');
  });

  test(
    "a score found by name is not another title's with the same id",
    () async {
      final folder = await Directory.systemTemp.createTemp('scores');
      addTearDown(() => folder.delete(recursive: true));
      final at = DateTime.now().millisecondsSinceEpoch;
      await File('${folder.path}/title_scores.json')
          .writeAsString('{"1":{"by":"name:Show","at":$at,"score":8.0}}');
      final scores = TitleScores(directory: () async => folder);

      expect(await scores.scoreOf(testManga(id: 1, name: 'Show'), []), 8.0);
      expect(scores.kept(testManga(id: 1, name: 'Another'), []), isNull);
    },
  );
}
