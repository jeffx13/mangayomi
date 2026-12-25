import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';

/// Destinations folded into one in the navigation; the routes themselves stay,
/// for links, the user's order and the TV.
abstract final class NavGroup {
  static const library = '_library';
  static const activity = '_activity';

  static const members = {
    library: ['/MangaLibrary', '/AnimeLibrary', '/NovelLibrary'],
    activity: ['/updates', '/history', '/upcoming'],
  };

  /// The group [route] belongs to, or null.
  static String? of(String? route) {
    if (route == null) return null;
    for (final MapEntry(:key, :value) in members.entries) {
      if (value.contains(route)) return key;
    }
    return null;
  }
}

/// The navigation route of a media's library.
String libraryRouteFor(ItemType type) => switch (type) {
  ItemType.manga => '/MangaLibrary',
  ItemType.anime => '/AnimeLibrary',
  ItemType.novel => '/NovelLibrary',
};

/// A group with one visible member keeps that member's own name.
List<String> groupDestinations(List<String> destinations) {
  final counts = <String, int>{};
  for (final d in destinations) {
    final g = NavGroup.of(d);
    if (g != null) counts[g] = (counts[g] ?? 0) + 1;
  }
  final out = <String>[];
  for (final d in destinations) {
    final g = NavGroup.of(d);
    if (g == null || counts[g]! < 2) {
      out.add(d);
    } else if (!out.contains(g)) {
      out.add(g);
    }
  }
  return out;
}

/// A group opens the member last visited, else its first visible one.
String resolveNavDestination(
  String destination, {
  required List<String> visible,
  String? lastVisited,
}) {
  final members = NavGroup.members[destination];
  if (members == null) return destination;
  // Upcoming is no entry of the navigation settings: it shows with its group.
  if (lastVisited != null &&
      (visible.contains(lastVisited) ||
          lastVisited == '/upcoming' && visible.any(members.contains))) {
    return lastVisited;
  }
  return visible.firstWhere(members.contains, orElse: () => members.first);
}

/// Which of the destinations [shown] stands for [route]: its group, itself, or
/// for Upcoming, which has none of its own, the part of Activity shown.
String? destinationOf(String route, List<String> shown) {
  final group = NavGroup.of(route);
  if (group != null && shown.contains(group)) return group;
  if (shown.contains(route)) return route;
  // A hidden part opened from More leaves More marked.
  if (route != '/upcoming') return null;
  return shown.where(NavGroup.members[NavGroup.activity]!.contains).firstOrNull;
}

/// The destinations the user has visible, in their order: hidden items and
/// the anime-only TV layout's dropped libraries removed.
final visibleNavDestinationsProvider = Provider<List<String>>((ref) {
  final order = ref.watch(navigationOrderStateProvider);
  final hidden = ref.watch(hideItemsStateProvider);
  final animeOnly = ref.watch(animeOnlyTvModeProvider);
  return order
      .where((d) => !hidden.contains(d))
      .where(
        (d) => !animeOnly || (d != '/MangaLibrary' && d != '/NovelLibrary'),
      )
      .toList();
});

/// The last member visited in each group, so a tap on the group returns
/// where the user was.
class LastNavMemberState extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const {};

  void visit(String route) {
    final group = NavGroup.of(route);
    if (group == null || state[group] == route) return;
    state = {...state, group: route};
  }
}

final lastNavMemberProvider =
    NotifierProvider<LastNavMemberState, Map<String, String>>(
      LastNavMemberState.new,
    );
