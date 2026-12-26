import 'dart:math' as math;

import 'package:mangayomi/utils/platform_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// One column, or two where the screen is wider than high. The [footer], the
/// way on, stays at the foot of the controls while what is above it scrolls.
class OnboardingLayout extends StatelessWidget {
  const OnboardingLayout({
    super.key,
    required this.size,
    required this.bottomInset,
    required this.header,
    required this.controls,
    required this.footer,
    this.typing = false,
  });

  final Size size;

  /// What the home indicator or the keyboard covers at the bottom.
  final double bottomInset;

  /// The mark, the dots and the step's words.
  final List<Widget> header;

  /// The step's choices, given the height its list may take.
  final List<Widget> Function(double listHeight) controls;

  final List<Widget> footer;

  /// With a keyboard up, what is left is for the field: the footer scrolls.
  final bool typing;

  @override
  Widget build(BuildContext context) {
    final sideBySide = size.width > size.height && size.width >= 600;
    if (!sideBySide) {
      return _footed(
        context,
        _scrolled(
          context,
          [
            ...header,
            const SizedBox(height: ShioriSpace.s32),
            ...controls(size.height < 760 ? 264 : 320),
            if (typing) ...[const SizedBox(height: ShioriSpace.s24), ...footer],
          ],
          // Clear of the back arrow, which what scrolls would run under.
          top: ShioriSpace.s48,
          edges: const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
          inset: typing ? bottomInset : 0,
        ),
      );
    }
    return Row(
      children: [
        Expanded(child: _scrolled(context, header, top: ShioriSpace.s48)),
        // The arrow is over the first half alone, so this one has the height.
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) => _footed(
              context,
              _scrolled(context, [
                // The list takes what the buttons under it leave.
                ...controls(
                  math.max(
                    constraints.maxHeight -
                        MediaQuery.paddingOf(context).bottom -
                        168,
                    150,
                  ),
                ),
                if (typing) ...footer,
              ], inset: typing ? bottomInset : 0),
            ),
          ),
        ),
      ],
    );
  }

  Widget _footed(BuildContext context, Widget above) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(child: above),
      if (!typing)
        Padding(
          padding: _sides(context).add(
            EdgeInsets.only(
              top: ShioriSpace.s8,
              bottom: ShioriSpace.s8 + bottomInset,
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: _width),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: footer,
              ),
            ),
          ),
        ),
    ],
  );

  double get _width => isTv ? 620 : 420;

  EdgeInsetsGeometry _sides(BuildContext context) =>
      EdgeInsets.symmetric(horizontal: isTv ? ShioriSpace.s48 : ShioriSpace.s24)
          .add(tvOverscanHorizontalInsets(context));

  /// [children] down the middle of what there is, scrolling where they are
  /// taller.
  Widget _scrolled(
    BuildContext context,
    List<Widget> children, {
    double top = 0,
    EdgeInsets edges = const EdgeInsets.symmetric(vertical: ShioriSpace.s8),
    double inset = 0,
  }) {
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Center(
        child: SingleChildScrollView(
          padding: edges
              .add(_sides(context))
              // Room for the keyboard, so the repository field and the button
              // under it stay reachable.
              .add(EdgeInsets.only(bottom: inset)),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: _width),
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
