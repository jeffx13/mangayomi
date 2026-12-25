import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

import '../../support/test_db.dart';

void main() {
  test('marking titles read can be taken back, places included', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final db = await openTestDb();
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
      for (final chapter in [
        Chapter(id: 1, mangaId: 1, name: 'Chapter 1')
          ..isRead = true
          ..lastPageRead = '9',
        Chapter(id: 2, mangaId: 1, name: 'Chapter 2')
          ..lastPageRead = '5'
          ..position = 'place',
        Chapter(id: 3, mangaId: 1, name: 'Chapter 3'),
      ]) {
        db.chapters.putSync(chapter..manga.value = manga);
      }
    });
    List<(bool?, String?, String?)> marks() => [
      for (final c in db.chapters.getAllSync([1, 2]))
        (c!.isRead, c.lastPageRead, c.position),
    ];
    final before = marks();

    for (final read in [true, false]) {
      final undo = markChapters(
        db.mangas.getSync(1)!.chapters,
        read: read,
        toTrackers: (_) => () {},
      );
      await dbWriteQueue.run(() {});
      expect([for (final (isRead, _, _) in marks()) isRead], [read, read]);
      await undo();
      expect(marks(), before);
      // Never opened, but marked and unmarked: without a mark of that a sync
      // would keep it read.
      final untouched = db.chapters.getSync(3)!;
      expect((untouched.isRead, untouched.lastPageRead), (false, '1'));
    }
  });

  test('a chapter marked read counts for its copies from other groups, and '
      'is taken back with them', () async {
    final db = await openTestDb();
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
    );
    final chapters = [
      for (final (i, (number, group)) in [(1, 'A'), (1, 'B'), (2, 'A')].indexed)
        Chapter(
          id: i + 1,
          mangaId: 1,
          name: 'Chapter $number',
          scanlator: group,
        ),
    ];
    db.writeTxnSync(() {
      db.mangas.putSync(manga);
      for (final chapter in chapters) {
        db.chapters.putSync(chapter..manga.value = manga);
        chapter.manga.saveSync();
      }
    });
    List<bool?> read() => [
      for (final c in db.chapters.getAllSync([1, 2, 3])) c!.isRead,
    ];

    final undo = markChapters(
      [db.chapters.getSync(1)!],
      read: true,
      toTrackers: (_) => () {},
    );
    await dbWriteQueue.run(() {});
    expect(read(), [true, true, false]);
    await undo();
    expect(read(), [false, false, false]);

    for (final (id, isRead) in [(1, true), (2, false)]) {
      markChapters(
        [db.chapters.getSync(id)!],
        read: isRead,
        toTrackers: (_) => () {},
      );
      await dbWriteQueue.run(() {});
      expect(read(), [isRead, isRead, false]);
    }

    // A bookmark set since a reader took the list of chapters stays.
    final held = db.chapters.getSync(1)!.manga.value!..chaptersInOrder();
    db.writeTxnSync(
      () => db.chapters.putSync(db.chapters.getSync(2)!..isBookmarked = true),
    );
    expect(
      held.copiesToMark([chapters[0]], read: true).single.isBookmarked,
      isTrue,
    );
  });
}
