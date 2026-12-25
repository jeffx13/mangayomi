import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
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

  testWidgets("back from the site's page the videos are asked for again", (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('player_web_view');
    addTearDown(() => directory.deleteSync(recursive: true));
    isar = Isar.openSync(
      [MangaSchema, ChapterSchema, SettingsSchema, SourceSchema],
      directory: directory.path,
      name: 'player_web_view',
    );
    final episode = Chapter(id: 1, mangaId: 1, name: 'Episode 1', url: '/1');
    isar.writeTxnSync(() {
      isar.settings.putSync(Settings());
      isar.sources.putSync(
        Source(id: 1, name: 'Site', lang: 'en', baseUrl: 'https://site.test')
          ..isAdded = true,
      );
      final manga = Manga(
        id: 1,
        source: 'Site',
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

    var asked = 0;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const AnimePlayerView(episodeId: 1),
        ),
        GoRoute(
          path: '/mangawebview',
          builder: (_, _) => const Text('The site'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          getVideoListProvider.overrideWith((ref, _) async {
            asked++;
            throw Exception('blocked');
          }),
        ],
        child: testRouterApp(
          router,
          theme: testTheme(brightness: Brightness.dark),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(asked, 1);

    await tester.tap(find.text('Web view'));
    await tester.pumpAndSettle();
    expect(find.text('The site'), findsOneWidget);
    router.pop();
    await pumpUntil(tester, () => asked == 2);
    await unmountAndClose(tester, isar);
  });
}
