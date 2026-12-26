import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/manga_reader/managers/reader_position.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';
import 'package:window_manager/window_manager.dart';

// Not on a chapter switch: the new reader already holds the screen.
void releaseReaderScreen() {
  readerLock.release();
  VolumeKeys.disable();
  releaseReaderOrientation();
  applyReaderScreenBrightness(-1);
  ReaderPosition.pickedWhileAuto = null;
  KeepAwake.release(KeepAwake.reading);
  if (isDesktop) {
    setFullScreen(value: false);
  } else {
    restoreSystemUI();
  }
}

/// What the reader holds of the device while it is open, as the settings and
/// the app's state ask for it.
class ReaderScreenHold {
  ReaderScreenHold(
    this.ref, {
    required this.onVolumeKey,
    required this.barsShown,
  });

  final WidgetRef ref;

  /// A volume button turning the page.
  final void Function({required bool forward}) onVolumeKey;

  /// The status bar stays while the reader's own bars are up.
  final bool Function() barsShown;

  bool _covered = false;
  bool _disposed = false;

  /// What waits for the first frame.
  void take() {
    takeVolumeKeys();
    VolumeKeys.heard.addListener(takeVolumeKeys);
    applyReaderOrientation(ref.read(readerOrientationStateProvider));
    applyReaderScreenBrightness(ref.read(readerScreenBrightnessStateProvider));
  }

  void keepAwake() {
    if (ref.read(keepScreenOnReaderStateProvider)) {
      KeepAwake.hold(KeepAwake.reading);
    }
  }

  /// Follows the settings changed while reading. From build.
  void watchSettings() {
    ref.listen<bool>(volumeKeysPagingStateProvider, (_, on) {
      _setVolumeKeys(on);
    });
    ref.listen<bool>(keepScreenOnReaderStateProvider, (_, on) {
      on
          ? KeepAwake.hold(KeepAwake.reading)
          : KeepAwake.release(KeepAwake.reading);
    });
    ref.listen<bool>(
      fullScreenReaderStateProvider,
      (_, on) => applyFullScreen(on),
    );
    ref.listen<int>(readerOrientationStateProvider, (_, value) {
      applyReaderOrientation(value);
    });
    ref.listen<int>(readerScreenBrightnessStateProvider, (_, value) {
      applyReaderScreenBrightness(value);
    });
  }

  void lifecycleChanged(AppLifecycleState state) {
    // Control Center, a notification or a call: volume changed there isn't a
    // page turn, so the buttons go back to the system until the reader returns.
    if (state == AppLifecycleState.inactive) VolumeKeys.disable();
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (ref.read(keepScreenOnReaderStateProvider)) {
        KeepAwake.release(KeepAwake.reading);
      }
      // The volume buttons are the system's again while away (on iOS the
      // volume comes back too), and the reader's on return.
      VolumeKeys.disable();
      applyReaderScreenBrightness(-1);
    } else if (state == AppLifecycleState.resumed) {
      keepAwake();
      takeVolumeKeys();
      applyReaderScreenBrightness(
        ref.read(readerScreenBrightnessStateProvider),
      );
    }
  }

  /// Opens a page over the reader, which leaves the volume buttons to the
  /// system until it is closed.
  Future<void> openOver(Future<Object?> Function() push) async {
    _covered = true;
    VolumeKeys.disable();
    await push();
    _covered = false;
    if (!_disposed) takeVolumeKeys();
  }

  void takeVolumeKeys() =>
      _setVolumeKeys(ref.read(volumeKeysPagingStateProvider));

  // Volume down turns forward. Read aloud and other screens keep the buttons.
  void _setVolumeKeys(bool on) {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (!on ||
        _covered ||
        VolumeKeys.heard.value ||
        lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      VolumeKeys.disable();
      return;
    }
    VolumeKeys.enable((up) {
      if (_disposed) return;
      final inverted = ref.read(volumeKeysInvertedStateProvider);
      onVolumeKey(forward: inverted ? up : !up);
    });
  }

  /// Toggles fullscreen, going by the window itself on desktop: it may have
  /// left it without the reader.
  Future<void> toggleFullScreen() async {
    final setting = fullScreenReaderStateProvider;
    final on = isDesktop
        ? !await windowManager.isFullScreen()
        : !ref.read(setting);
    if (_disposed) return;
    if (ref.read(setting) == on) applyFullScreen(on);
    ref.read(setting.notifier).set(on);
  }

  /// Takes the whole screen or gives it back: the window on desktop, elsewhere
  /// the status bar.
  void applyFullScreen(bool on) {
    if (isDesktop) {
      setFullScreen(value: on);
    } else if (on && !barsShown()) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    } else {
      restoreSystemUI();
    }
  }

  /// After the bars changed: the full screen of a phone follows them.
  void barsChanged() {
    if (!isDesktop && ref.read(fullScreenReaderStateProvider)) {
      applyFullScreen(true);
    }
  }

  void dispose() {
    _disposed = true;
    VolumeKeys.heard.removeListener(takeVolumeKeys);
  }
}
