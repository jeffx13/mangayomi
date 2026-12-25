import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/main_view/nav_destinations.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/widgets/row_handle.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/utils/reorder.dart';

class CustomNavigationSettings extends ConsumerStatefulWidget {
  const CustomNavigationSettings({super.key});

  @override
  ConsumerState<CustomNavigationSettings> createState() =>
      _CustomNavigationSettingsState();
}

class _CustomNavigationSettingsState
    extends ConsumerState<CustomNavigationSettings> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final navigationOrder = ref.watch(navigationOrderStateProvider);
    final hideItems = ref.watch(hideItemsStateProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.reorder_navigation)),
      body: ReorderableListView.builder(
        padding: pageInsets(context),
        header: isTv
            ? ShioriSettingsGroup(
                children: [
                  ShioriSwitchRow(
                    title: l10n.anime_only_tv_layout,
                    subtitle: l10n.anime_only_beta_subtitle,
                    value: ref.watch(animeOnlyTvModeProvider),
                    onChanged: (v) =>
                        ref.read(animeOnlyTvModeProvider.notifier).set(v),
                  ),
                ],
              )
            : null,
        buildDefaultDragHandles: false,
        itemCount: navigationOrder.length,
        itemBuilder: (context, index) {
          final navigation = navigationOrder[index];
          // Always shown, so there is a way back to the settings and sources.
          final fixed = navigation == "/more" || navigation == "/browse";
          return Row(
            key: Key('navigation_$navigation'),
            children: [
              RowHandle(index),
              Expanded(
                child: ShioriSwitchRow(
                  key: Key(navigation),
                  title: NavDestination.of(navigation).label(l10n),
                  value: !hideItems.contains(navigation),
                  onChanged: fixed
                      ? null
                      : (shown) =>
                            ref.read(hideItemsStateProvider.notifier).set([
                              ...hideItems.where((item) => item != navigation),
                              if (!shown) navigation,
                            ]),
                ),
              ),
            ],
          );
        },
        onReorderItem: (oldIndex, newIndex) => ref
            .read(navigationOrderStateProvider.notifier)
            .set(moveItem(navigationOrder, oldIndex, newIndex)),
      ),
    );
  }
}
