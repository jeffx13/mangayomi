import 'package:flutter/widgets.dart';

/// Keeps keys working when a focused control is removed, without taking focus
/// from outside [playerFocusNode].
void restorePlayerFocusBeforeUnmount(FocusNode playerFocusNode) {
  if (playerFocusNode.hasFocus) {
    playerFocusNode.requestFocus();
  }
}
