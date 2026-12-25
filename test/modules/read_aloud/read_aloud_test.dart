// The engine says nothing until told how each utterance went.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/utils/sleep_timer.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/widgets/listening_bar.dart';
import 'package:mangayomi/modules/title/providers/isar_providers.dart';
import 'package:mangayomi/modules/book_reader/section_text.dart';
import 'package:mangayomi/providers/listening_memory.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/read_aloud/read_aloud.dart';
import 'package:mangayomi/modules/read_aloud/speech_engine.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

import '../../support/fake_speech_engine.dart';
import '../../support/read_aloud_settings.dart';
import '../../support/test_app.dart';

import 'package:mangayomi/repositories/db_write_queue.dart';

import '../../support/pump_until.dart';

Manga _manga(int id, {String source = ''}) => Manga(
  source: source,
  author: '',
  artist: '',
  genre: const [],
  imageUrl: null,
  lang: 'en',
  link: '/title-$id',
  name: 'Title $id',
  status: Status.ongoing,
  description: '',
  sourceId: null,
  itemType: ItemType.novel,
  isLocalArchive: source.isEmpty,
  customCoverImage: base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAIAAAAmkwkpAAAAEElEQVR4nGOQSzkBRwzEcQAN'
    '8hShLrTBdwAAAABJRU5ErkJggg==',
  ),
)..id = id;

/// A book of [sections], each the number of its chapter and its text, null
/// for a page of pictures; [notes] are out of the reading order.
SpokenBook _book(
  List<(int, String?)> sections, {
  bool web = false,
  int manga = 1,
  String path = '/a.epub',
  Set<int> notes = const {},
  Map<int, Future<void>> slow = const {},
  bool incognito = true,
}) {
  final title = _manga(manga);
  final rows = {
    for (final (id, _) in sections)
      id:
          Chapter(
              mangaId: manga,
              name: 'Chapter $id',
              archivePath: web ? null : path,
            )
            ..id = id
            ..manga.value = title,
  };
  return SpokenBook(
    manga: title,
    web: web,
    rows: [for (final (id, _) in sections) rows[id]!],
    sectionIds: [for (final i in sections.indexed) 's${i.$1}'],
    linear: [for (final i in sections.indexed) !notes.contains(i.$1)],
    starts: [for (var i = 0; i <= sections.length; i++) i / sections.length],
    language: 'en',
    incognito: incognito,
    textOf: (i) async {
      await slow[i];
      final text = sections[i].$2;
      return '<body>${text == null ? '<img src="p.png"/>' : '<p>$text</p>'}'
          '</body>';
    },
  );
}

Future<void> settle() => Future<void>.delayed(Duration.zero);

