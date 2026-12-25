import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/library/providers/add_torrent.dart';
import 'package:path/path.dart' as p;

import '../../support/test_db.dart';
import '../../support/test_paths.dart';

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

  setUp(() async {
    root = useTestFolders();
    db = await openTestDb();
  });

  test("a torrent file is kept, not the picker's copy of it", () async {
    final picked = File(p.join(root.path, 'tmp', 'Show.torrent'))
      ..createSync(recursive: true)
      ..writeAsBytesSync([0, 1, 2]);
    FilePickerPlatform.instance = _Picker([picked.path]);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(
      addTorrentFromUrlOrFromFileProvider(null, init: true).future,
    );
    // The system empties the folder the picker left it in.
    if (picked.existsSync()) picked.deleteSync();

    final chapter = db.chapters.where().findFirstSync()!;
    expect(File(chapter.archivePath!).readAsBytesSync(), [0, 1, 2]);
  });
}
