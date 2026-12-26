import 'package:flutter/animation.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shiori/shiori.dart';

/// The pan towards the next page; null when the page is to be turned instead.
double? spreadPanTarget({
  required double dx,
  required double maxX,
  required double step,
  required bool towardPositive,
}) {
  const edgeSlack = 15.0;
  if (maxX < edgeSlack) return null;
  if (towardPositive) {
    if (dx >= maxX - edgeSlack) return null;
    return (dx + step).clamp(-maxX, maxX);
  }
  if (dx <= -maxX + edgeSlack) return null;
  return (dx - step).clamp(-maxX, maxX);
}

/// Animates a zoomed spread's pan.
class DoublePagePanAnimator {
  DoublePagePanAnimator(this._vsync);

  final TickerProvider _vsync;
  AnimationController? _controller;

  void dispose() {
    _controller?.dispose();
  }

  // Looked up at every tick: which spread is current can change under it.
  void animateTo({
    required PhotoViewController? Function() controllerLookup,
    required double targetDx,
  }) {
    final controller = controllerLookup();
    if (controller == null) return;

    _controller?.dispose();

    final startDx = controller.position.dx;
    final dy = controller.position.dy;

    final animationController = AnimationController(
      duration: ShioriMotion.standard,
      vsync: _vsync,
    );
    _controller = animationController;

    final animation = Tween<double>(begin: startDx, end: targetDx).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeOutCubic),
    );

    animation.addListener(() {
      final activeController = controllerLookup();
      if (activeController != null) {
        activeController.position = Offset(animation.value, dy);
      }
    });

    animationController.forward();
  }
}
