import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/main_view/nav_destinations.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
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

    Widget part(String route, int index) => Row(
      key: Key('navigation_$route'),
      children: [
        RowHandle(index),
        Expanded(
          child: ShioriSwitchRow(
            key: Key(route),
            title: NavDestination.of(route).label(l10n),
            // Always shown, so there is a way back to the settings and sources.
            subtitle: _fixed(route) ? l10n.nav_always_shown : null,
            value: !hideItems.contains(route),
            onChanged: _fixed(route)
                ? null
                : (shown) => ref.read(hideItemsStateProvider.notifier).set([
                    ...hideItems.where((item) => item != route),
                    if (!shown) route,
                  ]),
          ),
        ),
      ],
    );

    void order(List<String> routes) =>
        ref.read(navigationOrderStateProvider.notifier).set(routes);

    // A television keeps one destination per route.
    final blocks = isTv ? null : _blocks(navigationOrder, hideItems);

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
        footer: isTv
            ? null
            : ShioriSettingsGroup(
                footer: l10n.nav_order_help,
                children: const [],
              ),
        buildDefaultDragHandles: false,
        itemCount: blocks?.length ?? navigationOrder.length,
        itemBuilder: (context, index) {
          if (blocks == null) return part(navigationOrder[index], index);
          final (tab, routes) = blocks[index];
          if (!NavGroup.members.containsKey(tab)) return part(tab, index);
          final shown = [
            for (final route in routes)
              if (!hideItems.contains(route)) NavDestination.of(route),
          ];
          return Column(
            key: Key('navigation_$tab'),
            children: [
              Row(
                children: [
                  RowHandle(index),
                  Expanded(
                    child: ShioriSettingRow(
                      title: NavDestination.of(tab).label(l10n),
                      subtitle: switch (shown) {
                        [] => l10n.nav_not_shown,
                        [final only] => l10n.nav_shown_as(only.label(l10n)),
                        _ => null,
                      },
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: ShioriSpace.s32,
                ),
                child: ReorderableListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  buildDefaultDragHandles: false,
                  itemCount: routes.length,
                  itemBuilder: (context, i) => part(routes[i], i),
                  onReorderItem: (oldIndex, newIndex) => order([
                    for (final (other, members) in blocks)
                      ...other == tab
                          ? moveItem(members, oldIndex, newIndex)
                          : members,
                  ]),
                ),
              ),
            ],
          );
        },
        onReorderItem: (oldIndex, newIndex) => order(
          blocks == null
              ? moveItem(navigationOrder, oldIndex, newIndex)
              : [
                  for (final (_, members) in moveItem(
                    blocks,
                    oldIndex,
                    newIndex,
                  ))
                    ...members,
                ],
        ),
      ),
    );
  }

  static bool _fixed(String route) => route == '/more' || route == '/browse';

  /// The bar's tabs in its order, each with the routes it holds. One with
  /// every part off stands where its first part is, to be switched on again.
  List<(String, List<String>)> _blocks(
    List<String> order,
    List<String> hidden,
  ) {
    final members = <String, List<String>>{};
    for (final route in order) {
      (members[NavGroup.of(route) ?? route] ??= []).add(route);
    }
    int place(List<String> routes) => order.indexOf(
      routes.firstWhere(
        (route) => !hidden.contains(route),
        orElse: () => routes.first,
      ),
    );
    return [for (final MapEntry(:key, :value) in members.entries) (key, value)]
      ..sort((a, b) => place(a.$2).compareTo(place(b.$2)));
  }
}
