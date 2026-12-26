import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/more/categories/widgets/default_category_row.dart';
import 'package:mangayomi/providers/category_providers.dart';
import 'package:mangayomi/providers/date_format_state_provider.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/title/widgets/chapter_order_settings.dart';
import 'package:mangayomi/modules/updates/widgets/new_chapters_offer.dart';
import 'package:mangayomi/providers/general_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/library_updater.dart';
import 'package:mangayomi/services/new_chapters/notification_channel.dart';
import 'package:mangayomi/utils/item_type_filters.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/platform_utils.dart';

class LibrarySettingsScreen extends ConsumerWidget {
  const LibrarySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final autoUpdateInterval = ref.watch(
      autoLibraryUpdateIntervalStateProvider,
    );
    final autoUpdateWifiOnly = ref.watch(
      autoLibraryUpdateWifiOnlyStateProvider,
    );
    final animeOnly = ref.watch(animeOnlyTvModeProvider);
    final settings = ref.watch(settingsStreamProvider).asData?.value;
    final notify =
        NewChapterNotifications.isSupported &&
        (settings?.notifyNewChapters ?? false);
    final types = [
      for (final type in visibleItemTypes(ref.watch(hideItemsStateProvider)))
        if (!animeOnly || type == ItemType.anime) type,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.library)),
      body: ListView(
        padding: pageInsets(context),
        children: [
          ShioriSettingsGroup(
            title: l10n.updates,
            children: [
              ShioriValueRow<int>(
                autofocus: isTv,
                title: l10n.auto_library_update,
                value: autoUpdateInterval,
                // Never while the app is closed, whatever the interval.
                description: l10n.auto_library_update_when,
                options: [
                  for (final hours in libraryUpdateIntervals)
                    ShioriChoice(
                      hours,
                      _autoLibraryUpdateLabel(context, hours),
                    ),
                ],
                onChanged: (v) => ref
                    .read(autoLibraryUpdateIntervalStateProvider.notifier)
                    .set(v),
              ),
              if (autoUpdateInterval > 0 || notify)
                ShioriSwitchRow(
                  title: l10n.auto_library_update_wifi_only,
                  subtitle: l10n.auto_library_update_wifi_only_subtitle,
                  value: autoUpdateWifiOnly,
                  onChanged: (v) => ref
                      .read(autoLibraryUpdateWifiOnlyStateProvider.notifier)
                      .set(v),
                ),
              _UpdateRestrictionsRow(),
              if (NewChapterNotifications.isSupported)
                _NewChaptersRow(value: notify),
            ],
          ),
          _CategorySettings(types),
          ChapterOrderSettings(types),
        ],
      ),
    );
  }
}

/// The switch of the new chapter notifications, which says so where the
/// device's settings hold them back.
class _NewChaptersRow extends StatefulWidget {
  const _NewChaptersRow({required this.value});

  final bool value;

  @override
  State<_NewChaptersRow> createState() => _NewChaptersRowState();
}

class _NewChaptersRowState extends State<_NewChaptersRow> {
  late final AppLifecycleListener _lifecycle;
  String? _blocked;

  Future<void> _ask() async {
    final blocked = await NewChapterNotifications.blocked();
    if (mounted) setState(() => _blocked = blocked);
  }

  @override
  void initState() {
    super.initState();
    // The device's settings may have changed meanwhile.
    _lifecycle = AppLifecycleListener(onResume: _ask);
    _ask();
  }

  @override
  void didUpdateWidget(_NewChaptersRow old) {
    super.didUpdateWidget(old);
    if (old.value != widget.value) _ask();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final row = ShioriSwitchRow(
      title: l10n.notify_new_chapters,
      subtitle: switch (_blocked) {
        'notifications' => l10n.notify_new_chapters_refused(mobileSystem),
        'refresh' when isIOS => l10n.notify_new_chapters_no_refresh,
        'refresh' => l10n.notify_new_chapters_restricted,
        _ => l10n.notify_new_chapters_subtitle(mobileSystem),
      },
      value: widget.value,
      onChanged: (v) async {
        final allowed = await switchNewChapterNotifications(v);
        await _ask();
        // Else the row says it.
        if (!allowed && _blocked == null) sayNotificationsRefused(l10n);
      },
    );
    if (_blocked == null) return row;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row,
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ShioriSpace.s16,
            bottom: ShioriSpace.s8,
          ),
          child: ShioriButton.secondary(
            label: l10n.open_settings,
            icon: Symbols.open_in_new_rounded,
            onPressed: NewChapterNotifications.openSettings,
          ),
        ),
      ],
    );
  }
}

