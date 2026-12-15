import 'dart:io';

import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/library/widgets/continue_shelf.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/pump_until.dart';

void main() {
  testWidgets('moves on as chapters are read, until none is left', (
    tester,
  ) async {
    late Directory dir;
    late Isar db;
    final chapters = [
      for (var n = 1; n <= 3; n++)
        Chapter(id: n, mangaId: 1, name: 'Chapter $n')..isRead = n == 1,
    ];
    void read(int n) => db.writeTxnSync(() {
      db.chapters.putSync(chapters[n - 1]..isRead = true);
      db.historys.putSync(
        History(
          id: 1,
          mangaId: 1,
          chapterId: n,
          date: '$n',
          itemType: ItemType.manga,
        )..chapter.value = chapters[n - 1],
      );
    });
    await tester.runAsync(() async {
      await Isar.initializeIsarCore(download: true);
      dir = await Directory.systemTemp.createTemp('continue-shelf-');
      db = await StorageProvider().initDB(dir.path);
      app.isar = db;
      final manga = Manga(
        id: 1,
        source: 'Demo',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: '',
        lang: 'en',
        link: '/series',
        name: 'Series',
        status: Status.ongoing,
        description: '',
        sourceId: null,
        favorite: true,
      );
      db.writeTxnSync(() {
        db.mangas.putSync(manga);
        for (final chapter in chapters) {
          db.chapters.putSync(chapter..manga.value = manga);
        }
      });
      read(1);
    });
    final rebuild = ValueNotifier(0);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildShioriTheme(
            brightness: Brightness.dark,
            colors: FlexColor.schemesList[2].dark,
            tintSurfaces: false,
            blendLevel: 10,
            density: ShioriDensity.phone,
          ),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ValueListenableBuilder(
              valueListenable: rebuild,
              // Not const: the library builds a new one each time.
              // ignore: prefer_const_constructors
              builder: (_, _, _) => ContinueShelf(itemType: ItemType.manga),
            ),
          ),
        ),
      ),
    );
    double progress() =>
        tester.widget<ShioriCover>(find.byType(ShioriCover)).progress;
    await pumpUntil(tester, () => find.text('Chapter 2').evaluate().isNotEmpty);
    expect(progress(), closeTo(1 / 3, 0.001));

    // A tap of a selection rebuilds the row, with nothing read meanwhile.
    rebuild.value++;
    await tester.pump();
    expect(find.text('Chapter 2'), findsOneWidget);

    read(2);
    await pumpUntil(tester, () => find.text('Chapter 3').evaluate().isNotEmpty);
    expect(progress(), closeTo(2 / 3, 0.001));

    read(3);
    await pumpUntil(tester, () => find.byType(ShioriCover).evaluate().isEmpty);
    await unmountAndClose(tester, db);
    await tester.runAsync(() => dir.delete(recursive: true));
  });
}
