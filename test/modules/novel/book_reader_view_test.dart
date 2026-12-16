// The book reader with a stand-in for its page: what the app keeps of what the
// page reports, in the chapters and the history.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_view.dart';
import 'package:mangayomi/modules/novel/book_reader/book_server.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';

class _Platform extends InAppWebViewPlatform {
  _Page? page;

  /// Called for every build of the widget, which keeps its page.
  @override
  PlatformInAppWebViewWidget createPlatformInAppWebViewWidget(
    PlatformInAppWebViewWidgetCreationParams params,
  ) => _WebView(params, page ??= _Page(params));
}

class _WebView extends PlatformInAppWebViewWidget {
  _WebView(super.params, this.page) : super.implementation();

  final _Page page;

  @override
  T controllerFromPlatform<T>(PlatformInAppWebViewController controller) =>
      params.controllerFromPlatform!(controller) as T;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (_) {
      page.begin();
      return const SizedBox.expand();
    },
  );

  @override
  void dispose() {}
}

/// Takes the app's calls, and sends what the page would.
class _Page extends PlatformInAppWebViewController {
  _Page(this.view)
    : super.implementation(
        const PlatformInAppWebViewControllerCreationParams(id: 0),
      );

  final PlatformInAppWebViewWidgetCreationParams view;
  Function? _app;

  /// What the app called in the page, with its arguments.
  final calls = <(String, List<dynamic>)>[];
  var reloads = 0;

  Object get _controller => view.controllerFromPlatform!(this) as Object;

  void begin() {
    if (_app == null) view.onWebViewCreated!(_controller);
  }

  @override
  void addJavaScriptHandler({
    required String handlerName,
    required Function callback,
  }) => _app = callback;

  @override
  Future<dynamic> evaluateJavascript({
    required String source,
    ContentWorld? contentWorld,
  }) async {
    final call = RegExp(
      r'^globalThis\.reader\?\.(\w+)\((.*)\)$',
      dotAll: true,
    ).firstMatch(source)!;
    calls.add((call[1]!, jsonDecode('[${call[2]}]') as List));
  }

  @override
  Future<void> reload() async => reloads++;

  @override
  void dispose({bool isKeepAlive = false}) {}

  void send(String type, [Map<String, Object?> message = const {}]) =>
      _app!(<dynamic>[
        <String, dynamic>{'type': type, ...message},
      ]);

  /// Chapter [index] is on the screen from [at] of it, for [reason].
  void show(int index, double at, String reason, {bool? end, bool? failed}) =>
      send('relocate', {
        'index': index,
        'fraction': (index + at) / 3,
        'sectionFraction': at,
        'stored': 'epubcfi(/4/${index + 1}:${(at * 100).round()})',
        'cfi': 'epubcfi(/6/${index + 1}!/4)',
        'reason': reason,
        'atEnd': false,
        'sectionEnd': ?end,
        'failed': ?failed,
      });

  void die() => view.onWebContentProcessDidTerminate!(_controller);
}

void main() {
  final platform = _Platform();
  late Directory dir;
  late Isar db;
  late GoRouter router;

  setUpAll(() async {
    InAppWebViewPlatform.instance = platform;
    KeepAwake.apply = (_) async {};
    debugPlatformOverride = TargetPlatform.iOS;
    await Isar.initializeIsarCore(download: true);
    await BookServer.instance;
  });

  tearDownAll(() => debugPlatformOverride = null);

  Chapter stored(int id) => db.chapters.getSync(id)!;
  String? cfiOf(int id) => switch (stored(id).position) {
    final position? => (jsonDecode(position) as Map)['cfi'] as String,
    null => null,
  };
  int? history() => db.historys.where().findAllSync().singleOrNull?.chapterId;

  /// Lets the app write what it has, as after a second's reading.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    // Each of these ends after the writes queued so far, which may queue more.
    for (var i = 0; i < 4; i++) {
      var written = false;
      unawaited(dbWriteQueue.run(() => written = true));
      await pumpUntil(tester, () => written);
    }
  }

  Future<void> close(WidgetTester tester) async {
    while (router.canPop()) {
      router.pop();
      await settle(tester);
    }
  }

  /// Opens chapter [id] of a web novel of three, the second one's place kept.
  Future<_Page> open(WidgetTester tester, int id) async {
    await tester.runAsync(() async {
      dir = await Directory.systemTemp.createTemp('mangayomi-book-reader-');
      db = app.isar = await StorageProvider().initDB(dir.path);
      final manga = Manga(
        source: 'Demo',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: null,
        lang: 'en',
        link: '/novel',
        name: 'Novel',
        status: Status.ongoing,
        description: '',
        sourceId: null,
        itemType: ItemType.novel,
      )..id = 1;
      await db.writeTxn(() async {
        await db.settings.put(Settings());
        await db.mangas.put(manga);
        for (var i = 1; i <= 3; i++) {
          final row =
              Chapter(
                  mangaId: 1,
                  name: 'Chapter $i',
                  url: '/$i',
                  lastPageRead: i == 2 ? '0.7' : '',
                )
                ..id = i
                ..position = i == 2 ? '{"cfi":"epubcfi(/4/2:70)"}' : null;
          await db.chapters.put(row);
          row.manga.value = manga;
          await row.manga.save();
        }
      });
    });
    platform.page = null;
    router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold()),
        GoRoute(
          path: '/novelReaderView',
          builder: (_, state) => BookReaderView(chapterId: state.extra as int),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    unawaited(router.push('/novelReaderView', extra: id));
    await pumpUntil(tester, () => platform.page != null);
    return platform.page!;
  }

  const opened = <String, Object?>{
    'title': '',
    'sectionIds': ['0', '1', '2'],
    'linear': [true, true, true],
    'starts': [0, 1 / 3, 2 / 3, 1],
  };

  /// Opens it as [open] does, and has the page say the book is there.
  Future<_Page> openAndShow(WidgetTester tester, int id) async {
    final page = await open(tester, id);
    page.send('ready');
    await settle(tester);
    page
      ..send('opened', opened)
      ..show(id - 1, 0, 'navigation');
    await settle(tester);
    return page;
  }

  /// Takes [steps] on an iPhone, then closes the reader and the database.
  void journey(String name, Future<void> Function(WidgetTester) steps) =>
      testWidgets(name, (tester) async {
        try {
          await steps(tester);
        } finally {
          await close(tester);
          // The app's write queue outlives the test, whose clock then stands
          // still: its last future has to be one of the real clock's.
          await tester.runAsync(() async => unawaited(dbWriteQueue.run(() {})));
          await unmountAndClose(tester, db);
          await tester.runAsync(() => dir.delete(recursive: true));
        }
      });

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

  journey('at the end it offers a chapter that came meanwhile', (tester) async {
    final page = await openAndShow(tester, 3);
    await tester.runAsync(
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
