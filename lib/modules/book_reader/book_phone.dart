import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/read_aloud/novel_tts_service.dart';
import 'package:mangayomi/modules/reader_common/utils/reader_orientation.dart';
import 'package:mangayomi/modules/reader_common/widgets/reader_lock.dart';
import 'package:mangayomi/providers/reader_state_provider.dart';
import 'package:mangayomi/services/keep_awake.dart';
import 'package:mangayomi/services/volume_keys.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/system_ui.dart';

class BookPhone {
  BookPhone(this.context, this.ref, {required this.turnPage});

  final BuildContext context;
  final WidgetRef ref;

  final void Function({required bool forward}) turnPage;

  bool covered = false;

  void take() {
    if (ref.read(keepScreenOnReaderStateProvider)) {
      KeepAwake.hold(KeepAwake.reading);
    }
    if (!isDesktop && ref.read(fullScreenReaderStateProvider)) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
    }
  }

  void arrive() {
    volumeKeys();
    applyReaderOrientation(ref.read(readerOrientationStateProvider));
    applyReaderScreenBrightness(ref.read(readerScreenBrightnessStateProvider));
  }

  /// To be called as the reader builds.
  void follow() {
    ref.listen(
      readerOrientationStateProvider,
      (_, v) => applyReaderOrientation(v),
    );
    ref.listen(
      readerScreenBrightnessStateProvider,
      (_, v) => applyReaderScreenBrightness(v),
    );
    ref.listen(fullScreenReaderStateProvider, (_, on) {
      if (isDesktop) return;
      on
          ? SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive)
          : restoreSystemUI();
    });
  }

  void away() {
    if (ref.read(keepScreenOnReaderStateProvider)) {
      KeepAwake.release(KeepAwake.reading);
    }
    applyReaderScreenBrightness(-1);
  }

  void back() {
    if (ref.read(keepScreenOnReaderStateProvider)) {
      KeepAwake.hold(KeepAwake.reading);
    }
    applyReaderScreenBrightness(ref.read(readerScreenBrightnessStateProvider));
  }

  Future<void> coveredBy(Future<Object?> push) async {
    covered = true;
    volumeKeys();
    applyReaderScreenBrightness(-1);
    await push;
    if (!context.mounted) return;
    covered = false;
    // A reader opened over this one gave them back as it closed.
    take();
    arrive();
  }

  /// The buttons change the volume while the voice reads and under other screens.
  void volumeKeys() {
    final voice = NovelTtsService.instance;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (voice.state == TtsState.playing ||
        voice.waiting ||
        covered ||
        lifecycle != null && lifecycle != AppLifecycleState.resumed ||
        !ref.read(volumeKeysPagingStateProvider)) {
      VolumeKeys.disable();
      return;
    }
    VolumeKeys.enable((up) {
      if (!context.mounted) return;
      final inverted = ref.read(volumeKeysInvertedStateProvider);
      turnPage(forward: inverted ? up : !up);
    });
  }

  /// [switching] to another book, its reader already owns it all.
  void giveBack({required bool switching}) {
    if (switching) return;
    readerLock.release();
    VolumeKeys.disable();
    releaseReaderOrientation();
    applyReaderScreenBrightness(-1);
    if (isDesktop) {
      setFullScreen(value: false);
    } else {
      restoreSystemUI();
    }
    KeepAwake.release(KeepAwake.reading);
  }
}
