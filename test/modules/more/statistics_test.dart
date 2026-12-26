import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/statistics/statistics_screen.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;
  setUp(() async => db = await openTestDb());

  /// A title with [chapters] chapters, the first [read] of them read, and
  /// [seconds] spent on the first.
  void title(
    String name, {
    required bool favorite,
    required int chapters,
    required int read,
    required int seconds,
    Status status = Status.ongoing,
    bool downloaded = false,
  }) {
    final manga = Manga(
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: '/$name',
      name: name,
      status: status,
      description: '',
      sourceId: null,
      favorite: favorite,
    );
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      for (var i = 0; i < chapters; i++) {
        final chapter = Chapter(
          mangaId: manga.id,
          name: 'Chapter $i',
          isRead: i < read,
        )..manga.value = manga;
        db.chapters.putSync(chapter);
        if (i > 0) continue;
        db.historys.putSync(
          History(
            itemType: ItemType.manga,
            chapterId: chapter.id,
            mangaId: manga.id,
            date: '1',
            readingTimeSeconds: seconds,
          )..chapter.value = chapter,
        );
        if (!downloaded) continue;
        db.downloads.putSync(
          Download(
            succeeded: 1,
            failed: 0,
            total: 1,
            isDownload: true,
            isStartDownload: true,
          )..chapter.value = chapter,
        );
      }
    });
  }

  testWidgets("the figures are the library's, the total time everything's", (
    tester,
  ) async {
    title(
      'Finished',
      favorite: true,
      status: Status.completed,
      chapters: 2,
      read: 2,
      seconds: 360,
    );
    title(
      'Going',
      favorite: true,
      chapters: 5,
      read: 1,
      seconds: 240,
      downloaded: true,
    );
    title('Tried', favorite: false, chapters: 4, read: 4, seconds: 3000);
    useScreen(tester, const Size(600, 2000));
    await tester.pumpWidget(
      ProviderScope(child: testApp(const StatisticsScreen())),
    );
    await tester.tap(find.text('Manga'));
    await pumpUntil(tester, () => find.text('1 h').evaluate().isNotEmpty);

    // In the library, completed and the share of them; chapters, read, unread
    // and downloaded; chapters a title and the share read; all the time spent,
    // and the library's a title.
    const figures = {
      '2': 1, '1': 2, '50%': 1, //
      '7': 1, '3': 1, '4': 1,
      '3.5': 1, '43%': 1,
      '1 h': 1, '5 min': 1,
    };
    for (final MapEntry(key: figure, value: times) in figures.entries) {
      expect(find.text(figure), findsNWidgets(times), reason: figure);
    }
  });
}
