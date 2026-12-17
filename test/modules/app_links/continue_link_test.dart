import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:isar_community/isar.dart';
import 'package:mangayomi/main.dart' as app;
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/app_links/deep_links.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/router/router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  late Directory directory;

  setUpAll(() => Isar.initializeIsarCore(download: true));

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('mangayomi-continue-');
    app.isar = await Isar.open(
      [
        MangaSchema,
        ChapterSchema,
        HistorySchema,
        SettingsSchema,
        SourceSchema,
        TrackSchema,
        DownloadSchema,
      ],
      directory: directory.path,
      name: 'continue_link_test',
    );
    await app.isar.writeTxn(() async {
      await app.isar.settings.put(Settings());
      for (final (id, title) in [(1, 'Older'), (2, 'Last')]) {
        final manga = Manga(
          id: id,
          name: title,
          source: 'local',
          sourceId: null,
          author: '',
          artist: '',
          genre: const [],
          imageUrl: '',
          lang: '',
          link: '',
          status: Status.ongoing,
          description: '',
          isLocalArchive: true,
        );
        await app.isar.mangas.put(manga);
        for (final number in [1, 2]) {
          final chapter = Chapter(
            id: id * 10 + number,
            mangaId: id,
            name: 'Chapter $number',
            isRead: number == 1,
          )..manga.value = manga;
          await app.isar.chapters.put(chapter);
          await chapter.manga.save();
        }
        await app.isar.historys.put(
          History(
            itemType: ItemType.manga,
            chapterId: id * 10 + 1,
            mangaId: id,
            date: '170000000000$id',
          ),
        );
      }
    });
  });

  tearDown(() async {
    await app.isar.close(deleteFromDisk: true);
    await directory.delete(recursive: true);
  });

  testWidgets('continue opens the last title, once the app is unlocked', (
    tester,
  ) async {
    late MockStreamHandlerEventSink links;
    tester.binding.defaultBinaryMessenger.setMockStreamHandler(
      const EventChannel('com.llfbandit.app_links/events'),
      MockStreamHandler.inline(
        onListen: (_, events) {
          links = events;
        },
      ),
    );
    final opened = <Object?>[];
    final router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: '/more',
      routes: [
        GoRoute(path: '/more', builder: (_, _) => const Text('More')),
        GoRoute(
          path: '/mangaReaderView',
          builder: (_, state) {
            if (!opened.contains(state.extra)) opened.add(state.extra);
            return Text('Reader ${state.extra}');
          },
        ),
      ],
    );
    var locked = false;
    final container = ProviderContainer(
      overrides: [
        routerProvider.overrideWithValue(router),
        appLockedProvider.overrideWith((_) => locked),
      ],
    );
    addTearDown(container.dispose);
    void lock(bool on) {
      locked = on;
      container.invalidate(appLockedProvider);
    }

    container.listen(routerCurrentLocationStateProvider, (_, _) {});
    late DeepLinks deepLinks;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, child) {
            deepLinks = DeepLinks(ref);
            return child!;
          },
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );
    deepLinks.listen();
    addTearDown(deepLinks.dispose);
    await tester.pumpAndSettle();

    // A lock with a delay closes only once the app is in front.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    links.success('mangayomi://continue');
    await tester.pumpAndSettle();
    expect(opened, isEmpty, reason: 'the app is not in front yet');

    lock(true);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    deepLinks.continueIfAsked();
    await tester.pumpAndSettle();
    expect(opened, isEmpty, reason: 'the app is locked');

    lock(false);
    deepLinks.continueIfAsked();
    await tester.pumpAndSettle();
    expect(find.text('Reader 22'), findsOneWidget);

    // Coming back, and asking again with the reader open, add nothing.
    deepLinks.continueIfAsked();
    links.success('mangayomi://continue?again');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('More'), findsOneWidget);
    expect(opened, [22]);
  });
}
