import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/modules/title/tv/widgets/tv_detail_episodes_panel.dart';
import 'package:mangayomi/modules/reader_common/widgets/btn_chapter_list_dialog.dart';
import 'package:mangayomi/modules/downloads/download_page_widget.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/shots.dart';
import '../../support/test_app.dart';
import '../../support/titles.dart';
import '../../support/test_db.dart';

const _frame = Key('frame');

Future<void> _show(WidgetTester tester, Widget child, Size size) async {
  useScreen(tester, size);
  await tester.pumpWidget(
    ProviderScope(
      child: RepaintBoundary(
        key: _frame,
        child: shotApp(Scaffold(body: child)),
      ),
    ),
  );
  await settle(tester, times: 4);
}

void main() {
  setUpAll(() async {
    if (shots != null) await loadShotFonts();
  });

  testWidgets('the reader list jumps to a part of a long series', (
    tester,
  ) async {
    late Isar db;
    late Chapter first;
    await tester.runAsync(() async {
      db = await openTestDb();
      final manga = Manga(
        source: 'Demo',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: null,
        lang: 'en',
        link: '/series',
        name: 'Series',
        status: Status.ongoing,
        description: '',
        sourceId: null,
      );
      await db.writeTxn(() async {
        if (await db.settings.count() == 0) await db.settings.put(Settings());
        await db.mangas.put(manga);
        for (var i = 1; i <= 250; i++) {
          final chapter = Chapter(mangaId: manga.id, name: 'Chapter $i')
            ..place = i;
          await db.chapters.put(chapter);
          chapter.manga.value = manga;
          await chapter.manga.save();
          if (i == 1) first = chapter;
        }
      });
    });
    await _show(
      tester,
      ChapterListWidget(chapter: first),
      const Size(393, 700),
    );
    int listed() => find.text('Chapter 101').evaluate().length;
    final before = listed();
    await tester.tap(find.text('101–200'));
    await settle(tester, times: 4);
    final after = listed();
    if (shots case final directory?) {
      await saveShot(tester, _frame, '$directory/reader-ranges.png');
    }
    await unmountAndClose(tester, db);
    expect((before, after), (0, 1));
  });

  testWidgets('the reader list downloads where the title\'s source is there', (
    tester,
  ) async {
    late Isar db;
    late Chapter here, gone;
    await tester.runAsync(() async {
      db = await openTestDb();
      Chapter titled(String source, int sourceId) {
        final manga = Manga(
          source: source,
          author: '',
          artist: '',
          genre: const [],
          imageUrl: null,
          lang: 'en',
          link: '/$source',
          name: source,
          status: Status.ongoing,
          description: '',
          sourceId: sourceId,
        );
        db.mangas.putSync(manga);
        final chapter = Chapter(mangaId: manga.id, name: 'Chapter 1')
          ..manga.value = manga;
        db.chapters.putSync(chapter);
        return chapter;
      }

      db.writeTxnSync(() {
        if (db.settings.countSync() == 0) db.settings.putSync(Settings());
        db.sources.putSync(
          Source(id: 5, name: 'Here', lang: 'en', isAdded: true),
        );
        here = titled('Here', 5);
        gone = titled('Gone', 6);
      });
    });
    chapterDownloadButton = (chapter) => ChapterPageDownload(chapter: chapter);
    addTearDown(() => chapterDownloadButton = null);
    int buttons() => find.byType(ChapterPageDownload).evaluate().length;
    await _show(tester, ChapterListWidget(chapter: here), const Size(393, 700));
    final withSource = buttons();
    await _show(
      tester,
      ChapterListWidget(key: UniqueKey(), chapter: gone),
      const Size(393, 700),
    );
    final without = buttons();
    await unmountAndClose(tester, db);
    expect((withSource, without), (1, 0));
  });

  testWidgets('an episode under way says how much of it is left', (
    tester,
  ) async {
    late Isar db;
    late Chapter episode;
    await tester.runAsync(() async {
      db = await openTestDb();
      final manga = testManga(itemType: ItemType.anime);
      await db.writeTxn(() async {
        await db.settings.put(Settings());
        await db.mangas.put(manga);
        episode = Chapter(
          mangaId: manga.id,
          name: 'Episode 1',
          isRead: false,
          lastPageRead: '600000',
          duration: '1080000',
        );
        await db.chapters.put(episode..manga.value = manga);
        await episode.manga.save();
      });
    });
    await _show(
      tester,
      ChapterListWidget(chapter: episode),
      const Size(393, 700),
    );
    // Kept together on its line.
    final left = find.text('8\u00a0min\u00a0left').evaluate().length;
    await unmountAndClose(tester, db);
    expect(left, 1);
  });

  testWidgets('an episode with a name has its number under it, one without '
      'is named by it', (tester) async {
    late Isar db;
    late Chapter first;
    await tester.runAsync(() async {
      db = await openTestDb();
      final manga = testManga(itemType: ItemType.anime);
      await db.writeTxn(() async {
        await db.settings.put(Settings());
        await db.mangas.put(manga);
        for (final (i, name) in ['3 - Homecoming', 'Episode 4'].indexed) {
          final chapter = Chapter(mangaId: manga.id, name: name)..place = i;
          await db.chapters.put(chapter..manga.value = manga);
          await chapter.manga.save();
          if (i == 0) first = chapter;
        }
      });
    });
    await _show(
      tester,
      ChapterListWidget(chapter: first),
      const Size(393, 700),
    );
    int said(String text) => find.text(text).evaluate().length;
    final shown = (said('3 - Homecoming'), said('Episode 3'));
    final bare = said('Episode 4');
    await unmountAndClose(tester, db);
    expect((shown, bare), ((1, 1), 1));
  });

  testWidgets('a remote reaches the parts on the TV title page', (
    tester,
  ) async {
    debugIsTvOverride = true;
    addTearDown(() => debugIsTvOverride = null);
    await _show(
      tester,
      TvDetailEpisodesPanel(
        heading: '',
        title: 'Show',
        episodes: [
          for (var i = 1; i <= 250; i++)
            Chapter(mangaId: 1, name: 'Episode $i')..id = i,
        ],
        resumeId: 1,
        loading: false,
        onExitLeft: () {},
        onOpen: (_) {},
      ),
      const Size(480, 540),
    );
    Focus.of(tester.element(find.text('Episode 1'))).requestFocus();
    await tester.pump();

    Future<void> press(LogicalKeyboardKey key) async {
      await tester.sendKeyEvent(key);
      await settle(tester, times: 2);
    }

    String? focused() => FocusManager.instance.primaryFocus!.context!
        .findAncestorWidgetOfExactType<TvPill>()
        ?.label;

    await press(LogicalKeyboardKey.arrowUp);
    expect(focused(), isNotNull);
    // Whichever part is nearest, left and right walk them.
    for (var i = 0; i < 2; i++) {
      await press(LogicalKeyboardKey.arrowLeft);
    }
    await press(LogicalKeyboardKey.arrowRight);
    expect(focused(), '101–200');
    await press(LogicalKeyboardKey.select);
    expect(find.text('Episode 101'), findsOneWidget);
    if (shots case final directory?) {
      await saveShot(tester, _frame, '$directory/tv-ranges.png');
    }
  });
}
