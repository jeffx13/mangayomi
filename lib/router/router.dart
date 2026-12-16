import 'package:mangayomi/modules/more/settings/keyboard_shortcuts/keyboard_shortcuts_screen.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/services/discovery/media_lookup_context.dart';
import 'package:mangayomi/modules/anime/anime_player_view.dart';
import 'package:mangayomi/modules/browse/extension/edit_code.dart';
import 'package:mangayomi/modules/browse/extension/extension_detail.dart';
import 'package:mangayomi/modules/browse/extension/widgets/create_extension.dart';
import 'package:mangayomi/modules/browse/sources/sources_filter_screen.dart';
import 'package:mangayomi/modules/calendar/calendar_screen.dart';
import 'package:mangayomi/modules/manga/detail/widgets/migrate_screen.dart';
import 'package:mangayomi/modules/mass_migration/mass_migration_source_selection_screen.dart';
import 'package:mangayomi/modules/manga/detail/widgets/recommendation_screen.dart';
import 'package:mangayomi/modules/manga/detail/widgets/related_screen.dart';
import 'package:mangayomi/modules/manga/detail/widgets/watch_order_screen.dart';
import 'package:mangayomi/modules/more/data_and_storage/create_backup.dart';
import 'package:mangayomi/modules/more/data_and_storage/data_and_storage.dart';
import 'package:mangayomi/modules/more/settings/appearance/custom_navigation_settings.dart';
import 'package:mangayomi/modules/more/settings/browse/source_repositories.dart';
import 'package:mangayomi/modules/more/settings/player/custom_button_screen.dart';
import 'package:mangayomi/modules/more/settings/player/player_advanced_screen.dart';
import 'package:mangayomi/modules/more/settings/player/player_audio_screen.dart';
import 'package:mangayomi/modules/more/settings/player/player_decoder_screen.dart';
import 'package:mangayomi/modules/more/settings/player/player_overview_screen.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/more/statistics/statistics_screen.dart';
import 'package:mangayomi/modules/more/vocabulary/vocabulary_screen.dart';
import 'package:mangayomi/modules/novel/novel_reader_view.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_view.dart';
import 'package:mangayomi/services/http/m_client.dart' show hasWebView;
import 'package:mangayomi/modules/tracker_library/tracker_library_screen.dart';
import 'package:mangayomi/modules/updates/updates_screen.dart';
import 'package:mangayomi/modules/more/categories/categories_screen.dart';
import 'package:mangayomi/modules/more/settings/downloads/downloads_screen.dart';
import 'package:mangayomi/modules/more/settings/player/player_screen.dart';
import 'package:mangayomi/modules/more/settings/sync/device_sync/device_sync_screen.dart';
import 'package:mangayomi/modules/more/settings/sync/sync.dart';
import 'package:mangayomi/modules/more/settings/track/track.dart';
import 'package:mangayomi/modules/more/settings/track/manage_trackers/manage_trackers.dart';
import 'package:mangayomi/modules/more/settings/track/manage_trackers/tracking_detail.dart';
import 'package:mangayomi/modules/webview/webview.dart';
import 'package:mangayomi/modules/widgets/clear_of_cutout.dart';
import 'package:mangayomi/modules/browse/browse_screen.dart';
import 'package:mangayomi/modules/browse/extension/extension_lang.dart';
import 'package:mangayomi/modules/browse/global_search/global_search_screen.dart';
import 'package:mangayomi/modules/main_view/main_screen.dart';
import 'package:mangayomi/modules/history/history_screen.dart';
import 'package:mangayomi/modules/library/library_screen.dart';
import 'package:mangayomi/modules/manga/detail/manga_detail_main.dart';
import 'package:mangayomi/modules/manga/home/local_source_screen.dart';
import 'package:mangayomi/modules/manga/home/manga_home_screen.dart';
import 'package:mangayomi/services/local_books/local_titles.dart'
    show isLocalSource;
