import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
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
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/tracker_library_cache.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/services/backup_password_storage.dart';
import 'package:path/path.dart' as p;

class _FakeZipFileEncoder implements ZipFileEncoder {
  _FakeZipFileEncoder({
    this.failOnCreate = false,
    this.failOnAddFile = false,
    this.failOnClose = false,
  });

  final bool failOnCreate;
  final bool failOnAddFile;
  final bool failOnClose;

  var createCalls = 0;
  var addFileCalls = 0;
  var closeCalls = 0;
  String? createdZipPath;
  String? addedFrom;
  Map<String, dynamic>? addedJson;
  var addedExisted = false;

  @override
  void create(String zipPath, {int? level, DateTime? modified}) {
    createCalls++;
    if (failOnCreate) {
      throw const FileSystemException('create failed');
    }
    createdZipPath = zipPath;
    File(zipPath).writeAsBytesSync(const [1, 2, 3]);
  }

  @override
  Future<void> addFile(File file, [String? filename, int? level]) async {
    addFileCalls++;
    addedFrom = file.path;
    addedExisted = file.existsSync();
    addedJson = jsonDecode(file.readAsStringSync());
    if (failOnAddFile) {
      throw const FileSystemException('addFile failed');
    }
  }

  @override
  Future<void> close() async {
    closeCalls++;
    if (failOnClose) {
      throw const FileSystemException('close failed');
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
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
    directory = Directory.systemTemp.createTempSync('backup_zip_cleanup');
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
        SyncPreferenceSchema,
        SourcePreferenceSchema,
        SourcePreferenceStringValueSchema,
        BackupPasswordFallbackSchema,
        TrackerLibraryCacheSchema,
      ],
      directory: directory.path,
      name: 'backup_zip_cleanup_${directory.path.hashCode}',
    );
    await isar.writeTxn(() async {
      await isar.settings.put(Settings());
    });
  });

  tearDown(() async {
    await isar.close(deleteFromDisk: true);
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  });

  List<FileSystemEntity> leftoverDbFiles() =>
      directory.listSync().where((e) => e.path.endsWith('.backup.db')).toList();

  List<FileSystemEntity> leftoverZipFiles() =>
      directory.listSync().where((e) => e.path.endsWith('.backup')).toList();

  test('cleans up plaintext .backup.db (including encrypted backup password) and partial zip when addFile fails', () async {
    await isar.writeTxn(() async {
      await isar.settings.put(Settings()..backupEncryptionEnabled = true);
    });
    await BackupPasswordStorage.savePlaintextFallback('top-secret-password');

    late _FakeZipFileEncoder fakeEncoder;
    await expectLater(
      writeMangayomiBackupZip(
        list: const [0],
        directory: directory.path,
        encrypt: true,
        zipEncoderFactory: ({String? password}) {
          expect(password, 'top-secret-password');
          return fakeEncoder = _FakeZipFileEncoder(failOnAddFile: true);
        },
      ),
      throwsA(
        isA<FileSystemException>().having(
          (e) => e.message,
          'message',
          'addFile failed',
        ),
      ),
    );

    expect(fakeEncoder.createCalls, 1);
    expect(fakeEncoder.addFileCalls, 1);
    expect(fakeEncoder.closeCalls, 1);
    expect(leftoverDbFiles(), isEmpty);
    expect(leftoverZipFiles(), isEmpty);
  });

  test('cleans up .backup.db without calling close when ZipFileEncoder.create fails', () async {
    late _FakeZipFileEncoder fakeEncoder;
    await expectLater(
      writeMangayomiBackupZip(
        list: const [0],
        directory: directory.path,
        encrypt: false,
        zipEncoderFactory: ({String? password}) =>
            fakeEncoder = _FakeZipFileEncoder(failOnCreate: true),
      ),
      throwsA(
        isA<FileSystemException>().having(
          (e) => e.message,
          'message',
          'create failed',
        ),
      ),
    );

    expect(fakeEncoder.createCalls, 1);
    expect(fakeEncoder.closeCalls, 0);
    expect(leftoverDbFiles(), isEmpty);
    expect(leftoverZipFiles(), isEmpty);
  });

  test('cleans up .backup.db and partial zip and avoids double-close when close fails', () async {
    late _FakeZipFileEncoder fakeEncoder;
    await expectLater(
      writeMangayomiBackupZip(
        list: const [0],
        directory: directory.path,
        encrypt: false,
        zipEncoderFactory: ({String? password}) =>
            fakeEncoder = _FakeZipFileEncoder(failOnClose: true),
      ),
      throwsA(
        isA<FileSystemException>().having(
          (e) => e.message,
          'message',
          'close failed',
        ),
      ),
    );

    expect(fakeEncoder.closeCalls, 1);
    expect(leftoverDbFiles(), isEmpty);
    expect(leftoverZipFiles(), isEmpty);
  });

  test(
    'awaits deletion of .backup.db before returning on successful backup',
    () async {
      final zipPath = await writeMangayomiBackupZip(
        list: const [0],
        directory: directory.path,
        encrypt: false,
      );

      expect(File(zipPath).existsSync(), isTrue);
      expect(leftoverDbFiles(), isEmpty);
      expect(leftoverZipFiles().map((e) => e.path), [zipPath]);
    },
  );

  test('the JSON is staged outside the backup folder', () async {
    late _FakeZipFileEncoder fakeEncoder;
    await writeMangayomiBackupZip(
      list: const [0],
      directory: directory.path,
      encrypt: false,
      zipEncoderFactory: ({String? password}) =>
          fakeEncoder = _FakeZipFileEncoder(),
    );

    expect(fakeEncoder.addedExisted, isTrue);
    expect(fakeEncoder.addedFrom, endsWith('.backup.db'));
    expect(p.isWithin(directory.path, fakeEncoder.addedFrom!), isFalse);
    expect(File(fakeEncoder.addedFrom!).existsSync(), isFalse);
  });

  test(
    'a title outside the library goes in for what the backup holds of it',
    () async {
      Manga manga(String name, {required bool favorite}) => Manga(
        source: 'src',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '/$name',
        name: name,
        status: Status.unknown,
        description: '',
        sourceId: 1,
        favorite: favorite,
      );
      final kept = manga('kept', favorite: true);
      final idle = manga('idle', favorite: false);
      final tracked = manga('tracked', favorite: false);
      final read = manga('read', favorite: false);
      final watched = manga('watched', favorite: false);
      await isar.writeTxn(() async {
        await isar.mangas.putAll([kept, idle, tracked, read, watched]);
        await isar.chapters.putAll([
          for (final m in [kept, idle, tracked, read, watched])
            Chapter(mangaId: m.id, name: 'ch ${m.name}', isRead: m == read),
        ]);
        await isar.tracks.put(
          Track(mangaId: tracked.id, syncId: 1, status: TrackStatus.reading),
        );
        await isar.historys.put(
          History(
            chapterId: 1,
            mangaId: watched.id,
            itemType: ItemType.manga,
            date: '1',
          ),
        );
      });

      Future<Map<String, dynamic>> export(List<int> list) async {
        late _FakeZipFileEncoder fakeEncoder;
        await writeMangayomiBackupZip(
          list: list,
          directory: directory.path,
          encrypt: false,
          zipEncoderFactory: ({String? password}) =>
              fakeEncoder = _FakeZipFileEncoder(),
        );
        return fakeEncoder.addedJson!;
      }

      List<dynamic> column(
        Map<String, dynamic> json,
        String key,
        String field,
      ) => [for (final row in json[key] as List) (row as Map)[field]];

      final all = await export(const [0, 2, 3, 4]);
      expect(
        column(all, 'manga', 'name'),
        unorderedEquals(['kept', 'tracked', 'read', 'watched']),
      );
      expect(
        column(all, 'chapters', 'name'),
        unorderedEquals(['ch kept', 'ch tracked', 'ch read', 'ch watched']),
      );
      expect(column(all, 'tracks', 'mangaId'), [tracked.id]);

      final libraryOnly = await export(const [0]);
      expect(column(libraryOnly, 'manga', 'name'), ['kept']);
    },
  );

  test(
    'a cover the scan makes again stays out, a chosen one goes in',
    () async {
      Manga title(String name, {String? coverStamp}) => Manga(
        source: 'local',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: '',
        link: 'Books/$name',
        name: name,
        status: Status.unknown,
        description: '',
        sourceId: null,
        favorite: true,
        customCoverImage: const [1, 2, 3],
        coverStamp: coverStamp,
      );
      await isar.writeTxn(
        () => isar.mangas.putAll([
          title('scanned', coverStamp: 'epub:Books/scanned/1.epub:5:6'),
          title('chosen'),
        ]),
      );

      late _FakeZipFileEncoder fakeEncoder;
      await writeMangayomiBackupZip(
        list: const [0],
        directory: directory.path,
        encrypt: false,
        zipEncoderFactory: ({String? password}) =>
            fakeEncoder = _FakeZipFileEncoder(),
      );

      final rows = {
        for (final m in fakeEncoder.addedJson!['manga'] as List) m['name']: m,
      };
      expect(rows['chosen']['customCoverImage'], [1, 2, 3]);
      // Its stamp too: a scan takes a title with one for having its cover.
      expect(rows['scanned']['customCoverImage'], isNull);
      expect(rows['scanned']['coverStamp'], isNull);
    },
  );

  test(
    'session cookies are in the backup only with the sensitive settings',
    () async {
      await isar.writeTxn(() async {
        await isar.settings.put(
          Settings()
            ..cookiesList = [MCookie(host: 'example.com', cookie: 'a=b')],
        );
      });

      Future<List<dynamic>> cookies(List<int> list) async {
        late _FakeZipFileEncoder fakeEncoder;
        await writeMangayomiBackupZip(
          list: list,
          directory: directory.path,
          encrypt: false,
          zipEncoderFactory: ({String? password}) =>
              fakeEncoder = _FakeZipFileEncoder(),
        );
        return (fakeEncoder.addedJson!['settings'] as List)
            .single['cookiesList'];
      }

      expect(await cookies(const [6]), isEmpty);
      expect(await cookies(const [6, 8]), hasLength(1));
    },
  );

  test('a scheduled run keeps the newest five and one a day for a week, touches no other backup, and clears leftovers', () {
    String auto(String day, String hour) =>
        'mangayomi_auto_2026-12-${day}_${hour}_00_00.000.backup';
    final names = [
      auto('01', '10'),
      auto('10', '06'),
      auto('10', '12'),
      auto('10', '18'),
      auto('11', '06'),
      auto('11', '12'),
      auto('11', '18'),
      auto('12', '06'),
      auto('12', '12'),
      'mangayomi_2026-11-01_10_00_00.000.backup',
      'mangayomi_auto_2026-12-01_10_00_00.000.backup.db',
      'mangayomi_auto_2026-12-12_18_00_00.000.backup.tmp',
      'notes.txt',
    ];
    expect(autoBackupsToPrune(names), [
      auto('01', '10'),
      auto('10', '06'),
      auto('10', '12'),
      'mangayomi_auto_2026-12-01_10_00_00.000.backup.db',
      'mangayomi_auto_2026-12-12_18_00_00.000.backup.tmp',
    ]);
    expect(autoBackupsToPrune(names.take(5)), isEmpty);
  });

  test('a backup is complete under its name or absent', () async {
    final fake = _FakeZipFileEncoder(failOnClose: true);
    await expectLater(
      writeMangayomiBackupZip(
        list: const [0],
        directory: directory.path,
        encrypt: false,
        zipEncoderFactory: ({String? password}) => fake,
      ),
      throwsA(anything),
    );
    List<String> backupFiles() => [
      for (final e in directory.listSync())
        if (p.basename(e.path).startsWith('mangayomi_')) e.path,
    ];
    expect(backupFiles(), isEmpty);
    late _FakeZipFileEncoder ok;
    final zipPath = await writeMangayomiBackupZip(
      list: const [0],
      directory: directory.path,
      encrypt: false,
      zipEncoderFactory: ({String? password}) => ok = _FakeZipFileEncoder(),
    );
    expect(ok.createdZipPath, '$zipPath.tmp');
    expect(backupFiles(), [zipPath]);
  });
}
