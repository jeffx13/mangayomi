import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/book_reader/book_reader_view.dart';
import 'package:mangayomi/modules/book_reader/book_server.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/services/get_html_content.dart';
import 'package:mangayomi/services/update_manga_detail_providers.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_speech_engine.dart';
import '../../support/pump_until.dart';
import '../../support/test_app.dart';
import '../../support/test_db.dart';
import '../../support/test_paths.dart';

class FakeReaderPlatform extends InAppWebViewPlatform {
  FakePage? page;

  @override
  PlatformInAppWebViewWidget createPlatformInAppWebViewWidget(
    PlatformInAppWebViewWidgetCreationParams params,
  ) => _WebView(params, page ??= FakePage(params));
}

class _WebView extends PlatformInAppWebViewWidget {
  _WebView(super.params, this.page) : super.implementation();

  final FakePage page;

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

class FakePage extends PlatformInAppWebViewController {
  FakePage(this.view)
    : super.implementation(
        const PlatformInAppWebViewControllerCreationParams(id: 0),
      );

  final PlatformInAppWebViewWidgetCreationParams view;
  Function? _app;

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

  /// The turns the app asked for under its curl, and the page it pictures.
  final turns = <(bool, bool)>[];
  Uint8List? picture;

  String? whole;

  /// What the page answers when its text up to the page is asked for.
  Object? story;

  @override
  Future<CallAsyncJavaScriptResult?> callAsyncJavaScript({
    required String functionBody,
    Map<String, dynamic> arguments = const <String, dynamic>{},
    ContentWorld? contentWorld,
  }) async {
    if (arguments['name'] == 'picture') {
      return CallAsyncJavaScriptResult(value: whole);
    }
    if (arguments['name'] == 'storyText') {
      return CallAsyncJavaScriptResult(value: story);
    }
    if (!functionBody.contains('turnNow')) {
      return CallAsyncJavaScriptResult(value: 'none'); // nothing beside
    }
    final forward = arguments['forward'] as bool;
    final provisional = arguments['provisional'] as bool;
    turns.add((forward, provisional));
    // Chapter one's last screen, or back to the start of chapter two.
    forward ? show(1, 0, 'page') : show(0, 0.9, 'page', end: true);
    return CallAsyncJavaScriptResult(value: true);
  }

  @override
  Future<Uint8List?> takeScreenshot({
    ScreenshotConfiguration? screenshotConfiguration,
  }) async => picture;

  @override
  Future<void> reload() async => reloads++;

  @override
  void dispose({bool isKeepAlive = false}) {}

  dynamic send(String type, [Map<String, Object?> message = const {}]) =>
      _app!(<dynamic>[
        <String, dynamic>{'type': type, ...message},
      ]);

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

final platform = FakeReaderPlatform();
late Directory dir;
late Isar db;
late GoRouter router;

Chapter stored(int id) => db.chapters.getSync(id)!;
String? cfiOf(int id) => switch (stored(id).position) {
  final position? => (jsonDecode(position) as Map)['cfi'] as String,
  null => null,
};
int? history() => db.historys.where().findAllSync().singleOrNull?.chapterId;
Uint8List? curlPicture;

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

Future<void> Function()? refreshed;

Future<FakePage> open(WidgetTester tester, int id, {String? options}) async {
  await tester.runAsync(() async {
    dir = testFolder();
    db = await openTestDb();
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
      await db.settings.put(Settings()..bookReaderOptions = options);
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
      GoRoute(
        path: '/manga-reader/detail',
        builder: (_, _) => const Scaffold(body: Text('The title')),
      ),
    ],
  );
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        updateMangaDetailProvider.overrideWith((_, _) async {
          await refreshed?.call();
        }),
        getHtmlContentProvider.overrideWith(
          (_, _) async => (
            '<body><p>First paragraph.</p><p>Second paragraph.</p></body>',
            null,
          ),
        ),
      ],
      child: testRouterApp(router),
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

Future<FakePage> openAndShow(
  WidgetTester tester,
  int id, {
  String? options,
}) async {
  final page = await open(tester, id, options: options);
  page.picture = curlPicture;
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
        // The write queue outlives the test: end it on the real clock.
        await tester.runAsync(() async => unawaited(dbWriteQueue.run(() {})));
        await unmountAndClose(tester, db);
        await tester.runAsync(() => dir.delete(recursive: true));
      }
    });

FakeEngine voice(WidgetTester tester) {
  final engine = FakeEngine();
  NovelTtsService.instance = NovelTtsService(engine: engine);
  const playing = MethodChannel('com.kodjodevf.mangayomi.now_playing');
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(playing, (_) async => null);
  addTearDown(() => messenger.setMockMethodCallHandler(playing, null));
  return engine;
}

BookReaderState reader(WidgetTester tester) =>
    tester.state(find.byType(BookReaderView));

void useReader() {
  setUpAll(() async {
    InAppWebViewPlatform.instance = platform;
    KeepAwake.apply = (_) async {};
    debugPlatformOverride = TargetPlatform.iOS;

    await BookServer.instance;
  });
  tearDownAll(() => debugPlatformOverride = null);
  setUp(() {
    refreshed = null;
    curlPicture = null;
  });
}