import 'package:mangayomi/modules/manga/reader/manga_reader_view.dart';
import 'package:mangayomi/modules/more/about/about_screen.dart';
import 'package:mangayomi/modules/more/about/error_reports_screen.dart';
import 'package:mangayomi/modules/more/about/licenses_screen.dart';
import 'package:mangayomi/modules/more/download_queue/download_queue_screen.dart';
import 'package:mangayomi/modules/more/more_screen.dart';
import 'package:mangayomi/modules/more/settings/appearance/appearance_screen.dart';
import 'package:mangayomi/modules/more/settings/browse/browse_settings_screen.dart';
import 'package:mangayomi/modules/more/settings/browse/extension_server_screen.dart';
import 'package:mangayomi/modules/more/settings/general/general_screen.dart';
import 'package:mangayomi/modules/more/settings/reader/novel_reader_screen.dart';
import 'package:mangayomi/modules/more/settings/reader/reader_screen.dart';
import 'package:mangayomi/modules/more/settings/settings_screen.dart';
import 'package:mangayomi/modules/more/settings/security/security_screen.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/router/missing_extra_page.dart';
import 'package:mangayomi/services/crash_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
export 'package:mangayomi/core/navigation/app_navigator.dart' show navigatorKey;
part 'router.g.dart';

/// The routes of the shell's branches, in the order they are declared below.
const _shellBranchRoutes = [
  '/MangaLibrary',
  '/AnimeLibrary',
  '/NovelLibrary',
  '/trackerLibrary',
  '/history',
  '/updates',
  '/browse',
  '/more',
];

@riverpod
GoRouter router(Ref ref) {
  final router = RouterNotifier();
  final initLocation = homeLocation(
    ref.read(navigationOrderStateProvider),
    ref.read(hideItemsStateProvider),
  );

  return GoRouter(
    observers: [BotToastNavigatorObserver()],
    initialLocation: initLocation,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: router,
    routes: router._routes,
    navigatorKey: navigatorKey,
    onException: (context, state, router) => router.go(initLocation),
  );
}

/// Where the app opens: the first destination of the navigation bar that is
/// not hidden.
String homeLocation(List<String> order, List<String> hidden) =>
    order.firstWhere((e) => !hidden.contains(e), orElse: () => '/more');

@riverpod
class RouterCurrentLocationState extends _$RouterCurrentLocationState {
  @override
  String? build() {
    ref.keepAlive();
    // Delay listener registration until after the first frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!ref.mounted) return;
      final router = ref.read(routerProvider);
      void onChange() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (ref.mounted) refresh();
      });
      router.routerDelegate.addListener(onChange);
      ref.onDispose(() => router.routerDelegate.removeListener(onChange));
      refresh();
    });
    return null;
  }

  void refresh() {
    final matches = ref
        .read(routerProvider)
        .routerDelegate
        .currentConfiguration;
    // Nothing to publish before the router has a location.
    if (matches.isEmpty) return;
    final lastMatch = matches.last;
    final matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : matches;
    state = matchList.uri.toString();
    recordCrashScreen(matchList.uri.path);
  }
}

