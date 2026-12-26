import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/modules/browse/show_extensions.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Why a global search has nothing to search; only one is solved by installing.
enum NoSourcesReason {
  /// Nothing installed for this item type. The novel library on a device that
  /// only ever installed manga extensions, for instance.
  noneInstalled,

  /// Sources exist, but "Only include pinned sources" is on and none of them
  /// are pinned.
  nonePinned,

  /// Sources exist and are not excluded by the pinned setting, so the NSFW
  /// filter is what removed them.
  allNsfw,
}

/// Which of the three, once the list to search is known to be empty.
NoSourcesReason noSourcesReason({
  required int installed,
  required bool pinnedOnly,
}) {
  if (installed == 0) return NoSourcesReason.noneInstalled;
  if (pinnedOnly) return NoSourcesReason.nonePinned;
  return NoSourcesReason.allNsfw;
}

/// Says why there is no source to search, and what puts it right. Two of the
/// three reasons are settings, so "no sources installed" would mislead.
class NoSourcesState extends ConsumerWidget {
  const NoSourcesState({
    super.key,
    required this.itemType,
    required this.installed,
    required this.pinnedOnly,
  });

  final ItemType itemType;
  final int installed;
  final bool pinnedOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reason = noSourcesReason(
      installed: installed,
      pinnedOnly: pinnedOnly,
    );
    final (String message, String hint) = switch (reason) {
      NoSourcesReason.noneInstalled => (
        l10n.global_search_no_sources(itemType.localized(l10n)),
        l10n.global_search_no_sources_hint,
      ),
      NoSourcesReason.nonePinned => (
        l10n.global_search_only_pinned(installed),
        l10n.global_search_only_pinned_hint,
      ),
      NoSourcesReason.allNsfw => (
        l10n.global_search_all_nsfw,
        l10n.global_search_all_nsfw_hint,
      ),
    };
    return ShioriEmptyState(
      mood: ShioriMood.worried,
      title: message,
      message: hint,
      actionLabel: reason == NoSourcesReason.noneInstalled
          ? l10n.show_extensions
          : l10n.settings,
      onAction: reason == NoSourcesReason.noneInstalled
          ? () => showExtensionsPage(ref, context, itemType)
          : () => context.push(SettingsPage.sources.route),
    );
  }
}
