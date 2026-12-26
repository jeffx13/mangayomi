import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/nav_actions.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/modules/main_view/widgets/nav_badges.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';

/// Every place the tab bar and the rail lead to, and what they show for it.
enum NavDestination {
  mangaLibrary('/MangaLibrary', Symbols.book_rounded),
  animeLibrary('/AnimeLibrary', Symbols.video_library_rounded),
  novelLibrary('/NovelLibrary', Symbols.auto_stories_rounded),
  updates(
    '/updates',
    Symbols.new_releases_rounded,
    badge: UpdatesBadgeWidget.new,
  ),
  history('/history', Symbols.history_rounded),
  browse('/browse', Symbols.explore_rounded, badge: ExtensionBadgeWidget.new),
  more('/more', Symbols.more_horiz_rounded),
  trackerLibrary('/trackerLibrary', Symbols.account_tree_rounded),
  library(NavGroup.library, Symbols.collections_bookmark_rounded),
  activity(
    NavGroup.activity,
    Symbols.notifications_rounded,
    badge: UpdatesBadgeWidget.new,
  );

  const NavDestination(this.route, this.symbol, {this.badge});

  final String route;
  final IconData symbol;
  final Widget Function({required Widget icon})? badge;

  static NavDestination of(String route) =>
      values.firstWhere((d) => d.route == route);

  /// Whether [location] is a tab's own page, so the tabs belong on screen.
  static bool isTab(String? location) =>
      location == null ||
      NavGroup.of(location) == NavGroup.activity ||
      values.any(
        (d) => d.route == location && !NavGroup.members.containsKey(d.route),
      );

  String label(AppLocalizations l10n) => switch (this) {
    mangaLibrary => l10n.manga,
    animeLibrary => l10n.anime,
    novelLibrary => l10n.novel,
    updates => l10n.updates,
    history => l10n.history,
    browse => l10n.browse,
    more => l10n.more,
    trackerLibrary => l10n.tracking,
    library => l10n.library,
    activity => l10n.activity,
  };

  Widget icon({bool chosen = false}) {
    final icon = Icon(symbol, fill: chosen ? 1 : null);
    return badge?.call(icon: icon) ?? icon;
  }

  /// What a double tap does on a library, whose tab opens [kind] where it is
  /// one for all; null on the other tabs.
  String? _searchHint(AppLocalizations l10n, ItemType kind) {
    final searched =
        itemTypeForNavDest(route) ?? (this == library ? kind : null);
    if (searched == null) return null;
    final name = of(libraryRouteFor(searched)).label(l10n);
    return l10n.double_tap_search_hint(name);
  }
}

/// The tabs at [routes], as a tab bar draws them.
List<NavigationDestination> barDestinations(
  BuildContext context,
  List<String> routes, {
  required ItemType kind,
  required bool searchHint,
}) {
  final l10n = context.l10n;
  return [
    for (final d in routes.map(NavDestination.of))
      NavigationDestination(
        icon: d.icon(),
        selectedIcon: d.icon(chosen: true),
        label: d.label(l10n),
        tooltip: switch (d._searchHint(l10n, kind)) {
          null => null,
          final hint => searchHint ? hint : '',
        },
      ),
  ];
}

/// The tabs at [routes], as a rail draws them.
List<NavigationRailDestination> railDestinations(
  BuildContext context,
  List<String> routes, {
  required ItemType kind,
  required bool searchHint,
}) {
  final l10n = context.l10n;
  // Closer together on a turned phone, which has little height.
  final gap = isSideways(MediaQuery.sizeOf(context)) ? 0.0 : ShioriSpace.s4;
  Widget hinted(String? hint, Widget icon) =>
      !searchHint || hint == null ? icon : Tooltip(message: hint, child: icon);
  return [
    for (final d in routes.map(NavDestination.of))
      NavigationRailDestination(
        padding: isTv
            ? const EdgeInsets.symmetric(vertical: ShioriSpace.s8)
            : null,
        icon: hinted(d._searchHint(l10n, kind), d.icon()),
        selectedIcon: hinted(d._searchHint(l10n, kind), d.icon(chosen: true)),
        label: Padding(
          padding: EdgeInsets.only(top: gap),
          child: Text(
            d == NavDestination.updates
                ? _brokenForRail(context, d.label(l10n))
                : d.label(l10n),
            textAlign: TextAlign.center,
          ),
        ),
      ),
  ];
}

/// "Updates" in two lines, where one would widen the rail.
String _brokenForRail(BuildContext context, String label) =>
    switch (Localizations.localeOf(context).languageCode) {
      'de' => 'Aktuali-\nsierungen',
      'es' => 'Actuali-\nzaciones',
      'it' => 'Aggiorna-\nmenti',
      'tr' => 'Güncel-\nlemeler',
      _ => label,
    };