class RouterNotifier extends ChangeNotifier {
  List<RouteBase> get _routes => [
    // Each tab lives in its own StatefulShellBranch so switching tabs keeps
    // the other screens mounted (scroll position, queries, images preserved).
    //
    // Except on a television, where that retention is not affordable. Measured
    // on a Fire TV: every branch left mounted holds roughly 14 MB of GPU
    // surfaces, three tabs took Graphics from 27 MB to 69 MB, and the box has
    // around 300 MB free with most of its swap already spent. Off TV the
    // trade is the other way round and IndexedStack stays.
    StatefulShellRoute(
      // A page of its own, so the shell recedes under a page pushed over it
      // as any page does.
      pageBuilder: (context, state, navigationShell) => transitionPage(
        key: state.pageKey,
        child: MainScreen(child: navigationShell),
      ),
      navigatorContainerBuilder: (context, navigationShell, children) {
        assert(
          children.length == _shellBranchRoutes.length,
          '_shellBranchRoutes must list every branch, in order',
        );
        return isTv
            ? children[navigationShell.currentIndex]
            // Switched with Material's fade through, switches its
            // tabs; every tab stays mounted.
            : ShioriFadeThroughStack(
                index: navigationShell.currentIndex,
                // Between two members of a group (Manga, Anime and Novels in
                // Library), the tab slides along the switcher's row.
                slideDirection: (from, to) => navGroupDirection(
                  _shellBranchRoutes[from],
                  _shellBranchRoutes[to],
                  ProviderScope.containerOf(
                    context,
                    listen: false,
                  ).read(visibleNavDestinationsProvider),
                ),
                children: children,
              );
      },
      branches: [
        _branch(
          _genericRoute<LibrarySearch?>(
            name: "MangaLibrary",
            fullWidth: true,
            builder: (search) =>
                LibraryScreen(itemType: ItemType.manga, search: search),
          ),
        ),
        _branch(
          _genericRoute<LibrarySearch?>(
            name: "AnimeLibrary",
            fullWidth: true,
            builder: (search) =>
                LibraryScreen(itemType: ItemType.anime, search: search),
          ),
        ),
        _branch(
          _genericRoute<LibrarySearch?>(
            name: "NovelLibrary",
            fullWidth: true,
            builder: (search) =>
                LibraryScreen(itemType: ItemType.novel, search: search),
          ),
        ),
        _branch(
          _genericRoute<String?>(
            name: "trackerLibrary",
            builder: (id) => TrackerLibraryScreen(presetInput: id),
          ),
        ),
        _branch(_genericRoute(name: "history", child: const HistoryScreen())),
        _branch(_genericRoute(name: "updates", child: const UpdatesScreen())),
        _branch(_genericRoute(name: "browse", child: const BrowseScreen())),
        _branch(_genericRoute(name: "more", child: const MoreScreen())),
      ],
    ),
    _genericRoute<(Source?, bool)>(
      name: "mangaHome",
      builder: (id) => isLocalSource(id.$1!)
          ? LocalSourceScreen(source: id.$1!, isLatest: id.$2)
          : MangaHomeScreen(source: id.$1!, isLatest: id.$2),
    ),
    _genericRoute<(Source?, String)>(
      name: "mangaHomeGenre",
      builder: (id) => MangaHomeScreen(source: id.$1!, genre: id.$2),
    ),
    _genericRoute<int>(
      path: "/manga-reader/detail",
      fullWidth: true,
      builder: (id) => MangaReaderDetail(mangaId: id),
    ),
    _genericRoute<int>(
      name: "mangaReaderView",
      // Keyed by chapter id so a chapter-to-chapter pushReplacement fully
      // remounts instead of reusing the Element and going stale.
      builder: (id) =>
          MangaReaderView(key: ValueKey('mangaReader-$id'), chapterId: id),
      reader: true,
    ),
    _genericRoute<int>(
      name: "animePlayerView",
      fullWidth: true,
      builder: (id) =>
          AnimePlayerView(key: ValueKey('animePlayer-$id'), episodeId: id),
    ),
    _genericRoute<int>(
      name: "novelReaderView",
      builder: (id) => hasWebView
          ? BookReaderView(key: ValueKey('bookReader-$id'), chapterId: id)
          : NovelReaderView(key: ValueKey('novelReader-$id'), chapterId: id),
      reader: true,
    ),
    _genericRoute<ItemType>(
      name: "ExtensionLang",
      builder: (itemType) => ExtensionsLang(itemType: itemType),
    ),
    _genericRoute(name: "settings", child: const SettingsScreen()),
    _genericRoute(name: "appearance", child: const AppearanceScreen()),
    _genericRoute<Source>(
      name: "extension_detail",
      builder: (source) => ExtensionDetail(source: source),
    ),
    _genericRoute<(String?, ItemType)>(
      name: "globalSearch",
      builder: (data) => GlobalSearchScreen(search: data.$1, itemType: data.$2),
    ),
    _genericRoute(name: "about", child: const AboutScreen()),
    _genericRoute(name: "errorReports", child: const ErrorReportsScreen()),
    _genericRoute(name: "openSourceLicenses", child: const LicensesScreen()),
    _genericRoute(name: "track", child: const TrackScreen()),
    _genericRoute(name: "sync", child: const SyncScreen()),
    _genericRoute(name: "deviceSync", child: const DeviceSyncScreen()),
    _genericRoute<ItemType>(
      name: "sourceFilter",
      builder: (itemType) => SourcesFilterScreen(itemType: itemType),
    ),
    _genericRoute(name: "downloadQueue", child: const DownloadQueueScreen()),
    _genericRoute<Map<String, dynamic>>(
      name: "mangawebview",
      builder: (data) => MangaWebView(url: data["url"]!, title: data['title']!),
    ),
    _genericRoute<(bool, int)>(
      name: "categories",
      builder: (data) => CategoriesScreen(data: data),
    ),
    _genericRoute(name: "statistics", child: const StatisticsScreen()),
    _genericRoute(name: "vocabulary", child: const VocabularyScreen()),
    _genericRoute(name: "general", child: const GeneralScreen()),
    _genericRoute(name: "readerMode", child: const ReaderScreen()),
    _genericRoute<int>(
      name: "readerSettingsSection",
      builder: (index) =>
          ReaderScreen(section: ReaderSettingsSection.values[index]),
    ),
    _genericRoute(name: "novelReaderMode", child: const NovelReaderScreen()),
    _genericRoute(name: "browseS", child: const BrowseSScreen()),
    _genericRoute(
      name: "extensionServer",
      child: const ExtensionServerScreen(),
    ),
    _genericRoute<ItemType>(
      name: "SourceRepositories",
      builder: (itemType) => SourceRepositories(itemType: itemType),
    ),
    _genericRoute(name: "downloads", child: const DownloadsScreen()),
    _genericRoute(name: "dataAndStorage", child: const DataAndStorage()),
    _genericRoute(name: "security", child: const SecurityScreen()),
    _genericRoute(name: "manageTrackers", child: const ManageTrackersScreen()),
    _genericRoute<TrackPreference>(
      name: "trackingDetail",
      builder: (trackerPref) => TrackingDetail(trackerPref: trackerPref),
    ),
    _genericRoute(name: "playerOverview", child: const PlayerOverviewScreen()),
    _genericRoute(name: "playerMode", child: const PlayerScreen()),
    _genericRoute(
      name: "keyboardShortcuts",
      child: const KeyboardShortcutsScreen(),
    ),
    _genericRoute<int>(
      name: "codeEditor",
      builder: (sourceId) => CodeEditorPage(sourceId: sourceId),
    ),
    _genericRoute<Source?>(
      name: "createExtension",
      builder: (source) => CreateExtension(editSource: source),
    ),
    _genericRoute(name: "createBackup", child: const CreateBackup()),
    _genericRoute(
      name: "customNavigationSettings",
      child: const CustomNavigationSettings(),
    ),
    _genericRoute(
      name: "customButtonScreen",
      child: const CustomButtonScreen(),
    ),
    _genericRoute(
      name: "playerDecoderScreen",
      child: const PlayerDecoderScreen(),
    ),
    _genericRoute(name: "playerAudioScreen", child: const PlayerAudioScreen()),
    _genericRoute(
      name: "playerAdvancedScreen",
      child: const PlayerAdvancedScreen(),
    ),
    _genericRoute<ItemType?>(
      name: "calendarScreen",
      builder: (itemType) => CalendarScreen(itemType: itemType),
    ),
    _genericRoute<Manga>(
      name: "migrate",
      builder: (manga) => MigrationScreen(manga: manga),
    ),
    _genericRoute<dynamic>(
      name: "massMigration",
      builder: (data) {
        if (data is (ItemType, Manga?, List<Manga>?)) {
          return MassMigrationSourceSelectionScreen(
            itemType: data.$1,
            prioritizedManga: data.$2,
            selectedMangas: data.$3,
          );
        }
        if (data is (ItemType, Manga?)) {
          return MassMigrationSourceSelectionScreen(
            itemType: data.$1,
            prioritizedManga: data.$2,
          );
        }
        return MassMigrationSourceSelectionScreen(itemType: data as ItemType);
      },
    ),
    _genericRoute<(Manga, TrackSearch)>(
      name: "migrate/tracker",
      builder: (data) => MigrationScreen(manga: data.$1, trackSearch: data.$2),
    ),
    _genericRoute<(String, ItemType)>(
      name: "related",
      builder: (data) => RelatedScreen(name: data.$1, itemType: data.$2),
    ),
    _genericRoute<MediaLookupContext>(
      name: "recommendations",
      builder: (media) => RecommendationScreen(media: media),
    ),
    _genericRoute<(MediaLookupContext, Track?)>(
      name: "watchOrder",
      builder: (data) => WatchOrderScreen(media: data.$1, track: data.$2),
    ),
  ];

