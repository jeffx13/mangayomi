import 'package:mangayomi/services/sync_host/sync_host_controller.dart';
import 'package:mangayomi/services/http/webview_server.dart';

import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/modules/library/widgets/library_update_runner.dart';
import 'package:mangayomi/modules/app_links/deep_links.dart';
import 'package:mangayomi/modules/app_links/open_files.dart';
import 'package:mangayomi/modules/book_reader/paragraph_translations.dart';
import 'package:mangayomi/modules/main_view/app_background_work.dart';
import 'package:mangayomi/modules/main_view/app_frame.dart';
import 'package:mangayomi/modules/main_view/app_scroll_behavior.dart';
import 'package:mangayomi/modules/main_view/controllers/main_screen_lifecycle_mixin.dart';
import 'package:mangayomi/modules/player/mpv_config.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/launch_queue.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/providers/tracker_sync.dart';
import 'package:mangayomi/providers/theme_mode_state_provider.dart';
import 'package:mangayomi/providers/theme_provider.dart';
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/backup_exclusion.dart';
import 'package:mangayomi/services/crash_native.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/services/get_chapter_pages.dart'
    show clearArchivePages;
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/services/local_books/opened_files.dart';
import 'package:mangayomi/services/m_extension_server.dart';
import 'package:mangayomi/services/new_chapters/new_chapters.dart';
import 'package:mangayomi/services/secure_screen.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/services/torrent_server.dart';
import 'package:mangayomi/startup.dart';
import 'package:mangayomi/utils/app_identity.dart';
import 'package:mangayomi/utils/app_lock.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/rotation_lock.dart';
import 'package:mangayomi/utils/window_geometry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:window_manager/window_manager.dart';

export 'package:mangayomi/background_check.dart' show backgroundCheck;
export 'package:mangayomi/repositories/db.dart';
export 'package:mangayomi/services/discord_rpc.dart' show discordRpc;
export 'package:mangayomi/services/http/m_client.dart' show webViewEnvironment;

/// What the app was started with: on a desktop, files to open.
var _arguments = const <String>[];

