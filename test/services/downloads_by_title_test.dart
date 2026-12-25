// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/services/downloaded_chapter.dart';
import 'package:mangayomi/services/downloads_by_title.dart';
import 'package:path/path.dart' as p;

import '../support/test_db.dart';
import '../support/test_paths.dart';

Manga _manga(int id, String name, {bool local = false}) => Manga(
  source: 'test',
  author: '',
  artist: '',
  genre: const [],
  imageUrl: '',
  lang: 'en',
  link: '/$name',
  name: name,
  status: Status.ongoing,
  description: '',
  sourceId: 1,
  isLocalArchive: local,
)..id = id;

Download _record(int id, {bool done = true}) => Download(
  id: id,
  succeeded: done ? 100 : 40,
  failed: 0,
  total: 100,
  isDownload: done,
  isStartDownload: true,
);

void main() {
  late Directory directory;

  setUp(() => directory = useTestFolders());

  File write(String path, int bytes) => File(p.join(directory.path, path))
    ..createSync(recursive: true)
    ..writeAsBytesSync(List.filled(bytes, 0));

  test('sizes are the files a download names, each counted once', () {
    write('title/One.cbz', 10);
    write('title/Two/001.jpg', 3);
    write('title/Two/002.jpg', 4);
    write('title/Three.mp4', 100);
    write('title/Three_subtitles/en.srt', 5);
    write('title/.tmp_hls_3_0123456789abcdef/seg0.ts', 20);
    // Another chapter's segments, a cover and a file of no download.
    write('title/.tmp_hls_33_0123456789abcdef/seg0.ts', 999);
    write('title/cover.jpg', 999);
    write('title/One.txt', 999);

    DownloadNames names(int id, List<String> files, List<String> folders) =>
        (files: files, folders: folders, segments: segmentFolderPrefix(id));
    final found = findDownloadFiles([
      (
        folders: [
          p.join(directory.path, 'title'),
          p.join(directory.path, 'no'),
        ],
        chapters: {
          1: names(1, ['One.cbz'], ['One']),
          2: names(2, ['Two.cbz'], ['Two']),
          3: names(3, ['Three.mp4'], ['Three_subtitles']),
          4: names(4, ['One.cbz'], ['Four']),
        },
      ),
    ]);

    expect(downloadBytes([found[1]!]), 10);
    expect(downloadBytes([found[2]!]), 7);
    expect(downloadBytes([found[3]!]), 125);
    // A file two chapters name is there once.
    expect(downloadBytes(found.values), 10 + 7 + 125);
  });

  test('what is read goes, but for bookmarked and reread chapters', () {
    Chapter chapter({bool read = true, bool kept = false, String page = '1'}) =>
        Chapter(
          mangaId: 1,
          name: 'One',
          isRead: read,
          isBookmarked: kept,
          lastPageRead: page,
        )..manga.value = _manga(1, 'Work');

    expect(isDoneWith(chapter()), isTrue);
    expect(isDoneWith(chapter(read: false)), isFalse);
    expect(isDoneWith(chapter(kept: true)), isFalse);
    expect(isDoneWith(chapter(page: '7')), isFalse);
  });

  group('in the library', () {
    late List<Chapter> chapters;

    setUp(() async {
      await openTestDb();
      final work = _manga(1, 'Work');
      final own = _manga(2, 'Own', local: true);
      chapters = [
        for (var i = 1; i <= 5; i++)
          Chapter(id: i, mangaId: i == 5 ? 2 : 1, name: 'Chapter $i')
            ..manga.value = i == 5 ? own : work,
      ];
      await isar.writeTxn(() async {
        await isar.settings.put(Settings());
        await isar.mangas.putAll([work, own]);
        await isar.chapters.putAll(chapters);
        for (final chapter in chapters) {
          await chapter.manga.save();
        }
        await isar.downloads.putAll([
          _record(1),
          _record(2),
          _record(3, done: false),
          _record(4),
          _record(5),
        ]);
      });
    });

    List<int> listed({Set<int> open = const {}}) => [
      for (final title in downloadedTitles(open: open))
        for (final chapter in title.chapters) chapter.id!,
    ];

    test('what runs, is open or is a local title may not be deleted', () {
      expect(listed(), [1, 2, 4]);
      expect(listed(open: {2}), [1, 4]);
      scheduleDownload(4);
      addTearDown(() => unscheduleDownload(4));
      expect(listed(), [1, 2]);
    });

    Future<File> archive(Chapter chapter) async => File(
      p.join(
        (await StorageProvider().getMangaMainDirectory(chapter))!.path,
        '${chapter.name}.cbz',
      ),
    )..createSync(recursive: true);

    test('records go at once and files only when not undone', () async {
      final one = await archive(chapters[0]);
      final two = await archive(chapters[1]);

      final undone = await DownloadRemoval.begin([chapters[0], chapters[1]]);
      expect(undone.count, 2);
      expect(listed(), [4]);
      expect(one.existsSync(), isTrue);
      await undone.undo();
      await undone.commit();
      expect(listed(), [1, 2, 4]);
      expect(one.existsSync(), isTrue);

      final removal = await DownloadRemoval.begin([chapters[0], chapters[1]]);
      // Queued again before the files went: they are the new download's.
      await isar.writeTxn(() => isar.downloads.put(_record(2, done: false)));
      await removal.commit();
      expect(one.existsSync(), isFalse);
      expect(two.existsSync(), isTrue);
      expect(listed(), [4]);
    });

    test('files whose Undo the app did not outlive go at its start', () async {
      final one = await archive(chapters[0]);
      final two = await archive(chapters[1]);
      final four = await archive(chapters[3]);
      final waiting = File(p.join(directory.path, 'pending_removals.json'));
      await DownloadRemoval.resume(waiting);
      expect(waiting.existsSync(), isFalse);

      await DownloadRemoval.begin([chapters[0], chapters[1]]);
      final undone = await DownloadRemoval.begin([chapters[3]]);
      await undone.undo();
      final kept = waiting.readAsStringSync();
      // The app ends here, and the second is queued again as it starts.
      await isar.writeTxn(() => isar.downloads.put(_record(2, done: false)));
      final next = File(p.join(directory.path, 'next.json'))
        ..writeAsStringSync(kept);
      await DownloadRemoval.resume(next);
      expect(one.existsSync(), isFalse);
      expect(two.existsSync(), isTrue);
      expect(four.existsSync(), isTrue);
    });

    test("another group's chapter of the same name keeps its file", () async {
      final file = await archive(chapters[0]);
      final removal = await DownloadRemoval.begin([chapters[0]]);
      // Downloaded since, under the name that had become free.
      isar.writeTxnSync(() {
        isar.chapters.putSync(
          Chapter(id: 9, mangaId: 1, name: 'Chapter 1', scanlator: 'Other')
            ..manga.value = chapters[0].manga.value,
        );
        isar.downloads.putSync(_record(9)..namedById = false);
      });
      await removal.commit();
      expect(file.existsSync(), isTrue);
    });
  });
}