  StatefulShellBranch _branch(GoRoute route) =>
      StatefulShellBranch(routes: [route]);

  /// A page of the app, kept clear of a cutout at its side unless it lays out
  /// the [fullWidth] itself, as a [reader] does.
  GoRoute _genericRoute<T>({
    String? name,
    String? path,
    Widget Function(T extra)? builder,
    Widget? child,
    bool reader = false,
    bool fullWidth = false,
  }) {
    return GoRoute(
      path: path ?? (name != null ? "/$name" : "/"),
      name: name,
      // Explicit, not left to go_router: without a page builder it looks for
      // a MaterialApp above it, does not find this app's, and falls back to
      // a page with no transition, so every page outside Apple appeared at
      // once.
      pageBuilder: (context, state) {
        final page = builder == null
            ? child!
            : routeChild<T>(
                route: name ?? path ?? '/',
                builder: builder,
                extra: state.extra,
              );
        return reader
            ? _ReaderPage<void>(key: state.pageKey, child: page)
            : transitionPage(
                key: state.pageKey,
                child: fullWidth ? page : ClearOfCutout(child: page),
              );
      },
    );
  }
}

/// A reader page: it animates like [transitionPage]'s, but appears
/// instantly when a book read straight on moves to its next or previous
/// section, and when a manga is turned back a chapter.
class _ReaderPage<T> extends MaterialPage<T> {
  const _ReaderPage({required super.key, required super.child});

