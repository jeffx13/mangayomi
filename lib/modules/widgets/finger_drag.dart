import 'package:flutter/gestures.dart';
import 'package:shiori/shiori.dart';

/// How wide the screen's edges are, from where a finger turns the page
/// whatever it touches there.
const pageEdge = ShioriSpace.s32;

/// A drag sideways that knows how many fingers are down: one turns to another
/// tab or draws a line aside, two turn to another kind.
abstract class FingerDrag extends HorizontalDragGestureRecognizer {
  FingerDrag({super.debugOwner, super.supportedDevices});

  final _down = <int>{};
  int get fingers => _down.length;
  bool tracks(int pointer) => _down.contains(pointer);

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _down.add(event.pointer);
    super.addAllowedPointer(event);
  }

  @override
  void stopTrackingPointer(int pointer) {
    _down.remove(pointer);
    super.stopTrackingPointer(pointer);
  }
}
