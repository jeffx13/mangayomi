import 'dart:io';

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/detail/manga_detail_main.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:shiori/shiori.dart';

import '../../../support/pump_until.dart';

void main() {
  late Directory dir;
  late Isar db;

  setUp(() async {
    await Isar.initializeIsarCore(download: true);
    dir = await Directory.systemTemp.createTemp('mangayomi-detail-');
    db = await StorageProvider().initDB(dir.path);
    app.isar = db;
    final manga = Manga(
      source: 'Demo',
      author: 'Author',
      artist: '',
      genre: const ['Drama'],
      imageUrl: null,
      lang: 'en',
      link: '/series',
      name: 'Series',
      status: Status.ongoing,
      description: 'A description.',
      sourceId: null,
      favorite: true,
    );
    await db.writeTxn(() async {
      await db.mangas.put(manga);
      for (var i = 3; i >= 1; i--) {
        final chapter = Chapter(
          mangaId: manga.id,
          name: 'Chapter $i',
          isRead: i == 1,
        );
        await db.chapters.put(chapter);
        chapter.manga.value = manga;
        await chapter.manga.save();
      }
    });
  });

  tearDown(() async {
    if (db.isOpen) await db.close(deleteFromDisk: true);
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  Future<void> open(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final manga = await tester.runAsync(() => db.mangas.where().findFirst());
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildShioriTheme(
            brightness: Brightness.dark,
            colors: FlexColor.schemesList[2].dark,
            tintSurfaces: false,
            blendLevel: 10,
            density: ShioriDensity.phone,
          ).copyWith(platform: TargetPlatform.iOS),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MangaReaderDetail(mangaId: manga!.id!),
        ),
      ),
    );
    await pumpUntil(
      tester,
      () =>
          find.text('No estimate').evaluate().isNotEmpty &&
          find.textContaining('Chapter 2').evaluate().isNotEmpty,
    );
  }

  // Opened straight from a fresh database, with no sort or filter saved for
  // the series (they used to be created only by tapping its card), the page
  // used to fail on a null check.
  testWidgets('opens on a fresh database and offers the next chapter', (
    tester,
  ) async {
    await open(tester, const Size(400, 900));
    expect(tester.takeException(), isNull);
    expect(find.text('Series'), findsWidgets);
    expect(find.textContaining('Chapter 2'), findsWidgets);
    expect(find.text('No estimate'), findsOneWidget);
    await unmountAndClose(tester, db);
  });

  testWidgets("a tap on the iPhone's clock goes back to the top", (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(top: 47);
    await open(tester, const Size(400, 500));
    final list = find
        .ancestor(
          of: find.textContaining('Chapter 2').last,
          matching: find.byType(CustomScrollView),
        )
        .first;
    final place = tester.widget<CustomScrollView>(list).controller!;
    await tester.drag(list, const Offset(0, -300));
    await tester.pump(const Duration(seconds: 1));
    final scrolled = place.offset;

    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.statusBar.name,
      SystemChannels.statusBar.codec.encodeMethodCall(
        const MethodCall('handleScrollToTop'),
      ),
      (_) {},
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    final afterTap = place.offset;
    // First, or a failure would leave the database's close waiting forever.
    await unmountAndClose(tester, db);
    expect(scrolled, greaterThan(100));
    expect(afterTap, 0);
  });
}
