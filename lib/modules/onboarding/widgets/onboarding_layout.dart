import 'dart:math' as math;

import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// One column, or two where the screen is wider than high and one would put
/// the way on under its edge.
class OnboardingLayout extends StatelessWidget {
  const OnboardingLayout({
    super.key,
    required this.size,
    required this.bottomInset,
    required this.header,
    required this.controls,
  });

  final Size size;

  /// What the home indicator or the keyboard covers at the bottom.
  final double bottomInset;

  /// The mark, the dots and the step's words.
  final List<Widget> header;

  /// The step's choices and the way on, given the height its list may take.
  final List<Widget> Function(double listHeight) controls;

  @override
  Widget build(BuildContext context) {
    final sideBySide = size.width > size.height && size.width >= 600;
    if (!sideBySide) {
      return _scrolled(
        context,
        [...header, const SizedBox(height: ShioriSpace.s32), ...controls(300)],
        // Clear of the back arrow, which what scrolls would run under.
        top: ShioriSpace.s48,
        edges: const EdgeInsets.fromLTRB(0, ShioriSpace.s8, 0, ShioriSpace.s32),
      );
    }
    return Row(
      children: [
        Expanded(child: _scrolled(context, header, top: ShioriSpace.s48)),
        // The arrow is over the first half alone, so this one has the height.
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => _scrolled(
              context,
              // The list takes what the two buttons under it leave.
              controls(
                math.max(
                  constraints.maxHeight -
                      MediaQuery.paddingOf(context).bottom -
                      168,
                  150,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// [children] down the middle of what there is, scrolling where they are
  /// taller.
  Widget _scrolled(
    BuildContext context,
    List<Widget> children, {
    double top = 0,
    EdgeInsets edges = const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
  }) {
    final side = isTv ? ShioriSpace.s48 : ShioriSpace.s24;
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Center(
        child: SingleChildScrollView(
          padding: edges
              .add(EdgeInsets.symmetric(horizontal: side))
              .add(tvOverscanHorizontalInsets(context))
              // Clear of the home indicator, and room for the keyboard, so the
              // repository field and the button under it stay reachable.
              .add(EdgeInsets.only(bottom: bottomInset)),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isTv ? 620 : 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// A step's words or choices, easing into the next one's from the side the
/// reader is headed.
class OnboardingStepSwitcher extends StatelessWidget {
  const OnboardingStepSwitcher({
    super.key,
    required this.step,
    required this.forward,
    required this.duration,
    required this.child,
  });

  final Object step;
  final bool forward;
  final Duration duration;
  final Widget child;

  @override
  // The height eases, or what is below would jump between steps.
  Widget build(BuildContext context) => AnimatedSize(
    duration: duration,
    curve: Curves.easeOutCubic,
    alignment: Alignment.topCenter,
    child: AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        // Forward arrives from below and leaves upward; back does the
        // reverse, so the movement matches the direction of travel.
        final entering = child.key == ValueKey(step);
        final from = forward ? 0.05 : -0.05;
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, entering ? from : -from),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(key: ValueKey(step), child: child),
    ),
  );
}
