import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import 'dart:async';
import 'dart:io';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mangayomi/modules/anime/mpv_config.dart';
import 'package:mangayomi/modules/anime/utils/series_picks.dart';
import 'package:mangayomi/modules/app_links/deep_links.dart';
import 'package:mangayomi/modules/app_links/open_files.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/rotation_lock.dart';
export 'package:mangayomi/repositories/db.dart';
export 'package:mangayomi/services/http/m_client.dart' show webViewEnvironment;
import 'package:mangayomi/providers/track_state_providers.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/auto_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/providers/storage_usage.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/modules/onboarding/onboarding_screen.dart';
import 'package:mangayomi/modules/onboarding/providers/onboarding_state_provider.dart';
import 'package:mangayomi/providers/storage_provider.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/providers/theme_mode_state_provider.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/main_view/controllers/main_screen_lifecycle_mixin.dart';
import 'package:mangayomi/l10n/l10n_delegates.dart';
import 'package:mangayomi/utils/legacy_material.dart';
import 'package:mangayomi/services/backup_exclusion.dart';
import 'package:mangayomi/services/get_chapter_pages.dart'
    show clearArchivePages, setAsideArchivePages;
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
import 'package:mangayomi/services/background_work/away_pause.dart';
import 'package:mangayomi/services/background_work/background_work.dart';
import 'package:mangayomi/services/background_work/download_work.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/services/download_manager/download_gate.dart';
import 'package:mangayomi/providers/security_state_provider.dart';
import 'package:mangayomi/modules/more/settings/security/app_lock_screen.dart';
import 'package:media_kit/media_kit.dart';
import 'package:path_provider/path_provider.dart';
import 'package:window_manager/window_manager.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter/services.dart'
    show Clipboard, ClipboardData, LogicalKeyboardKey;
import 'package:mangayomi/utils/window_geometry.dart';
import 'package:mangayomi/modules/more/settings/general/providers/memory_probe_provider.dart';
import 'package:mangayomi/modules/widgets/memory_overlay.dart';
import 'package:mangayomi/core/app_layers.dart';
import 'package:mangayomi/modules/widgets/app_ui_scale.dart';
import 'package:mangayomi/providers/app_ui_scale_state_provider.dart';
import 'package:mangayomi/utils/provider_error_observer.dart';
import 'package:mangayomi/utils/startup_error_hint.dart';
import 'package:mangayomi/services/local_books/opened_files.dart';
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

      final storage = StorageProvider();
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
      // The background work notification's buttons reach the app through
      // this port.
      if (Platform.isAndroid) FlutterForegroundTask.initCommunicationPort();
      await _launch(storage);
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

bool _prepared = false;

/// Platform setup that has to finish before the database opens.
Future<void> _prepare() async {
  if (_prepared) return;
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
  try {
    final support = await getApplicationSupportDirectory();
    await SeriesPicks.load(File(p.join(support.path, 'series_picks.json')));
  } catch (error, stack) {
    recordError(error, stack: stack, source: 'series_picks');
  }
  _prepared = true;
}

/// Opens the database and starts the app, or shows why it could not start,
/// with a way to try again.
Future<void> _launch(StorageProvider storage) async {
  try {
    await _prepare();
    // Android's "all files access" is not requested at launch: the database
    // lives in scoped storage, and `createDirectorySafely` asks the first time
    // a public path needs writing.
    isar = await storage.initDB(null, inspector: kDebugMode);
    await trackRepository.markAllRefreshing();
  } catch (e, st) {
    AppLogger.log('Startup failed: $e\n$st', logLevel: LogLevel.error);
    CrashReports.record(source: 'startup', error: e, stack: st);
    runApp(
      _StartupErrorApp(error: e.toString(), onRetry: () => _launch(storage)),
    );
    return;
  }
  await setAsideArchivePages();
  try {
    final support = await getApplicationSupportDirectory();
    PendingDownloadDeletions.load(
      File(p.join(support.path, 'pending_deletions.json')),
    );
    unawaited(PendingDownloadDeletions.flush());
  } catch (error, stack) {
    recordError(error, stack: stack, source: 'pending_deletions');
  }
  runApp(
    ProviderScope(
      observers: [ProviderErrorObserver()],
      retry: (retryCount, error) => null,
      child: MyApp(),
    ),
  );
  unawaited(_postLaunchInit(storage));
}

