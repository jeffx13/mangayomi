import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/main_view/nav_actions.dart';
import 'package:mangayomi/modules/main_view/nav_destinations.dart';
import 'package:mangayomi/modules/main_view/widgets/listening_bar.dart';
import 'package:mangayomi/modules/widgets/nav_item.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/utils/extensions/build_context_extensions.dart';
import 'package:mangayomi/modules/widgets/bottom_select_bar.dart';

class MainTabletLayout extends ConsumerStatefulWidget {
  const MainTabletLayout({
    super.key,
    required this.isLongPressed,
    required this.location,
    required this.dest,
    required this.destinations,
    required this.currentIndex,
    required this.child,
  });

  final bool isLongPressed;
  final String? location;
  final List<String> dest;

  /// What the rail shows for [dest].
  final List<NavigationRailDestination> destinations;
  final int currentIndex;
  final Widget child;

  @override
  ConsumerState<MainTabletLayout> createState() => _TabletLayoutState();
}

class _TabletLayoutState extends ConsumerState<MainTabletLayout> {
  static const _railWidth = 100.0;

  // D-pad traversal doesn't cross into the rail, so focus is moved between the
  // two scopes by hand.
  final FocusScopeNode _railScope = FocusScopeNode(debugLabel: 'navRailScope');
  final FocusScopeNode _contentScope = FocusScopeNode(
    debugLabel: 'navContentScope',
  );
  bool _didAutofocusRail = false;

  // NavigationRail takes taps itself, so a double tap is told by its time.
  int? _lastNavTapIndex;
  DateTime? _lastNavTapTime;

  void _onDestinationTapped(BuildContext context, int newIndex) {
    final now = DateTime.now();
    final isDoubleTap = isNavDoubleTap(
      newIndex,
      _lastNavTapIndex,
      _lastNavTapTime,
      now,
    );

    if (isDoubleTap) {
      _lastNavTapIndex = null;
      _lastNavTapTime = null;
    } else {
      _lastNavTapIndex = newIndex;
      _lastNavTapTime = now;
    }
    openNavDestination(
      context,
      ref,
      widget.dest[newIndex],
      isDoubleTap: isDoubleTap,
    );
  }

  @override
  void dispose() {
    _railScope.dispose();
    _contentScope.dispose();
    super.dispose();
  }

