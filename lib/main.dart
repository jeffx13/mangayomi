import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_links/app_links.dart';
import 'package:archive/archive.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mangayomi/eval/model/m_bridge.dart';
import 'package:mangayomi/models/custom_button.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/repositories/custom_button_repository.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/utils/rotation_lock.dart';
import 'package:mangayomi/repositories/track_repository.dart';
export 'package:mangayomi/repositories/db.dart';
export 'package:mangayomi/services/http/m_client.dart' show webViewEnvironment;
import 'package:mangayomi/models/track.dart' as track;
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/storage_usage.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/onboarding/onboarding_screen.dart';
import 'package:mangayomi/modules/onboarding/providers/onboarding_state_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/providers/theme_mode_state_provider.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/utils/legacy_material.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/services/sync_server.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/m_extension_server.dart';
import 'package:mangayomi/src/rust/frb_generated.dart';
import 'package:mangayomi/services/discord_rpc.dart';
import 'package:mangayomi/services/crash_native.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/client_id.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/url_protocol/api.dart';
import 'package:mangayomi/providers/theme_provider.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart';
import 'package:mangayomi/utils/app_lock.dart';
import 'package:mangayomi/services/secure_screen.dart';
import 'package:mangayomi/modules/manga/download/providers/download_provider.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/background_work/download_work.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/modules/more/settings/security/app_lock_screen.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:window_manager/window_manager.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/services.dart' show rootBundle, LogicalKeyboardKey;
import 'package:mangayomi/utils/window_geometry.dart';
import 'package:mangayomi/modules/more/settings/general/providers/memory_probe_provider.dart';
import 'package:mangayomi/modules/widgets/memory_overlay.dart';
import 'package:mangayomi/core/app_layers.dart';
import 'package:mangayomi/modules/widgets/app_ui_scale.dart';
import 'package:mangayomi/providers/app_ui_scale_state_provider.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/provider_error_observer.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/startup_error_hint.dart';
import 'package:mangayomi/services/local_books/local_archive.dart';
import 'package:mangayomi/modules/manga/detail/widgets/read_action.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/services/local_books/opened_files.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/services/download_manager/download_isolate_pool.dart';
export 'package:mangayomi/services/discord_rpc.dart' show discordRpc;

