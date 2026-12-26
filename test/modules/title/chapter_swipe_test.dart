import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/title/widgets/chapter_swipe.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;

  setUp(() async {
    db = await openTestDb();
  });

  testWidgets('a swipe marks the row read before the save lands', (
    tester,
  ) async {
    final chapter = Chapter(id: 1, mangaId: 1, name: 'Chapter 1');
    // Holds the save back, as a busy write queue does.
    final busy = Completer<void>();
    unawaited(dbWriteQueue.run(() => busy.future));

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: testTheme(brightness: Brightness.dark),
          home: Scaffold(
            body: ChapterSwipe(
              chapter: chapter,
              builder: (_) => SizedBox(
                width: 400,
                height: 60,
                child: Text(chapter.isRead! ? 'read' : 'unread'),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('unread'), findsOneWidget);

    // Leftwards: the end action, which is "mark read" by default.
    await tester.drag(find.text('unread'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('read'), findsOneWidget);
    expect(db.chapters.getSync(1), isNull);

    busy.complete();
    await handOverQueue(tester);
    expect(db.chapters.getSync(1)?.isRead, isTrue);
  });

  testWidgets('a swipe saves the title too, whose badges count it', (
    tester,
  ) async {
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
    final chapter = Chapter(id: 1, mangaId: 1, name: 'Chapter 1')
      ..manga.value = manga;
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      db.chapters.putSync(chapter);
    });
    var titleSaves = 0;
    final saves = db.mangas.watchLazy().listen((_) => titleSaves++);

    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (context, ref, _) => GestureDetector(
            onTap: () => performChapterSwipeAction(
              ChapterSwipeAction.toggleBookmark,
              chapter,
              ref,
            ),
            behavior: HitTestBehavior.opaque,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(GestureDetector));
    await pumpUntil(tester, () => titleSaves > 0);
    expect(db.chapters.getSync(1)?.isBookmarked, isTrue);
    await tester.runAsync(saves.cancel);
  });
}
