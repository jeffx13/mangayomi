import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/continue_shelf.dart';
import 'package:mangayomi/modules/main_view/nav_actions.dart';
import 'package:mangayomi/repositories/settings_repository.dart';

import '../../support/test_db.dart';

Manga _manga(int id, {bool favorite = true}) => Manga(
  source: 's',
  sourceId: null,
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: '',
  name: 'Series $id',
  status: Status.ongoing,
  description: '',
  itemType: ItemType.manga,
  favorite: favorite,
)..id = id;

Chapter _chapter(int id, int mangaId) =>
    Chapter(mangaId: mangaId, name: 'Chapter $id')..id = id;

History _history(int chapterId, int mangaId, int at) => History(
  mangaId: mangaId,
  chapterId: chapterId,
  date: '$at',
  itemType: ItemType.manga,
);

void main() {
  final mangas = {1: _manga(1), 2: _manga(2), 3: _manga(3, favorite: false)};
  final chapters = {
    10: _chapter(10, 1),
    11: _chapter(11, 1),
    20: _chapter(20, 2),
    30: _chapter(30, 3),
  };

  test('most recent first, each series once, at its latest chapter', () {
    final out = continueEntries(
      [_history(10, 1, 100), _history(20, 2, 200), _history(11, 1, 300)],
      chapterById: chapters,
      mangaById: mangas,
    );
    expect(out.map((e) => e.manga.id), [1, 2]);
    expect(out.first.chapter.id, 11);
  });

  test('one taken off Continue is left out, older chapters and all', () {
    final out = continueEntries(
      [
        _history(10, 1, 100),
        _history(11, 1, 300)..offContinue = true,
        _history(20, 2, 200),
      ],
      chapterById: chapters,
      mangaById: mangas,
    );
    expect(out.map((e) => e.manga.id), [2]);
  });

  test('a series no longer in the library is left out', () {
    final out = continueEntries(
      [_history(30, 3, 500), _history(20, 2, 100)],
      chapterById: chapters,
      mangaById: mangas,
    );
    expect(out.map((e) => e.manga.id), [2]);
  });

  test('a title of a removed folder is left out', () {
    final gone = _manga(4)
      ..isLocalArchive = true
      ..link = 'Comics/Saga';
    final out = continueEntries(
      [_history(40, 4, 500), _history(20, 2, 100)],
      chapterById: {40: _chapter(40, 4), ...chapters},
      mangaById: {4: gone, ...mangas},
      removedFolders: {'Comics'},
    );
    expect(out.map((e) => e.manga.id), [2]);
  });

  test('a history row whose chapter is gone is skipped', () {
    final out = continueEntries(
      [_history(99, 1, 500)],
      chapterById: chapters,
      mangaById: mangas,
    );
    expect(out, isEmpty);
  });

  test('picks up after the last chapter read, and drops a finished one', () {
    final read = _chapter(11, 1)..isRead = true;
    final next = _chapter(12, 1);
    final finished = _chapter(20, 2)..isRead = true;
    final out = continueEntries(
      [_history(11, 1, 300), _history(20, 2, 200)],
      chapterById: {11: read, 20: finished},
      mangaById: mangas,
      pickUp: (manga, last) => last.id == 11 ? next : last,
      progressOf: (manga) => 1 / 4,
    );
    expect(out.map((e) => (e.chapter.id, e.progress)), [(12, 1 / 4)]);
  });

  test('a chapter that cannot be opened is left out', () {
    final out = continueEntries(
      [_history(11, 1, 300), _history(20, 2, 200)],
      chapterById: chapters,
      mangaById: mangas,
      opens: (manga, chapter) => chapter.id == 20,
    );
    expect(out.map((e) => e.chapter.id), [20]);
  });

  test('stops at the limit', () {
    final out = continueEntries(
      [_history(10, 1, 1), _history(20, 2, 2)],
      chapterById: chapters,
      mangaById: mangas,
      limit: 1,
    );
    expect(out, hasLength(1));
  });

  test('resolves only as many history rows as the shelf needs', () {
    final asked = <int>[];
    final rows = [
      _history(10, 1, 600),
      _history(11, 1, 500),
      _history(20, 2, 400),
      _history(99, 9, 300),
      _history(98, 9, 200),
      _history(97, 9, 100),
    ];
    final out = continueEntriesInBatches(
      (count) => rows.take(count).toList(),
      chaptersByIds: (ids) {
        asked.addAll(ids);
        return {
          for (final id in ids)
            if (chapters[id] != null) id: chapters[id]!,
        };
      },
      mangaByIds: (ids) => {
        for (final id in ids)
          if (mangas[id] != null) id: mangas[id]!,
      },
      limit: 2,
      batch: 3,
    );
    expect(out.map((e) => e.manga.id), [1, 2]);
    expect(asked, [10, 11, 20]);
  });

  test("the icon's Continue passes over a removed folder's title", () async {
    final db = await openTestDb();
    db.writeTxnSync(() {
      for (final (id, link) in [(1, 'Books/One'), (2, 'Gone/Two')]) {
        final manga = _manga(id)
          ..isLocalArchive = true
          ..link = link;
        db.mangas.putSync(manga);
        final chapter = _chapter(id * 10, id)..manga.value = manga;
        db.chapters.putSync(chapter);
        chapter.manga.saveSync();
        db.historys.putSync(
          _history(id * 10, id, id * 100)..chapter.value = chapter,
        );
      }
    });
    expect(latestToResume()?.mangaId, 2);
    await settingsRepository.update((s) => s.removedLocalFolders = ['Gone']);
    expect(latestToResume()?.mangaId, 1);
    expect(latestToResume(ItemType.manga)?.mangaId, 1);
    expect(latestToResume(ItemType.anime), isNull);
  });
}
