import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/widgets/nav_item.dart';
import 'package:mangayomi/providers/tab_bar_style_provider.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// In the tab bar's place and as high, so nothing moves.
class BottomSelectBar extends ConsumerWidget {
  const BottomSelectBar({
    super.key,
    required this.isVisible,
    required this.actions,
  });

  final bool isVisible;
  final List<ShioriBarAction> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      TweenAnimationBuilder<double>(
        tween: Tween<double>(end: isVisible ? 1 : 0),
        duration: ShioriMotion.of(context, ShioriMotion.standard),
        curve: ShioriMotion.standardCurve,
        builder: (context, shown, _) => shown == 0 && !isVisible
            ? const SizedBox(width: double.infinity)
            : ExcludeFocus(
                excluding: !isVisible,
                child: ExcludeSemantics(
                  excluding: !isVisible,
                  child: MessagesAbove(
                    // Comes up from below the screen's edge.
                    child: Align(
                      alignment: Alignment.topCenter,
                      heightFactor: shown,
                      child: _bar(context, ref.watch(tabBarStyleProvider)),
                    ),
                  ),
                ),
              ),
      );

  Widget _bar(BuildContext context, TabBarStyle style) {
    final content = ShioriActionBar.heightOf(context) + ShioriSpace.s4;
    final bar = ShioriActionBar(actions: actions);
    if (FloatingNavigationScope.enabledOf(context)) {
      final gap = tabCapsuleGap(context);
      return Padding(
        padding: EdgeInsets.fromLTRB(
          tabCapsuleMargin,
          0,
          tabCapsuleMargin,
          gap,
        ),
        child: ShioriGlass(
          radius: ShioriShape.pill,
          child: SizedBox(
            height: math.max(
              tabBarHeight(context, TabBarStyle.glass) - gap,
              content,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s8),
              child: Center(child: bar),
            ),
          ),
        ),
      );
    }
    // A page of its own has no capsule to stand in for.
    final strip = tabBarHeight(
      context,
      style == TabBarStyle.small ? style : TabBarStyle.plain,
    );
    final inset = MediaQuery.paddingOf(context).bottom;
    // The names keep clear of the system's bar; an iPhone's home indicator
    // takes only the lower part of its inset.
    final clear = isIOS ? math.min(inset, ShioriSpace.s16) : inset;
    return Container(
      height: math.max(strip, content + clear),
      width: double.infinity,
      alignment: Alignment.topCenter,
      padding: EdgeInsets.only(
        top: math.max(ShioriSpace.s4, (strip - inset - content) / 2),
      ),
      color: context.shiori.color.ink3,
      child: bar,
    );
  }
}

/// [child] in its place, but dimmed and out of reach while items are selected:
/// without it they would move from under the finger that holds one.
class OffWhileSelecting extends StatelessWidget {
  const OffWhileSelecting({
    super.key,
    required this.selecting,
    required this.child,
  });

  final bool selecting;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    excluding: selecting,
    child: IgnorePointer(
      ignoring: selecting,
      child: Opacity(opacity: selecting ? Alphas.disabled : 1, child: child),
    ),
  );
}