void main(List<String> args) async {
  // Zone-level catch-all for anything that slips through both layers
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      RotationLock.start();

      // Cap the decoded image cache so a large library grid can't fill the
      // default 100 MB ceiling with full-resolution covers and OOM constrained
      // mobile heaps. Mobile gets a tight 64 MB; desktop keeps 256 MB.
      PaintingBinding.instance.imageCache.maximumSizeBytes = isMobile
          ? 64 << 20
          : 256 << 20;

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

      MediaKit.ensureInitialized();
      await RustLib.init();
      // Detect Android TV / leanback so the UI can branch on form factor.
      // No-op on other platforms. See #729.
      await initIsTv();
      // Expensive worker isolates start lazily on first use instead of delaying
      // the first frame.
      if (!isMobile) {
        await windowManager.ensureInitialized();
        await WindowGeometryStore.restore();
      }
      if (Platform.isWindows) {
        registerProtocolHandler("mangayomi");
      }
      final storage = StorageProvider();
      // Don't force the Android "all files access" (MANAGE_EXTERNAL_STORAGE)
      // prompt at launch. The database lives in scoped app storage, so the app
      // can start, browse and read online without it. The permission is still
      // requested lazily by `createDirectorySafely` / `initDB` the first time a
      // public path actually needs to be written (e.g. a download). See #740.
      // Caught errors are kept for everyone, unlike the verbose log behind
      // "Enable logs". Anything raised before this is held in memory and
      // written out here.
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
      Object? startupError;
      try {
        isar = await storage.initDB(null, inspector: kDebugMode);
      } catch (e, st) {
        AppLogger.log('DB init failed: $e\n$st', logLevel: LogLevel.error);
        startupError = e;
      }
      // The background work notification's buttons reach the app through
      // this port.
      if (Platform.isAndroid) FlutterForegroundTask.initCommunicationPort();
      runApp(
        startupError != null
            ? _StartupErrorApp(error: startupError.toString())
            : ProviderScope(
                observers: [ProviderErrorObserver()],
                retry: (retryCount, error) => null,
                child: MyApp(),
              ),
      );
      if (startupError == null) unawaited(_postLaunchInit(storage));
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

class _StartupErrorApp extends StatelessWidget {
  final String error;
  const _StartupErrorApp({required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Symbols.error_outline_rounded,
                  fill: 1,
                  size: 64,
                  // shiori: the startup failure screen shows before any theme loads
                  color: Colors.red,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Failed to start Mangayomi',
                  // shiori: the startup failure screen shows before any theme loads
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (startupErrorHint(error) case final hint?) ...[
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Text(hint, textAlign: TextAlign.center),
                  ),
                ],
                const SizedBox(height: 8),
                SelectableText(
                  error,
                  // shiori: the startup failure screen shows before any theme loads
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The tracker library cache moved from Hive to Isar. Remove the box Hive
/// left behind, in the directory `Hive.initFlutter` used to open it.
Future<void> _deleteLegacyHiveCache() async {
  try {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Platform.isAndroid
        ? docs.path
        : p.join(
            docs.path,
            isApple ? "databases" : p.join("Mangayomi", "databases"),
          );
    for (final name in ["tracker_library.hive", "tracker_library.lock"]) {
      final file = File(p.join(dir, name));
      if (await file.exists()) await file.delete();
    }
  } catch (error, stackTrace) {
    recordError(error, stack: stackTrace, source: 'main');
  }
}

Future<void> _postLaunchInit(StorageProvider storage) async {
  await AppLogger.init();
  // Backfills clientId on rows saved before that field existed. Runs on every
  // launch rather than gating on a version check - once caught up it's just
  // six empty indexed lookups, so there's no real cost to checking again.
  unawaited(backfillMissingClientIds());
  // Six workers, started by the first download: spawning them at launch
  // slowed startup for nothing.
  DownloadIsolatePool.configure(poolSize: 6);
  unawaited(_deleteLegacyHiveCache());
  if (isDesktop && !kDebugMode) {
    discordRpc = DiscordRPC(applicationId: "1395040506677039157");
    await discordRpc?.initialize();
  }
  await storage.deleteBtDirectory();
  await webviewServer();
  // Deferred until after runApp() creates the window: on Windows,
  // WebViewEnvironment.create() needs COM initialized on a thread with an
  // active message pump, which doesn't exist yet during main()'s pre-launch
  // setup. Running it here (post-first-frame territory) avoids the
  // "CoInitialize has not been called" PlatformException.
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    final availableVersion = await WebViewEnvironment.getAvailableVersion();
    if (availableVersion != null) {
      final document = await getApplicationDocumentsDirectory();
      webViewEnvironment = await WebViewEnvironment.create(
        settings: WebViewEnvironmentSettings(
          userDataFolder: p.join(document.path, 'flutter_inappwebview'),
        ),
      );
    }
  }
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp>
    with WidgetsBindingObserver, WindowListener {
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  Uri? lastUri;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!isMobile) windowManager.addListener(this);
    initializeDateFormatting();
    ref.listenManual(
      secureScreenOnProvider,
      (_, secure) => SecureScreen.apply(secure),
      fireImmediately: true,
    );
    _initBackgroundWork();
    // The custom DNS setting was removed: it sent every host to one address.
    if ((settingsRepository.current.customDns ?? '').isNotEmpty) {
      unawaited(settingsRepository.update((s) => s.customDns = ''));
    }
    _initDeepLinks();
    OpenedFiles.listen(_openFiles);
    if (ref.read(useMpvConfigStateProvider)) _setupMpvConfig();

    // Tracker refresh and the local-library filesystem scan compete with the
    // first paint for network/CPU; run them shortly after the UI is up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        _checkTrackerRefresh();
        _scanLocalFolders();
      });
    });

    // The scheduled library refresh, when due, and a sync, which brings in what
    // other devices did while the app was closed. They run last and quietly:
    // launch is already busy, and they read data or use the network.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 5), () {
        if (!mounted) return;
        unawaited(_autoUpdateLibrary());
        unawaited(syncIfIdle(ref));
        // Resume what the queue held when the app last closed, unless paused.
        _startDownloadQueue();
      });
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!Platform.isIOS ||
          ref.read(autoStartExtensionServerOnLaunchStateProvider)) {
        MExtensionServerPlatform(ref).startServer();
      }
      if (ref.read(clearChapterCacheOnAppLaunchStateProvider)) {
        // Watch before calling clearcache to keep it alive, so that _getTotalDiskSpace completes safely
        ref.watch(totalChapterCacheSizeStateProvider);
        ref
            .read(totalChapterCacheSizeStateProvider.notifier)
            .clearCache(showToast: false);
      }
    });
  }

  /// When the app last left the screen, for the lock delay.
  DateTime? _backgroundedAt;
  DateTime? _localScannedAt;

  /// Rescans the local folders, at most every 30 seconds, so books added to
  /// a folder in Files or on another device show up when the app returns.
  /// An unchanged folder only costs a listing.
  void _scanLocalFolders() {
    final now = DateTime.now();
    final last = _localScannedAt;
    if (last != null && now.difference(last) < const Duration(seconds: 30)) {
      return;
    }
    _localScannedAt = now;
    unawaited(ref.read(scanLocalLibraryProvider.future));
  }

  /// Whether downloads were paused before iOS suspended the app, to resume
  /// on return.
  bool _downloadsPausedForBackground = false;
  Timer? _backgroundPauseTimer;
  StreamSubscription<List<ConnectivityResult>>? _connectivity;

  void _startDownloadQueue() {
    if (!mounted || downloadsPaused.value) return;
    ref.invalidate(processDownloadsProvider());
    ref.read(processDownloadsProvider());
  }

  /// Whether the app is off screen or on its way, on iOS, where a secure
  /// screen is covered so the app switcher's preview shows nothing.
  bool _obscured = false;

  /// The scheduled library refresh, when due; starts the download queue when
  /// it queued new chapters.
  Future<void> _autoUpdateLibrary() async {
    final result = await autoUpdateLibraryIfDue(ref);
    if (!mounted || (result?.queued ?? 0) == 0) return;
    ref.invalidate(processDownloadsProvider());
    ref.read(processDownloadsProvider());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // iOS takes the app switcher's preview as the app goes inactive.
    if (Platform.isIOS) {
      final obscured = state != AppLifecycleState.resumed;
      if (obscured != _obscured) setState(() => _obscured = obscured);
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      if (Platform.isLinux) {
        return;
      }
      // The first of the two events when leaving sends this device's changes
      // before iOS suspends the app. Checked before the lock below, so it runs
      // even when the app locks on leaving, but not when it was already locked.
      if (_backgroundedAt == null) unawaited(syncIfIdle(ref));
      // iOS suspends the app about 30 seconds after it leaves, which fails
      // running downloads, so stop them first, still queued, and resume on
      // return.
      if (Platform.isIOS && _backgroundedAt == null) {
        BackgroundWork.renewIosTask();
        _backgroundPauseTimer?.cancel();
        _backgroundPauseTimer = Timer(const Duration(seconds: 20), () {
          if (downloadsPaused.value || scheduledDownloads.value.isEmpty) {
            return;
          }
          pauseDownloads(remember: false);
          _downloadsPausedForBackground = true;
        });
      }
      // Lock the app when going to background (if lock is enabled), or note
      // when it left for a lock delay to count from.
      _backgroundedAt ??= DateTime.now();
      final lockEnabled = ref.read(appLockEnabledStateProvider);
      if (lockEnabled && ref.read(appLockDelayStateProvider) == 0) {
        ref.read(appUnlockedStateProvider.notifier).lock();
      }
    } else if (state == AppLifecycleState.resumed) {
      final wasAway = _backgroundedAt != null;
      _backgroundPauseTimer?.cancel();
      if (_downloadsPausedForBackground) {
        _downloadsPausedForBackground = false;
        resumeDownloads(ref);
      }
      if (ref.read(appLockEnabledStateProvider) &&
          shouldLockOnResume(
            delayMinutes: ref.read(appLockDelayStateProvider),
            backgroundedAt: _backgroundedAt,
            now: DateTime.now(),
          )) {
        ref.read(appUnlockedStateProvider.notifier).lock();
      }
      _backgroundedAt = null;
      // Launch is the other trigger for the scheduled refresh, so without this
      // a session that stays open for days - a desktop one, typically - would
      // never run one. The interval check makes this a no-op the rest of the
      // time.
      unawaited(_autoUpdateLibrary());
      // Back from the background, sync in other devices' changes (once
      // unlocked, if the app locked); back from a call, the app switcher or
      // Face ID alone, the sync interval decides.
      unawaited(wasAway ? syncIfIdle(ref) : autoSyncIfDue(ref));
      if (wasAway) _scanLocalFolders();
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
      builder: (context, child) {
        Widget content = child ?? const SizedBox.shrink();
        // First launch of a fresh install: the app has no sources of its own,
        // so say so before dropping the user into an empty Browse. Gating here
        // rather than in the router keeps the TV shortcuts, the UI scale and
        // the toast host below wrapping it exactly as they wrap everything else.
        // Fading rather than swapping. The first run used to vanish in a
        // single frame onto whatever the router had underneath it, which is
        // also the frame the browse branch is still building in, so the end of
        // the flow was the roughest part of it.
        final onboarding = !ref.watch(onboardingCompletedStateProvider);
        content = AnimatedSwitcher(
          // shiori: the onboarding hand-off is tuned to its own fade curves
          duration: const Duration(milliseconds: 380),
          // The app fades up over most of the window while the first run
          // holds, then leaves. Crossing them evenly showed both at half
          // strength through the middle, which reads as a flicker.
          switchInCurve: const Interval(0.35, 1, curve: Curves.easeOut),
          switchOutCurve: const Interval(0, 0.5, curve: Curves.easeIn),
          child: onboarding
              ? const OnboardingScreen()
              : KeyedSubtree(key: const ValueKey('app'), child: content),
        );
        // The theme's ground behind every page: a page transition fades the
        // page it leaves, and the window's black showed through on a light
        // theme.
        content = ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: content,
        );
        // On TV, a single-line text field consumes Up/Down for the text cursor,
        // trapping focus so the remote can't reach the surrounding buttons (a
        // dialog's Cancel/Add, etc.). Remap Up/Down to move focus app-wide: a
        // no-op everywhere except inside a text field, where it frees the field.
        if (isTv) {
          content = Shortcuts(
            shortcuts: const <ShortcutActivator, Intent>{
              SingleActivator(LogicalKeyboardKey.arrowDown):
                  DirectionalFocusIntent(TraversalDirection.down),
              SingleActivator(LogicalKeyboardKey.arrowUp):
                  DirectionalFocusIntent(TraversalDirection.up),
            },
            child: content,
          );
        }
        // Normalize the TV UI to a fixed reference width so it looks consistent
        // across TVs regardless of the density the device reports. No-op off-TV.
        final scaledChild = AppUiScale(
          scale: ref.watch(appUiScaleStateProvider),
          child: content,
        );
        // bot_toast draws its toasts on the old built-in Material library,
        // as do a few other packages under it.
        final base = LegacyMaterialBridge(
          child: BotToastInit()(context, scaledChild),
        );
        final withBackHandler = !isMobile
            ? _MouseBackButtonHandler(router: router, child: base)
            : base;

        final locked =
            !Platform.isLinux &&
            ref.watch(appLockEnabledStateProvider) &&
            !ref.watch(appUnlockedStateProvider);
        return AppLayers(
          app: withBackHandler,
          covers: [
            // Nothing syncs or updates behind the lock screen, so a launch or
            // return into the locked app does both once unlocked; otherwise the
            // scheduled library refresh never ran with a lock on.
            if (locked)
              AppLockScreen(
                key: const ValueKey(AppLockScreen),
                onUnlocked: () {
                  unawaited(syncIfIdle(ref));
                  unawaited(_autoUpdateLibrary());
                },
              ),
            // Above the lock screen, because a measurement is not worth
            // taking if navigating away ends it.
            if (ref.watch(memoryOverlayVisibleProvider))
              MemoryOverlay(
                key: const ValueKey(MemoryOverlay),
                probe: ref.read(memoryProbeProvider),
                onClose: () =>
                    ref.read(memoryOverlayVisibleProvider.notifier).set(false),
              ),
            // Over everything, so the app switcher shows none of it.
            if (_obscured && ref.watch(secureScreenOnProvider))
              ColoredBox(
                key: const ValueKey('secure screen cover'),
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
          ],
        );
      },
      routeInformationParser: router.routeInformationParser,
      routerDelegate: router.routerDelegate,
      routeInformationProvider: router.routeInformationProvider,
      title: 'MangaYomi',
      scrollBehavior: AllowScrollBehavior(),
    );
  }

  /// The notification shown while the app works in the background, and
  /// what its buttons do.
  void _initBackgroundWork() {
    DownloadWork.instance.start();
    downloadsPaused.value =
        settingsRepository.current.downloadQueuePaused ?? false;
    // Downloads waiting for the network or Wi-Fi start as it connects.
    _connectivity = Connectivity().onConnectivityChanged.listen((results) {
      // Retry tracker updates that failed for lack of a network.
      if (!results.contains(ConnectivityResult.none) && mounted) {
        unawaited(ref.read(trackerSyncProvider.notifier).retryPending());
      }
      final wait = downloadWait.value;
      if (wait == null) return;
      if (downloadWaitFor(results, onlyOnWifi: wait == DownloadWait.wifi) ==
          null) {
        downloadWait.value = null;
        _startDownloadQueue();
      }
    }, onError: (Object _) {});
    FlutterForegroundTask.addTaskDataCallback(BackgroundWork.handleAction);
    BackgroundWork.onAction = (action) {
      switch (action) {
        case 'stop_library_update':
          ref.read(libraryUpdateProvider.notifier).requestCancel();
        case 'cancel_downloads':
          for (final id in scheduledDownloads.value) {
            chapterRepository.findByIdSync(id)?.cancelDownloads(id);
          }
      }
    };
  }

  @override
  void dispose() {
    DownloadWork.instance.dispose();
    _connectivity?.cancel();
    _backgroundPauseTimer?.cancel();
    FlutterForegroundTask.removeTaskDataCallback(BackgroundWork.handleAction);
    WidgetsBinding.instance.removeObserver(this);
    if (!isMobile) {
      windowManager.removeListener(this);
      unawaited(WindowGeometryStore.save());
    }
    MExtensionServerPlatform(ref).stopServer();
    _linkSubscription?.cancel();
    discordRpc?.destroy();
    stopwebviewServer();
    AppLogger.dispose();
    super.dispose();
  }

  // Linux emits `resize`/`move` at each step of a resize or move; Windows and
  // macOS emit `resized`/`moved` once it settles. Handle both, or the geometry
  // is never saved on Linux and the window size is not remembered.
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
    if (Platform.isLinux) exit(0);
  }

  /// Imports a book or volume opened in Mangayomi from Files into the books
  /// folder and the library, then opens it where it was left. Shows progress
  /// as it arrives, and why when it can't.
  Future<void> _openFiles(List<OpenedFile> files) async {
    // On a cold start the files can arrive before the first frame, which a
    // toast needs.
    await WidgetsBinding.instance.endOfFrame;
    Manga? manga;
    void Function() hideAdding = () {};
    // Report failures together at the end: each toast replaces the previous.
    final failures = <(Object, StackTrace?)>[];
    final messages = <String>[];
    void failed(String name, String reason, Object error, [StackTrace? s]) {
      failures.add((error, s));
      messages.add(
        localizedMessage((l10n) => l10n.book_open_failed(name, reason)),
      );
    }

    for (final file in files) {
      final path = file.path;
      if (path == null) {
        failed(file.name, file.error ?? '', '${file.name}: ${file.error}');
        continue;
      }
      hideAdding = botToast(
        localizedMessage((l10n) => l10n.adding_book(file.name)),
      );
      try {
        final added = await ref.read(openedFileProvider(path).future);
        if (added == null) {
          failures.add((
            '${file.name}: the books folder cannot be reached',
            null,
          ));
          messages.add(localizedMessage((l10n) => l10n.book_not_added));
        }
        manga = added ?? manga;
      } catch (e, stack) {
        failed(file.name, errorToastMessage(e), e, stack);
      }
    }
    if (failures.isEmpty) {
      hideAdding();
    } else {
      for (final (error, stack) in failures.skip(1)) {
        recordError(error, stack: stack, source: 'open in');
      }
      final (error, stack) = failures.first;
      toastError(
        error,
        stack: stack,
        source: 'open in',
        message: messages.join('\n'),
      );
    }
    if (manga == null) return;
    final context = navigatorKey.currentContext;
    // Not during first-run setup: the book stays in the library.
    if (context == null || !context.mounted) {
      if (failures.isEmpty) {
        botToast(localizedMessage((l10n) => l10n.added_to_library));
      }
      return;
    }
    final chapter =
        resumeTargetFor(
          manga,
          incognito: ref.read(incognitoModeStateProvider),
        ) ??
        manga.getChapterListForReading().firstOrNull;
    if (chapter == null) {
      if (failures.isEmpty) botToast(context.l10n.added_to_library);
      return;
    }
    chapter.manga.value ??= manga;
    await pushMangaReaderView(context: context, chapter: chapter);
  }

  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) async {
      if (uri == lastUri) return; // Debouncing Deep Links
      lastUri = uri;
      switch (uri.host) {
        case "add-repo":
          final repoName = uri.queryParameters["repo_name"];
          final repoUrl = uri.queryParameters["repo_url"];
          final mangaRepoUrls = uri.queryParametersAll["manga_url"];
          final animeRepoUrls = uri.queryParametersAll["anime_url"];
          final novelRepoUrls = uri.queryParametersAll["novel_url"];
          final context = navigatorKey.currentContext;
          if (context == null || !context.mounted) return;
          final l10n = context.l10n;
          // repo_name and repo_url are only labels the link chooses for
          // itself; the *_url lists are what actually gets installed. Show
          // those, or a link can borrow a trusted repo's name for its own.
          final sourcesToAdd = [
            for (final url in mangaRepoUrls ?? const <String>[])
              (l10n.manga, url),
            for (final url in animeRepoUrls ?? const <String>[])
              (l10n.anime, url),
            for (final url in novelRepoUrls ?? const <String>[])
              (l10n.novel, url),
          ];
          if (sourcesToAdd.isEmpty) return;
          showDialog(
            context: navigatorKey.currentContext!,
            builder: (BuildContext context) {
              return ShioriDialog(
                title: l10n.add_repo,
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.label_value(l10n.name, repoName ?? l10n.unknown),
                      ),
                      const SizedBox(height: 8),
                      Text(l10n.label_value(l10n.url, repoUrl ?? l10n.unknown)),
                      const SizedBox(height: 16),
                      Text(l10n.add_repo_sources_to_add),
                      const SizedBox(height: 4),
                      for (final (type, url) in sourcesToAdd)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: SelectableText(l10n.label_value(type, url)),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        l10n.add_repo_warning,
                        style: TextStyle(
                          color: context.shiori.color.error.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  ShioriButton.quiet(
                    label: l10n.cancel,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  ShioriButton(
                    label: l10n.add,
                    onPressed: () async {
                      if (context.mounted) Navigator.of(context).pop();

                      final validUrls = await _checkValidUrls([
                        ...mangaRepoUrls ?? [],
                        ...animeRepoUrls ?? [],
                        ...novelRepoUrls ?? [],
                      ]);

                      if (!validUrls) {
                        botToast(l10n.unsupported_repo);
                        return;
                      }

                      Future<void> addRepos(
                        ItemType type,
                        List<String>? urls,
                      ) async {
                        if (urls == null) return;
                        final current = ref.read(
                          extensionsRepoStateProvider(type),
                        );
                        final existingUrls = current
                            .map((r) => r.jsonUrl?.trim().toLowerCase())
                            .whereType<String>()
                            .toSet();
                        final newRepos = urls
                            .where((e) {
                              final clean = e.trim().toLowerCase();
                              return !existingUrls.contains(clean) &&
                                  !existingUrls.contains('$clean/') &&
                                  !existingUrls.contains(
                                    clean.endsWith('/')
                                        ? clean.substring(0, clean.length - 1)
                                        : clean,
                                  );
                            })
                            .map(
                              (e) => Repo(
                                name: repoName,
                                jsonUrl: e,
                                website: repoUrl,
                              ),
                            )
                            .toList();
                        if (newRepos.isEmpty) return;
                        final updated = [...current, ...newRepos];
                        await ref
                            .read(extensionsRepoStateProvider(type).notifier)
                            .set(updated);
                      }

                      await Future.wait([
                        addRepos(ItemType.manga, mangaRepoUrls),
                        addRepos(ItemType.anime, animeRepoUrls),
                        addRepos(ItemType.novel, novelRepoUrls),
                      ]);
                      botToast(l10n.repo_added);
                    },
                  ),
                ],
              );
            },
          );
          break;
        case "add-button":
          final buttonDataRaw = uri.queryParametersAll["button"];
          final context = navigatorKey.currentContext;
          if (context == null || !context.mounted || buttonDataRaw == null) {
            return;
          }
          final l10n = context.l10n;
          for (final buttonRaw in buttonDataRaw) {
            final Object? buttonData;
            try {
              buttonData = jsonDecode(utf8.decode(base64.decode(buttonRaw)));
            } catch (_) {
              continue;
            }
            if (buttonData is Map<String, dynamic>) {
              final customButton = CustomButton.fromJson(buttonData);
              // The button's code becomes an mpv Lua script, which can touch
              // the filesystem and spawn processes. Show every line of it
              // before it is saved, not just the title the link picked.
              final codeSections = [
                (l10n.custom_buttons_js_code, customButton.codePress),
                (l10n.custom_buttons_js_code_long, customButton.codeLongPress),
                (l10n.custom_buttons_startup, customButton.codeStartup),
              ].where((s) => s.$2?.trim().isNotEmpty ?? false);
              await showDialog(
                context: navigatorKey.currentContext!,
                builder: (BuildContext context) {
                  return ShioriDialog(
                    title: l10n.custom_buttons_add,
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.label_value(
                              l10n.name,
                              customButton.title ?? l10n.unknown,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.custom_buttons_add_warning,
                            style: TextStyle(
                              color: context.shiori.color.error.foreground,
                            ),
                          ),
                          for (final (label, code) in codeSections) ...[
                            const SizedBox(height: 16),
                            Text(label),
                            const SizedBox(height: 4),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              color: context.shiori.color.ink2,
                              child: SelectableText(
                                code!,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  // shiori: monospace crash details
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    actions: [
                      ShioriButton.quiet(
                        label: l10n.cancel,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      ShioriButton(
                        label: l10n.add,
                        onPressed: () async {
                          if (context.mounted) Navigator.of(context).pop();
                          final pos = await customButtonRepository.count();
                          await customButtonRepository.save(
                            customButton
                              ..pos = pos
                              ..isFavourite = false
                              ..id = null,
                          );
                          botToast(l10n.custom_buttons_added);
                        },
                      ),
                    ],
                  );
                },
              );
            }
          }
          break;
        default:
      }
    });
  }

  Future<bool> _checkValidUrls(List<String> urls) async {
    final http = MClient.init(reqcopyWith: {'useDartHttpClient': true});
    for (final url in urls) {
      try {
        final req = await http.get(Uri.parse(url));
        final sourceList = (jsonDecode(req.body) as List).map(
          (e) => Source.fromJson(e),
        );
        if (sourceList.firstOrNull?.name == null) {
          return false;
        }
      } catch (err, stackTrace) {
        recordError(err, stack: stackTrace, source: 'main');
        return false;
      }
    }
    return true;
  }

  Future<void> _setupMpvConfig() async {
    try {
      final provider = StorageProvider();
      final dir = await provider.getMpvDirectory();
      final mpvFile = File(p.join(dir!.path, 'mpv.conf'));
      final inputFile = File(p.join(dir.path, 'input.conf'));
      final filesMissing =
          !(await mpvFile.exists()) && !(await inputFile.exists());
      if (filesMissing) {
        final bytes = await rootBundle.load("assets/mangayomi_mpv.zip");
        final archive = ZipDecoder().decodeBytes(bytes.buffer.asUint8List());
        final shadersDir = Directory(p.join(dir.path, 'shaders'));
        final scriptsDir = Directory(p.join(dir.path, 'scripts'));
        await Future.wait([
          shadersDir.create(recursive: true),
          scriptsDir.create(recursive: true),
        ]);

        final List<Future> writes = [];
        for (final file in archive.files) {
          final name = file.name;
          if (name == "mpv.conf") {
            writes.add(mpvFile.writeAsBytes(file.content));
          } else if (name == "input.conf") {
            writes.add(inputFile.writeAsBytes(file.content));
          } else if (name.startsWith("shaders/") && name.endsWith(".glsl")) {
            final shaderFile = File(p.join(shadersDir.path, p.basename(name)));
            writes.add(shaderFile.writeAsBytes(file.content));
          } else if (name.startsWith("scripts/") &&
              (name.endsWith(".js") || name.endsWith(".lua"))) {
            final scriptFile = File(p.join(scriptsDir.path, p.basename(name)));
            writes.add(scriptFile.writeAsBytes(file.content));
          }
        }
        await Future.wait(writes);
      }
    } catch (e) {
      // Best-effort: on Android the mpv config dir is in shared storage, which
      // may not be writable until the all-files permission is granted (now
      // requested lazily, not forced at launch). Skip setup rather than throw;
      // it's retried on a later launch once the directory is writable. See #740.
      if (kDebugMode) debugPrint('mpv config setup skipped: $e');
    }
  }

  Future<void> _checkTrackerRefresh() async {
    final prefs = await trackRepository.getAllPreferencesWithSyncId();
    for (final pref in prefs) {
      final temp = track.Track(
        syncId: pref.syncId,
        status: track.TrackStatus.completed,
      );
      ref
          .read(
            trackStateProvider(
              track: temp,
              itemType: null,
              widgetRef: ref,
            ).notifier,
          )
          .checkRefresh();
    }
    // Retry tracker updates that failed before, with refreshed tokens.
    await Future<void>.delayed(const Duration(seconds: 3));
    if (mounted) {
      unawaited(ref.read(trackerSyncProvider.notifier).retryPending());
    }
  }
}

class _MouseBackButtonHandler extends StatelessWidget {
  final GoRouter router;
  final Widget child;

  const _MouseBackButtonHandler({required this.router, required this.child});

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) {
        if (event.buttons & kBackMouseButton != 0) {
          if (router.canPop()) router.pop();
        }
      },
      child: child,
    );
  }
}

class AllowScrollBehavior extends MaterialScrollBehavior {
  // This allows the scrollable widgets to be scrolled with touch, mouse, stylus,
  // inverted stylus, trackpad, and unknown pointer devices.
  // This is useful for accessibility purposes, such as when using VoiceAccess,
  // which sends pointer events with unknown type when scrolling scrollables.
  // This is also useful for desktop platforms, where touch, stylus, and trackpad
  // interactions are common, and we want to ensure a consistent scrolling experience
  // across all devices.
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.unknown,
  };
}
