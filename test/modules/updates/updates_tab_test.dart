import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/updates/providers/updates_last_seen_provider.dart';
import 'package:mangayomi/modules/activity/activity_part.dart';
import 'package:mangayomi/modules/activity/activity_screen.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_titles.dart';
import 'package:mangayomi/utils/constant.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  test('a missing cover is drawn without a request', () {
    expect(toImgUrl(''), startsWith('data:image/png;base64,'));
    expect(toImgUrl('https://a.test/c.jpg'), 'https://a.test/c.jpg');
  });

  late Isar db;

  setUpAll(() async {
    db = await openTestDb();
    // A series its source gave no cover.
    final manga = Manga(
      source: 'Demo',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: null,
      lang: 'en',
      link: '/series',
      name: 'Coverless',
      status: Status.ongoing,
      description: '',
      sourceId: null,
      favorite: true,
    );
    await db.writeTxn(() async {
      await db.mangas.put(manga);
      final chapter = Chapter(mangaId: manga.id, name: 'Chapter 1');
      await db.chapters.put(chapter);
      chapter.manga.value = manga;
      await chapter.manga.save();
      final update = Update(
        mangaId: manga.id,
        chapterName: chapter.name,
        date: '${DateTime.now().millisecondsSinceEpoch}',
      );
      await db.updates.put(update);
      update.chapter.value = chapter;
      await update.chapter.save();
    });
  });

  testWidgets('lists a new chapter of a series with no cover', (tester) async {
    useScreen(tester, const Size(400, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: testRouterApp(
          GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) =>
                    const ActivityScreen(part: ActivityPart.updates),
              ),
            ],
          ),
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    await pumpUntil(tester, () => find.text('Coverless').evaluate().isNotEmpty);
    expect(tester.takeException(), isNull);
    expect(find.text('Coverless'), findsOneWidget);

    // A day's chapters can be downloaded while the source is installed and
    // some are unread.
    final downloadAll = find.text('Download all');
    expect(downloadAll, findsNothing);
    db.writeTxnSync(
      () => db.sources.putSync(
        Source(name: 'Demo', lang: 'en', isAdded: true, isActive: true),
      ),
    );
    await pumpUntil(tester, () => downloadAll.evaluate().isNotEmpty);
    db.writeTxnSync(
      () => db.chapters.putSync(db.chapters.getSync(1)!..isRead = true),
    );
    await pumpUntil(tester, () => downloadAll.evaluate().isEmpty);

    // A swipe turns the page; a held line marks and bookmarks.
    // Not pumpAndSettle: a page beside, still being read, needs real time.
    Future<void> rest() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    bool? isRead() => db.chapters.getSync(1)!.isRead;
    await tester.longPress(find.text('Coverless'));
    await rest();
    await tester.tap(find.byTooltip('Mark as unread'));
    await pumpUntil(tester, () => isRead() == false);
    await pumpUntil(tester, () => downloadAll.evaluate().isNotEmpty);
    await rest();
    await tester.tap(find.text('Undo').hitTestable());
    await pumpUntil(tester, () => isRead() == true);
    await pumpUntil(tester, () => downloadAll.evaluate().isEmpty);

    await tester.longPress(find.text('Coverless'));
    await rest();
    await tester.tap(find.text('Bookmark'));
    await pumpUntil(tester, () => db.chapters.getSync(1)!.isBookmarked!);
    await rest();
    await tester.longPress(find.text('Coverless'));
    await rest();
    expect(find.text('Remove bookmark'), findsOneWidget);

    // Removed at once, back with Undo, and for good only after that.
    await tester.tap(find.text('Remove'));
    await rest();
    expect(find.text('Coverless'), findsNothing);
    await tester.tap(find.text('Undo').hitTestable());
    await pumpUntil(tester, () => find.text('Coverless').evaluate().isNotEmpty);
    expect(db.updates.countSync(), 1);
    await rest();

    // "View" on the message of a library update asks for its kind.
    updatesKindAsked.value = ItemType.anime;
    await tester.pump();
    expect(
      tester.widget<KindTitles>(find.byType(KindTitles)).selected,
      ItemType.anime,
    );
    expect(updatesKindAsked.value, isNull);
    await unmountAndClose(tester, db);
  });
}