class _StartupErrorApp extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _StartupErrorApp({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final l10n = AppLocalizations.of(context)!;
          return Scaffold(
            body: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Symbols.error_outline_rounded,
                      fill: 1,
                      size: 64,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.startup_failed,
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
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
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      children: [
                        OutlinedButton(
                          onPressed: () =>
                              Clipboard.setData(ClipboardData(text: error)),
                          child: Text(l10n.copy_error),
                        ),
                        FilledButton(
                          onPressed: onRetry,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<void> _postLaunchInit(StorageProvider storage) async {
  await AppLogger.init();
  unawaited(clearArchivePages());
  unawaited(excludeDownloadsFromBackup());
  // Backfills clientId on rows saved before that field existed. Runs on every
  // launch rather than gating on a version check - once caught up it's just
  // six empty indexed lookups, so there's no real cost to checking again.
  unawaited(backfillMissingClientIds());
  // Six workers, started by the first download: spawning them at launch
  // slowed startup for nothing.
  DownloadIsolatePool.configure(poolSize: 6);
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
  late final DeepLinks _deepLinks;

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
    _deepLinks = DeepLinks(ref)..listen();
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
    OpenedFiles.listen((files) => openFiles(ref, files));
    if (ref.read(useMpvConfigStateProvider)) unawaited(setupMpvConfig());

    // Tracker refresh and the local-library filesystem scan compete with the
    // first paint for network/CPU; run them shortly after the UI is up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        unawaited(refreshTrackers(ref, mounted: () => mounted));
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
        // Listened to keep it alive, so that _getTotalDiskSpace completes
        // safely.
        final keepAlive = ref.listenManual(
          totalChapterCacheSizeStateProvider,
          (_, _) {},
        );
        ref
            .read(totalChapterCacheSizeStateProvider.notifier)
            .clearCache(atLaunch: true)
            .whenComplete(keepAlive.close);
      }
    });
  }

  /// When the app last left the screen, for the lock delay.
  DateTime? _backgroundedAt;

  /// Rescans the local folders, so books added to a folder in Files or on
  /// another device show up when the app returns, even a moment after the
  /// last scan; a return while a scan runs gets the next one. An unchanged
  /// folder only costs a listing.
  void _scanLocalFolders() => unawaited(ref.read(localScanProvider)());

  /// Whether downloads were paused before iOS suspended the app, to resume
  /// on return.
  bool _downloadsPausedForBackground = false;
  late final _awayPause = AwayPause(
    pause: () {
      ref.read(libraryUpdateProvider.notifier).hold();
      if (downloadsPaused.value || scheduledDownloads.value.isEmpty) return;
      pauseDownloads(remember: false);
      _downloadsPausedForBackground = true;
    },
    resume: () {
      if (_downloadsPausedForBackground) {
        _downloadsPausedForBackground = false;
        resumeDownloads(ProviderScope.containerOf(context, listen: false));
      }
      ref.read(libraryUpdateProvider.notifier).release();
    },
  );
  StreamSubscription<List<ConnectivityResult>>? _connectivity;

  void _startDownloadQueue() {
    if (!mounted || downloadsPaused.value) return;
    ref.invalidate(processDownloadsProvider());
    ref.read(processDownloadsProvider());
  }

  /// Whether the app is off screen or on its way, on iOS, where a secure
  /// screen or an app lock is covered so the app switcher's preview shows
  /// nothing.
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
      // Running downloads and library updates would fail once iOS suspends the
      // app, so they stop first, still queued.
      if (Platform.isIOS) _awayPause.leave();
      // Lock the app when going to background (if lock is enabled), or note
      // when it left for a lock delay to count from.
      _backgroundedAt ??= DateTime.now();
      final lockEnabled = ref.read(appLockEnabledStateProvider);
      if (lockEnabled && ref.read(appLockDelayStateProvider) == 0) {
        ref.read(appUnlockedStateProvider.notifier).lock();
      }
    } else if (state == AppLifecycleState.resumed) {
      final wasAway = _backgroundedAt != null;
      _awayPause.comeBack();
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
      if (wasAway) {
        _scanLocalFolders();
        checkUpdatesAfterAway(ref);
        ref.read(checkAndBackupProvider);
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
          // shiori: the first run's hand-off, slower than any motion token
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

        final locked = ref.watch(appLockedProvider);
        return AppLayers(
          app: withBackHandler,
          appInert: locked,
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
                  _deepLinks.continueIfAsked();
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
            if (_obscured &&
                (ref.watch(secureScreenOnProvider) ||
                    ref.watch(appLockEnabledStateProvider)))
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
      title: 'Mangayomi',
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
    _awayPause.dispose();
    FlutterForegroundTask.removeTaskDataCallback(BackgroundWork.handleAction);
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
