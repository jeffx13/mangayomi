import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/providers/sync_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/sync/sync_change_collector.dart';

class _NoChanges extends Synching {
  @override
  List<ChangedPart> getChangedParts(List<ActionType> actionTypes) => const [];
}

void main() {
  late Directory directory;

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

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('local_titles_upload');
    isar = await Isar.open(
      [
        MangaSchema,
        ChapterSchema,
        CategorySchema,
        HistorySchema,
        TrackSchema,
        UpdateSchema,
        VocabularyWordSchema,
        SettingsSchema,
        ChangedPartSchema,
        SyncPreferenceSchema,
      ],
      directory: directory.path,
      name: 'local_titles_upload_${directory.path.hashCode}',
    );
    isar.writeTxnSync(() => isar.settings.putSync(Settings()));
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  Manga book(int clientId, {required bool favorite, int updatedAt = 0}) =>
      Manga(
          source: 'local',
          author: '',
          artist: '',
          genre: [],
          imageUrl: '',
          lang: '',
          link: 'Books/Book $clientId',
          name: 'Book $clientId',
          status: Status.unknown,
          description: '',
          sourceId: null,
          isLocalArchive: true,
          itemType: ItemType.novel,
          favorite: favorite,
        )
        ..clientId = clientId
        ..updatedAt = updatedAt;

  void addChapter(Manga manga, int clientId) => isar.writeTxnSync(
    () => isar.chapters.putSync(
      Chapter(
        mangaId: manga.id,
        name: 'Vol 1',
        archivePath: '${manga.link}/Vol 1.epub',
        updatedAt: 10,
      )..clientId = clientId,
    ),
  );

  // The scan stamps what it makes in a library title, and an upload since
  // then must carry it, with the file's path for the device without it.
  test('a library book goes up with its chapters and their paths', () {
    final inLibrary = book(1, favorite: true, updatedAt: 10);
    final outside = book(2, favorite: false);
    isar.writeTxnSync(() {
      isar.mangas.putAllSync([inLibrary, outside]);
    });
    addChapter(inLibrary, 11);
    addChapter(outside, 12);

    final changed = ChangedRows.collect(SyncPreference(since: 0), _NoChanges());

    expect([for (final m in changed.manga) m['clientId']], [1]);
    expect(changed.chapters.single['clientId'], 11);
    expect(changed.chapters.single['archivePath'], 'Books/Book 1/Vol 1.epub');
  });

  test('a title taken out of the library is sent once, without its rows', () {
    final removed = book(3, favorite: false, updatedAt: 20);
    isar.writeTxnSync(() => isar.mangas.putSync(removed));
    addChapter(removed, 13);

    final changed = ChangedRows.collect(SyncPreference(since: 0), _NoChanges());

    expect(changed.manga.single['favorite'], isFalse);
    expect(changed.chapters, isEmpty);
  });

  // A fresh install's defaults carry today's date, and replaced the settings
  // of every other device.
  test('settings go up only once the library holds something', () {
    isar.writeTxnSync(
      () => isar.settings.putSync(isar.settings.getSync(227)!..updatedAt = 50),
    );
    ChangedRows collect() =>
        ChangedRows.collect(SyncPreference(since: 0), _NoChanges());
    expect(collect().settings, isNull);

    isar.writeTxnSync(() => isar.mangas.putSync(book(5, favorite: true)));
    expect(collect().settings!['updatedAt'], 50);
  });

  test('"Upload only" sends an unread chapter as marked unread', () {
    final title = book(6, favorite: true, updatedAt: 10);
    isar.writeTxnSync(() => isar.mangas.putSync(title));
    addChapter(title, 16);

    final usual = ChangedRows.collect(SyncPreference(since: 0), _NoChanges());
    expect(usual.chapters.single['lastPageRead'], '');
    final forced = ChangedRows.collectAll(forcedUpdatedAt: 99);
    expect(forced.chapters.single['lastPageRead'], '1');
  });

  test(
    'joining the library stamps the chapters the scan left at zero',
    () async {
      final scanned = book(4, favorite: false);
      isar.writeTxnSync(() => isar.mangas.putSync(scanned));
      isar.writeTxnSync(
        () => isar.chapters.putSync(
          Chapter(mangaId: scanned.id, name: 'Vol 1', archivePath: 'Books/b')
            ..clientId = 14,
        ),
      );

      await mangaRepository.save(scanned..favorite = true);

      final changed = ChangedRows.collect(
        SyncPreference(since: 1),
        _NoChanges(),
      );
      expect(changed.manga, hasLength(1));
      expect(changed.chapters.single['clientId'], 14);
    },
  );
}
