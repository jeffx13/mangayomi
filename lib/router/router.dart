import 'package:mangayomi/modules/settings/changed_lately.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/modules/title/widgets/tracker_search_widget.dart';
import 'package:mangayomi/providers/tracker_links.dart';
import 'package:mangayomi/services/discovery/search_target.dart';
import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/source.dart';
import 'package:mangayomi/models/track_preference.dart';
import 'package:mangayomi/models/track_search.dart';
import 'package:mangayomi/modules/player/anime_player_view.dart';
import 'package:mangayomi/modules/browse/extension/edit_code.dart';
import 'package:mangayomi/modules/browse/extension/extension_detail.dart';
import 'package:mangayomi/modules/browse/extension/widgets/create_extension.dart';
import 'package:mangayomi/modules/browse/sources/sources_filter_screen.dart';
import 'package:mangayomi/modules/migration/change_source_screen.dart';
import 'package:mangayomi/modules/downloads/download_page_widget.dart';
import 'package:mangayomi/modules/reader_common/widgets/btn_chapter_list_dialog.dart';
import 'package:mangayomi/modules/reader_common/widgets/noted_reader.dart';
import 'package:mangayomi/modules/migration/mass_migration_source_selection_screen.dart';
import 'package:mangayomi/modules/title/widgets/related_screen.dart';
import 'package:mangayomi/modules/more/data_and_storage/create_backup.dart';
import 'package:mangayomi/modules/settings/appearance/custom_navigation_settings.dart';
import 'package:mangayomi/modules/settings/browse/source_repositories.dart';
import 'package:mangayomi/modules/settings/player/custom_button_screen.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/more/statistics/statistics_screen.dart';
import 'package:mangayomi/modules/lookup/dictionaries_screen.dart';
import 'package:mangayomi/modules/lookup/dictionary_screen.dart';
import 'package:mangayomi/modules/more/vocabulary/review_screen.dart';
import 'package:mangayomi/modules/more/vocabulary/vocabulary_screen.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_view.dart';
import 'package:mangayomi/modules/book_reader/book_reader_view.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/modules/tracker_library/discover_view.dart';
import 'package:mangayomi/modules/tracker_library/tracker_library_screen.dart';
import 'package:mangayomi/modules/activity/activity_part.dart';
import 'package:mangayomi/modules/activity/activity_screen.dart';
import 'package:mangayomi/modules/more/categories/categories_screen.dart';
import 'package:mangayomi/modules/settings/sync/device_sync/device_sync_screen.dart';
import 'package:mangayomi/modules/settings/sync/drive_screen.dart';
import 'package:mangayomi/modules/settings/sync/storage_books.dart';
import 'package:mangayomi/modules/settings/sync/webdav_screen.dart';
import 'package:mangayomi/modules/settings/track/manage_trackers/manage_trackers.dart';
import 'package:mangayomi/modules/settings/track/manage_trackers/tracking_detail.dart';
import 'package:mangayomi/modules/webview/webview.dart';
import 'package:mangayomi/modules/widgets/clear_of_cutout.dart';
import 'package:mangayomi/modules/widgets/still_while_hidden.dart';
import 'package:mangayomi/modules/browse/browse_screen.dart';
import 'package:mangayomi/modules/browse/extension/extension_lang.dart';
import 'package:mangayomi/modules/browse/global_search/global_search_screen.dart';
import 'package:mangayomi/modules/browse/source_check/source_check_screen.dart';
import 'package:mangayomi/modules/browse/sourceless/sourceless_titles_screen.dart';
import 'package:mangayomi/modules/main_view/main_screen.dart';
import 'package:mangayomi/modules/main_view/widgets/shell_tabs.dart';
import 'package:mangayomi/modules/library/library_screen.dart';
import 'package:mangayomi/modules/title/manga_detail_main.dart';
import 'package:mangayomi/modules/source/local_source_screen.dart';
import 'package:mangayomi/modules/source/manga_home_screen.dart';
import 'package:mangayomi/services/local_books/local_titles.dart'
    show isLocalSource;
import 'package:mangayomi/modules/manga_reader/manga_reader_view.dart';
import 'package:mangayomi/modules/more/about/error_reports_screen.dart';
import 'package:mangayomi/modules/more/about/licenses_screen.dart';
import 'package:mangayomi/modules/downloads/downloads_page.dart';
import 'package:mangayomi/modules/more/more_screen.dart';
import 'package:mangayomi/modules/settings/browse/extension_server_screen.dart';
import 'package:mangayomi/modules/settings/settings_highlight.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/modules/settings/settings_screen.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/router/missing_extra_page.dart';
import 'package:mangayomi/services/crash_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
export 'package:mangayomi/core/navigation/app_navigator.dart'
    show navigatorKey, onboardingNavigatorKey;
