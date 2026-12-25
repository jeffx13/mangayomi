import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/backup.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/services/backup_password_storage.dart';
import 'package:path/path.dart' as p;

import '../../../support/test_db.dart';
import '../../../support/test_paths.dart';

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
  Map<String, dynamic>? addedJson;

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
  void addArchiveFile(ArchiveFile file) {
    addFileCalls++;
    addedJson = jsonDecode(utf8.decode(file.content));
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

  setUp(() async {
    directory = testFolder();
    await openTestDb();
    await isar.writeTxn(() async {
      await isar.settings.put(Settings());
    });
  });

  List<FileSystemEntity> leftoverDbFiles() =>
      directory.listSync().where((e) => e.path.endsWith('.backup.db')).toList();

  List<FileSystemEntity> leftoverZipFiles() =>
      directory.listSync().where((e) => e.path.endsWith('.backup')).toList();

  test('leaves no partial zip when the JSON cannot be added', () async {
    await isar.writeTxn(() async {
      await isar.settings.put(Settings()..backupEncryptionEnabled = true);
    });
    await BackupPasswordStorage.savePlaintextFallback('top-secret-password');

    late _FakeZipFileEncoder fakeEncoder;
    await expectLater(
      writeMangayomiBackupZip(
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

  test('does not close a zip that could not be created', () async {
    late _FakeZipFileEncoder fakeEncoder;
    await expectLater(
      writeMangayomiBackupZip(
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

  test('removes the partial zip and closes once when closing fails', () async {
    late _FakeZipFileEncoder fakeEncoder;
    await expectLater(
      writeMangayomiBackupZip(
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

  test('the JSON is on disk only inside the zip', () async {
    final zipPath = await writeMangayomiBackupZip(
      directory: directory.path,
      encrypt: false,
    );

    expect(File(zipPath).existsSync(), isTrue);
    expect(leftoverDbFiles(), isEmpty);
    expect(leftoverZipFiles().map((e) => e.path), [zipPath]);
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

      Future<Map<String, dynamic>> export() async {
        late _FakeZipFileEncoder fakeEncoder;
        await writeMangayomiBackupZip(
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

      final all = await export();
      expect(
        column(all, 'manga', 'name'),
        unorderedEquals(['kept', 'tracked', 'read', 'watched']),
      );
      expect(
        column(all, 'chapters', 'name'),
        unorderedEquals(['ch kept', 'ch tracked', 'ch read', 'ch watched']),
      );
      expect(column(all, 'tracks', 'mangaId'), [tracked.id]);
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

  test('a scheduled run keeps the newest five and one a day for a week, touches no other backup, and clears leftovers', () {
    String auto(String day, String hour) =>
        'tabiyomi_auto_2026-12-${day}_${hour}_00_00.000.backup';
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
      'tabiyomi_2026-11-01_10_00_00.000.backup',
      'tabiyomi_auto_2026-12-01_10_00_00.000.backup.db',
      'tabiyomi_auto_2026-12-12_18_00_00.000.backup.tmp',
      'notes.txt',
    ];
    expect(autoBackupsToPrune(names), [
      auto('01', '10'),
      auto('10', '06'),
      auto('10', '12'),
      'tabiyomi_auto_2026-12-01_10_00_00.000.backup.db',
      'tabiyomi_auto_2026-12-12_18_00_00.000.backup.tmp',
    ]);
    expect(autoBackupsToPrune(names.take(5)), isEmpty);
  });

  test(
    "Mangayomi's scheduled backups count with the app's own by their time",
    () {
      String name(String app, String day) =>
          '${app}_auto_2026-12-${day}_10_00_00.000.backup';
      final names = [
        name('tabiyomi', '01'),
        name('mangayomi', '02'),
        name('tabiyomi', '03'),
        name('mangayomi', '04'),
      ];
      expect(autoBackupsToPrune(names, keep: 2, days: 1), [
        name('tabiyomi', '01'),
        name('mangayomi', '02'),
      ]);
      expect(autoBackupsToPrune(['mangayomi_2026-12-01.backup.tmp']), [
        'mangayomi_2026-12-01.backup.tmp',
      ]);
    },
  );

  test('a backup is complete under its name or absent', () async {
    final fake = _FakeZipFileEncoder(failOnClose: true);
    await expectLater(
      writeMangayomiBackupZip(
        directory: directory.path,
        encrypt: false,
        zipEncoderFactory: ({String? password}) => fake,
      ),
      throwsA(anything),
    );
    List<String> backupFiles() => [
      for (final e in directory.listSync())
        if (p.basename(e.path).startsWith('tabiyomi_')) e.path,
    ];
    expect(backupFiles(), isEmpty);
    late _FakeZipFileEncoder ok;
    final zipPath = await writeMangayomiBackupZip(
      directory: directory.path,
      encrypt: false,
      zipEncoderFactory: ({String? password}) => ok = _FakeZipFileEncoder(),
    );
    expect(ok.createdZipPath, '$zipPath.tmp');
    expect(backupFiles(), [zipPath]);
  });
}
