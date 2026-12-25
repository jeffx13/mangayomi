import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/updates/providers/updates_last_seen_provider.dart';
import 'package:mangayomi/providers/installed_sources_provider.dart';
import 'package:mangayomi/providers/show_updates_badge_state_provider.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/utils/item_type_filters.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// [icon] with [count] on it, if there is one. The count grows with the text
/// only as far as a navigation bar's labels do, not over the icon.
Widget _counted(int count, Widget icon) => count == 0
    ? icon
    : MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: Badge(label: Text('$count'), child: icon),
      );

class ExtensionBadgeWidget extends ConsumerWidget {
  const ExtensionBadgeWidget({super.key, required this.icon});

  final Widget icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    var count = 0;
    for (final type in visibleItemTypes(ref.watch(hideItemsStateProvider))) {
      count += ref.watch(extensionUpdateCountProvider(type));
    }
    return _counted(count, icon);
  }
}

final _newUpdates = StreamProvider.autoDispose<int>((ref) {
  final hideItems = ref.watch(hideItemsStateProvider);
  final lastSeenAt = ref.watch(updatesLastSeenStateProvider);
  ref.watch(updatesRuleProvider);
  return updateRepository
      .watchUnreadExcludingHiddenItemTypes(
        hideManga: hideItems.contains("/MangaLibrary"),
        hideAnime: hideItems.contains("/AnimeLibrary"),
        hideNovel: hideItems.contains("/NovelLibrary"),
        since: lastSeenAt,
      )
      .asyncMap(listedUpdatesInPassing)
      .map((updates) => countNewUpdates(updates, lastSeenAt));
});

/// The chapters found since Updates was last opened, as Mihon counts them.
/// Opening or leaving Updates clears it; reading a chapter takes it off.
class UpdatesBadgeWidget extends ConsumerWidget {
  const UpdatesBadgeWidget({super.key, required this.icon});

  final Widget icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(showUpdatesBadgeStateProvider)) return icon;
    return _counted(ref.watch(_newUpdates).value ?? 0, icon);
  }
}
