import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/main_view/nav_actions.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/router/router.dart';

/// The kinds one has not hidden, in the order of the navigation settings.
final visibleKindsProvider = Provider<List<ItemType>>(
  (ref) => [
    for (final route in ref.watch(visibleNavDestinationsProvider))
      ?itemTypeForNavDest(route),
  ],
);

/// The kind one is looking at. Library, Activity and Browse share it, so
/// going from one to the other stays with the anime.
final currentKindProvider = NotifierProvider<CurrentKind, ItemType>(
  CurrentKind.new,
);

class CurrentKind extends Notifier<ItemType> {
  ItemType? _picked;

  @override
  ItemType build() {
    ref.listen(routerCurrentLocationStateProvider, (_, location) {
      if (itemTypeForNavDest(location ?? '') case final kind?) set(kind);
    });
    final visible = ref.watch(visibleKindsProvider);
    if (visible.contains(_picked)) return _picked!;
    return visible.firstOrNull ?? ItemType.manga;
  }

  void set(ItemType kind) {
    state = _picked = kind;
    // So that a tap on the Library tab opens this kind.
    ref.read(lastNavMemberProvider.notifier).visit(libraryRouteFor(kind));
  }
}

/// The kind Activity shows: the one being looked at, unless news turned it to
/// another, where Library and Browse don't follow.
final activityKindProvider = NotifierProvider<ActivityKind, ItemType>(
  ActivityKind.new,
);

class ActivityKind extends Notifier<ItemType> {
  @override
  ItemType build() => ref.watch(currentKindProvider);

  /// Turns Activity alone.
  void turn(ItemType kind) => state = kind;

  /// The person's own pick, which every tab shares.
  void pick(ItemType kind) {
    ref.read(currentKindProvider.notifier).set(kind);
    state = kind;
  }
}
