// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final String root;
  @override
  Future<String?> getApplicationDocumentsPath() async => p.join(root, 'docs');
  @override
  Future<String?> getTemporaryPath() async => p.join(root, 'tmp');
  @override
  Future<String?> getApplicationSupportPath() async => p.join(root, 'support');
  @override
  Future<String?> getApplicationCachePath() async => p.join(root, 'cache');
}

/// A picked file on disk; the import reads only its path.
final class _File extends PlatformFile {
  _File(this.at);
  final String at;
  @override
  String get name => p.basename(at);
  @override
  Uri get uri => Uri.file(at);
  @override
  int? lengthSync() => File(at).lengthSync();
  @override
  Future<int> length() => File(at).length();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Picks [paths], as the picker hands over its copies.
class _Picker extends FilePickerPlatform {
  _Picker(this.paths);
  final List<String> paths;

  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => [for (final path in paths) _File(path)];
}

void main() {
  late Directory root;
  late Isar db;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
  });

  setUp(() async {
    root = Directory.systemTemp.createTempSync('archive-import-');
    PathProviderPlatform.instance = _Paths(root.path);
    final dbDir = Directory(p.join(root.path, 'db'))..createSync();
    db = await StorageProvider().initDB(dbDir.path);
    app.isar = db;
  });

  tearDown(() async {
    await db.close(deleteFromDisk: true);
    root.deleteSync(recursive: true);
  });

  test('a new anime title keeps its videos under its own id', () async {
    final picked = [
      for (final name in ['Episode 1.mp4', 'Episode 2.mp4'])
        File(p.join(root.path, 'tmp', name))
          ..createSync(recursive: true)
          ..writeAsBytesSync([0, 1, 2]),
    ];
    FilePickerPlatform.instance = _Picker([for (final f in picked) f.path]);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(
      importArchivesFromFileProvider(null, itemType: ItemType.anime).future,
    );

    final manga = db.mangas.filter().sourceEqualTo('archive').findAllSync();
    expect(manga, hasLength(1));
    final id = manga.single.id!;
    expect(id, isNot(Isar.autoIncrement));
    final chapters = db.chapters.filter().mangaIdEqualTo(id).findAllSync();
    expect(chapters, hasLength(2));
    for (final chapter in chapters) {
      expect(p.split(p.dirname(chapter.archivePath!)).last, '$id');
      expect(File(chapter.archivePath!).existsSync(), isTrue);
    }
  });
}
