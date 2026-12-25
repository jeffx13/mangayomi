// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/pre_import_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/storage_usage.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../../support/test_db.dart';
import '../../../support/test_paths.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;

  @override
  Future<String?> getApplicationDocumentsPath() async => path;

  @override
  Future<String?> getApplicationCachePath() async => p.join(path, 'cache');

  @override
  Future<String?> getApplicationSupportPath() async => p.join(path, 'support');
}

void main() {
  late Directory directory;
  late ProviderContainer container;

  Future<void> save(Settings settings) =>
      isar.writeTxn(() => isar.settings.put(settings));

  setUp(() async {
    directory = testFolder();
    final paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(directory.path);
    addTearDown(() => PathProviderPlatform.instance = paths);
    await openTestDb();
    await save(Settings());
    container = ProviderContainer();
    addTearDown(container.dispose);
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
      last!.written.difference(before).abs(),
      lessThan(const Duration(minutes: 1)),
    );
    expect(last.size, File(last.path).lengthSync());

    // Encrypted, with no password saved: it can't be written.
    await save(due()..backupEncryptionEnabled = true);
    await check();
    expect(settingsRepository.current.startDatebackup, 1);
    await save(due());
    await check();
    expect(made(), 1);
  });

  test('clearing the cache takes pages and covers', () async {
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

    await IOOverrides.runZoned(
      () => container
          .read(totalChapterCacheSizeStateProvider.notifier)
          .clearCache(),
      getSystemTempDirectory: () => directory,
    );
    expect(page.existsSync(), isFalse);
    expect(cover.existsSync(), isFalse);
    expect(size.read(), '0 B');
  });

  test('deleting every download takes leftovers only where the folder is the '
      "app's own", () async {
    File leftover(String root) =>
        File(p.join(root, 'Tabiyomi', 'downloads', 'Manga', 'Gone', '1.cbz'))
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
      p.join(directory.path, 'support', 'pre_import_backup', 'a.backup'),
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

  test('safety copies go to the app\'s own folder; those left among the files '
      'are still found and cleaned up', () async {
    // As an older build left one.
    final shared = p.join(directory.path, 'Tabiyomi', 'pre_import_backup');
    final old = File(p.join(shared, 'old.backup'))..createSync(recursive: true);
    final list = File(p.join(shared, 'last_library_snapshot.json'))
      ..writeAsStringSync(
        jsonEncode([
          {'backupPath': old.path, 'createdAt': 1, 'description': 'before'},
        ]),
      );
    final found = await container.read(lastLibrarySnapshotProvider.future);
    expect(p.equals(found.single.backupPath, old.path), isTrue);

    Future<String> copy(int at) async {
      final path = await createLibrarySafetyBackup();
      await writeLastLibrarySnapshot(
        LibrarySafetySnapshot(
          backupPath: path,
          createdAt: at,
          description: '$at',
        ),
      );
      return path;
    }

    final first = await copy(2);
    expect(p.isWithin(p.join(directory.path, 'support'), first), isTrue);
    expect(old.existsSync(), isTrue);

    // Three newer ones: the old one goes, and its list with it.
    await removeLibrarySnapshot(first);
    for (var at = 3; at <= 5; at++) {
      await copy(at);
    }
    expect(old.existsSync(), isFalse);
    expect(list.existsSync(), isFalse);
    container.invalidate(lastLibrarySnapshotProvider);
    final kept = await container.read(lastLibrarySnapshotProvider.future);
    expect([for (final s in kept) s.createdAt], [5, 4, 3]);
  });
}
