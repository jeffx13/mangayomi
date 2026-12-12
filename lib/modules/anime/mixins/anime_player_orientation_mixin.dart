import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/anime/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/anime/utils/phone_orientation.dart';
import 'package:mangayomi/modules/more/settings/player/providers/player_state_provider.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/rotation_lock.dart';

/// Which way the player's screen turns on a phone. Fullscreen there is
/// landscape only, which iOS's rotation lock cannot undo. On an iPhone the
/// player goes into fullscreen when iOS turns the screen sideways by itself,
/// which it does only with the lock off, and comes out when the phone is
/// turned upright while the lock is known to be off ([RotationLock]). So
/// with the lock on, turning the phone never moves the player. The padlock
/// holds the screen the way it is. An iPad turns as it likes: iPadOS does
/// not let an app that takes part in multitasking hold an orientation.
mixin AnimePlayerOrientationMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  /// The player's padlock.
  ValueNotifier<bool> get orientationLocked;

  static const _landscapeOnly = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];
  static const _anyOrientation = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  /// The last way iOS said the phone is held, true for sideways; null until
  /// it says.
  bool? _heldSideways;

  /// How the phone was held as the controls were locked.
  bool? _sidewaysWhenLocked;

  /// After the fullscreen pill leaves landscape on iOS, the screen stays
  /// upright until the phone is next turned, though it may be sideways.
  bool _holdingPortrait = false;

  bool get screenIsLandscape {
    final size =
        WidgetsBinding.instance.platformDispatcher.implicitView?.physicalSize;
    return size != null && size.width > size.height;
  }

  /// An iPad: its screen turns freely, and fullscreen only hides the bars.
  bool get onIpad {
    if (!Platform.isIOS) return false;
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    if (view == null) return false;
    return view.physicalSize.shortestSide / view.devicePixelRatio >= 600;
  }

  /// Starts in landscape or not, then follows the screen and the phone (on
  /// an iPhone) and the padlock.
  void startOrientation(bool landscape) {
    if (onIpad) return;
    _setOrientation(landscape);
    if (Platform.isIOS) {
      PhoneOrientation.listen(this, _onPhoneTurned);
      RotationLock.addListener(_onScreenTurned);
    }
    orientationLocked.addListener(_pinOrientationWhileLocked);
  }

  /// Replaced by another episode's player, which owns the orientation by
  /// now, this one leaves it; left for good, the app turns freely again.
  void stopOrientation() {
    if (onIpad) return;
    PhoneOrientation.cancel(this);
    RotationLock.removeListener(_onScreenTurned);
    if (!ReaderChapterNavigation.isNavigatingToChapter) {
      RotationLock.setOrientations(_anyOrientation);
    }
  }

  /// The fullscreen pill. On iOS leaving fullscreen turns the screen upright
  /// even with the phone held sideways, until the phone is next turned.
  void toggleFullscreenOnPhone(bool isFullscreen) {
    _log(isFullscreen ? 'pill: leave fullscreen' : 'pill: fullscreen');
    if (onIpad) {
      ref.read(fullscreenProvider.notifier).state = !isFullscreen;
      return;
    }
    _holdingPortrait = isFullscreen && Platform.isIOS;
    _setFullscreenOnPhone(!isFullscreen);
  }

  void _setOrientation(bool landscape) {
    RotationLock.setOrientations(
      landscape
          ? _landscapeOnly
          : _holdingPortrait
          ? const [DeviceOrientation.portraitUp]
          : _anyOrientation,
    );
  }

  void _setFullscreenOnPhone(bool fullscreen) {
    ref.read(fullscreenProvider.notifier).state = fullscreen;
    _setOrientation(fullscreen);
  }

  bool get _holdsStill =>
      !mounted ||
      orientationLocked.value ||
      ref.read(forceLandscapePlayerStateProvider);

  /// iOS turned the screen by itself, so the lock is off: sideways goes
  /// into fullscreen. Not while the controls are locked or Force landscape
  /// holds it.
  void _onScreenTurned(bool landscape) {
    if (_holdsStill) return;
    if (landscape && !ref.read(fullscreenProvider)) {
      _log('screen turned sideways by itself: fullscreen');
      _holdingPortrait = false;
      _setFullscreenOnPhone(true);
    }
  }

  /// Turned upright, the player leaves fullscreen only while the lock is
  /// known to be off: with it on (or switched since, in Control Center), a
  /// phone held upright, or lying down, keeps the video sideways. The first
  /// turn after the pill's portrait frees the screen again, for iOS to
  /// follow if the lock is off.
  void _onPhoneTurned(bool sideways) {
    _heldSideways = sideways;
    if (_holdsStill) return;
    final fullscreen = ref.read(fullscreenProvider);
    if (_holdingPortrait) {
      _holdingPortrait = false;
      _setOrientation(fullscreen);
      return;
    }
    if (sideways || !fullscreen) return;
    if (RotationLock.knownOff) {
      _log('turned upright, lock off: leave fullscreen');
      _setFullscreenOnPhone(false);
    } else {
      _log('turned upright, lock may be on: stay in fullscreen');
    }
  }

  /// The padlock holds the screen the way it is: neither turning the phone
  /// nor the system rotates it while the controls are locked.
  void _pinOrientationWhileLocked() {
    if (!mounted) return;
    if (orientationLocked.value) {
      _sidewaysWhenLocked = _heldSideways;
      RotationLock.setOrientations(
        screenIsLandscape
            ? _landscapeOnly
            : const [DeviceOrientation.portraitUp],
      );
      return;
    }
    // Unlocked, the mode's own orientations come back: held sideways, iOS
    // then turns the screen if the lock is off; turned upright while locked,
    // fullscreen ends as the turn would have ended it.
    final fullscreen = ref.read(fullscreenProvider);
    if (!ref.read(forceLandscapePlayerStateProvider) &&
        fullscreen &&
        _heldSideways == false &&
        _sidewaysWhenLocked == true &&
        RotationLock.knownOff) {
      _holdingPortrait = false;
      _setFullscreenOnPhone(false);
    } else {
      _setOrientation(fullscreen);
    }
  }

  void _log(String message) => AppLogger.log('[player] $message');
}