void main() {
  // No Azure key.
  FlutterSecureStorage.setMockInitialValues({});
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  late FakeEngine engine;
  late ProviderContainer providers;
  late List<String> finished;
  late StreamController<Manga?> title; // as the library has it

  NovelTtsService tts() => NovelTtsService.instance;
  ReadAloud voice() => providers.read(readAloudProvider.notifier);
  Spoken? now() => providers.read(readAloudProvider);

  Chapter? shown; // where the page is when not with the voice
  final OpenReader reader = (
    finish: (c) => finished.add(c.name!),
    shown: () => shown ?? now()?.row,
  );

  ProviderContainer container({bool readOn = true}) => ProviderContainer(
    overrides: [
      getMangaDetailStreamProvider.overrideWith((_, _) => title.stream),
      ...readAloudSettings(readOn: readOn),
      tabBarStyleProvider.overrideWithValue(TabBarStyle.glass),
    ],
  );

  setUp(() {
    debugPlatformOverride = TargetPlatform.windows;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (_) async => null,
    );
    engine = FakeEngine();
    NovelTtsService.instance = NovelTtsService(engine: engine);
    title = StreamController.broadcast();
    providers = container();
    finished = [];
    shown = null;
  });
  tearDown(() async {
    await tts().stop();
    providers.dispose();
    await title.close();
    debugPlatformOverride = null;
  });

  Future<void> start(SpokenBook book, int section) async {
    final text = SectionText((await book.textOf(section))!);
    await voice().start(
      book,
      section,
      text,
      paragraph: 0,
      offset: 0,
      reader: reader,
    );
    await settle();
  }

  Future<void> end() async {
    engine.end();
    await settle();
  }

  /// The section read, and the chapters finished.
  (int?, String) at() => (now()?.section, finished.join(', '));

  final novel = _book(
    const [
      (1, null), // its cover
      (1, 'One.'),
      (1, 'One, on.'),
      (1, 'A note.'),
      (1, null),
      (2, 'Two.'),
      (3, null),
      (4, 'Four.'),
    ],
    notes: {3},
  );

  test('a chapter is finished when no more of it can be read', () async {
    await start(novel, 1);
    expect(at(), (1, ''));
    await end();
    expect(at(), (2, ''));
    // Past a note and a picture; then past a chapter of pictures.
    await end();
    expect(at(), (5, 'Chapter 1'));
    await end();
    expect(at(), (7, 'Chapter 1, Chapter 2, Chapter 3'));
    await end();
    expect(at(), (null, 'Chapter 1, Chapter 2, Chapter 3, Chapter 4'));
    expect(tts().state, TtsState.stopped);
  });

  test('the next text is ready before it is reached', () async {
    await start(novel, 1);
    expect(engine.upcoming, [(text: 'One, on.', scope: '/a.epub s2')]);
    expect(engine.kept, {'/a.epub s1', '/a.epub s2'});
    await end();
    expect(engine.upcoming, [(text: 'Two.', scope: '/a.epub s5')]);
    await end();
    await end();
    expect(engine.upcoming, isEmpty);
    expect(engine.kept, {'/a.epub s7'});
  });

  test(
    'the timer pauses at the start of the next chapter, ⏭ goes on',
    () async {
      await start(novel, 1);
      voice().setSleep(const Sleep.at(SleepEnd.chapter));
      await end();
      expect(at(), (2, ''));
      await end();
      expect(
        (at(), voice().sleeper.value, tts().state),
        ((5, 'Chapter 1'), null, TtsState.paused),
      );
      unawaited(tts().resume());
      await settle();
      expect(engine.spoken.last.text, 'Two.');
      await tts().stop();
      finished.clear();

      await start(novel, 2);
      expect(voice().sleeper.value, isNull);
      voice().setSleep(const Sleep.at(SleepEnd.chapter));
      await tts().skipNext();
      await settle();
      expect(at(), (5, 'Chapter 1'));
      expect(voice().sleeper.atAnEnd, isTrue);
    },
  );

  test('the end of the chapter is as far off as the voice needs for what is '
      'left of it', () async {
    final book = _book([(1, 'a' * 840), (1, 'b' * 840), (2, 'Two.')]);
    await start(book, 0);
    expect(now()!.toSay(0, 420), (1680, 1260));
    voice().setSleep(const Sleep.at(SleepEnd.chapter));
    // Unheard as yet, a voice is taken to say 14 letters a second.
    final sleep = voice().sleeper.value!;
    expect((sleep.length!.inSeconds, sleep.left!.inSeconds), (120, 120));
    expect(voice().sleepStops().single.name, 'this chapter');
    // Where the contents name no chapters, each section is one.
    await start(_book([(1, 'a' * 840), (1, 'b' * 840)]), 0);
    expect(now()!.toSay(0, 420), (840, 420));
  });

  test('without reading on it stops at the end of the chapter', () async {
    providers.dispose();
    providers = container(readOn: false);
    await start(novel, 1);
    await end();
    expect(at(), (2, ''));
    await end();
    expect(at(), (null, 'Chapter 1'));
    // A book whose contents name no chapters: a section is one, and the book
    // is not read until its last.
    finished.clear();
    final plain = _book(const [(1, 'A.'), (1, 'B.')]);
    await start(plain, 0);
    await end();
    expect(at(), (null, ''));
    await start(plain, 1);
    await end();
    expect(at(), (null, 'Chapter 1'));
  });

  test('stopped while the next section loads, it finishes nothing', () async {
    final loaded = Completer<void>();
    await start(
      _book(const [(1, 'A.'), (2, 'B.')], slow: {1: loaded.future}),
      0,
    );
    await end();
    expect((tts().state, now()?.section), (TtsState.playing, 0));
    await tts().stop();
    loaded.complete();
    await settle();
    expect(engine.spoken.length, 1);
    expect(now(), isNull);
  });

  group('another reader', () {
    final chapters = _book(const [(1, 'One.'), (2, 'Two.')], web: true);

    test('of the same title takes over, its chapters changed', () async {
      await start(chapters, 0);
      voice().detach(reader);
      await settle();
      expect(now()!.open, isFalse);
      final anew = _book(const [
        (9, 'New.'),
        (1, 'One.'),
        (2, 'Two.'),
      ], web: true);
      expect(voice().attach(anew, reader), isTrue);
      expect((now()!.open, now()!.section), (true, 1));
      await end();
      expect(at(), (2, 'Chapter 1'));
      expect(now()!.book, same(anew));
    });

    test('opened while the next chapter loads has it at its place', () async {
      final loaded = Completer<void>();
      await start(
        _book(
          const [(1, 'One.'), (2, 'Two.')],
          web: true,
          slow: {1: loaded.future},
        ),
        0,
      );
      voice().detach(reader);
      await end();
      final anew = _book(const [
        (9, 'New.'),
        (1, 'One.'),
        (2, 'Two.'),
      ], web: true);
      expect(voice().attach(anew, reader), isTrue);
      loaded.complete();
      await settle();
      expect(now()!.section, 2);
      expect(now()!.book, same(anew));
      expect((now()!.open, engine.spoken.last.text), (true, 'Two.'));
    });

    test('of another title or file leaves the voice alone', () async {
      await start(chapters, 0);
      voice().detach(reader);
      await settle();
      expect(
        voice().attach(_book(const [(1, 'X.')], web: true, manga: 2), reader),
        isFalse,
      );
      expect(now()!.open, isFalse);
      await start(novel, 5);
      expect(
        voice().attach(_book(const [(2, 'X.')], path: '/b.epub'), reader),
        isFalse,
      );
      expect(now()!.section, 5);
    });

    test('closing later does not take the voice from the one open', () async {
      final OpenReader other = (finish: (_) {}, shown: () => now()?.row);
      await start(chapters, 0);
      voice().attach(chapters, other);
      voice().detach(reader);
      await settle();
      expect(now()!.open, isTrue);
      await end();
      expect(finished, isEmpty);
    });
  });

  testWidgets('the sleep timer runs only while the voice reads', (
    tester,
  ) async {
    unawaited(start(novel, 1));
    await tester.pump(const Duration(seconds: 1));
    int? left() => voice().sleeper.value?.minutes;
    voice().setSleep(const Sleep.after(Duration(minutes: 2)));
    await tester.pump(const Duration(seconds: 70));
    expect(left(), 1);
    unawaited(tts().pause());
    await tester.pump(const Duration(hours: 3));
    unawaited(tts().resume());
    await tester.pump(const Duration(seconds: 40));
    expect((tts().state, left()), (TtsState.playing, 1));
    await tester.pump(const Duration(seconds: 20));
    expect((tts().state, left()), (TtsState.paused, null));
    await tester.pump(const Duration(seconds: 30)); // the audio is given back
  });

  testWidgets('play soon after the timer paused it sets it again', (
    tester,
  ) async {
    var time = DateTime(2026, 1, 1, 23);
    await tester.pumpWidget(testApp(const Scaffold()));
    unawaited(start(novel, 1));
    await tester.pump(const Duration(seconds: 1));
    voice()
      ..sleeper.clock = (() => time)
      ..setSleep(const Sleep.after(Duration(minutes: 1)));
    await tester.pump(const Duration(seconds: 61));
    expect(tts().state, TtsState.paused);
    time = time.add(const Duration(minutes: 4));
    unawaited(tts().resume());
    await tester.pump(const Duration(seconds: 1));
    expect(voice().sleeper.value?.minutes, 1);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.widget<ShioriToastCard>(find.byType(ShioriToastCard)).message,
      'Sleep timer set again: 1 min',
    );
    await tester.pump(const Duration(seconds: 61));
    expect((tts().state, voice().sleeper.value), (TtsState.paused, null));
    // Later it was not for this night.
    time = time.add(const Duration(minutes: 6));
    unawaited(tts().resume());
    await tester.pump(const Duration(seconds: 1));
    expect((tts().state, voice().sleeper.value), (TtsState.playing, null));
    await tester.pumpAndSettle(const Duration(seconds: 11));
  });

  testWidgets('where it was, and where its timer was set, outlive the app', (
    tester,
  ) async {
    final support = Directory.systemTemp.createTempSync('mangayomi-heard-');
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    messenger.setMockMethodCallHandler(paths, (_) async => support.path);
    addTearDown(() {
      messenger.setMockMethodCallHandler(paths, null);
      support.deleteSync(recursive: true);
    });
    final book = _book(const [(1, 'One.'), (2, 'Two.')], incognito: false);
    unawaited(start(book, 0));
    await tester.pump(const Duration(seconds: 1));
    ListeningMemory kept() => providers.read(listeningMemoryProvider);
    expect((kept().last!.chapterId, kept().last!.place['after']), (1, 'One.'));
    voice().setSleep(const Sleep.after(Duration(minutes: 1)));
    await tester.pump(const Duration(seconds: 61));
    expect(kept().slept!.chapterId, 1);
    await tester.pump(const Duration(seconds: 30));

    // The next start of the app has both.
    final next = ProviderContainer();
    addTearDown(next.dispose);
    next.read(listeningMemoryProvider);
    await tester.pump();
    final found = next.read(listeningMemoryProvider);
    expect((found.last!.chapterId, found.slept!.chapterId), (1, 1));
    // Stopped by hand, no bar comes back for it.
    unawaited(tts().stop());
    await tester.pump(const Duration(seconds: 1));
    expect((kept().last, kept().slept!.chapterId), (null, 1));
  });

  testWidgets('the mini bar stands in for a closed reader', (tester) async {
    final opened = <Object?>[];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              const Scaffold(bottomNavigationBar: ListeningBar()),
        ),
        GoRoute(
          path: '/novelReaderView',
          builder: (_, state) {
            opened.add(state.extra);
            return const SizedBox();
          },
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: providers,
        child: testRouterApp(router),
      ),
    );
    unawaited(start(novel, 1));
    await tester.pumpAndSettle();
    expect(find.byType(InkWell), findsNothing);
    voice().detach(reader);
    await tester.pumpAndSettle();
    expect(find.text('Chapter 1'), findsOne);
    expect(find.text('Title 1'), findsOne);
    // As a Scaffold's bar it is offered the screen, and takes its own height.
    expect(tester.getSize(find.byType(ListeningBar)).height, lessThan(100));

    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(tts().state, TtsState.paused);
    await tester.tap(find.byTooltip('Play'));
    await tester.pumpAndSettle();
    expect(tts().state, TtsState.playing);
    engine.end();
    await tester.pumpAndSettle();
    engine.end();
    await tester.pumpAndSettle();
    expect(find.text('Chapter 2'), findsOne);
    await tester.tap(find.text('Chapter 2'));
    await tester.pumpAndSettle();
    expect(opened, [2]);
    router.pop();
    await tester.pumpAndSettle();

    // A voice that fails says so and waits for play.
    engine.fail(const SpeechEngineError('no voice'));
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Read aloud failed: no voice'), findsOne);
    expect(find.byTooltip('Play'), findsOne);
    // The message lies over the capsule until it goes.
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Stop'));
    await tester.pumpAndSettle();
    expect(find.byType(InkWell), findsNothing);
    expect(tts().state, TtsState.stopped);

    // Its book deleted, the voice stops.
    unawaited(start(novel, 1));
    await tester.pumpAndSettle();
    voice().detach(reader);
    await tester.pumpAndSettle();
    title.add(novel.manga);
    await tester.pumpAndSettle();
    expect(tts().state, TtsState.playing);
    title.add(null);
    await tester.pumpAndSettle();
    expect(tts().state, TtsState.stopped);
    expect(find.byType(InkWell), findsNothing);
  });

  group('with the reader closed', () {
    late Directory dir;
    late Isar db;
    late SpokenBook book;

    setUpAll(() async => Isar.initializeIsarCore(download: true));
    setUp(() async {
      dir = await Directory.systemTemp.createTemp('mangayomi-read-aloud-');
      db = app.isar = await StorageProvider().initDB(dir.path);
      final manga = _manga(1, source: 'Demo');
      final rows = [
        for (final i in [1, 2, 3])
          Chapter(mangaId: 1, name: 'Chapter $i', url: '/$i')..id = i,
      ];
      await db.writeTxn(() async {
        await db.mangas.put(manga);
        for (final row in rows) {
          await db.chapters.put(row);
          row.manga.value = manga;
          await row.manga.save();
        }
      });
      book = SpokenBook(
        manga: manga,
        web: true,
        rows: rows,
        sectionIds: ['1', '2', '3'],
        linear: [true, true, true],
        starts: [0, 1 / 3, 2 / 3, 1],
        language: 'en',
        incognito: false,
        textOf: (i) async => '<p>The text of chapter ${rows[i].id}.</p>',
      );
    });
    tearDown(() async {
      await tts().stop();
      // What stopping wrote, before the database closes.
      await pumpEventQueue();
      await dbWriteQueue.run(() {});
      await db.close(deleteFromDisk: true);
      if (await dir.exists()) await dir.delete(recursive: true);
    });

    Chapter stored(int id) => db.chapters.getSync(id)!;

    testWidgets('after the app was closed, its bar plays it from there', (
      tester,
    ) async {
      final opened = <Object?>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) =>
                const Scaffold(bottomNavigationBar: ListeningBar()),
          ),
          GoRoute(
            path: '/novelReaderView',
            builder: (_, state) {
              opened.add((state.extra, pendingReadAloud?.play));
              return const SizedBox();
            },
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: providers,
          child: testRouterApp(router),
        ),
      );
      // Its file is its own source.
      db.writeTxnSync(
        () => db.mangas.putSync(db.mangas.getSync(1)!..isLocalArchive = true),
      );
      final memory = providers.read(listeningMemoryProvider.notifier);
      memory.keepLast((chapterId: 2, place: {'after': 'text of chapter 2.'}));
      await tester.pumpAndSettle();
      expect(find.text('Chapter 2'), findsOne);
      expect(find.byTooltip('Pause'), findsNothing);
      await tester.tap(find.byTooltip('Play'));
      await tester.pumpAndSettle();
      expect(opened, [(2, true)]);
      router.pop();
      await tester.pumpAndSettle();
      expect(pendingReadAloud, isNull);
      await tester.tap(find.byTooltip('Stop'));
      await tester.pumpAndSettle();
      expect(find.byType(InkWell), findsNothing);
    });

    test('it keeps the place, the chapters read and the history', () async {
      await start(book, 0);
      // While its reader is on the screen, that keeps the place.
      engine.hear('text');
      voice().keepPlace();
      await dbWriteQueue.run(() {});
      expect(stored(1).position, isNull);

      voice().detach(reader);
      await settle();
      await tts().pause();
      await waitUntil(() => stored(1).position != null);
      final place = jsonDecode(stored(1).position!) as Map;
      expect(place, {
        'section': '',
        'at': 4 / 22,
        'f': closeTo(4 / 66, 1e-9),
        'start': 4,
        'before': 'The ',
        'after': 'text of chapter 1.',
      });
      expect(stored(1).lastPageRead, '${4 / 22}');

      await tts().resume();
      await settle();
      await end();
      await waitUntil(() => stored(1).isRead == true);
      expect(stored(1).position, isNull);
      expect(finished, isEmpty);
      List<History> history() => db.historys.where().findAllSync();
      await waitUntil(() => history().singleOrNull?.chapterId == 2);
      // Stopped, it keeps the place in the chapter it had come to.
      engine.hear('chapter');
      await tts().stop();
      await waitUntil(() => stored(2).position != null);
      expect((jsonDecode(stored(2).position!) as Map)['start'], 12);
      expect(stored(2).isRead, isNot(true));
    });

    test('with the app hidden, an open reader does not keep the place, '
        'so it does', () async {
      void app(List<AppLifecycleState> states) => states.forEach(
        TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged,
      );
      addTearDown(
        () => app(const [
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]),
      );
      await start(book, 0);
      app(const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]);
      engine.hear('text');
      await tts().pause();
      await waitUntil(() => stored(1).position != null, what: 'the place');
    });

    test('a chapter read before is being read again as it is heard', () async {
      final read = stored(1)..isRead = true;
      await db.writeTxn(() => db.chapters.put(read));
      await start(book, 0);
      voice().detach(reader);
      await settle();
      engine.hear('text');
      await tts().pause();
      await waitUntil(() => stored(1).position != null);
      expect((stored(1).isRead, stored(1).lastPageRead), (true, '${4 / 22}'));

      await tts().resume();
      await settle();
      await end();
      await waitUntil(() => stored(1).lastPageRead == '1');
      expect(stored(1).position, isNull);
    });

    test('a re-read in a later file of a chapter counts too', () async {
      final read = stored(1)..isRead = true;
      await db.writeTxn(() => db.chapters.put(read));
      final rows = [book.rows[0], book.rows[0], book.rows[1]];
      final files = SpokenBook(
        manga: book.manga,
        web: false,
        rows: rows,
        sectionIds: ['/1', '/1b', '/2'],
        linear: [true, true, true],
        starts: [0, 0.1, 0.5, 1],
        language: 'en',
        incognito: false,
        textOf: book.textOf,
      );
      await start(files, 1);
      voice().detach(reader);
      await settle();
      engine.hear('text');
      await tts().pause();
      await waitUntil(() => stored(1).position != null);
      // How far into both files, which end where the next chapter starts.
      expect(
        double.parse(stored(1).lastPageRead!),
        closeTo((0.1 + 0.4 * 4 / 22) / 0.5, 1e-9),
      );
    });

    test('with its reader on another chapter, it keeps its own', () async {
      shown = book.rows[2];
      await start(book, 0);
      engine.hear('text');
      await tts().pause();
      await waitUntil(() => stored(1).position != null);
      expect(stored(3).position, isNull);
    });

    test('a title deleted while it is read stays deleted', () async {
      await start(book, 0);
      voice().detach(reader);
      await settle();
      // Over a second, as that is what is kept of the time listened to.
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      await db.writeTxn(() async {
        await db.mangas.clear();
        await db.chapters.clear();
      });
      await tts().stop();
      await pumpEventQueue(); // the history write it began
      await dbWriteQueue.run(() {});
      expect((db.mangas.countSync(), db.historys.countSync()), (0, 0));
    });
  });
}
