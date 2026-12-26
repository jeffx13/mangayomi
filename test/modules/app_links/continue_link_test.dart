import 'dart:async';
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
import 'package:mangayomi/models/sync_preference.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/modules/app_links/deep_links.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/join_host.dart';
import 'package:mangayomi/modules/onboarding/providers/onboarding_state_provider.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/reader/reading_note.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/test_app.dart';
import '../../support/test_paths.dart';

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
        SyncPreferenceSchema,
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
    links.success('tabiyomi://continue');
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
    links.success('tabiyomi://continue?again');
    await tester.pumpAndSettle();
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('More'), findsOneWidget);
    expect(opened, [22]);
  });

  testWidgets('a start soon after the app was closed opens the chapter again, '
      'once unlocked, but not over an opened file', (tester) async {
    useTestFolders();
    debugPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugPlatformOverride = null);
    final router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: '/more',
      routes: [
        GoRoute(path: '/more', builder: (_, _) => const Text('More')),
        GoRoute(
          path: '/mangaReaderView',
          builder: (_, state) => Text('Reader ${state.extra}'),
        ),
      ],
    );
    var locked = true;
    final container = ProviderContainer(
      overrides: [
        routerProvider.overrideWithValue(router),
        appLockedProvider.overrideWith((_) => locked),
        onboardingCompletedStateProvider.overrideWithBuild((_, _) => true),
      ],
    );
    addTearDown(container.dispose);
    late DeepLinks deepLinks;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, child) {
            deepLinks = DeepLinks(ref);
            return child!;
          },
          child: testRouterApp(router),
        ),
      ),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    final file = (await tester.runAsync(ReadingNote.file))!;
    ReadingNote.write(file, app.isar.chapters.getSync(22)!);
    unawaited(deepLinks.reopenReading());
    await tester.pumpAndSettle();
    expect(find.textContaining('Reader'), findsNothing);
    expect(file.existsSync(), isFalse);

    locked = false;
    container.invalidate(appLockedProvider);
    deepLinks.continueIfAsked();
    await tester.pumpAndSettle();
    // The one history has for the noted title.
    expect(find.text('Reader 21'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();

    ReadingNote.write(file, app.isar.chapters.getSync(12)!);
    deepLinks.leadElsewhere();
    unawaited(deepLinks.reopenReading());
    await tester.pumpAndSettle();
    expect(find.text('More'), findsOneWidget);
    expect(find.textContaining('Reader'), findsNothing);
    debugPlatformOverride = null;
  });

  testWidgets("a title's link leaves the player it arrives over", (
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
    final router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: '/more',
      routes: [
        GoRoute(path: '/more', builder: (_, _) => const Text('More')),
        GoRoute(
          path: '/animePlayerView',
          builder: (_, _) => const Text('Player'),
        ),
        GoRoute(
          path: '/manga-reader/detail',
          builder: (_, state) => Text('Title ${state.extra}'),
        ),
      ],
    );
    final container = ProviderContainer(
      overrides: [
        routerProvider.overrideWithValue(router),
        appLockedProvider.overrideWith((_) => false),
      ],
    );
    addTearDown(container.dispose);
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
    router.push('/animePlayerView');
    await tester.pumpAndSettle();
    // A sheet of the player's.
    showDialog<void>(
      context: navigatorKey.currentContext!,
      builder: (_) => const Text('Sheet'),
    );
    await tester.pumpAndSettle();

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    links.success('tabiyomi://title?id=1');
    await tester.pumpAndSettle();
    expect(find.text('Title 1'), findsOneWidget);
    expect(find.text('Player', skipOffstage: false), findsNothing);
    expect(find.text('Sheet', skipOffstage: false), findsNothing);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('More'), findsOneWidget);
  });

  testWidgets('a sync invite asks on the sync page before anything is sent', (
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
    final router = GoRouter(
      navigatorKey: navigatorKey,
      initialLocation: '/more',
      routes: [
        GoRoute(path: '/more', builder: (_, _) => const Text('More')),
        GoRoute(
          path: '/deviceSync',
          builder: (_, _) => const Scaffold(body: Text('Sync page')),
        ),
      ],
    );
    var welcomed = true;
    final container = ProviderContainer(
      overrides: [
        routerProvider.overrideWithValue(router),
        appLockedProvider.overrideWith((_) => false),
        onboardingCompletedStateProvider.overrideWithBuild((_, _) => welcomed),
      ],
    );
    addTearDown(container.dispose);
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
          child: testRouterApp(router),
        ),
      ),
    );
    deepLinks.listen();
    addTearDown(deepLinks.dispose);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    final invite = PairingInvite(
      addresses: const ['https://10.0.0.2:53319'],
      fingerprint: 'A' * 64,
      code: 'ABCD-EFGH-JKMN',
    );
    links.success(invite.toLink());
    await tester.pumpAndSettle();
    expect(find.text('Sync page'), findsOneWidget);
    expect(find.textContaining('10.0.0.2:53319'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(app.isar.syncPreferences.getSync(1), isNull);

    // Hosting here, the link still says who asks before anything stops.
    app.isar.writeTxnSync(
      () => app.isar.syncPreferences.putSync(
        SyncPreference(syncId: 1, hostEnabled: true),
      ),
    );
    links.success('${invite.toLink()}&hosting');
    await tester.pumpAndSettle();
    expect(find.textContaining('10.0.0.2:53319'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(app.isar.syncPreferences.getSync(1)!.hostEnabled, isTrue);

    // During the first run the welcome screens take it over.
    welcomed = false;
    container.invalidate(onboardingCompletedStateProvider);
    router.pop();
    await tester.pumpAndSettle();
    links.success('${invite.toLink()}&again');
    await tester.pumpAndSettle();
    expect(container.read(linkedInviteProvider)?.code, invite.code);
    expect(find.text('Sync page'), findsNothing);
  });

  testWidgets('a repository link that starts the app asks once there is a '
      'page', (tester) async {
    late MockStreamHandlerEventSink links;
    tester.binding.defaultBinaryMessenger.setMockStreamHandler(
      const EventChannel('com.llfbandit.app_links/events'),
      MockStreamHandler.inline(
        onListen: (_, events) {
          links = events;
        },
      ),
    );
    final router = GoRouter(
      navigatorKey: navigatorKey,
      routes: [GoRoute(path: '/', builder: (_, _) => const Text('Home'))],
    );
    final started = ValueNotifier(false);
    addTearDown(started.dispose);
    late DeepLinks deepLinks;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [routerProvider.overrideWithValue(router)],
        child: Consumer(
          builder: (context, ref, child) {
            deepLinks = DeepLinks(ref);
            return child!;
          },
          child: ValueListenableBuilder(
            valueListenable: started,
            builder: (_, on, _) =>
                on ? testRouterApp(router) : const SizedBox(),
          ),
        ),
      ),
    );
    deepLinks.listen();
    addTearDown(deepLinks.dispose);
    links.success(
      'tabiyomi://add-repo?repo_name=Repo'
      '&manga_url=https://example.test/index.json',
    );
    await tester.idle();
    started.value = true;
    await tester.pumpAndSettle();
    expect(find.text('https://example.test/index.json'), findsOneWidget);
  });
}