part 'router.g.dart';

@riverpod
GoRouter router(Ref ref) {
  // The readers' and the player's chapter list downloads as a title page does.
  chapterDownloadButton = (chapter) => ChapterPageDownload(chapter: chapter);
  ref.read(trackerLinksProvider).askForEntry = (query, itemType) async {
    final context = navigatorKey.currentContext;
    return context == null
        ? null
        : trackersSearchDraggableMenu(
            context,
            track: query,
            itemType: itemType,
          );
  };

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
    StatefulShellRoute(
      // A page of its own, so the shell recedes under a page pushed over it
      // as any page does.
      pageBuilder: (context, state, navigationShell) => transitionPage(
        key: state.pageKey,
        child: MainScreen(child: navigationShell),
      ),
      navigatorContainerBuilder: (_, shell, children) =>
          ShellTabs(index: shell.currentIndex, children: children),
      branches: [
        StatefulShellBranch(
          routes: [for (final kind in ItemType.values) _libraryRoute(kind)],
        ),
        StatefulShellBranch(
          routes: [
            _genericRoute(
              name: "trackerLibrary",
              child: const TrackerLibraryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            for (final part in ActivityPart.values) _activityRoute(part),
          ],
        ),
        StatefulShellBranch(
          routes: [_genericRoute(name: "browse", child: const BrowseScreen())],
        ),
        StatefulShellBranch(
          routes: [_genericRoute(name: "more", child: const MoreScreen())],
        ),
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
    _genericRoute<(Source?, String, bool)>(
      name: "mangaHomeCreator",
      builder: (id) => MangaHomeScreen(
        source: id.$1!,
        creator: (name: id.$2, artist: id.$3),
      ),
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
      builder: (id) => NotedReader(
        chapterId: id,
        child: MangaReaderView(key: ValueKey('mangaReader-$id'), chapterId: id),
      ),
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
      builder: (id) => NotedReader(
        chapterId: id,
        child: hasWebView
            ? BookReaderView(key: ValueKey('bookReader-$id'), chapterId: id)
            : NovelReaderView(key: ValueKey('novelReader-$id'), chapterId: id),
      ),
      reader: true,
    ),
    _genericRoute<ItemType>(
      name: "ExtensionLang",
      builder: (itemType) => ExtensionsLang(itemType: itemType),
    ),
    _genericRoute(name: "settings", child: const SettingsScreen()),
    // Every page of Settings, at the tab and row a link or search names.
    for (final page in SettingsPage.values)
      _genericRoute<SettingsTarget?>(
        name: page.routeName,
        builder: (target) => SettingsPageView(page, target: target),
      ),
    _genericRoute<Source>(
      name: "extension_detail",
      builder: (source) => ExtensionDetail(source: source),
    ),
    _genericRoute<(String?, ItemType)>(
      name: "globalSearch",
      builder: (data) => GlobalSearchScreen(search: data.$1, itemType: data.$2),
    ),
    // A search for an entry of a tracker's list, linked to it once added.
    _genericRoute<(TrackSearch, ItemType)>(
      name: "findTracked",
      builder: (data) => GlobalSearchScreen(
        search: data.$1.title,
        itemType: data.$2,
        found: data.$1,
      ),
    ),
    // A search for a title of a catalog, under its name in each source's
    // language.
    _genericRoute<(SearchTarget, TitleNames)>(
      name: "findTitle",
      builder: (data) => GlobalSearchScreen(
        search: data.$1.query,
        itemType: data.$1.itemType,
        names: data.$2,
      ),
    ),
    _genericRoute(name: "sourceCheck", child: const SourceCheckScreen()),
    _genericRoute(name: "discover", child: const DiscoverScreen()),
    _genericRoute(
      name: "sourcelessTitles",
      child: const SourcelessTitlesScreen(),
    ),
    _genericRoute(name: "errorReports", child: const ErrorReportsScreen()),
    _genericRoute(name: "openSourceLicenses", child: const LicensesScreen()),
    _settingsSubpage("deviceSync", const DeviceSyncScreen()),
    _settingsSubpage(
      "devicePair",
      const DeviceSyncScreen(part: DeviceSyncPart.join),
    ),
    _settingsSubpage(
      "deviceHost",
      const DeviceSyncScreen(part: DeviceSyncPart.host),
    ),
    _settingsSubpage("webdav", const WebDavScreen()),
    _settingsSubpage("syncBooks", const StorageBooksScreen()),
    _settingsSubpage("drive", const DriveScreen()),
    _genericRoute<ItemType>(
      name: "sourceFilter",
      builder: (itemType) => SourcesFilterScreen(itemType: itemType),
    ),
    _genericRoute(name: "downloadQueue", child: const DownloadsPage()),
    _genericRoute<Map<String, dynamic>>(
      name: "mangawebview",
      builder: (data) => MangaWebView(
        url: data["url"]!,
        title: data['title']!,
        check: data['check'] ?? false,
        take: data['take'],
      ),
    ),
    _genericRoute<(bool, int)>(
      name: "categories",
      builder: (data) => CategoriesScreen(data: data),
    ),
    _genericRoute(name: "statistics", child: const StatisticsScreen()),
    _genericRoute(name: "vocabulary", child: const VocabularyScreen()),
    _genericRoute(name: "dictionary", child: const DictionaryScreen()),
    _settingsSubpage("dictionaries", const DictionariesScreen()),
    _genericRoute(
      name: "vocabularyReview",
      child: const VocabularyReviewScreen(),
    ),
    _settingsSubpage("extensionServer", const ExtensionServerScreen()),
    _genericRoute(
      name: "SourceRepositories",
      child: const SourceRepositories(),
    ),
    _settingsSubpage("manageTrackers", const ManageTrackersScreen()),
    _genericRoute<TrackPreference>(
      name: "trackingDetail",
      builder: (trackerPref) => TrackingDetail(trackerPref: trackerPref),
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
    _settingsSubpage(
      "customNavigationSettings",
      const CustomNavigationSettings(),
    ),
    _settingsSubpage("customButtonScreen", const CustomButtonScreen()),
    _genericRoute<Manga>(
      name: "migrate",
      builder: (manga) => ChangeSourceScreen(manga: manga),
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
      builder: (data) =>
          ChangeSourceScreen(manga: data.$1, trackSearch: data.$2),
    ),
    _genericRoute<int>(
      name: "related",
      builder: (mangaId) => RelatedScreen(mangaId: mangaId),
    ),
  ];

  /// A shared key keeps the page from one kind to the next.
  GoRoute _libraryRoute(ItemType kind) {
    final path = libraryRouteFor(kind);
    return GoRoute(
      path: path,
      name: path.substring(1),
      pageBuilder: (context, state) => transitionPage(
        key: const ValueKey('library'),
        name: path.substring(1),
        child: routeChild<LibrarySearch?>(
          route: path,
          extra: state.extra,
          builder: (search) => LibraryScreen(itemType: kind, search: search),
        ),
      ),
    );
  }

  /// A shared key keeps the page between the parts; one pushed over others has
  /// its own.
  GoRoute _activityRoute(ActivityPart part) => GoRoute(
    path: part.route,
    name: part.name,
    pageBuilder: (context, state) {
      final pushed = state.pageKey.value != part.route;
      return transitionPage(
        key: pushed ? state.pageKey : const ValueKey('activity'),
        name: part.name,
        child: ClearOfCutout(
          child: ActivityScreen(part: part, pushed: pushed),
        ),
      );
    },
  );

  GoRoute _settingsSubpage(String name, Widget child) =>
      _genericRoute<SettingsTarget?>(
        name: name,
        builder: (target) => SettingsHighlight(
          row: target?.row,
          group: target?.group,
          child: NoteSettingChanges(route: '/$name', child: child),
        ),
      );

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
                name: name,
                child: fullWidth ? page : ClearOfCutout(child: page),
              );
      },
    );
  }
}

/// Appears at once when a book read on changes section, and when a manga is
/// turned back a chapter.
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

/// The name every page of a mass migration goes by, so that leaving it at the
/// end goes back past them all.
const massMigrationRoute = 'massMigration';

/// [MissingExtraPage] where [extra] is not a [T]: go_router can rebuild a page
/// whose extra it lost.
Widget routeChild<T>({
  required String route,
  required Widget Function(T extra) builder,
  required Object? extra,
}) => extra is T
    ? builder(extra)
    : MissingExtraPage(route: route, expected: T, extra: extra);

/// Shiori's transition everywhere but Apple, which keeps Cupertino's swipe
/// back.
Page transitionPage({required LocalKey key, required child, String? name}) {
  return MaterialPage(
    key: key,
    name: name,
    child: StillWhileHidden(child: child),
  );
}

/// The route of a page that is not in the router, kept clear of a cutout at
/// its side unless it lays out the [fullWidth] itself.
Route<T> createRoute<T>({
  required Widget page,
  bool fullWidth = false,
  String? name,
}) {
  return MaterialPageRoute<T>(
    settings: RouteSettings(name: name),
    builder: (context) =>
        StillWhileHidden(child: fullWidth ? page : ClearOfCutout(child: page)),
  );
}
