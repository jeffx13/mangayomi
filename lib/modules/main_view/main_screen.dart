import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/main_view/controllers/main_screen_lifecycle_mixin.dart';
import 'package:mangayomi/modules/main_view/nav_actions.dart';
import 'package:mangayomi/modules/main_view/nav_groups.dart';
import 'package:mangayomi/modules/main_view/nav_shrink.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/main_view/widgets/mobile_bottom_navigation.dart';
import 'package:mangayomi/modules/main_view/widgets/mode_bars.dart';
import 'package:mangayomi/modules/main_view/widgets/nav_destination_builders.dart';
import 'package:mangayomi/modules/main_view/widgets/read_aloud_mini_bar.dart';
import 'package:mangayomi/modules/main_view/widgets/tablet_layout.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';
import 'package:mangayomi/providers/downloaded_only_state_provider.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/floating_navigation_bar_state_provider.dart';
import 'package:mangayomi/providers/browse_state_provider.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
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

  final NavDestinationBuilders _navBuilders = NavDestinationBuilders();

  // Double-tapping a Manga/Anime/Novel destination on the mobile bottom bar
  // opens Global Search scoped to that type, mirroring the desktop rail's
  // double-click. Keyed by destination string since the bottom bar callback
  // only hands back the route, not an index.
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
    final visible = order.where((e) => !hiddenItems.contains(e)).toList();
    _defaultLocation = visible.isNotEmpty ? visible.first : "/AnimeLibrary";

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

  bool _onPageScroll(
    ScrollNotification notification, {
    required bool useFloatingNav,
  }) {
    if (!useFloatingNav || notification.metrics.axis != Axis.vertical) {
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

  void _wakeNav() {
    if (_navShrink.reset()) setState(() {});
  }

  static bool _isReadingScreen(String? location) {
    return location == '/mangaReaderView' ||
        location == '/animePlayerView' ||
        location == '/novelReaderView';
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Locale>(l10nLocaleStateProvider, (previous, next) {
      _navBuilders.clearCache();
      setState(() {});
    });
    // Destinations are cached by route list alone, so a toggle that only
    // changes what's baked into those same widgets (the tooltip) needs its
    // own cache-busting listener, same as the locale above.
    ref.listen<bool>(showNavDoubleTapTooltipStateProvider, (previous, next) {
      _navBuilders.clearCache();
      setState(() {});
    });
    ref.listen<bool>(floatingNavigationBarStateProvider, (previous, next) {
      if (!next) _wakeNav();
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
    final grouped = ref.watch(navGroupingProvider) && !isTv;
    final location = ref.watch(routerCurrentLocationStateProvider);

    return Consumer(
      builder: (context, ref, child) {
        final useFloatingNav = shouldUseFloatingNav(
          enabled: ref.watch(floatingNavigationBarStateProvider),
        );
        final prefersNavRail = context.prefersNavRail(
          useFloatingNav: useFloatingNav,
        );
        final isReadingScreen = _isReadingScreen(location);
        List<String> dest = navigationOrder
            .where((nav) => !hideItems.contains(nav))
            .toList();

        // Anime-only TV layout: drop the manga & novel library tabs.
        if (ref.watch(animeOnlyTvModeProvider)) {
          dest = dest.where(isNotHiddenLibOnTv).toList();
        }

        if (grouped) dest = groupDestinations(dest);

        final group = NavGroup.of(location);
        final currentIdx = dest.indexOf(
          grouped && group != null && dest.contains(group)
              ? group
              : location ?? _defaultLocation,
        );
        if (currentIdx != -1) currentIndex = currentIdx;

        final incognitoMode = ref.watch(incognitoModeStateProvider);
        final downloadedOnly = ref.watch(downloadedOnlyStateProvider);
        final isLongPressed = ref.watch(isLongPressedStateProvider);

        return FloatingNavigationScope(
          enabled: useFloatingNav,
          child: Column(
            children: [
              if (!isReadingScreen)
                DownloadedOnlyBar(downloadedOnly: downloadedOnly),
              if (!isReadingScreen)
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
                      !isReadingScreen && (downloadedOnly || incognitoMode),
                  child: Scaffold(
                    extendBody: useFloatingNav,
                    body: NotificationListener<ScrollNotification>(
                      onNotification: (notification) => _onPageScroll(
                        notification,
                        useFloatingNav: useFloatingNav,
                      ),
                      child: prefersNavRail
                          ? MainTabletLayout(
                              isLongPressed: isLongPressed,
                              location: location,
                              dest: dest,
                              currentIndex: currentIndex,
                              ref: ref,
                              buildNavigationWidgetsDesktop:
                                  _navBuilders.buildNavigationWidgetsDesktop,
                              child: widget.child,
                            )
                          : widget.child,
                    ),
                    bottomNavigationBar: prefersNavRail
                        ? (isLongPressed
                              ? null
                              : const ReadAloudMiniBar(lowest: true))
                        : MainMobileBottomNavigation(
                            isLongPressed: isLongPressed,
                            location: location,
                            currentIndex: currentIndex,
                            dest: dest,
                            ref: ref,
                            useFloatingNav: useFloatingNav,
                            shrink: _navShrink.shrunk ? 1.0 : 0.0,
                            onWake: _wakeNav,
                            buildNavigationWidgetsMobile:
                                _navBuilders.buildNavigationWidgetsMobile,
                            onDestinationSelected: (destination) {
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
