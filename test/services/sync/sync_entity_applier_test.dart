import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/read_aloud/speech_rules.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/sync/sync_entity_applier.dart';
import 'package:mangayomi/utils/client_id.dart';

import '../../support/test_db.dart';

void main() {
  Map<String, dynamic> show() => {
    'clientId': 1,
    'updatedAt': 1,
    'itemType': 'ANIME',
    'source': 'Anikoto',
    'lang': 'en',
    'link': '/show',
    'name': 'Show',
  };

  setUp(openTestDb);

  // A client may send only the fields it knows; the library's Last read sort
  // crashes on the null lastRead such a row would leave.
  test('a field a pulled row lacks takes the model default', () async {
    await const SyncEntityApplier().apply({
      'manga': [show()],
      'chapters': [
        {
          'clientId': 2,
          'mangaClientId': 1,
          'updatedAt': 1,
          'name': 'Episode 1',
          'url': '/show/1',
        },
      ],
    });

    final manga = isar.mangas.where().findFirstSync()!;
    expect(manga.lastRead, 0);
    expect(manga.favorite, isFalse);
    expect(manga.isLocalArchive, isFalse);
    expect(manga.genre, isEmpty);
    final chapter = isar.chapters.where().findFirstSync()!;
    expect(chapter.isRead, isFalse);
    expect(chapter.isBookmarked, isFalse);
    expect(chapter.lastPageRead, '');
    expect(chapter.scanlator, '');
    expect(chapter.isFiller, isFalse);
  });

  // Matched by episode, a device that watched another one leaves a second row,
  // and History lists the title twice.
  test('a title keeps one history row', () async {
    const applier = SyncEntityApplier();
    Map<String, dynamic> chapter(int id, String url) => {
      'clientId': id,
      'mangaClientId': 1,
      'updatedAt': 1,
      'name': url,
      'url': url,
    };
    Map<String, dynamic> history(int id, int chapter, int at) => {
      'clientId': id,
      'mangaClientId': 1,
      'chapterClientId': chapter,
      'itemType': 'ANIME',
      'date': at,
      'updatedAt': at,
      'readingTimeSeconds': at == 10 ? 90 : 30,
    };
    await applier.apply({
      'manga': [show()],
      'chapters': [chapter(2, '/show/1'), chapter(3, '/show/2')],
      'histories': [history(4, 2, 10)],
    });
    int chapterId(String url) =>
        isar.chapters.filter().urlEqualTo(url).findFirstSync()!.id!;
    // A second row for the title, as an older sync left it.
    isar.writeTxnSync(
      () => isar.historys.putSync(
        History(
            itemType: ItemType.anime,
            chapterId: chapterId('/show/1'),
            mangaId: isar.mangas.where().findFirstSync()!.id,
            date: '15',
          )
          ..clientId = 6
          ..updatedAt = 15,
      ),
    );

    await applier.apply({
      'histories': [history(5, 3, 20)],
    });

    final rows = isar.historys.where().findAllSync();
    expect(rows, hasLength(1));
    expect(rows.single.clientId, 5);
    expect(rows.single.date, '20');
    expect(rows.single.chapterId, chapterId('/show/2'));
    // The longer reading time stays, also where an older row brings it.
    expect(rows.single.readingTimeSeconds, 90);
    await applier.apply({
      'histories': [
        {...history(5, 3, 15), 'readingTimeSeconds': 200},
      ],
    });
    final kept = isar.historys.where().findFirstSync()!;
    expect((kept.date, kept.readingTimeSeconds), ('20', 200));
  });

  test('chapters of a local title without urls stay separate', () async {
    Map<String, dynamic> volume(int id, String name) => {
      'clientId': id,
      'mangaClientId': 1,
      'updatedAt': 1,
      'name': name,
      'url': '',
    };
    await const SyncEntityApplier().apply({
      'manga': [show()],
      'chapters': [volume(2, 'Vol 1'), volume(3, 'Vol 2'), volume(4, 'Vol 3')],
    });

    final names = isar.chapters.where().findAllSync().map((c) => c.name);
    expect(names, unorderedEquals(['Vol 1', 'Vol 2', 'Vol 3']));
  });

  test(
    'the same folder scanned on two devices stays one set of rows',
    () async {
      Map<String, dynamic> volume(int id, String name, int at) => {
        'clientId': id,
        'mangaClientId': 1,
        'updatedAt': at,
        'name': name,
        'url': '',
      };
      const applier = SyncEntityApplier();
      await applier.apply({
        'manga': [show()],
        'chapters': [volume(2, 'Vol 1', 1), volume(3, 'Vol 2', 1)],
      });

      await applier.apply({
        'chapters': [volume(12, 'Vol 1', 2), volume(13, 'Vol 2', 2)],
      });

      final rows = isar.chapters.where().findAllSync();
      expect(rows.map((c) => c.name), unorderedEquals(['Vol 1', 'Vol 2']));
      expect(rows.map((c) => c.clientId), unorderedEquals([12, 13]));
    },
  );

  group('local titles', () {
    Map<String, dynamic> book({
      int id = 1,
      String link = 'Books/Series',
      bool favorite = true,
      int at = 5,
    }) => {
      'clientId': id,
      'updatedAt': at,
      'itemType': 'NOVEL',
      'source': 'local',
      'lang': '',
      'link': link,
      'name': 'Series',
      'favorite': favorite,
      'isLocalArchive': true,
    };

    Map<String, dynamic> section(
      int id,
      String path, {
      int manga = 1,
      String url = 'item1',
      int at = 5,
    }) => {
      'clientId': id,
      'mangaClientId': manga,
      'updatedAt': at,
      'name': 'Chapter 1',
      'url': url,
      'archivePath': path,
    };

    void scanned(String link) => isar.writeTxnSync(
      () => isar.mangas.putSync(
        Manga(
          source: 'local',
          author: '',
          artist: '',
          genre: [],
          imageUrl: '',
          lang: '',
          link: link,
          name: 'Series',
          status: Status.unknown,
          description: '',
          sourceId: null,
          isLocalArchive: true,
          itemType: ItemType.novel,
          favorite: false,
        )..clientId = 99,
      ),
    );

    // The iPhone calls the folder Books and Windows calls it Novels: one
    // book, not two, and each keeps the path it can open.
    test('a title is the one scanned here under another folder name', () async {
      scanned('Novels/Series');

      await const SyncEntityApplier().apply({
        'manga': [book()],
        'chapters': [section(2, 'Books/Series/Vol 1.epub')],
      });

      final rows = isar.mangas.where().findAllSync();
      expect(rows, hasLength(1));
      expect(rows.single.clientId, 1);
      expect(rows.single.link, 'Novels/Series');
      expect(rows.single.favorite, isTrue);
    });

    test('a title outside the library does not make a row here', () async {
      await const SyncEntityApplier().apply({
        'manga': [book(favorite: false)],
      });

      expect(isar.mangas.where().findAllSync(), isEmpty);
    });

    test('a new title keeps the path it came with, per volume', () async {
      await const SyncEntityApplier().apply({
        'manga': [book()],
        'chapters': [
          section(2, 'Books/Series/Vol 1.epub'),
          section(3, 'Books/Series/Vol 2.epub'),
        ],
      });

      final rows = isar.chapters.where().findAllSync();
      expect(rows.map((c) => c.archivePath), [
        'Books/Series/Vol 1.epub',
        'Books/Series/Vol 2.epub',
      ]);
    });

    test('a volume is found again under another folder name', () async {
      const applier = SyncEntityApplier();
      await applier.apply({
        'manga': [book()],
        'chapters': [
          section(2, 'Books/Series/Vol 1.epub'),
          section(3, 'Books/Series/Vol 2.epub'),
        ],
      });

      await applier.apply({
        'manga': [book(id: 11, link: 'Novels/Series', at: 6)],
        'chapters': [
          {
            ...section(13, 'Novels/Series/Vol 2.epub', manga: 11, at: 6),
            'isRead': true,
          },
        ],
      });

      final volumes = {
        for (final c in isar.chapters.where().findAllSync())
          c.archivePath: c.isRead,
      };
      expect(volumes, {
        'Books/Series/Vol 1.epub': false,
        'Books/Series/Vol 2.epub': true,
      });
    });

    // Older hosts take a section of volume 2 for the one of volume 1 that has
    // its id, so the two shared one clientId and one place.
    test('volumes given one id by an older host are told apart', () async {
      const applier = SyncEntityApplier();
      await applier.apply({
        'manga': [book()],
        'chapters': [
          section(2, 'Books/Series/Vol 1.epub'),
          section(3, 'Books/Series/Vol 2.epub'),
        ],
      });
      List<(int?, bool?)> volumes() => [
        for (final c in isar.chapters.where().findAllSync())
          (c.clientId, c.isRead),
      ];

      await applier.apply({
        'chapterClientIdRemap': {'3': 2},
        'chapters': [
          {...section(2, 'Books/Series/Vol 2.epub', at: 9), 'isRead': true},
        ],
      });
      expect(volumes(), [(2, false), (3, true)]);

      // As a device already has them.
      isar.writeTxnSync(() {
        for (final c in isar.chapters.where().findAllSync()) {
          isar.chapters.putSync(c..clientId = 2);
        }
      });
      await backfillMissingClientIds();
      final [first, second] = volumes();
      expect(first.$1, 2);
      expect(second.$1, isNot(2));
    });
  });

  // Taking each other's id, two devices would swap theirs at every sync, and a
  // title that names the one just given up would lose its category.
  test('a category made on two devices keeps its titles', () async {
    Map<String, dynamic> category(int id) => {
      'clientId': id,
      'updatedAt': 1,
      'name': 'Reading',
      'forItemType': 'ANIME',
    };
    isar.writeTxnSync(
      () => isar.categorys.putSync(
        Category(name: 'Reading', forItemType: ItemType.anime)
          ..clientId = 31
          ..updatedAt = 1,
      ),
    );

    // The hub holds it more than once, and a title names one not kept.
    await const SyncEntityApplier().apply({
      'categories': [category(32), category(30), category(33)],
      'manga': [
        {
          ...show(),
          'categoryClientIds': [33],
        },
      ],
    });

    final categories = isar.categorys.where().findAllSync();
    expect(categories, hasLength(1));
    expect(categories.single.clientId, 30);
    expect(isar.mangas.where().findFirstSync()!.categories, [
      categories.single.id,
    ]);
  });

  test('a deleted category leaves no dead id on its titles', () async {
    const applier = SyncEntityApplier();
    await applier.apply({
      'categories': [
        {
          'clientId': 20,
          'updatedAt': 1,
          'name': 'Reading',
          'forItemType': 'ANIME',
        },
      ],
      'manga': [
        {
          ...show(),
          'favorite': true,
          'categoryClientIds': [20],
        },
      ],
    });
    expect(isar.mangas.where().findFirstSync()!.categories, hasLength(1));

    await applier.apply({
      'tombstones': {
        'categories': [20],
      },
    });

    expect(isar.categorys.countSync(), 0);
    expect(isar.mangas.where().findFirstSync()!.categories, isEmpty);
  });

  // Source ids are per device: a pulled id could name another extension here.
  test('a pulled title keeps this device\'s source binding', () async {
    const applier = SyncEntityApplier();
    await applier.apply({
      'manga': [
        {...show(), 'sourceId': 99},
      ],
    });
    expect(isar.mangas.where().findFirstSync()!.sourceId, isNull);

    final local = isar.mangas.where().findFirstSync()!;
    isar.writeTxnSync(() => isar.mangas.putSync(local..sourceId = 5));
    await applier.apply({
      'manga': [
        {...show(), 'updatedAt': 2, 'sourceId': 99},
      ],
    });
    expect(isar.mangas.where().findFirstSync()!.sourceId, 5);

    await applier.apply({
      'manga': [
        {...show(), 'updatedAt': 3, 'source': 'Other', 'sourceId': 99},
      ],
    });
    expect(isar.mangas.where().findFirstSync()!.sourceId, isNull);
  });

  // An older host takes the two for one and says so; one id for both would
  // have them deleted together.
  test('a title does not take the id another of ours has', () async {
    const applier = SyncEntityApplier();
    await applier.apply({
      'manga': [
        show(),
        {...show(), 'clientId': 2, 'lang': 'fr'},
      ],
    });

    await applier.apply({
      'mangaClientIdRemap': {'2': 1},
    });

    expect(
      {for (final m in isar.mangas.where().findAllSync()) m.lang: m.clientId},
      {'en': 1, 'fr': 2},
    );
  });

  test('a title sent without a language keeps the one known here', () async {
    const applier = SyncEntityApplier();
    await applier.apply({
      'manga': [show()],
    });

    await applier.apply({
      'manga': [
        {...show(), 'clientId': 2, 'updatedAt': 2, 'name': 'Renamed'}
          ..remove('lang'),
      ],
    });

    final manga = isar.mangas.where().findFirstSync()!;
    expect((manga.name, manga.lang, manga.clientId), ('Renamed', 'en', 2));
    expect(isar.mangas.countSync(), 1);
  });

  // An older host or server leaves out the fields it doesn't list. Taken as "no
  // highlights", two devices would send a chapter to each other forever.
  test('a row without highlights keeps ours and is not sent back', () async {
    const applier = SyncEntityApplier();
    Map<String, dynamic> row(int at, {Object? notes = #absent}) => {
      'clientId': 2,
      'mangaClientId': 1,
      'updatedAt': at,
      'name': 'Chapter 1',
      'url': 'ch1',
      if (notes != #absent) 'annotations': notes,
    };
    final mine = encodeAnnotations([
      BookAnnotation(id: 'a1', cfi: 'epubcfi(/6/2)', created: 1, updated: 1),
    ]);
    await applier.apply({
      'manga': [show()],
      'chapters': [row(1, notes: mine)],
    });

    await applier.apply({
      'chapters': [row(5)],
    });
    var chapter = isar.chapters.where().findFirstSync()!;
    expect(chapter.annotations, mine);
    expect(chapter.updatedAt, 5);

    // A newer row from a device that has none: ours are sent back to it.
    await applier.apply({
      'chapters': [row(9, notes: null)],
    });
    chapter = isar.chapters.where().findFirstSync()!;
    expect(decodeAnnotations(chapter.annotations).single.id, 'a1');
    expect(chapter.updatedAt, greaterThan(9));
  });

  group('a chapter only listed on one device keeps the other\'s marks', () {
    const applier = SyncEntityApplier();
    Map<String, dynamic> row(int at, {int id = 2, bool read = false}) => {
      'clientId': id,
      'mangaClientId': 1,
      'updatedAt': at,
      'name': 'Episode, as of $at',
      'url': '/show/1',
      'isRead': read,
      if (read) ...{
        'isBookmarked': true,
        'lastPageRead': '9000',
        'duration': 10000,
      },
    };
    Chapter stored() => isar.chapters.where().findFirstSync()!;
    void expectMarked() {
      final chapter = stored();
      expect(chapter.isRead, isTrue);
      expect(chapter.isBookmarked, isTrue);
      expect(chapter.lastPageRead, '9000');
      expect(chapter.duration, '10000');
      expect(chapter.updatedAt, greaterThan(1000), reason: 'goes up again');
    }

    test('when the listed one is newer', () async {
      await applier.apply({
        'manga': [show()],
        'chapters': [row(5, read: true)],
      });
      await applier.apply({
        'chapters': [row(9)],
      });
      expectMarked();
      expect(stored().name, 'Episode, as of 9');
    });

    test('when the read one comes later but is older', () async {
      await applier.apply({
        'manga': [show()],
        'chapters': [row(9)],
      });
      await applier.apply({
        'chapters': [row(5, id: 3, read: true)],
      });
      expectMarked();
      expect(stored().name, 'Episode, as of 9');
      expect(stored().clientId, 2);
    });

    test('but a mark taken away still counts', () async {
      await applier.apply({
        'manga': [show()],
        'chapters': [row(5, read: true)],
      });
      await applier.apply({
        'chapters': [
          {...row(9), 'lastPageRead': '1'},
        ],
      });
      expect(stored().isRead, isFalse);
      expect(stored().isBookmarked, isFalse);
      expect(stored().updatedAt, 9);
    });
  });

  // Opening a title in Browse stores it outside the library; newer, it took
  // the title out of the library of the device it met.
  test('two devices meet with a title in one library only', () async {
    const applier = SyncEntityApplier();
    Map<String, dynamic> title(int id, int at, {required bool favorite}) => {
      ...show(),
      'clientId': id,
      'updatedAt': at,
      'name': 'As of $at',
      'favorite': favorite,
    };
    Manga stored() => isar.mangas.where().findAllSync().single;

    // Ours is in the library, theirs newer and not.
    await applier.apply({
      'manga': [title(1, 5, favorite: true)],
    });
    await applier.apply({
      'manga': [title(2, 9, favorite: false)],
    });
    expect((stored().favorite, stored().name), (true, 'As of 5'));
    // Had it taken theirs, and that device ours, they would swap for good.
    expect(stored().clientId, 1);
    expect(stored().updatedAt, greaterThan(1000), reason: 'goes up again');

    // The other way round, ours newer and not in the library.
    isar.writeTxnSync(
      () => isar.mangas.putSync(
        stored()
          ..favorite = false
          ..updatedAt = 9,
      ),
    );
    await applier.apply({
      'manga': [title(3, 7, favorite: true)],
    });
    expect((stored().favorite, stored().name), (true, 'As of 7'));
    expect(stored().clientId, 3);

    // One title by now: taken out there, it leaves the library here.
    final later = stored().updatedAt! + 1;
    await applier.apply({
      'manga': [title(3, later, favorite: false)],
    });
    expect(stored().favorite, isFalse);
  });

  test('a word saved on two devices is one word here', () async {
    const applier = SyncEntityApplier();
    Map<String, dynamic> word(int id, int at) => {
      'clientId': id,
      'word': 'walked',
      'sentence': 'She walked home.',
      'meaning': 'from $id',
      'updatedAt': at,
    };
    await applier.apply({
      'words': [word(7, 5), word(6, 3), word(8, 9)],
    });
    final saved = isar.vocabularyWords.where().findAllSync();
    expect([for (final w in saved) (w.clientId, w.meaning)], [(6, 'from 8')]);

    // The host knows one of them, and says which.
    await applier.apply({
      'wordClientIdRemap': {'6': 8},
    });
    expect(isar.vocabularyWords.where().findFirstSync()!.clientId, 8);
  });

  test(
    'an update finds its chapter, new or renamed by the same page',
    () async {
      const applier = SyncEntityApplier();
      Map<String, dynamic> chapter(int id, String name, int at) => {
        'clientId': id,
        'mangaClientId': 1,
        'name': name,
        'url': '/show/$id',
        'updatedAt': at,
      };
      Map<String, dynamic> update(int id, String name) => {
        'clientId': id,
        'mangaClientId': 1,
        'chapterName': name,
        'date': 9,
        'updatedAt': 9,
      };
      await applier.apply({
        'manga': [show()],
        'chapters': [chapter(2, 'Episode 2', 5)],
      });
      await applier.apply({
        'chapters': [
          chapter(3, 'Episode 3', 9),
          chapter(2, 'Episode 2: Home', 9),
        ],
        'updates': [update(4, 'Episode 3'), update(5, 'Episode 2: Home')],
      });
      expect(
        {
          for (final u in isar.updates.where().findAllSync())
            u.chapterName: (u.chapter..loadSync()).value?.clientId,
        },
        {'Episode 3': 3, 'Episode 2: Home': 2},
      );
    },
  );

  test('an update finds its chapter on a later page', () async {
    const applier = SyncEntityApplier();
    final waiting = <String, List<Map<String, dynamic>>>{};
    await applier.apply({
      'manga': [show()],
      'updates': [
        for (final (id, name) in [(4, 'Episode 3'), (5, 'Gone')])
          {
            'clientId': id,
            'mangaClientId': 1,
            'chapterName': name,
            'date': 9,
            'updatedAt': 9,
          },
      ],
      'hasMore': true,
    }, waiting: waiting);
    await applier.apply({
      'chapters': [
        {
          'clientId': 3,
          'mangaClientId': 1,
          'name': 'Episode 3',
          'url': '/show/3',
          'updatedAt': 9,
        },
      ],
    }, waiting: waiting);

    expect(waiting.values.expand((rows) => rows), isEmpty);
    expect(
      {
        for (final u in isar.updates.where().findAllSync())
          u.chapterName: (u.chapter..loadSync()).value?.clientId,
      },
      {'Episode 3': 3, 'Gone': null},
    );
  });

  test('a pulled chapter keeps its list number and extra mark', () async {
    const applier = SyncEntityApplier();
    await applier.apply({
      'manga': [show()],
      'chapters': [
        {
          'clientId': 2,
          'mangaClientId': 1,
          'updatedAt': 1,
          'name': 'Behind the scenes',
          'url': 'ch1',
          'number': 4.0,
          'isExtra': true,
        },
      ],
    });
    final chapter = isar.chapters.where().findFirstSync()!;
    expect(chapter.number, 4.0);
    expect(chapter.isExtra, true);
  });

  test('a pulled category adopts the same-named one made here', () async {
    const applier = SyncEntityApplier();
    isar.writeTxnSync(
      () => isar.categorys.putSync(
        Category(name: 'Reading', forItemType: ItemType.manga)..clientId = 9,
      ),
    );
    await applier.apply({
      'categories': [
        {
          'clientId': 5,
          'updatedAt': 3,
          'name': 'Reading',
          'forItemType': 'MANGA',
        },
      ],
    });
    final all = isar.categorys.where().findAllSync();
    expect(all, hasLength(1));
    expect(all.single.clientId, 5);
  });

  test('a saved word: the newest wins, and a tombstone removes it', () async {
    const applier = SyncEntityApplier();
    Map<String, dynamic> word(int at, String meaning) => {
      'clientId': 7,
      'word': 'walked',
      'lang': 'en',
      'meaning': meaning,
      'sentence': 'She walked home.',
      'bookTitle': 'Book',
      'createdAt': 1,
      'updatedAt': at,
    };
    await applier.apply({
      'words': [
        {...word(5, 'new'), 'dictionary': 'longman', 'note': 'kept'},
      ],
    });
    await applier.apply({
      'words': [word(3, 'old')],
    });
    expect(isar.vocabularyWords.where().findFirstSync()!.meaning, 'new');
    // A host from before the field sends none: the one known stays.
    await applier.apply({
      'words': [word(6, 'newer')],
    });
    expect(isar.vocabularyWords.where().findFirstSync()!.dictionary, 'longman');
    expect(isar.vocabularyWords.where().findFirstSync()!.note, 'kept');
    await applier.apply({
      'tombstones': {
        'words': [7],
      },
    });
    expect(isar.vocabularyWords.countSync(), 0);
  });

  test(
    'a deleted title takes its chapters, history and updates with it',
    () async {
      const applier = SyncEntityApplier();
      await applier.apply({
        'manga': [show()],
        'chapters': [
          {
            'clientId': 2,
            'mangaClientId': 1,
            'updatedAt': 1,
            'name': 'Episode 1',
            'url': '/show/1',
          },
        ],
        'histories': [
          {
            'clientId': 3,
            'mangaClientId': 1,
            'chapterClientId': 2,
            'itemType': 'ANIME',
            'date': 5,
            'updatedAt': 5,
          },
        ],
      });
      expect(isar.historys.countSync(), 1);

      await applier.apply({
        'tombstones': {
          'manga': [1],
        },
      });

      expect(isar.mangas.countSync(), 0);
      expect(isar.chapters.countSync(), 0);
      expect(isar.historys.countSync(), 0);
    },
  );

  test(
    'a download whose files cannot be reached does not stop a delete',
    () async {
      const applier = SyncEntityApplier();
      await applier.apply({
        'manga': [show()],
        'chapters': [
          {
            'clientId': 2,
            'mangaClientId': 1,
            'updatedAt': 1,
            'name': 'Episode 1',
            'url': '/show/1',
          },
        ],
      });
      final chapterId = isar.chapters.where().findFirstSync()!.id!;
      isar.writeTxnSync(
        () => isar.downloads.putSync(
          Download(
            id: chapterId,
            succeeded: 1,
            failed: 0,
            total: 1,
            isDownload: true,
            isStartDownload: true,
          ),
        ),
      );

      await applier.apply({
        'tombstones': {
          'chapters': [2],
        },
      });

      expect(isar.chapters.countSync(), 0);
      expect(isar.downloads.countSync(), 0);
    },
  );

  // The sheet writes 400 ms after a change, and a sync may replace the settings
  // in between.
  test('a reader option changed just before a sync stays', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final options = container.read(bookReaderOptionsProvider.notifier)
      ..set((o) => o.fontSize = 150);

    await const SyncEntityApplier().apply({
      'settings': {
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
        'data': {'lookupOptions': '{"translator":"deepl"}'},
      },
    });
    container.invalidate(settingsRowProvider);
    await container.pump();
    // What the timer does.
    options.persist();
    await settingsRepository.transaction(() {});

    final stored = jsonDecode(settingsRepository.current.bookReaderOptions!);
    expect(stored['fontSize'], 150);
    expect(stored['translator'], 'deepl');
  });

  // Applied again to the list that arrived, it would reach past its end.
  test('a rule removed just before a sync leaves the options usable', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final options = container.read(bookReaderOptionsProvider.notifier)
      ..set(
        (o) => o.speechRules = [
          const SpeechRule(find: 'a'),
          const SpeechRule(find: 'b'),
        ],
      )
      ..persist();
    await settingsRepository.transaction(() {});
    options.set((o) => o.speechRules = [...o.speechRules]..removeAt(1));

    await const SyncEntityApplier().apply({
      'settings': {
        'updatedAt': DateTime.now().millisecondsSinceEpoch + 1000,
        'data': {'lookupOptions': '{"speechRules":[]}'},
      },
    });
    container.invalidate(settingsRowProvider);
    await container.pump();

    final rules = container.read(bookReaderOptionsProvider).speechRules;
    expect([for (final r in rules) r.find], ['a']);
    options.persist();
    await settingsRepository.transaction(() {});
  });

  test('a row whose parent is on a later page waits for it', () async {
    const applier = SyncEntityApplier();
    final waiting = <String, List<Map<String, dynamic>>>{};
    await applier.apply({
      'chapters': [
        {
          'clientId': 2,
          'mangaClientId': 1,
          'updatedAt': 1,
          'name': 'Episode 1',
          'url': '/show/1',
        },
      ],
      'histories': [
        {
          'clientId': 3,
          'mangaClientId': 1,
          'chapterClientId': 2,
          'itemType': 'ANIME',
          'date': 5,
          'updatedAt': 5,
        },
      ],
    }, waiting: waiting);
    expect(isar.chapters.where().findAllSync(), isEmpty);

    await applier.apply({
      'manga': [show()],
    }, waiting: waiting);

    expect(isar.chapters.where().findAllSync(), hasLength(1));
    expect(isar.historys.where().findFirstSync()?.clientId, 3);
    expect(waiting.values.expand((rows) => rows), isEmpty);
  });
}
