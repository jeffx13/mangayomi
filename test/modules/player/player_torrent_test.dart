import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/player/anime_player_view.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_until.dart';
import '../../support/test_app.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    try {
      await Isar.initializeIsarCore(download: true);
    } finally {
      HttpOverrides.global = overrides;
    }
  });

  testWidgets('a torrent left while it loads is removed once it is there', (
    tester,
  ) async {
    final removed = <String>[];
    final overrides = HttpOverrides.current;
    HttpOverrides.global = null;
    addTearDown(() => HttpOverrides.global = overrides);
    final directory = Directory.systemTemp.createTempSync('player_torrent');
    addTearDown(() => directory.deleteSync(recursive: true));
    final server = (await tester.runAsync(
      () => HttpServer.bind(InternetAddress.loopbackIPv4, 0),
    ))!;
    addTearDown(() => server.close(force: true));
    server.listen((request) {
      if (request.method == 'DELETE') {
        removed.add(request.uri.queryParameters['infohash']!);
      }
      request.response.close();
    });

    isar = Isar.openSync(
      [MangaSchema, ChapterSchema, SettingsSchema, HistorySchema],
      directory: directory.path,
      name: 'player_torrent',
    );
    final episode = Chapter(id: 1, mangaId: 1, name: 'Episode 1', url: '/1');
    isar.writeTxnSync(() {
      isar.settings.putSync(Settings()..btServerPort = server.port);
      final manga = Manga(
        id: 1,
        source: 'torrent',
        author: '',
        artist: '',
        genre: const [],
        imageUrl: null,
        lang: 'en',
        link: '/show',
        name: 'Show',
        status: Status.ongoing,
        description: '',
        sourceId: 1,
        itemType: ItemType.anime,
      )..lastUpdate = 1;
      isar.mangas.putSync(manga);
      isar.chapters.putSync(episode..manga.value = manga);
      episode.manga.saveSync();
    });

    final coming = Completer<(List<Never>, bool, List<String>, Directory?)>();
    Widget app(Widget page) => ProviderScope(
      overrides: [
        getVideoListProvider.overrideWith((ref, _) {
          ref.keepAlive();
          return coming.future;
        }),
      ],
      child: testApp(page, theme: testTheme(brightness: Brightness.dark)),
    );
    await tester.pumpWidget(app(const AnimePlayerView(episodeId: 1)));
    await tester.pump();
    await tester.pumpWidget(app(const SizedBox()));
    expect(removed, isEmpty);

    final hash = 'a' * 40;
    coming.complete((const <Never>[], false, [hash], null));
    await pumpUntil(tester, () => removed.isNotEmpty);
    expect(removed, [hash]);
    // The answer comes on real time, then the connection idles on the test's.
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await tester.pump(const Duration(seconds: 20));
    await unmountAndClose(tester, isar);
  });
}
