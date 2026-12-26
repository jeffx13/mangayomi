import 'package:flutter/services.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// Phones only, for a change of mode under the finger.
void selectionHaptic() {
  if (isMobile && !isTv) HapticFeedback.selectionClick();
}
