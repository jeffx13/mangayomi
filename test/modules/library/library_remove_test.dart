// Titles marked in the library leave it at once and come back with Undo; what
// can't come back goes only once the message has.
import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/library_screen.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/services/library_removal.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/test_paths.dart';

void main() {
  late Isar db;
  late File kept;
  late File downloaded;

  Manga title(int id, String name, {bool imported = false}) => Manga(
    id: id,
    source: imported ? 'archive' : 'Demo',
    author: '',
    artist: '',
    genre: const [],
    imageUrl: null,
    lang: 'en',
    link: '/$id',
    name: name,
    status: Status.ongoing,
    description: '',
    sourceId: null,
    favorite: true,
    dateAdded: 1000 + id,
    isLocalArchive: imported,
  );

  setUp(() async {
    useTestFolders();
    db = await openTestDb();
    final loaded = title(4, 'Loaded');
    final chapter = Chapter(id: 40, mangaId: 4, name: 'Chapter 1')
      ..manga.value = loaded;
    final read = Chapter(id: 30, mangaId: 3, name: 'own', updatedAt: 1);
    await db.writeTxn(() async {
      await db.mangas.putAll([
        title(1, 'One'),
        title(2, 'Two'),
        title(3, 'Own', imported: true),
        loaded,
      ]);
      await db.chapters.putAll([chapter, read]);
      await chapter.manga.save();
      await db.downloads.put(
        Download(
          id: 40,
          succeeded: 1,
          failed: 0,
          total: 1,
          isDownload: true,
          isStartDownload: true,
        ),
      );
    });
    final storage = StorageProvider();
    kept = File(
      p.join((await storage.getDefaultDirectory())!.path, 'imports/3/own.cbz'),
    )..createSync(recursive: true);
    downloaded = File(
      p.join(
        (await storage.getMangaMainDirectory(chapter))!.path,
        'Chapter 1.cbz',
      ),
    )..createSync(recursive: true);
  });

  Future<void> open(WidgetTester tester) async {
    useScreen(tester, const Size(400, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: testRouterApp(
          GoRouter(
            initialLocation: '/MangaLibrary',
            routes: [
              GoRoute(
                path: '/MangaLibrary',
                builder: (_, _) =>
                    const LibraryScreen(itemType: ItemType.manga, search: null),
              ),
            ],
          ),
        ),
      ),
    );
    await pumpUntil(tester, () => find.text('One').evaluate().isNotEmpty);
  }

  /// Marks the titles [names] and asks for them to go.
  Future<void> delete(WidgetTester tester, List<String> names) async {
    await tester.longPress(find.text(names.first));
    await tester.pump(const Duration(milliseconds: 300));
    for (final name in names.skip(1)) {
      await tester.tap(find.text(name));
      await tester.pump(const Duration(milliseconds: 300));
    }
    await tester.tap(find.byTooltip('Remove from library'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Pumps until [write], which another page asks for, is through.
  Future<void> finishWrite(WidgetTester tester, Future<void> write) async {
    var done = false;
    unawaited(write.whenComplete(() => done = true));
    await pumpUntil(tester, () => done);
  }

  Future<void> untilGone(WidgetTester tester, String name) =>
      pumpUntil(tester, () => find.text(name).evaluate().isEmpty);

  // The bar behind the dialog says Remove too.
  final dialogRemove = find.descendant(
    of: find.byType(ShioriDialog),
    matching: find.text('Remove'),
  );

  Future<void> undo(WidgetTester tester) async {
    // The message slides in first.
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Undo'));
  }

  Future<void> untilBack(WidgetTester tester, String name) =>
      pumpUntil(tester, () => find.text(name).evaluate().isNotEmpty);

  // One test: the queue for database writes keeps to the clock of the first.
  testWidgets('marked titles go at once, and for good only without Undo', (
    tester,
  ) async {
    await open(tester);

    // Nothing is asked where nothing is lost.
    await delete(tester, ['One', 'Two']);
    expect(find.byType(ShioriDialog), findsNothing);
    await untilGone(tester, 'Two');
    expect(find.text('One'), findsNothing);
    expect(find.text('2 selected'), findsNothing);
    expect(find.text('2 titles removed from library'), findsOneWidget);

    await undo(tester);
    await untilBack(tester, 'Two');
    expect(db.mangas.getSync(1)!.dateAdded, 1001);

    // An import is nothing but the app's copy.
    await delete(tester, ['Own']);
    await untilGone(tester, 'Own');
    expect(
      find.text('Removed from library, imported files too'),
      findsOneWidget,
    );
    await undo(tester);
    await untilBack(tester, 'Own');
    await tester.pump(const Duration(minutes: 1));
    expect(kept.existsSync(), isTrue);
    expect(
      db.chapters.getSync(30)!.updatedAt,
      greaterThan(1),
      reason: 'a sync while it was out sent none of its chapters',
    );

    // Put back and removed again, only the last removal's Undo counts.
    await delete(tester, ['Own']);
    await untilGone(tester, 'Own');
    await tester.pump(const Duration(seconds: 4));
    await finishWrite(tester, mangaRepository.setInLibrary([3], true));
    await finishWrite(tester, mangaRepository.setInLibrary([3], false));
    await tester.pump(const Duration(seconds: 8));
    await tester.pump(const Duration(minutes: 1));
    expect(kept.existsSync(), isTrue);
    await finishWrite(tester, mangaRepository.setInLibrary([3], true));
    await untilBack(tester, 'Own');

    // As the heart on its page removes it.
    await finishWrite(tester, removeTitles([db.mangas.getSync(3)!]));
    await untilGone(tester, 'Own');
    await tester.pump(const Duration(seconds: 8));
    expect(kept.existsSync(), isTrue);
    await tester.pump(const Duration(seconds: 3));
    await pumpUntil(tester, () => db.mangas.getSync(3) == null);
    expect(kept.parent.existsSync(), isFalse);

    // With downloads it asks whether they go too.
    await delete(tester, ['Loaded']);
    expect(find.text('Remove 1 title'), findsOneWidget);
    await tester.tap(find.text('Downloaded chapters'));
    await tester.pump();
    await tester.tap(dialogRemove);
    await untilGone(tester, 'Loaded');
    expect(db.downloads.countSync(), 0);
    expect(downloaded.existsSync(), isTrue);
    await undo(tester);
    await untilBack(tester, 'Loaded');
    await pumpUntil(tester, () => db.downloads.countSync() == 1);
    await delete(tester, ['Loaded']);
    await tester.tap(find.text('From library'));
    await tester.tap(find.text('Downloaded chapters'));
    await tester.pump();
    await tester.tap(dialogRemove);
    await pumpUntil(
      tester,
      () => find.text('Download deleted').evaluate().isNotEmpty,
    );
    await tester.pump(const Duration(seconds: 11));
    await pumpUntil(tester, () => !downloaded.parent.existsSync());
    expect(db.mangas.getSync(4)!.favorite, isTrue);
    await unmountAndClose(tester, db);
  });
}
