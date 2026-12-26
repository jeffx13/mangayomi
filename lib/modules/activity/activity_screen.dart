import 'package:mangayomi/modules/main_view/widgets/kind_pager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/activity/activity_part.dart';
import 'package:mangayomi/modules/history/history_feed.dart';
import 'package:mangayomi/modules/history/history_tab.dart';
import 'package:mangayomi/modules/activity/activity_filters.dart';
import 'package:mangayomi/modules/activity/activity_selection.dart';
import 'package:mangayomi/modules/widgets/search_in_bar.dart';
import 'package:mangayomi/modules/main_view/current_kind.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/modules/main_view/widgets/kind_titles.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/upcoming/upcoming_tab.dart';
import 'package:mangayomi/modules/updates/providers/updates_last_seen_provider.dart';
import 'package:mangayomi/modules/updates/updates_tab.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';
import 'package:mangayomi/modules/widgets/desktop_keys.dart';
import 'package:mangayomi/modules/widgets/restore_bottom_padding.dart';
import 'package:mangayomi/modules/widgets/selection_app_bar.dart';
import 'package:mangayomi/modules/widgets/tv_pill.dart';
import 'package:mangayomi/providers/history_filters_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/services/update_errors_provider.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A television has one page for Updates and one for History instead.
class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({required this.part, this.pushed = false, super.key});

  final ActivityPart part;

  /// Over other pages, where it changes its part by itself, not by the route.
  final bool pushed;

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  late ActivityPart _part = widget.part;
  late final KindPagerPosition _position;

  final _searches = <ActivityPart, TextEditingController>{};

  final _histories = <ItemType, GlobalKey<HistoryTabState>>{};
  final _updates = <ItemType, GlobalKey<UpdateTabState>>{};

  var _selected = 0;

  /// Kept, so that the bar leaves with its buttons.
  var _actions = const <ShioriBarAction>[];

  late ItemType _kind;

  /// A message asked for a kind, which the news don't then change.
  var _asked = false;

  late final ProviderContainer _container;

  @override
  void initState() {
    super.initState();
    _container = ProviderScope.containerOf(context, listen: false);
    _position = KindPagerPosition((
      kind: ref.read(activityKindProvider),
      tab: _part,
    ));
    // A visited tab stays mounted, so the route marks entering and leaving.
    ref.listenManual<String?>(routerCurrentLocationStateProvider, (
      previous,
      next,
    ) {
      final was = isUpdatesLocation(previous);
      final there = isUpdatesLocation(next);
      // A link leads away past the selection bar, whose room the tabs need.
      if (NavGroup.of(previous) == NavGroup.activity &&
          NavGroup.of(next) != NavGroup.activity) {
        _clearSelection();
      }
      if (there && !was) {
        _arrive();
      } else if (was && !there) {
        _asked = false;
        ref.read(updatesLastSeenStateProvider.notifier).markSeen();
      }
    });
    updatesKindAsked.addListener(_openAskedKind);
    // Already there when first built.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _openAskedKind();
      if (_part == ActivityPart.updates &&
          (widget.pushed ||
              isUpdatesLocation(
                ref.read(routerCurrentLocationStateProvider),
              ))) {
        _arrive();
      }
    });
  }

  @override
  void didUpdateWidget(ActivityScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.part != oldWidget.part) _show(widget.part);
  }

  @override
  void dispose() {
    updatesKindAsked.removeListener(_openAskedKind);
    _position.dispose();
    for (final search in _searches.values) {
      search.dispose();
    }
    if (_selected > 0) {
      // Not while the navigator builds, when a provider can't change.
      final container = _container;
      Future(() {
        try {
          container.read(isLongPressedStateProvider.notifier).update(false);
        } on StateError {
          // The whole app went with the page, and the selection with it.
        }
      });
    }
    super.dispose();
  }

  void _openAskedKind() {
    final kind = updatesKindAsked.value;
    if (kind == null || !mounted) return;
    updatesKindAsked.value = null;
    if (!ref.read(visibleKindsProvider).contains(kind)) return;
    _asked = true;
    ref.read(activityKindProvider.notifier).turn(kind);
  }

  /// On the kind that has the news, which then stop being new.
  void _arrive() {
    if (!_asked) {
      final since = ref.read(updatesLastSeenStateProvider);
      final kinds = ref.read(visibleKindsProvider);
      final shown = ref.read(activityKindProvider);
      ref
          .read(activityKindProvider.notifier)
          .turn(kindWithNews(kinds, shown, since));
    }
    ref.read(updatesLastSeenStateProvider.notifier).markSeen();
    ref.read(updateErrorsProvider.notifier).prune();
  }

  /// Changes to [part], at once; a selection ends with its part.
  void _show(ActivityPart part) {
    if (part == _part) return;
    final was = _part;
    _part = part;
    // Once this build is over, when a list and a provider may change.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _clearSelection();
      // Pushed over other pages there is no route to tell of it.
      if (!widget.pushed) return;
      if (part == ActivityPart.updates) {
        _arrive();
      } else if (was == ActivityPart.updates) {
        ref.read(updatesLastSeenStateProvider.notifier).markSeen();
      }
    });
  }

  void _turn(ItemType kind, ActivityPart part) {
    if (kind != _kind) ref.read(activityKindProvider.notifier).pick(kind);
    if (part == _part) return;
    setState(() => _show(part));
    if (!widget.pushed) context.go(part.route);
  }

  ActivitySelection? get _picking => switch (_part) {
    ActivityPart.updates => _updates[_kind]?.currentState,
    ActivityPart.history => _histories[_kind]?.currentState,
    ActivityPart.upcoming => null,
  };

  void _clearSelection() {
    for (final list in [..._updates.values, ..._histories.values]) {
      (list.currentState as ActivitySelection?)?.clearSelection();
    }
  }

  void _onSelection(int count) {
    setState(() => _selected = count);
    ref.read(isLongPressedStateProvider.notifier).update(count > 0);
  }

  void _openSearch() {
    if (_part == ActivityPart.upcoming) return;
    setState(() => _searches[_part] ??= TextEditingController());
  }

  bool _closeSearch([ActivityPart? of]) {
    final search = _searches[of ?? _part];
    if (search == null) return false;
    setState(() => _searches.remove(of ?? _part));
    // Its field is still there until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => search.dispose());
    return true;
  }

  /// The navigation settings' parts in order, the one shown, and Upcoming.
  List<ActivityPart> _parts(List<String> destinations) {
    if (isTv) return [_part];
    final listed = [
      for (final route in destinations)
        for (final part in const [ActivityPart.updates, ActivityPart.history])
          if (part.route == route) part,
    ];
    if (_part != ActivityPart.upcoming && !listed.contains(_part)) {
      listed.add(_part);
    }
    return [...listed, ActivityPart.upcoming];
  }

  String _label(ActivityPart part) => switch (part) {
    ActivityPart.updates => context.l10n.updates,
    ActivityPart.history => context.l10n.history,
    ActivityPart.upcoming => context.l10n.upcoming,
  };

  @override
  Widget build(BuildContext context) {
    final kinds = ref.watch(visibleKindsProvider);
    if (kinds.isEmpty) return const SizedBox.shrink();
    final current = ref.watch(activityKindProvider);
    // A link can open a hidden library, which makes its kind the current one.
    final kind = _kind = kinds.contains(current) ? current : kinds.first;
    final parts = _parts(ref.watch(visibleNavDestinationsProvider));
    // Another kind starts afresh.
    ref.listen(activityKindProvider, (previous, next) {
      _clearSelection();
      [..._searches.keys].forEach(_closeSearch);
    });
    final selecting = _selected > 0;

    if (selecting) {
      _actions = _picking?.selectionActions(context) ?? const [];
    }

    final page = Scaffold(
      extendBody: selecting && FloatingNavigationScope.enabledOf(context),
      appBar: selecting
          ? SelectionAppBar(
              count: _selected,
              onClose: _clearSelection,
              onAll: () => _picking?.selectAll(),
            )
          : _head(kinds, kind),
      bottomNavigationBar: BottomSelectBar(
        isVisible: selecting,
        actions: _actions,
      ),
      // The bar above keeps its place, so the tabs' room comes off the padding.
      body: RestoreBottomPadding(
        bottom: selecting ? 0 : MediaQuery.paddingOf(context).bottom,
        child: KindPager(
          position: _position,
          tabs: {for (final kind in kinds) kind: parts},
          shown: (kind: kind, tab: _part),
          tabOf: (_) => _part,
          onTurned: (page) => _turn(page.kind, page.tab as ActivityPart),
          turning: selecting ? KindTurning.off : KindTurning.round,
          words: (kind) => parts.length < 2
              ? null
              : [
                  for (final part in parts)
                    part == ActivityPart.updates
                        ? _UpdatesWord(label: _label(part), kind: kind)
                        : Tab(text: _label(part)),
                ],
          ahead: isTv ? null : (_) => true,
          given: (page) => _queryOf(page, kind),
          page: (page) =>
              _list(page.tab as ActivityPart, page.kind, _queryOf(page, kind)),
        ),
      ),
    );
    return PageKeys(
      find: _part == ActivityPart.upcoming ? null : _openSearch,
      close: () {
        if (_selected > 0) {
          _clearSelection();
          return true;
        }
        return _closeSearch();
      },
      child: PopScope(
        canPop: !selecting,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) _clearSelection();
        },
        child: page,
      ),
    );
  }

  /// The words searched for on [page]; only the kind [shown] has any.
  String _queryOf(KindTab page, ItemType shown) =>
      page.kind == shown ? _searches[page.tab]?.text ?? '' : '';

  Widget _list(ActivityPart part, ItemType kind, String query) =>
      switch (part) {
        ActivityPart.updates => UpdateTab(
          key: _updates.putIfAbsent(kind, GlobalKey<UpdateTabState>.new),
          itemType: kind,
          query: query,
          onRefresh: () => updateKind(ref, context, kind),
          onSelectionChanged: _onSelection,
        ),
        ActivityPart.history => HistoryTab(
          key: _histories.putIfAbsent(kind, GlobalKey<HistoryTabState>.new),
          itemType: kind,
          query: query,
          onSelectionChanged: _onSelection,
        ),
        ActivityPart.upcoming => UpcomingTab(itemType: kind),
      };

  PreferredSizeWidget _head(List<ItemType> kinds, ItemType kind) {
    final search = _searches[_part];
    final l10n = context.l10n;
    final c = context.shiori.color;
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      centerTitle: false,
      // Beside a back arrow the three kinds need the room.
      titleSpacing: widget.pushed ? 0 : null,
      leadingWidth: widget.pushed ? kMinInteractiveDimension : null,
      title: search != null
          ? null
          : isTv
          ? Text(
              _label(_part),
              style: context.shiori.text.screenTitle.copyWith(color: c.fg),
            )
          : KindTitles(
              kinds: kinds,
              selected: kind,
              position: _position,
              onSelected: (kind) => _turn(kind, _part),
            ),
      actions: [
        if (search != null)
          SearchInBar(
            controller: search,
            // Back at a search that has words, the keyboard stays down.
            autofocus: search.text.isEmpty,
            onChanged: (_) => setState(() {}),
            onBack: () => _closeSearch(),
          )
        else if (_part != ActivityPart.upcoming)
          IconButton(
            tooltip: MaterialLocalizations.of(context).searchFieldLabel,
            focusColor: tvIconFocusColor(context),
            onPressed: _openSearch,
            icon: const Icon(Symbols.search_rounded),
          ),
        ...switch (_part) {
          ActivityPart.updates => _updatesActions(kind),
          ActivityPart.history => _historyActions(kind),
          ActivityPart.upcoming => const <Widget>[],
        },
      ],
      // A television picks the kind by pills.
      bottom: isTv && kinds.length > 1
          ? PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Padding(
                padding: const EdgeInsets.only(bottom: ShioriSpace.s8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: ShioriSpace.s8,
                  children: [
                    for (final each in kinds)
                      TvPill(
                        label: each.localized(l10n),
                        selected: each == kind,
                        onTap: () =>
                            ref.read(activityKindProvider.notifier).pick(each),
                      ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  /// The tint under a television's focus, so the remote's place is seen.
  Color? tvIconFocusColor(BuildContext context) => isTv
      ? context.shiori.color.accent.withValues(alpha: Alphas.tvFocus)
      : null;

  List<Widget> _updatesActions(ItemType kind) {
    final l10n = context.l10n;
    // Without a finger there is no pulling down, so it has a button.
    final button = isDesktop || isTv;
    return [
      _filterButton(
        kind,
        ref.watch(updatesFiltersProvider)[kind]?.isOn ?? false,
        updates: true,
      ),
      if (button)
        IconButton(
          tooltip: l10n.refresh,
          focusColor: tvIconFocusColor(context),
          icon: const Icon(Symbols.refresh_rounded),
          onPressed: () => updateKind(ref, context, kind),
        ),
      ..._emptying(
        () => confirmClearUpdates(context, kind),
        others: [
          if (!button)
            ShioriMenuItem(
              label: l10n.update_library,
              icon: Symbols.refresh_rounded,
              onSelected: () => updateKind(ref, context, kind),
            ),
        ],
      ),
    ];
  }

  List<Widget> _historyActions(ItemType kind) => [
    _filterButton(
      kind,
      ref.watch(historyFiltersProvider)[kind]?.isOn ?? false,
      updates: false,
    ),
    ..._emptying(() => confirmClearHistory(context, kind)),
  ];

  Widget _filterButton(ItemType kind, bool on, {required bool updates}) =>
      IconButton(
        focusColor: tvIconFocusColor(context),
        tooltip: context.l10n.filter,
        isSelected: on,
        icon: Icon(
          Symbols.filter_list_rounded,
          color: on ? context.shiori.color.accentInk : null,
        ),
        onPressed: () => showActivityFilters(
          context,
          kind,
          updates ? updateSources(kind) : historySources(kind),
          updates: updates,
        ),
      );

  /// A television has a button for removing everything.
  List<Widget> _emptying(
    VoidCallback empty, {
    List<ShioriMenuItem> others = const [],
  }) {
    final label = context.l10n.remove_everything;
    return [
      if (isTv)
        IconButton(
          tooltip: label,
          focusColor: tvIconFocusColor(context),
          onPressed: empty,
          icon: const Icon(Symbols.delete_sweep_rounded),
        )
      else
        ShioriMenuButton(
          tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
          items: [
            ...others,
            ShioriMenuItem(
              label: label,
              icon: Symbols.delete_sweep_rounded,
              destructive: true,
              onSelected: empty,
            ),
          ],
        ),
    ];
  }
}

class _UpdatesWord extends ConsumerWidget {
  const _UpdatesWord({required this.label, required this.kind});

  final String label;
  final ItemType kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(unreadUpdateCountProvider(kind)).value ?? 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ShioriSpace.s4,
      children: [
        Tab(text: label),
        if (count > 0)
          Text(
            '$count',
            style: context.shiori.text.meta.copyWith(
              color: context.shiori.color.fgMuted,
            ),
          ),
      ],
    );
  }
}
