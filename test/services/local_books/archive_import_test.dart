// ignore_for_file: depend_on_referenced_packages

import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/library_dialogs.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'local_scan_flow_test.dart' show writeEpub;

import '../../support/test_app.dart';
import '../../support/pump_until.dart';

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
  TestWidgetsFlutterBinding.ensureInitialized();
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

  test('an import that fails leaves no empty title', () async {
    final there = File(p.join(root.path, 'tmp', 'Episode 1.mp4'))
      ..createSync(recursive: true)
      ..writeAsBytesSync([0, 1, 2]);
    final gone = p.join(root.path, 'tmp', 'Episode 2.mp4');
    // As in the app, which asks nothing again by itself.
    final container = ProviderContainer(retry: (_, _) => null);
    addTearDown(container.dispose);
    Future<int> titlesAfter(List<String> picked) async {
      FilePickerPlatform.instance = _Picker(picked);
      await expectLater(
        container.read(
          importArchivesFromFileProvider(null, itemType: ItemType.anime).future,
        ),
        throwsA(isA<FileSystemException>()),
      );
      container.invalidate(importArchivesFromFileProvider);
      return db.mangas.countSync();
    }

    expect(await titlesAfter([gone]), 0);
    // The last picked is read first, and stays.
    expect(await titlesAfter([gone, there.path]), 1);
    expect(db.chapters.countSync(), 1);
  });

  testWidgets('Import opens one book at once, and offers to open a single '
      'title of another kind', (tester) async {
    final epub = writeEpub(p.join(root.path, 'tmp', 'Voyage.epub'), 'Voyage');
    final video = File(p.join(root.path, 'tmp', 'Film.mp4'))
      ..createSync(recursive: true)
      ..writeAsBytesSync([0, 1, 2]);
    final opened = <Object?>[];
    final router = GoRouter(
      navigatorKey: navigatorKey,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        for (final path in ['/novelReaderView', '/animePlayerView'])
          GoRoute(
            path: path,
            builder: (_, state) {
              opened.add((path, state.extra));
              return const SizedBox();
            },
          ),
      ],
    );
    late WidgetRef ref;
    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (_, widgetRef, _) {
            ref = widgetRef;
            return testRouterApp(router);
          },
        ),
      ),
    );

    Future<void> import(
      File file,
      ItemType itemType,
      bool Function() done,
    ) async {
      FilePickerPlatform.instance = _Picker([file.path]);
      await tester.runAsync(() async {
        unawaited(
          showImportLocalDialog(navigatorKey.currentContext!, ref, itemType),
        );
      });
      await pumpUntil(tester, done, what: '${p.basename(file.path)} imported');
      await tester.pumpAndSettle();
    }

    await import(epub, ItemType.novel, () => opened.isNotEmpty);
    final book = db.chapters.where().findFirstSync()!;
    expect(opened, [('/novelReaderView', book.id)]);
    router.pop();
    await tester.pumpAndSettle();

    final added = find.text('Added to the library');
    await import(video, ItemType.anime, () => added.evaluate().isNotEmpty);
    expect(opened, hasLength(1));
    expect(added, findsOne);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect('${opened.last}', contains('/animePlayerView'));
    await tester.pumpAndSettle(const Duration(seconds: 11));
    // Told to close in real time, "Adding" is gone only with its next turn.
    await tester.runAsync(() async {});
  });
}