  // Left that can't move inside the content goes to the rail; Right from the
  // rail goes back.
  KeyEventResult _handleTvKey(KeyEvent event, bool railVisible) {
    if (!railVisible) return KeyEventResult.ignored;
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowLeft) {
      if (_railScope.hasFocus) return KeyEventResult.ignored;
      final current = FocusManager.instance.primaryFocus;
      final moved = current?.focusInDirection(TraversalDirection.left) ?? false;
      if (!moved) _railScope.requestFocus();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight && _railScope.hasFocus) {
      // The scope restores its focused child, on the grid the first cover.
      _contentScope.requestFocus();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final destinations = widget.destinations;
    final shown = NavDestination.isTab(widget.location);
    final railVisible = shown && !widget.isLongPressed;
    // A phone on its side: as narrow as its names, on the ground of the bars.
    final sideways = isSideways(MediaQuery.sizeOf(context));
    // The bar of what is heard, at the foot of the page: over it where the bars
    // are glass, as over a tab bar.
    final listening =
        !widget.isLongPressed &&
        ref.watch(listeningProvider.select((heard) => heard != null));
    final glass = ref.watch(tabBarStyleProvider) == TabBarStyle.glass;

    // On a TV, open with the tab rail focused so the user lands on the tabs and
    // dives into content with RIGHT. One-shot per mount.
    if (isTv && railVisible && !_didAutofocusRail) {
      _didAutofocusRail = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _railScope.requestFocus();
      });
    }

    final scheme = Theme.of(context).colorScheme;
    // In the font one has chosen, which a style of its own would not name.
    final label = Theme.of(context).textTheme.labelMedium!;
    Widget navRail = NavigationRail(
      labelType: NavigationRailLabelType.all,
      useIndicator: true,
      backgroundColor: sideways ? context.shiori.color.ink1 : null,
      minWidth: sideways ? 72 : null,
      scrollable: sideways,
      // Centre the tabs rather than bunching them under the logo with dead
      // space below. A tablet keeps the default top alignment.
      groupAlignment: isTv || sideways ? 0.0 : null,
      // Brand the rail on TV: the app glyph, then the beta flag under it.
      leading: isTv ? const _TvRailHeader() : null,
      // Restated, since a theme given replaces the rail's defaults, colors
      // included.
      selectedIconTheme: isTv
          ? IconThemeData(size: 28, color: scheme.onSecondaryContainer)
          : null,
      unselectedIconTheme: isTv
          ? IconThemeData(size: 28, color: context.shiori.color.fgMuted)
          : null,
      selectedLabelTextStyle: isTv
          ? label.copyWith(
              fontSize: context.shiori.text.meta.fontSize,
              fontWeight: FontWeight.w700,
              color: context.shiori.color.fg,
            )
          : null,
      unselectedLabelTextStyle: isTv
          ? label.copyWith(
              fontSize: context.shiori.text.meta.fontSize,
              color: context.shiori.color.fgMuted,
            )
          : null,
      destinations: destinations,
      selectedIndex:
          (widget.currentIndex >= 0 &&
              widget.currentIndex < destinations.length)
          ? widget.currentIndex
          : 0,
      onDestinationSelected: (newIndex) =>
          _onDestinationTapped(context, newIndex),
    );
    if (isTv) {
      navRail = FocusScope(node: _railScope, child: navRail);
    }
    // Slides out as wide as it is, instead of being squeezed.
    if (!sideways) {
      navRail = ClipRect(
        child: OverflowBox(
          alignment: AlignmentDirectional.centerEnd,
          minWidth: _railWidth,
          maxWidth: _railWidth,
          child: navRail,
        ),
      );
    }

    if (sideways) {
      navRail = MediaQuery.withClampedTextScaling(
        maxScaleFactor: tabNameMaxScale,
        child: navRail,
      );
    }

    Widget content = widget.child;
    if (isTv) {
      content = FocusScope(node: _contentScope, child: content);
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // With no bar it has to be null: Scaffold takes the body's bottom padding
    // for any widget there.
    content = Scaffold(
      extendBody: glass,
      body: content,
      bottomNavigationBar: listening ? const ListeningBar(lowest: true) : null,
    );
    // The rail keeps clear of what is at its own side of the screen.
    content = MediaQuery.removePadding(
      context: context,
      removeLeft: shown && !rtl,
      removeRight: shown && rtl,
      child: content,
    );

    Widget row = Row(
      children: [
        AnimatedContainer(
          duration: Duration(milliseconds: isTv ? 220 : 0),
          curve: Curves.easeOutCubic,
          width: !shown
              ? 0
              : sideways
              ? null
              : _railWidth,
          child: Stack(
            children: [
              NavigationRailTheme(
                data: NavigationRailThemeData(
                  indicatorShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(ShioriShape.sheet),
                  ),
                ),
                // The rail's own focus overlay is too faint to see across a
                // room.
                child: Theme(
                  data: Theme.of(context).copyWith(
                    focusColor: isTv
                        ? context.shiori.color.accent.withValues(alpha: 0.45)
                        : Theme.of(context).focusColor,
                  ),
                  child: OffWhileSelecting(
                    selecting: widget.isLongPressed,
                    child: navRail,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(child: content),
      ],
    );

    // Wrap in a non-focusable key handler on TV so we can move focus across the
    // rail/content scope boundary that directional traversal won't cross.
    if (isTv) {
      row = Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onKeyEvent: (node, event) => _handleTvKey(event, railVisible),
        child: row,
      );
    }
    return row;
  }
}

class _TvRailHeader extends StatelessWidget {
  const _TvRailHeader();

  @override
  Widget build(BuildContext context) {
    final accent = context.shiori.color.accentInk;
    return Padding(
      // Tight under the glyph: the first destination already carries its
      // own vertical padding, so this only needs to clear the beta pill.
      padding: const EdgeInsets.only(top: ShioriSpace.s12, bottom: 2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            appMarkAsset,
            width: 30,
            height: 30,
            color: accent,
            filterQuality: FilterQuality.medium,
          ),
          const SizedBox(height: ShioriSpace.s8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: ShioriSpace.s8,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(ShioriShape.cover),
            ),
            child: Text(
              'BETA',
              style: TextStyle(
                color: context.shiori.color.fg,
                fontSize: context.shiori.text.badge.fontSize,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
