import 'package:flutter/services.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:window_manager/window_manager.dart';

/// Under Wayland, Flutter 3.50 can freeze going fullscreen
/// (flutter/flutter#196529); drop once #196945 is released.
final bool mayEnterFullScreenOnItsOwn = !isLinuxWayland;

void restoreSystemUI() => SystemChrome.setEnabledSystemUIMode(
  SystemUiMode.manual,
  overlays: SystemUiOverlay.values,
);

/// A video hides the clock, the battery and Android's bar; a file of sound
/// keeps them.
void setPlayerSystemUI({required bool sound}) => sound
    ? restoreSystemUI()
    : SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

Future<bool> setFullScreen({bool? value}) async {
  if (value != null) {
    await windowManager.setFullScreen(value);
    return value;
  }
  final isFullScreen = await windowManager.isFullScreen();
  await windowManager.setFullScreen(!isFullScreen);
  return !isFullScreen;
}
