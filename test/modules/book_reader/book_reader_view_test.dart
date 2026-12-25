import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/book_reader/book_keeper.dart';
import 'package:mangayomi/modules/book_reader/book_reader_view.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import 'reader_harness.dart';

void main() {
  useReader();

  journey('a chapter that did not load keeps its place', (tester) async {
    final page = await open(tester, 2);
    page.send('ready');
    await settle(tester);
    expect(page.calls.single.$1, 'open');
    expect((page.calls.single.$2.single as Map)['position'], {
      'cfi': 'epubcfi(/4/2:70)',
      'index': 1,
    });
    page
      ..send('opened', opened)
      ..show(1, 0, 'navigation', failed: true);
    await settle(tester);
    expect(cfiOf(2), 'epubcfi(/4/2:70)');
    // On to the next one, which did not either.
    page.show(2, 0, 'scroll', failed: true);
    await settle(tester);
    await close(tester);
    expect((cfiOf(2), stored(2).lastPageRead), ('epubcfi(/4/2:70)', '0.7'));
    expect([
      for (var i = 1; i <= 3; i++) stored(i).isRead,
    ], everyElement(false));
    expect(cfiOf(3), isNull);
    expect(history(), 2, reason: 'the one asked for');
  });

  journey('its last screen finishes a chapter, unless turned back to', (
    tester,
  ) async {
    final page = await openAndShow(tester, 2);
    page.show(0, 0.9, 'page', end: true);
    await settle(tester);
    expect((stored(1).isRead, cfiOf(1)), (false, 'epubcfi(/4/1:90)'));
    page.show(1, 0.5, 'page');
    await settle(tester);
    expect((stored(2).isRead, cfiOf(2)), (false, 'epubcfi(/4/2:50)'));
    page.show(1, 0.9, 'page', end: true);
    await settle(tester);
    expect((stored(2).isRead, cfiOf(2)), (true, null));
    // A chapter of one screen is read as soon as it is turned to.
    page.show(2, 0, 'page', end: true);
    await settle(tester);
    await close(tester);
    expect((stored(3).isRead, cfiOf(3)), (true, null));
    expect(history(), 3);
  });

  journey('a finished chapter is read again once past its first screen, and '
      'finishing it starts it over', (tester) async {
    final page = await openAndShow(tester, 1);
    final read = stored(1)
      ..isRead = true
      ..lastPageRead = '1';
    await whilePumping(tester, () => db.writeTxn(() => db.chapters.put(read)));
    page.show(0, 0, 'page');
    await settle(tester);
    expect(stored(1).lastPageRead, '1');
    page.show(0, 0.5, 'page');
    await settle(tester);
    expect((stored(1).isRead, stored(1).lastPageRead), (true, '0.5'));
    page.show(0, 0.9, 'page', end: true);
    await settle(tester);
    expect((stored(1).lastPageRead, cfiOf(1)), ('1', null));
  });

  journey('a turn under the curl let go of is not read', (tester) async {
    await tester.runAsync(() async {
      final recorder = ui.PictureRecorder();
      Canvas(recorder).drawColor(const Color(0xFFFFFFFF), BlendMode.src);
      final image = await recorder.endRecording().toImage(4, 8);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      curlPicture = png!.buffer.asUint8List();
    });
    final page = await openAndShow(
      tester,
      2,
      options:
          '{"pageTurn":"curl",'
          '"webView":"paged"}',
    );
    void curl(String phase, double x) => page.send('curl', {
      'phase': phase,
      'x': x,
      'y': 300,
      'forward': false,
      'rtl': false,
      'v': 0,
    });
    // Its pictures come in real time, and each frame of it costs much here.
    Future<void> turned(int times) async {
      await pumpUntil(
        tester,
        () => page.turns.length >= times,
        what: 'turn $times',
        step: const Duration(milliseconds: 100),
      );
      await settle(tester);
    }

    // Peek back at chapter one, then let go.
    curl('start', 20);
    curl('move', 60);
    await turned(1);
    curl('end', 60);
    await turned(2);
    expect(page.turns, [(false, true), (true, true)]);
    expect((stored(1).isRead, stored(2).isRead, history()), (false, false, 2));
    expect(cfiOf(1), isNull);
    // All the way, it is turned back to.
    curl('start', 20);
    curl('move', 500);
    await settle(tester);
    curl('end', 500);
    await turned(3);
    await close(tester);
    expect(cfiOf(1), 'epubcfi(/4/1:90)');
  });

  journey('at the end it offers a chapter that came meanwhile', (tester) async {
    final page = await openAndShow(tester, 3);
    await whilePumping(
      tester,
      () => db.writeTxn(() async {
        final row = Chapter(mangaId: 1, name: 'Chapter 4', url: '/4')..id = 4;
        await db.chapters.put(row);
        row.manga.value = await db.mangas.get(1);
        await row.manga.save();
      }),
    );
    page.send('end');
    await settle(tester);
    platform.page = null;
    await tester.tap(find.textContaining('Chapter 4'));
    await settle(tester);
    platform.page!.send('ready');
    await settle(tester);
    final (name, args) = platform.page!.calls.single;
    expect(name, 'open');
    expect((args.single as Map)['position'], {'section': '3'});
  });

  journey('a phone turned while the book loads has it laid out for that', (
    tester,
  ) async {
    final page = await open(tester, 1);
    page.send('ready');
    await settle(tester);
    tester.view.viewPadding = const FakeViewPadding(left: 141, right: 141);
    addTearDown(tester.view.reset);
    await settle(tester);
    expect([for (final (name, _) in page.calls) name], ['open']);
    page.send('opened', opened);
    await settle(tester);
    expect(page.calls.last.$1, 'setOptions', reason: '${page.calls}');
  });

  journey('a page that died loads again, given up only before the reader', (
    tester,
  ) async {
    final page = await openAndShow(tester, 1);
    final app = tester.binding;
    app
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.paused);
    page.die();
    await tester.pump(const Duration(minutes: 5));
    final failure = find.text('Retry');
    expect((page.reloads, failure.evaluate().length), (1, 0));
    app
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden)
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 29));
    expect(failure, findsNothing);
    await tester.pump(const Duration(seconds: 2));
    expect(failure, findsOne);
  });

  journey('glanced at after the app was away, nothing is dated anew', (
    tester,
  ) async {
    final page = await openAndShow(tester, 1);
    page.show(0, 0.5, 'page');
    await settle(tester);
    Future<void> away() async {
      const states = [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ];
      states.forEach(tester.binding.handleAppLifecycleStateChanged);
      await settle(tester);
      for (final state in [
        ...states.reversed.skip(1),
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await settle(tester);
    }

    (int?, String?) dates() => (
      db.chapters.getSync(1)!.updatedAt,
      historyRepository.findFirstByMangaId(1)!.date,
    );
    await away();
    final left = dates();
    await away();
    expect(dates(), left);

    page.show(0, 0.6, 'page');
    await settle(tester);
    await away();
    expect(dates().$1, greaterThan(left.$1!));
  });

  journey('a highlight looked at moves the place only once it is read on', (
    tester,
  ) async {
    final page = await openAndShow(tester, 2);
    page.show(1, 0.5, 'page');
    await settle(tester);
    Future<void> lookBack() async {
      unawaited(
        reader(tester).goToAnnotation(
          BookAnnotation(
            id: 'a',
            kind: 'highlight',
            cfi: 'epubcfi(/4/1:20)',
            text: 'Once',
            created: 1,
            updated: 1,
          ),
          0,
        ),
      );
      await settle(tester);
      page.show(0, 0.2, 'navigation');
      await settle(tester);
      page.show(0, 0.3, 'page');
      page.show(0, 0.4, 'page');
      await settle(tester);
    }

    await lookBack();
    expect((cfiOf(1), cfiOf(2), history()), (null, 'epubcfi(/4/2:50)', 2));
    // Its chip goes back there, and reading is kept again from there on.
    await tester.tap(find.text('Back'));
    await settle(tester);
    expect(page.calls.last.$1, 'goTo');
    page.show(1, 0.5, 'navigation');
    await settle(tester);
    page.show(1, 0.6, 'page');
    await settle(tester);
    expect((cfiOf(1), cfiOf(2), history()), (null, 'epubcfi(/4/2:60)', 2));

    await lookBack();
    page.show(0, 0.5, 'page');
    await settle(tester);
    expect((cfiOf(1), history()), ('epubcfi(/4/1:50)', 1));
    expect(find.text('Back'), findsNothing);
  });

  journey('Go to place marks the word and leaves the reading place', (
    tester,
  ) async {
    await openAndShow(tester, 2);
    await close(tester);
    pendingBookPlace = (chapterId: 1, cfi: 'epubcfi(/4/1:40)');
    platform.page = null;
    unawaited(router.push('/novelReaderView', extra: 1));
    await pumpUntil(tester, () => platform.page != null);
    final page = platform.page!;
    page.send('ready');
    await settle(tester);
    expect((page.calls.single.$2.single as Map)['position'], {
      'cfi': 'epubcfi(/4/1:40)',
      'index': 0,
      'mark': true,
    });
    page
      ..send('opened', opened)
      ..show(0, 0.4, 'navigation');
    await settle(tester);
    page.show(0, 0.5, 'page');
    await settle(tester);
    await tester.tap(find.text('Back'));
    await settle(tester);
    expect(page.calls.last.$1, 'showPlace');
    expect(page.calls.last.$2.single, {'cfi': 'epubcfi(/4/2:0)', 'index': 1});
    await close(tester);
    expect((cfiOf(1), cfiOf(2), history()), (null, 'epubcfi(/4/2:0)', 2));
  });

  journey('Go to place after a finished chapter opens no other in History', (
    tester,
  ) async {
    await openAndShow(tester, 2);
    await close(tester);
    await whilePumping(
      tester,
      () => db.writeTxn(
        () async => db.chapters.put((await db.chapters.get(2))!..isRead = true),
      ),
    );
    pendingBookPlace = (chapterId: 1, cfi: 'epubcfi(/4/1:40)');
    platform.page = null;
    unawaited(router.push('/novelReaderView', extra: 1));
    await pumpUntil(tester, () => platform.page != null);
    platform.page!
      ..send('ready')
      ..send('opened', opened)
      ..show(0, 0.4, 'navigation');
    await settle(tester);
    await close(tester);
    expect((cfiOf(1), history()), (null, 2));
  });

  journey("the title opens the title's page, or goes back to it", (
    tester,
  ) async {
    final page = await openAndShow(tester, 1);
    page.send('chrome');
    await settle(tester);
    await tester.tap(find.text('Novel'));
    await settle(tester);
    expect(find.text('The title'), findsOne);
    await close(tester);

    // Opened from there, the reader makes way for it.
    unawaited(router.push('/manga-reader/detail', extra: 1));
    await settle(tester);
    platform.page = null;
    unawaited(router.push('/novelReaderView', extra: 1));
    await pumpUntil(tester, () => platform.page != null);
    platform.page!.send('ready');
    await settle(tester);
    platform.page!
      ..send('opened', opened)
      ..show(0, 0, 'navigation');
    platform.page!.send('chrome');
    await settle(tester);
    await tester.tap(find.text('Novel'));
    await settle(tester);
    expect(find.byType(BookReaderView), findsNothing);
    expect(find.text('The title'), findsOne);
  });

  journey('the end of a web novel offers a chapter the source has since', (
    tester,
  ) async {
    var asked = 0;
    refreshed = () async {
      asked++;
      db.writeTxnSync(() {
        final row = Chapter(mangaId: 1, name: 'Chapter 4', url: '/4')..id = 4;
        db.chapters.putSync(row);
        row.manga.value = db.mangas.getSync(1);
        row.manga.saveSync();
      });
    };
    final page = await openAndShow(tester, 3);
    page.send('end');
    await settle(tester);
    expect(find.text('Next: Chapter 4'), findsOne);
    expect(asked, 1);
  });

  journey('a reader opened from the title page does not take the screen from '
      'the one under it', (tester) async {
    final page = await openAndShow(tester, 1);
    page.send('chrome');
    await settle(tester);
    await tester.tap(find.text('Novel'));
    await settle(tester);
    platform.page = null;
    unawaited(router.push('/novelReaderView', extra: 2));
    await pumpUntil(tester, () => platform.page != null);
    await settle(tester);
    router.pop();
    await settle(tester);
    router.pop();
    await settle(tester);
    expect(find.byType(BookReaderView), findsOne);
    expect(KeepAwake.isHeld, isTrue);
  });

  journey('closed, it gives back what it took of the phone', (tester) async {
    final page = await openAndShow(tester, 1);
    expect(KeepAwake.isHeld, isTrue);
    page.send('annotation', {
      'op': 'delete',
      'annotation': {
        'id': 'a',
        'kind': 'highlight',
        'cfi': 'epubcfi(/4/1:0)',
        'text': 'Once',
        'index': 0,
      },
    });
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Undo'), findsOne);
    final asked = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        asked.add(call.method);
        return null;
      },
    );
    await close(tester);
    expect(KeepAwake.isHeld, isFalse);
    expect(find.text('Undo'), findsNothing);
    expect(asked, contains('SystemChrome.setEnabledSystemUIOverlays'));
  });
}
