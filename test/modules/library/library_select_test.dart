// Holding a series selects it where it is: the library neither moves nor goes
// back to the top, then or when the selection ends.
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/library_screen.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';

void main() {
  late Directory dir;
  late Isar db;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    dir = await Directory.systemTemp.createTemp('mangayomi-library-');
    db = await StorageProvider().initDB(dir.path);
    app.isar = db;
    await db.writeTxn(
      () => db.mangas.putAll([
        for (var i = 10; i < 50; i++)
          Manga(
            source: 'Demo',
            author: '',
            artist: '',
            genre: const [],
            imageUrl: null,
            lang: 'en',
            link: '/$i',
            name: 'Series $i',
            status: Status.ongoing,
            description: '',
            sourceId: null,
            favorite: true,
          ),
      ]),
    );
  });

  tearDownAll(() async {
    if (db.isOpen) await db.close(deleteFromDisk: true);
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  testWidgets('the library stays where it is', (tester) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: GoRouter(
            initialLocation: '/MangaLibrary',
            routes: [
              GoRoute(
                path: '/MangaLibrary',
                builder: (_, _) =>
                    const LibraryScreen(itemType: ItemType.manga, search: null),
              ),
            ],
          ),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> selectsInPlace(String name) async {
      final series = find.text(name);
      final at = tester.getCenter(series);
      await tester.longPress(series);
      await settle();
      expect(find.text('1 selected'), findsOneWidget);
      expect(tester.getCenter(series), at, reason: 'while $name is held');
      await tester.tap(find.byTooltip('Close'));
      await settle();
      expect(find.text('1 selected'), findsNothing);
      expect(tester.getCenter(series), at, reason: 'after $name is let go');
    }

    await pumpUntil(tester, () => find.text('Series 10').evaluate().isNotEmpty);
    await selectsInPlace('Series 10');
    await tester.drag(find.text('Series 10'), const Offset(0, -700));
    await settle();
    expect(find.text('Series 10').hitTestable(), findsNothing);
    await selectsInPlace('Series 16');
    await unmountAndClose(tester, db);
  });
}
