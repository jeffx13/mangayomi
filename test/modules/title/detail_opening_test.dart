import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/title/manga_detail_main.dart';
import 'package:mangayomi/modules/title/widgets/chapter_list_tile_widget.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';

void main() {
  late Isar db;
  late Manga manga;

  setUp(() async {
    db = await openTestDb();
  });

  /// A series of [chapters], the first [read] of them read and the next one
  /// opened last when any is.
  Future<void> seed(
    WidgetTester tester, {
    required int read,
    int chapters = 60,
  }) => tester.runAsync(() async {
    manga = Manga(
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
      lastUpdate: 1,
    );
    await db.writeTxn(() async {
      await db.mangas.put(manga);
      for (var i = 1; i <= chapters; i++) {
        final chapter = Chapter(
          mangaId: manga.id,
          name: 'Chapter $i',
          isRead: i <= read,
        )..place = i;
        await db.chapters.put(chapter);
        chapter.manga.value = manga;
        await chapter.manga.save();
      }
    });
  });

  Future<void> readTo(WidgetTester tester, int number, {String date = '1'}) =>
      tester.runAsync(() async {
        final chapter = (await db.chapters
            .filter()
            .nameEqualTo('Chapter $number')
            .findFirst())!;
        await db.writeTxn(() async {
          await db.historys.where().mangaIdEqualTo(manga.id).deleteAll();
          final history = History(
            mangaId: manga.id,
            chapterId: chapter.id,
            date: date,
            itemType: ItemType.manga,
          )..chapter.value = chapter;
          await db.historys.put(history);
          await history.chapter.save();
        });
      });

  final navigator = GlobalKey<NavigatorState>();

  Future<void> open(WidgetTester tester) async {
    useScreen(tester, const Size(400, 800));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          navigatorKey: navigator,
          theme: testTheme(brightness: Brightness.dark)
              .copyWith(platform: TargetPlatform.iOS),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MangaReaderDetail(mangaId: manga.id!),
        ),
      ),
    );
  }

  /// The first frame that shows the list, and no more.
  Future<void> firstList(WidgetTester tester) => pumpUntil(
    tester,
    () => find.byType(CustomScrollView).evaluate().isNotEmpty,
  );

  Future<void> pumpFor(WidgetTester tester, int milliseconds) async {
    for (var i = 0; i < milliseconds; i += 50) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  double? top(int number) {
    final row = find.text('Chapter $number');
    return row.evaluate().isEmpty ? null : rowTop(row);
  }

  /// Down to the next chapter, by the button beside the count.
  Future<void> goToNext(WidgetTester tester) async {
    await tester.tap(find.textContaining('Go to'));
    await pumpFor(tester, 800);
  }

  double offset(WidgetTester tester) => tester
      .widget<CustomScrollView>(find.byType(CustomScrollView))
      .controller!
      .offset;

  testWidgets('opens at its top, however far one has read', (tester) async {
    await seed(tester, read: 58);
    await readTo(tester, 58);
    await open(tester);
    await firstList(tester);
    final first = offset(tester);
    await pumpFor(tester, 500);
    final (later, header) = (
      offset(tester),
      find.text('Related').evaluate().length,
    );
    await goToNext(tester);
    final next = top(59);
    await unmountAndClose(tester, db);
    expect((first, later, header), (0, 0, 1));
    expect(next, isNotNull);
  });

  testWidgets('keeps its place as the phone turns', (tester) async {
    await seed(tester, read: 30);
    await readTo(tester, 30);
    await open(tester);
    await firstList(tester);
    await pumpFor(tester, 500);
    await goToNext(tester);
    // Wide enough for the two columns.
    tester.view.physicalSize = const Size(800, 400);
    await pumpFor(tester, 500);
    final sideways = top(31);
    tester.view.physicalSize = const Size(400, 800);
    await pumpFor(tester, 500);
    final upright = top(31);
    await unmountAndClose(tester, db);
    expect(sideways, isNotNull);
    expect(upright, isNotNull);
  });

  testWidgets('blurs the pictures of episodes to come, not of the next', (
    tester,
  ) async {
    await seed(tester, read: 2);
    await tester.runAsync(
      () => db.writeTxn(() async {
        await db.mangas.put(manga..itemType = ItemType.anime);
        final chapters = await db.chapters.where().findAll();
        await db.chapters.putAll([
          for (final c in chapters) c..thumbnailUrl = _pixel,
        ]);
        final settings = (await db.settings.get(227))!
          ..blurUnwatchedPictures = true
          ..webEpisodeInfo = false;
        await db.settings.put(settings);
      }),
    );
    await open(tester);
    await firstList(tester);
    await pumpFor(tester, 500);
    await goToNext(tester);
    bool blurred(int number) => find
        .descendant(
          of: find.ancestor(
            of: find.text('Chapter $number'),
            matching: find.byType(ChapterListTileWidget),
          ),
          matching: find.byType(ImageFiltered),
        )
        .evaluate()
        .isNotEmpty;
    final rows = [blurred(2), blurred(3), blurred(4), blurred(5)];
    await unmountAndClose(tester, db);
    expect(rows, [false, false, true, true]);
  });

  testWidgets(
    'back from reading it stays at the top, and follows in the list',
    (tester) async {
      await seed(tester, read: 10);
      await readTo(tester, 10);
      await open(tester);
      await firstList(tester);
      await pumpFor(tester, 500);

      Future<void> read(int number, String date) async {
        navigator.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const Scaffold()),
        );
        await pumpFor(tester, 600);
        await readTo(tester, number, date: date);
        navigator.currentState!.pop();
        await pumpFor(tester, 1000);
      }

      await read(30, '2');
      final atTop = offset(tester);
      await goToNext(tester);
      final before = top(31);
      // Still on screen: the list stays where it was.
      await read(32, '3');
      final stayed = top(31);
      await read(50, '4');
      final followed = top(50);
      await unmountAndClose(tester, db);
      expect(atTop, 0);
      expect(before, isNotNull);
      expect(stayed, before);
      expect(followed, lessThan(250));
    },
  );
}

const _pixel =
    'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJ'
    'AAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

double rowTop(Finder row) => (row.evaluate().single.renderObject! as RenderBox)
    .localToGlobal(Offset.zero)
    .dy;