void main(List<String> args) async {
  _arguments = args;
  // Zone-level catch-all for anything that slips through both layers
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      RotationLock.start();

      // Widget-layer errors (build / layout / paint)
      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details); // keep default red-screen in debug
        AppLogger.log(
          'FlutterError: ${details.exceptionAsString()}\n${details.stack}',
          logLevel: LogLevel.error,
        );
        CrashReports.record(
          source: 'FlutterError',
          error: details.exceptionAsString(),
          stack: details.stack,
        );
      };

      // Async errors that escape the Flutter framework (PlatformDispatcher)
      PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
        AppLogger.log(
          'PlatformDispatcher error: $error\n$stack',
          logLevel: LogLevel.error,
        );
        CrashReports.record(
          source: 'PlatformDispatcher',
          error: error,
          stack: stack,
        );
        return true; // handled — prevent app termination
      };

      final storage = StorageProvider();
      // Caught errors are kept for everyone, unlike the log behind "Enable
      // logs"; earlier ones are held in memory until here.
      unawaited(
        storage
            .getDefaultDirectory()
            .then((directory) async {
              await CrashReports.init(directory);
              // After CrashReports, because a native crash from the last run
              // is recorded into it.
              await NativeCrashHandler.init(directory);
            })
            .catchError((_) {}),
      );
      // The background work notification's buttons reach the app through
      // this port.
      if (isAndroid) FlutterForegroundTask.initCommunicationPort();
      await startApp(const MyApp());
    },
    (Object error, StackTrace stack) {
      AppLogger.log(
        'runZonedGuarded error: $error\n$stack',
        logLevel: LogLevel.error,
      );
      CrashReports.record(
        source: 'runZonedGuarded',
        error: error,
        stack: stack,
      );
    },
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp>
    with WidgetsBindingObserver, WindowListener {
  late final DeepLinks _deepLinks;
  late final AppBackgroundWork _work;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!isMobile) windowManager.addListener(this);
    initializeDateFormatting();
    // Like the app's other numbers.
    for (final locale in AppLocalizations.supportedLocales) {
      DateFormat.useNativeDigitsByDefaultFor(locale.languageCode, false);
    }
    ref.listenManual(
      secureScreenOnProvider,
      (_, secure) => SecureScreen.apply(secure),
      fireImmediately: true,
    );
    _work = AppBackgroundWork(ProviderScope.containerOf(context, listen: false))
      ..start();
    _deepLinks = DeepLinks(ref)..listen();
    unawaited(_deepLinks.reopenReading());
    ref.listenManual(
      l10nLocaleStateProvider,
      (_, locale) => DeepLinks.offerContinue(
        lookupAppLocalizations(
          basicLocaleListResolution([
            locale,
          ], AppLocalizations.supportedLocales),
        ).continue_reading,
      ),
      fireImmediately: true,
    );
    OpenedFiles.listen((files) {
      _deepLinks.leadElsewhere();
      openFiles(ref, files, beforeRestore: _deepLinks.leaveReading);
    });
    if (isDesktop) {
      if (filesAmong(_arguments) case final files when files.isNotEmpty) {
        _deepLinks.leadElsewhere();
        unawaited(openFiles(ref, files));
      }
    }
    if (ref.read(useMpvConfigStateProvider)) unawaited(setupMpvConfig());

    _queueLaunch();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      MExtensionServerPlatform(ref).startServer();
    });
  }

  /// What the start puts off, in turn: what is seen first, then downloads and
  /// the library update, then the housekeeping.
  void _queueLaunch() {
    final queue = ref.read(launchQueueProvider);
    void add(String source, FutureOr<void> Function() step) =>
        queue.add(source, () {
          if (mounted) return step();
        });
    // The first page is drawn and its covers read before any of it.
    add('start', () => Future<void>.delayed(const Duration(seconds: 2)));
    add('local folders', _scanLocalFolders);
    // Brings in what other devices did while the app was closed.
    add('sync', () => syncIfIdle(ref));
    // Resume what the queue held when the app last closed, unless paused.
    add('downloads', _work.startDownloads);
    add('library update', _autoUpdateLibrary);
    add('trackers', () => refreshTrackers(ref, mounted: () => mounted));
    add('reader leftovers', clearArchivePages);
    add('torrent leftovers', MTorrentServer().sweepLeftovers);
    add('backup exclusion', excludeDownloadsFromBackup);
    add(
      'translations',
      () async => deleteStrayTranslations(
        await getApplicationSupportDirectory(),
        (id) => mangaRepository.findById(id) != null,
      ),
    );
  }

  /// When the app last left the screen, for the lock delay.
  DateTime? _backgroundedAt;

  /// So books added in Files or on another device show up on return.
  Future<void> _scanLocalFolders() => ref.read(localScanProvider)();

  /// Covers the app switcher's preview of a secure screen or a locked app.
  bool _obscured = false;

  DateTime _lookedAt = DateTime(0);

  /// The scheduled library refresh, when due, else a look for what is expected
  /// by now; starts the download queue when new chapters were queued.
  Future<void> _autoUpdateLibrary() async {
    _lookedAt = DateTime.now();
    final container = ProviderScope.containerOf(context, listen: false);
    final result = await ref
        .read(libraryUpdateProvider.notifier)
        .autoUpdateIfDue(onCheck: updateAfterCheck(container));
    final queued =
        result?.queued ??
        await lookForDue(
          container,
          links: await Connectivity().checkConnectivity(),
        );
    if (!mounted || queued == 0) return;
    _work.runDownloads();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // iOS takes the app switcher's preview as the app goes inactive.
    if (isIOS) {
      final obscured = state != AppLifecycleState.resumed;
      if (obscured != _obscured) setState(() => _obscured = obscured);
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (isLinux) {
        return;
      }
      // Sends this device's changes before iOS suspends the app, also when it
      // locks on leaving.
      if (_backgroundedAt == null) unawaited(syncIfIdle(ref));
      // Running downloads and library updates would fail once iOS suspends the
      // app, so they stop first, still queued.
      if (isIOS) _work.leave();
      unawaited(syncNewChapterBadge());
      // Lock the app when going to background (if lock is enabled), or note
      // when it left for a lock delay to count from.
      _backgroundedAt ??= DateTime.now();
      final lockEnabled = ref.read(appLockEnabledStateProvider);
      if (lockEnabled && ref.read(appLockDelayStateProvider) == 0) {
        ref.read(appUnlockedStateProvider.notifier).lock();
      }
    } else if (state == AppLifecycleState.resumed) {
      final wasAway = _backgroundedAt != null;
      _work.comeBack();
      if (ref.read(appLockEnabledStateProvider) &&
          shouldLockOnResume(
            delayMinutes: ref.read(appLockDelayStateProvider),
            backgroundedAt: _backgroundedAt,
            now: DateTime.now(),
          )) {
        ref.read(appUnlockedStateProvider.notifier).lock();
      }
      _backgroundedAt = null;
      // A session that stays open for days would otherwise never refresh; a
      // moment in Control Center or another window asks for nothing.
      if (wasAway ||
          DateTime.now().difference(_lookedAt) > const Duration(minutes: 10)) {
        unawaited(_autoUpdateLibrary());
      }
      // After a call, the app switcher or Face ID alone, the sync interval
      // decides.
      unawaited(wasAway ? syncIfIdle(ref) : autoSyncIfDue(ref));
      if (wasAway) {
        if (isIOS) {
          unawaited(
            ref.read(syncHostControllerProvider.notifier).listenAgain(),
          );
        }
        unawaited(_scanLocalFolders());
        checkUpdatesAfterAway(ref);
        // What a tracker did not take waited for this, or for the network.
        unawaited(ref.read(trackerSyncProvider.notifier).retryPending());
      }
      _deepLinks.continueIfAsked();
    }
  }

  @override
  Widget build(BuildContext context) {
    final followSystem = ref.watch(followSystemThemeStateProvider);
    final forcedDark = ref.watch(themeModeStateProvider);
    final themeMode = followSystem
        ? ThemeMode.system
        : (forcedDark ? ThemeMode.dark : ThemeMode.light);
    final locale = ref.watch(l10nLocaleStateProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      theme: ref.watch(lightThemeProvider),
      darkTheme: ref.watch(darkThemeProvider),
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      locale: locale,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => AppFrame(
        router: router,
        obscured: _obscured,
        // Nothing syncs or updates behind the lock screen.
        onUnlocked: () {
          unawaited(syncIfIdle(ref));
          unawaited(_autoUpdateLibrary());
          _deepLinks.continueIfAsked();
        },
        child: child,
      ),
      routeInformationParser: router.routeInformationParser,
      routerDelegate: router.routerDelegate,
      routeInformationProvider: router.routeInformationProvider,
      title: appName,
      scrollBehavior: const AppScrollBehavior(),
    );
  }

  @override
  void dispose() {
    _work.dispose();
    WidgetsBinding.instance.removeObserver(this);
    if (!isMobile) {
      windowManager.removeListener(this);
      unawaited(WindowGeometryStore.save());
    }
    MExtensionServerPlatform(ref).stopServer();
    _deepLinks.dispose();
    discordRpc?.destroy();
    stopwebviewServer();
    AppLogger.dispose();
    super.dispose();
  }

  // Linux sends only `resize`/`move`, at each step; Windows and macOS also
  // `resized`/`moved` once it settles.
  @override
  void onWindowResize() => WindowGeometryStore.scheduleSave();

  @override
  void onWindowResized() => WindowGeometryStore.scheduleSave();

  @override
  void onWindowMove() => WindowGeometryStore.scheduleSave();

  @override
  void onWindowMoved() => WindowGeometryStore.scheduleSave();

  @override
  Future<void> onWindowClose() async {
    // Awaited: on Linux the exit below would otherwise come first.
    await WindowGeometryStore.save();
    // Workaround for libepoxy error when closing app; caused by media-kit
    if (isLinux) exit(0);
  }
}
