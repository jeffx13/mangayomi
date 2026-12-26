import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Material motion's LinearOutSlowIn, for what fades in.
const Curve _linearOutSlowIn = Cubic(0, 0, 0.2, 1);

/// Material motion's FastOutLinearIn, for what fades out.
const Curve _fastOutLinearIn = Cubic(0.4, 0, 1, 1);

/// Material's shared axis on X, mirrored going back; none with reduced motion.
class ShioriPageTransitionsBuilder extends PageTransitionsBuilder {
  const ShioriPageTransitionsBuilder();

  @override
  Duration get transitionDuration => ShioriPageTransition.duration;

  @override
  Duration get reverseTransitionDuration => ShioriPageTransition.duration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (ShioriMotion.stillOf(context)) return child;
    if (ShioriMotion.reducedOf(context)) {
      // A fade in place of the slide.
      return FadeTransition(opacity: animation, child: child);
    }
    return ShioriPageTransition(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}

/// The movement [ShioriPageTransitionsBuilder] draws, for routes built by
/// hand.
class ShioriPageTransition extends StatelessWidget {
  const ShioriPageTransition({
    super.key,
    required this.animation,
    required this.secondaryAnimation,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> secondaryAnimation;
  final Widget child;

  /// Material's default motion duration.
  static const Duration duration = Duration(milliseconds: 300);

  /// How far a page travels, in logical pixels.
  static const double slideDistance = 30;

  /// The share of the movement the outgoing page takes to fade out; the
  /// incoming page fades in over the rest.
  static const double _outgoingShare = 0.35;

  // FastOutSlowIn for the slides, LinearOutSlowIn for the fade in and
  // FastOutLinearIn for the fade out: Material motion's own easings.
  static final _slide = CurveTween(curve: Curves.fastOutSlowIn);
  static final _fadeIn = CurveTween(
    curve: const Interval(_outgoingShare, 1, curve: _linearOutSlowIn),
  );
  static final _fadeOut = Tween<double>(begin: 1, end: 0).chain(
    CurveTween(
      curve: const Interval(0, _outgoingShare, curve: _fastOutLinearIn),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final sign = rtl ? -1.0 : 1.0;
    final enterSlide = animation.drive(_slide);
    final exitSlide = secondaryAnimation.drive(_slide);
    return AnimatedBuilder(
      animation: Listenable.merge([enterSlide, exitSlide]),
      // The incoming page from the right; the page under a new one to the
      // left. Popping runs both animations backwards, mirroring the move.
      builder: (context, child) => Transform.translate(
        offset: Offset(
          sign * slideDistance * ((1 - enterSlide.value) - exitSlide.value),
          0,
        ),
        child: child,
      ),
      child: FadeTransition(
        opacity: secondaryAnimation.drive(_fadeOut),
        child: FadeTransition(opacity: animation.drive(_fadeIn), child: child),
      ),
    );
  }
}
