import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// The player's picture-in-picture. The Video widget handles play, pause and
/// seek for the window's buttons, and pauses when it's closed.
class PlayerPip {
  /// Whether it is showing or about to.
  final ValueNotifier<bool> shown = ValueNotifier(false);
  bool get active => shown.value;

  /// Goes in from the button; [autoEnter] has it go in on leaving too.
  void enter(VideoController controller, {required bool autoEnter}) {
    final pip = controller.pictureInPicture;
    if (isIOS) {
      unawaited(pip.enter());
      return;
    }
    // Android's enter() does nothing: it goes in as it is told to start.
    final state = controller.player.state;
    unawaited(
      pip.start(
        handle: 0,
        videoSize: Size(
          (state.width ?? 16).toDouble(),
          (state.height ?? 9).toDouble(),
        ),
        autoEnter: autoEnter,
        startImmediately: true,
      ),
    );
  }

  /// [onClosed] is for the window closed from outside the app.
  void onEvent(PipEvent event, {required VoidCallback onClosed}) {
    AppLogger.log('[pip] $event');
    switch (event) {
      case PipWillStart() || PipDidStart():
        shown.value = true;
      case PipClosed():
        shown.value = false;
        onClosed();
      case PipDidStop() || PipFailed():
        shown.value = false;
      default:
    }
  }

  void dispose() => shown.dispose();
}