class _CategorySettings extends ConsumerWidget {
  const _CategorySettings(this.types);

  final List<ItemType> types;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(settingsStreamProvider).asData?.value;
    return Column(
      children: [
        ShioriSettingsGroup(
          title: l10n.categories,
          children: [
            ShioriSettingRow(
              title: l10n.edit_categories,
              arrow: true,
              onTap: () => context.push('/categories', extra: (false, 0)),
            ),
          ],
        ),
        if (settings != null)
          ShioriSettingsGroup(
            title: l10n.default_category,
            footer: l10n.default_category_description,
            children: [
              for (final type in types)
                _KindCategoryRow(type, settings: settings),
            ],
          ),
      ],
    );
  }
}

/// A kind's [DefaultCategoryRow], named after the kind.
class _KindCategoryRow extends ConsumerWidget {
  const _KindCategoryRow(this.itemType, {required this.settings});

  final ItemType itemType;
  final Settings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) => DefaultCategoryRow(
    itemType: itemType,
    settings: settings,
    categories:
        ref
            .watch(getMangaCategorieStreamProvider(itemType: itemType))
            .asData
            ?.value ??
        const [],
    title: itemType.localized(context.l10n),
  );
}

/// The label for one of [libraryUpdateIntervals], in hours.
String _autoLibraryUpdateLabel(BuildContext context, int hours) {
  final l10n = context.l10n;
  return switch (hours) {
    12 => l10n.auto_library_update_12_hours,
    24 => l10n.auto_library_update_daily,
    48 => l10n.auto_library_update_2_days,
    168 => l10n.auto_library_update_weekly,
    _ => l10n.auto_library_update_never,
  };
}

enum _UpdateRestriction { ended, unread, notStarted }

/// The entries every library update leaves alone, picked in one sheet.
class _UpdateRestrictionsRow extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final values = {
      _UpdateRestriction.ended: ref.watch(libraryUpdateSkipEndedStateProvider),
      _UpdateRestriction.unread: ref.watch(
        libraryUpdateSkipUnreadStateProvider,
      ),
      _UpdateRestriction.notStarted: ref.watch(
        libraryUpdateSkipNotStartedStateProvider,
      ),
    };
    String label(_UpdateRestriction r) => switch (r) {
      _UpdateRestriction.ended => l10n.library_update_skip_ended,
      _UpdateRestriction.unread => l10n.library_update_skip_unread,
      _UpdateRestriction.notStarted => l10n.library_update_skip_not_started,
    };
    final selected = {
      for (final MapEntry(:key, :value) in values.entries)
        if (value) key,
    };
    return ShioriSettingRow(
      title: l10n.library_update_restrictions,
      subtitle: selected.isEmpty
          ? l10n.library_update_restrictions_none
          : selected.map(label).join(', '),
      arrow: true,
      onTap: () async {
        final picked = await showShioriMultiChoice<_UpdateRestriction>(
          context,
          title: l10n.library_update_restrictions,
          message: l10n.library_update_restrictions_subtitle,
          selected: selected,
          options: [
            for (final r in _UpdateRestriction.values)
              ShioriChoice(r, label(r)),
          ],
        );
        if (picked == null) return;
        ref
            .read(libraryUpdateSkipEndedStateProvider.notifier)
            .set(picked.contains(_UpdateRestriction.ended));
        ref
            .read(libraryUpdateSkipUnreadStateProvider.notifier)
            .set(picked.contains(_UpdateRestriction.unread));
        ref
            .read(libraryUpdateSkipNotStartedStateProvider.notifier)
            .set(picked.contains(_UpdateRestriction.notStarted));
      },
    );
  }
}
