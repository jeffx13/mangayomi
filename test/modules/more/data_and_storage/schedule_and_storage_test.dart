// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/eval/model/source_preference.dart';
import 'package:mangayomi/models/backup_password_fallback.dart';
import 'package:mangayomi/models/category.dart';
import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/models/vocabulary_word.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/pre_import_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/storage_usage.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;

  @override
  Future<String?> getApplicationCachePath() async => p.join(path, 'cache');
}

void main() {
  late Directory directory;
  late ProviderContainer container;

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

  Future<void> save(Settings settings) =>
      isar.writeTxn(() => isar.settings.put(settings));

  setUp(() async {
    directory = Directory.systemTemp.createTempSync('schedule_and_storage');
    final paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(directory.path);
    addTearDown(() => PathProviderPlatform.instance = paths);
    isar = await Isar.open(
      [
        MangaSchema,
        ChangedPartSchema,
        ChapterSchema,
        CategorySchema,
        CustomButtonSchema,
        UpdateSchema,
        HistorySchema,
        DownloadSchema,
        SourceSchema,
        SettingsSchema,
        TrackPreferenceSchema,
        TrackSchema,
        SourcePreferenceSchema,
        SourcePreferenceStringValueSchema,
        BackupPasswordFallbackSchema,
        VocabularyWordSchema,
      ],
      directory: directory.path,
      name: 'schedule_and_storage',
    );
    await save(Settings());
    container = ProviderContainer();
  });

  tearDown(() async {
    container.dispose();
    await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  test('a due backup is made and dated; a failed one waits an hour', () async {
    final folder = p.join(directory.path, 'backups');
    Settings due() => Settings()
      ..backupFrequency = 3
      ..autoBackupLocation = folder
      ..startDatebackup = 1;
    int made() =>
        Directory(folder)
            .listSync()
            .where((f) => f.path.endsWith('.backup'))
            .length;
    Future<void> check() async {
      await container.read(checkAndBackupProvider.future);
      // The next date is written through the queue.
      await settingsRepository.update((_) {});
    }

    await save(due());
    // As the settings page does.
    container.listen(lastBackupProvider, (_, _) {});
    expect(await container.read(lastBackupProvider.future), isNull);

    final before = DateTime.now();
    await check();
    expect(made(), 1);
    expect(
      settingsRepository.current.startDatebackup,
      greaterThan(before.add(const Duration(hours: 23)).millisecondsSinceEpoch),
    );
    final last = await container.read(lastBackupProvider.future);
    expect(
      last!.difference(before).abs(),
      lessThan(const Duration(minutes: 1)),
    );

    // Encrypted, with no password saved: it can't be written.
    await save(due()..backupEncryptionEnabled = true);
    await check();
    expect(settingsRepository.current.startDatebackup, 1);
    await save(due());
    await check();
    expect(made(), 1);
  });

  test('clearing the cache takes the covers, clearing it at launch leaves '
      'them', () async {
    File cached(String folder) =>
        File(p.join(directory.path, 'cache', folder, 'picture'))
          ..createSync(recursive: true)
          ..writeAsStringSync('12345');
    final cover = cached('cacheimagecover');
    final page = cached('cacheimagemanga');
    final size = container.listen(
      totalChapterCacheSizeStateProvider,
      (_, _) {},
    );
    Future<void> clear({required bool atLaunch}) => IOOverrides.runZoned(
      () => container
          .read(totalChapterCacheSizeStateProvider.notifier)
          .clearCache(atLaunch: atLaunch),
      getSystemTempDirectory: () => directory,
    );

    await clear(atLaunch: true);
    expect(page.existsSync(), isFalse);
    expect(cover.existsSync(), isTrue);
    await clear(atLaunch: false);
    expect(cover.existsSync(), isFalse);
    expect(size.read(), '0 B');
  });

  test('deleting every download takes leftovers only where the folder is the '
      "app's own", () async {
    File leftover(String root) =>
        File(p.join(root, 'Mangayomi', 'downloads', 'Manga', 'Gone', '1.cbz'))
          ..createSync(recursive: true);
    final chosen = p.join(directory.path, 'chosen');
    final own = leftover(directory.path);
    final theirs = leftover(chosen);

    await save(Settings()..downloadLocation = chosen);
    await deleteAllDownloads();
    await save(Settings());
    await deleteAllDownloads();

    expect(theirs.existsSync(), isTrue);
    expect(own.existsSync(), isFalse);
  });

  test("a safety copy is found after the app's folder moved", () async {
    final copy = File(
      p.join(directory.path, 'Mangayomi', 'pre_import_backup', 'a.backup'),
    )..createSync(recursive: true);
    await writeLastLibrarySnapshot(
      LibrarySafetySnapshot(
        backupPath: '/var/mobile/Old/pre_import_backup/a.backup',
        createdAt: 1,
        description: 'before',
      ),
    );

    final found = await container.read(lastLibrarySnapshotProvider.future);
    expect(p.equals(found.single.backupPath, copy.path), isTrue);
  });
}
