import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/settings/settings_index.dart';
import 'package:mangayomi/modules/settings/settings_pages.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

const _kept = 3;

/// The settings changed last on this device, the latest first, by their names
/// in the search's index.
final changedSettingsProvider = NotifierProvider<ChangedSettings, List<String>>(
  ChangedSettings.new,
);

class ChangedSettings extends Notifier<List<String>> {
  @override
  List<String> build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.currentOrNull?.changedSettings ?? const [];
  }

  void note(String key) {
    if (state.firstOrNull == key) return;
    final now = [
      key,
      for (final other in state)
        if (other != key) other,
    ].take(_kept).toList();
    state = now;
    settingsRepository.update((settings) => settings.changedSettings = now);
  }
}

String _keyOf(SettingsEntry entry) =>
    '${entry.page.name}/${entry.tab?.name ?? ''}/'
    '${entry.title(lookupAppLocalizations(const Locale('en')))}';

/// The entries of the index that [keys] name, in their order.
List<SettingsEntry> changedEntries(List<String> keys) {
  if (keys.isEmpty) return const [];
  final byKey = {for (final e in settingsEntries()) _keyOf(e): e};
  return [for (final key in keys) ?byKey[key]];
}

/// Notes which settings the rows of the page at [route] change.
class NoteSettingChanges extends ConsumerWidget {
  const NoteSettingChanges({
    super.key,
    required this.route,
    this.tabs = const [],
    required this.child,
  });

  final String route;

  /// The tabs under the [DefaultTabController] above, if the page has any.
  final List<SettingsTab> tabs;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = tabs.isEmpty ? null : DefaultTabController.of(context);
    return ShioriSettingChanges(
      onChanged: (title) {
        final tab = controller == null ? null : tabs[controller.index];
        final entry = settingsEntries()
            .where(
              (e) =>
                  (e.route ?? e.page.route) == route &&
                  (tab == null || e.tab == tab) &&
                  e.title(l10n) == title,
            )
            .firstOrNull;
        if (entry == null || !context.mounted) return;
        ref.read(changedSettingsProvider.notifier).note(_keyOf(entry));
      },
      child: child,
    );
  }
}
