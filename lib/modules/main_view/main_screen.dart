import 'package:mangayomi/utils/once_built.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/modules/main_view/current_kind.dart';
import 'package:mangayomi/modules/main_view/controllers/main_screen_lifecycle_mixin.dart';
import 'package:mangayomi/modules/main_view/nav_actions.dart';
import 'package:mangayomi/modules/main_view/nav_destinations.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/modules/main_view/nav_shrink.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/main_view/widgets/mobile_bottom_navigation.dart';
import 'package:mangayomi/modules/main_view/widgets/mode_bars.dart';
import 'package:mangayomi/modules/main_view/widgets/tablet_layout.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/widgets/nav_item.dart' show tabBarHeight;
import 'package:mangayomi/providers/downloaded_only_state_provider.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/router/router.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/utils/platform_utils.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen>
    with MainScreenLifecycleMixin, WidgetsBindingObserver {
  late final String _defaultLocation;

  // Keyed by route: the bottom bar hands back no index.
  String? _lastMobileNavDest;
  DateTime? _lastMobileNavTapTime;

  int currentIndex = 0;

  final NavShrink _navShrink = NavShrink();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    final navigationOrder = ref.read(navigationOrderStateProvider);
    final hiddenItems = ref.read(hideItemsStateProvider);

    // On the anime-only TV layout, never land on a hidden manga/novel library.
    final order = ref.read(animeOnlyTvModeProvider)
        ? navigationOrder.where(isNotHiddenLibOnTv).toList()
        : navigationOrder;
    _defaultLocation = homeLocation(order, hiddenItems);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.go(_defaultLocation);
        initLifecycleServices();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    disposeLifecycleServices();
    super.dispose();
  }

  // A tab's Scaffold does this itself, but not for a list with a controller of
  // its own, nor below a band across the top (Incognito, Downloaded only).
  @override
  void handleStatusBarTap() {
    if (ModalRoute.of(context)?.isCurrent ?? true) scrollTabToTop(context);
  }

  bool _onPageScroll(ScrollNotification notification, {required bool glass}) {
    if (!glass || notification.metrics.axis != Axis.vertical) {
      return false;
    }

    var changed = false;
    if (notification is ScrollUpdateNotification) {
      final metrics = notification.metrics;
      if (metrics.maxScrollExtent <= 0 ||
          metrics.pixels <= metrics.minScrollExtent) {
        changed = _navShrink.reset();
      } else {
        changed = _navShrink.update(notification.scrollDelta ?? 0);
      }
    }
    if (changed) setState(() {});
    return false;
  }

  final _pageKey = GlobalKey();

  void _wakeNav() {
    if (_navShrink.reset()) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TabBarStyle>(tabBarStyleProvider, (previous, next) {
      if (next != TabBarStyle.glass) _wakeNav();
    });
    // Remember where the user was inside each group, so tapping the group
    // brings them back there.
    ref.listen<String?>(routerCurrentLocationStateProvider, (_, location) {
      if (location != null) {
        ref.read(lastNavMemberProvider.notifier).visit(location);
      }
    });

    final navigationOrder = ref.watch(navigationOrderStateProvider);
    final hideItems = ref.watch(hideItemsStateProvider);
    // A television has its own home and keeps one destination per route.
    final grouped = !isTv;
    final location = ref.watch(routerCurrentLocationStateProvider);

    return Consumer(
      builder: (context, ref, child) {
        final style = ref.watch(tabBarStyleProvider);
        final rail = wantsNavRail(
          MediaQuery.sizeOf(context),
          glassPicked:
              !isTv && ref.watch(tabBarChoiceProvider) == TabBarStyle.glass,
        );
        final foot = rail || !TickerMode.valuesOf(context).enabled
            ? 0.0
            : tabBarHeight(context, style);
        onceBuilt(() => tabBarFoot.value = foot);
        // Whether the capsule floats over the page.
        final glass = !rail && style == TabBarStyle.glass;
        final onReadingScreen = isReadingScreen(location);
        List<String> dest = navigationOrder
            .where((nav) => !hideItems.contains(nav))
            .toList();

        // Anime-only TV layout: drop the manga & novel library tabs.
        if (ref.watch(animeOnlyTvModeProvider)) {
          dest = dest.where(isNotHiddenLibOnTv).toList();
        }

        if (grouped) dest = groupDestinations(dest);

        final here = location ?? _defaultLocation;
        final currentIdx = dest.indexOf(destinationOf(here, dest) ?? here);
        if (currentIdx != -1) currentIndex = currentIdx;

        final incognitoMode = ref.watch(incognitoModeStateProvider);
        final downloadedOnly = ref.watch(downloadedOnlyStateProvider);
        final isLongPressed = ref.watch(isLongPressedStateProvider);
        final searchHint = ref.watch(showNavDoubleTapTooltipStateProvider);
        final kind = ref.watch(currentKindProvider);
        // Turning a phone moves the pages beside the rail and back: by the
        // key they move as they are.
        final page = KeyedSubtree(key: _pageKey, child: widget.child);

        return FloatingNavigationScope(
          enabled: glass,
          child: Column(
            children: [
              if (!onReadingScreen)
                DownloadedOnlyBar(downloadedOnly: downloadedOnly),
              if (!onReadingScreen)
                // Under the downloaded-only band, the band takes the
                // status bar's space.
                MediaQuery.removePadding(
                  context: context,
                  removeTop: downloadedOnly,
                  child: IncognitoModeBar(incognitoMode: incognitoMode),
                ),
              Flexible(
                child: MediaQuery.removePadding(
                  context: context,
                  // A band takes the status bar's space.
                  removeTop:
                      !onReadingScreen && (downloadedOnly || incognitoMode),
                  child: Scaffold(
                    extendBody: glass,
                    body: NotificationListener<ScrollNotification>(
                      onNotification: (notification) =>
                          _onPageScroll(notification, glass: glass),
                      child: rail
                          ? MainTabletLayout(
                              isLongPressed: isLongPressed,
                              location: location,
                              dest: dest,
                              destinations: railDestinations(
                                context,
                                dest,
                                kind: kind,
                                searchHint: searchHint,
                              ),
                              currentIndex: currentIndex,
                              child: page,
                            )
                          : page,
                    ),
                    // While selecting, a bar of no height would still take the
                    // home indicator's room from the selection bar in the page.
                    bottomNavigationBar: rail || isLongPressed
                        ? null
                        : MainMobileBottomNavigation(
                            isLongPressed: isLongPressed,
                            location: location,
                            currentIndex: currentIndex,
                            destinations: barDestinations(
                              context,
                              dest,
                              kind: kind,
                              searchHint: searchHint,
                            ),
                            style: style,
                            shrink: _navShrink.shrunk ? 1.0 : 0.0,
                            onWake: _wakeNav,
                            onDestinationSelected: (index) {
                              final destination = dest[index];
                              final now = DateTime.now();
                              final isDoubleTap = isNavDoubleTap(
                                destination,
                                _lastMobileNavDest,
                                _lastMobileNavTapTime,
                                now,
                              );
                              if (isDoubleTap) {
                                _lastMobileNavDest = null;
                                _lastMobileNavTapTime = null;
                              } else {
                                _lastMobileNavDest = destination;
                                _lastMobileNavTapTime = now;
                              }
                              openNavDestination(
                                context,
                                ref,
                                destination,
                                isDoubleTap: isDoubleTap,
                              );
                            },
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
