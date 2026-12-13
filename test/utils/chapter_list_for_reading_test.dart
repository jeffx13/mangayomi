import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

void main() {
  late Directory directory;
  late Manga manga;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      await Isar.initializeIsarCore(download: true);
    } finally {
      HttpOverrides.global = overrides;
    }
  });

  /// Chapters 1 to 4 of a series, chapter 2 in two copies (scanlators A and
  /// B), chapters 1 and 3 read, and the unread filter on when [unreadOnly];
  /// [rows] in their place when given.
  Future<void> seed(
    void Function(Settings) configure, {
    bool unreadOnly = false,
    List<Chapter>? rows,
  }) async {
    manga = Manga(
      source: 'test',
      author: '',
      artist: '',
      genre: const [],
      imageUrl: '',
      lang: 'en',
      link: '/test',
      name: 'Test',
      status: Status.ongoing,
      description: '',
      sourceId: 1,
    );
    final chapters =
        rows ??
        [
          for (final (name, scanlator, read) in [
            ('Chapter 1', 'A', true),
            ('Chapter 2', 'A', false),
            ('Chapter 2', 'B', false),
            ('Chapter 3', 'B', true),
            ('Chapter 4', 'B', false),
          ])
            Chapter(
              mangaId: 1,
              name: name,
              url: '/$name/$scanlator',
              scanlator: scanlator,
              isRead: read,
            ),
        ];
    await isar.writeTxn(() async {
      final settings = Settings();
      if (unreadOnly) {
        settings.chapterFilterUnreadList = [
          ChapterFilterUnread(mangaId: 1, type: 1),
        ];
      }
      configure(settings);
      await isar.settings.put(settings);
      manga.id = 1;
      await isar.mangas.put(manga);
      for (final c in chapters) {
        await isar.chapters.put(c);
        c.manga.value = manga;
        await c.manga.save();
      }
    });
    manga.chapters.loadSync();
  }

  List<String> names(List<Chapter> list) => [
    for (final c in list) '${c.name}/${c.scanlator}',
  ];

  Chapter chapter(String name, String scanlator) => manga.chapters.firstWhere(
    (c) => c.name == name && c.scanlator == scanlator,
  );

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('chapter_list');
    isar = await Isar.open(
      [
        MangaSchema,
        ChapterSchema,
        SettingsSchema,
        SourceSchema,
        DownloadSchema,
      ],
      directory: directory.path,
      name: 'chapter_list_${directory.path.hashCode}',
    );
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  test('by default one copy per number, the first one', () async {
    await seed((_) {});
    expect(names(manga.getChapterListForReading()), [
      'Chapter 1/A',
      'Chapter 2/A',
      'Chapter 3/B',
      'Chapter 4/B',
    ]);
  });

  test('the copy from the scanlator being read is kept', () async {
    await seed((_) {});
    expect(
      names(manga.getChapterListForReading(current: chapter('Chapter 3', 'B'))),
      ['Chapter 1/A', 'Chapter 2/B', 'Chapter 3/B', 'Chapter 4/B'],
    );
  });

  test('every copy when duplicates are not skipped', () async {
    await seed((s) => s.skipDuplicateChapters = false);
    expect(manga.getChapterListForReading(), hasLength(5));
  });

  test('read chapters are skipped, but not the one being read', () async {
    await seed((s) => s.skipReadChapters = true);
    expect(
      names(manga.getChapterListForReading(current: chapter('Chapter 3', 'B'))),
      ['Chapter 2/B', 'Chapter 3/B', 'Chapter 4/B'],
    );
  });

  test('filtered chapters stay when they are not skipped', () async {
    await seed((_) {}, unreadOnly: true);
    expect(names(manga.getChapterListForReading()), [
      'Chapter 2/A',
      'Chapter 4/B',
    ]);

    final settings = isar.settings.getSync(227)!..skipFilteredChapters = false;
    await isar.writeTxn(() => isar.settings.put(settings));
    expect(manga.getChapterListForReading(), hasLength(4));
  });

  // Resume after finishing a chapter under the Unread filter reopened it.
  test('the chapter being read stays when a filter hides it', () async {
    await seed((_) {}, unreadOnly: true);
    expect(
      names(manga.getChapterListForReading(current: chapter('Chapter 3', 'B'))),
      ['Chapter 2/B', 'Chapter 3/B', 'Chapter 4/B'],
    );
  });

  test('a variety show\'s extras are next in line and unread', () async {
    // Going by the names, 第1期 and 第1期纯享 would be one episode.
    Chapter row(String name, double number, {bool extra = false}) => Chapter(
      mangaId: 1,
      name: name,
      url: '/$name',
      number: number,
      isExtra: extra,
    );
    await seed(
      (_) {},
      rows: [row('第1期', 1), row('第1期纯享', 2, extra: true), row('第2期', 3)],
    );
    expect(names(manga.getChapterListForReading()), ['第1期/', '第1期纯享/', '第2期/']);
    expect(manga.unreadChaptersCount(isar.settings.getSync(227)!), 3);
  });

  test(
    'a chapter\'s copies have its exact number, and none without one',
    () async {
      Chapter row(String name, String scanlator) => Chapter(
        mangaId: 1,
        name: name,
        url: '/$name/$scanlator',
        scanlator: scanlator,
      );
      await seed(
        (_) {},
        rows: [
          row('Chapter 12', 'A'),
          row('Chapter 12', 'B'),
          row('Chapter 12.5', 'A'),
          row('Special', 'A'),
          row('Prologue', 'B'),
        ],
      );
      expect(names(manga.copiesOf(chapter('Chapter 12', 'A'))), [
        'Chapter 12/B',
      ]);
      expect(manga.copiesOf(chapter('Chapter 12.5', 'A')), isEmpty);
      expect(manga.copiesOf(chapter('Special', 'A')), isEmpty);
    },
  );

  test(
    'seasons stay apart when a filter hides their repeated numbers',
    () async {
      Chapter row(String name, bool read) =>
          Chapter(mangaId: 1, name: name, url: '/$name', isRead: read);
      await seed(
        (_) {},
        unreadOnly: true,
        rows: [
          for (final n in ['Episode 1', 'Episode 2', 'Episode 3']) row(n, true),
          for (final n in [
            'Season 2 Episode 1',
            'Season 2 Episode 2',
            'Season 2 Episode 3',
          ])
            row(n, true),
          row('Episode 5', false),
          row('Season 2 Episode 5', false),
          row('Episode 6', false),
          row('Episode 7', false),
        ],
      );
      expect(names(manga.getChapterListForReading()), [
        'Episode 5/',
        'Episode 6/',
        'Episode 7/',
        'Season 2 Episode 5/',
      ]);
    },
  );
}