  @override
  Route<T> createRoute(BuildContext context) {
    if (!ReaderChapterNavigation.consumeInstant()) {
      return super.createRoute(context);
    }
    return PageRouteBuilder<T>(
      settings: this,
      transitionDuration: Duration.zero,
      pageBuilder: (_, _, _) => child,
      // Going back animates, and swipes on Apple platforms, like any page.
      transitionsBuilder: (context, animation, secondaryAnimation, child) =>
          Theme.of(context).pageTransitionsTheme.buildTransitions<T>(
            ModalRoute.of(context)! as PageRoute<T>,
            context,
            animation,
            secondaryAnimation,
            child,
          ),
    );
  }
}

/// The page of a route that shows [extra] as a [T], or [MissingExtraPage]
/// when it got something else: go_router can rebuild a page it has lost the
/// extra of, and the cast used to crash there (#997).
Widget routeChild<T>({
  required String route,
  required Widget Function(T extra) builder,
  required Object? extra,
}) => extra is T
    ? builder(extra)
    : MissingExtraPage(route: route, expected: T, extra: extra);

/// A page that moves as the theme says: Shiori's page transition (Mihon's
/// shared axis) everywhere but Apple, which keeps Cupertino's and its edge
/// swipe back. A MaterialPage and a MaterialPageRoute both follow it.
Page transitionPage({required LocalKey key, required child}) {
  return MaterialPage(key: key, child: child);
}

/// The route of a page that is not in the router, kept clear of a cutout at
/// its side unless it lays out the [fullWidth] itself.
Route<T> createRoute<T>({required Widget page, bool fullWidth = false}) {
  return MaterialPageRoute<T>(
    builder: (context) => fullWidth ? page : ClearOfCutout(child: page),
  );
}
