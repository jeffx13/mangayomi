import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/widgets/continue_shelf.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/test_paths.dart';
import '../../support/titles.dart';

void main() {
  testWidgets('moves on as chapters are read, until none is left', (
    tester,
  ) async {
    late Directory dir;
    late Isar db;
    final chapters = [
      for (var n = 1; n <= 3; n++)
        Chapter(id: n, mangaId: 1, name: 'Chapter $n', scanlator: 'Group $n')
          ..isRead = n == 1,
    ];
    // As the title's page saves it: a filter of its own, `updatedAt` unmoved.
    void hide(List<String> groups) => db.writeTxnSync(() {
      db.settings.putSync(
        db.settings.getSync(227)!
          ..filterScanlatorList = [
            FilterScanlator(mangaId: 1, scanlators: groups),
          ],
      );
    });
    void read(int n) => db.writeTxnSync(() {
      db.chapters.putSync(chapters[n - 1]..isRead = true);
      db.historys.putSync(
        History(
          id: 1,
          mangaId: 1,
          chapterId: n,
          date: '$n',
          itemType: ItemType.manga,
        )..chapter.value = chapters[n - 1],
      );
    });
    await tester.runAsync(() async {
      dir = testFolder();
      db = await openTestDb();
      final manga = Manga(
        id: 1,
        source: 'Demo',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '/series',
        name: 'Series',
        status: Status.ongoing,
        description: '',
        sourceId: null,
        favorite: true,
      );
      db.writeTxnSync(() {
        db.mangas.putSync(manga);
        for (final chapter in chapters) {
          db.chapters.putSync(chapter..manga.value = manga);
        }
      });
      read(1);
    });
    final rebuild = ValueNotifier(0);
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          Scaffold(
            body: ValueListenableBuilder(
              valueListenable: rebuild,
              // Not const: the library builds a new one each time.
              // ignore: prefer_const_constructors
              builder: (_, _, _) => ContinueShelf(itemType: ItemType.manga),
            ),
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    double progress() =>
        tester.widget<ShioriProgressBar>(find.byType(ShioriProgressBar)).value!;
    await pumpUntil(tester, () => find.text('Chapter 2').evaluate().isNotEmpty);
    expect(progress(), closeTo(1 / 3, 0.001));

    // A tap of a selection rebuilds the row, with nothing read meanwhile.
    rebuild.value++;
    await tester.pump();
    expect(find.text('Chapter 2'), findsOneWidget);

    hide(['Group 2']);
    rebuild.value++;
    await pumpUntil(tester, () => find.text('Chapter 3').evaluate().isNotEmpty);
    hide([]);
    rebuild.value++;
    await pumpUntil(tester, () => find.text('Chapter 2').evaluate().isNotEmpty);

    read(2);
    await pumpUntil(tester, () => find.text('Chapter 3').evaluate().isNotEmpty);
    expect(progress(), closeTo(2 / 3, 0.001));

    read(3);
    await pumpUntil(
      tester,
      () => find.byType(ShioriProgressBar).evaluate().isEmpty,
    );

    // Taken up again and left halfway: the row is back, at that chapter.
    db.writeTxnSync(() => db.chapters.putSync(chapters[2]..lastPageRead = '7'));
    await pumpUntil(tester, () => find.text('Chapter 3').evaluate().isNotEmpty);
    await unmountAndClose(tester, db);
    await tester.runAsync(() => dir.delete(recursive: true));
  });
  testWidgets('an episode begun says what is left, and a low page has no row', (
    tester,
  ) async {
    final db = (await tester.runAsync(() async {
      final db = await openTestDb();
      final series = testManga(
        id: 1,
        name: 'A show with a name long enough to need both lines of the row',
        sourceId: 1,
        itemType: ItemType.anime,
      );
      final episode = Chapter(id: 1, mangaId: 1, name: 'Episode 4')
        ..isRead = false
        ..lastPageRead = '${2 * Duration.millisecondsPerMinute}'
        ..duration = '${97 * Duration.millisecondsPerMinute}';
      db.writeTxnSync(() {
        db.mangas.putSync(series);
        db.chapters.putSync(episode..manga.value = series);
        db.historys.putSync(
          History(mangaId: 1, chapterId: 1, date: '1', itemType: ItemType.anime)
            ..chapter.value = episode,
        );
      });
      return db;
    }))!;
    useScreen(tester, const Size(393, 852));
    await tester.pumpWidget(
      ProviderScope(
        child: testApp(
          const Scaffold(body: ContinueShelf(itemType: ItemType.anime)),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    await pumpUntil(tester, () => find.text('Episode 4').evaluate().isNotEmpty);
    expect(find.text('1 h 35 min left'), findsOneWidget);
    expect(find.bySemanticsLabel('Continue'), findsOneWidget);
    expect(tester.takeException(), isNull);

    tester.view.physicalSize = const Size(852, 393);
    await tester.pump();
    expect(find.text('Episode 4'), findsNothing);
    await unmountAndClose(tester, db);
  });
}
