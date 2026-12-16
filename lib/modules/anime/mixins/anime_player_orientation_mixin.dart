import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/anime/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/anime/utils/phone_orientation.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/rotation_lock.dart';

/// Frees the rotation a replaced player handed on, when the player that was
/// to take it over never started.
void releaseHandedOverOrientation() =>
    RotationLock.setOrientations(AnimePlayerOrientationMixin._anyOrientation);

/// How the player's screen rotates on a phone. Fullscreen there starts
/// landscape only, which iOS's rotation lock can't undo. An iPhone's player
/// enters fullscreen when iOS turns the screen sideways by itself, and leaves
/// it when the phone is turned upright, unless the rotation lock is known to
/// be on ([RotationLock]). To find that out, the screen is free to turn again
/// while the phone is held sideways: with the lock on, iOS then turns it
/// upright at once, and the player takes it back to landscape to stay. The
/// padlock keeps the screen as it is. An iPad rotates freely: iPadOS doesn't
/// let an app that supports multitasking lock its orientation.
mixin AnimePlayerOrientationMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  /// The player's orientation lock (the padlock).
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

  /// How the phone was last reported to be held, true for sideways; null
  /// until iOS says.
  bool? _heldSideways;
  DateTime _turnedAt = DateTime(0);

  /// When turning the phone upright last ended fullscreen, until its next
  /// turn.
  DateTime? _leftByTurn;

  /// Whether the screen may turn upright in fullscreen.
  bool _free = false;

  /// Runs out once a turn has settled.
  Timer? _settling;

  /// The phone's orientation when the controls were locked.
  bool? _sidewaysWhenLocked;

  /// After the fullscreen pill leaves landscape on iOS, the screen stays
  /// upright until the phone is next turned, even if held sideways.
  bool _holdingPortrait = false;

  bool get screenIsLandscape {
    final size =
        WidgetsBinding.instance.platformDispatcher.implicitView?.physicalSize;
    return size != null && size.width > size.height;
  }

  /// Whether this is an iPad, which rotates freely; there fullscreen only
  /// hides the bars.
  bool get onIpad {
    if (!isIOS) return false;
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    if (view == null) return false;
    return view.physicalSize.shortestSide / view.devicePixelRatio >= 600;
  }

  /// Starts in landscape or not, then follows the screen, the phone (on an
  /// iPhone) and the padlock.
  void startOrientation(bool landscape) {
    if (onIpad) return;
    _setOrientation(landscape);
    if (isIOS) {
      PhoneOrientation.listen(this, _onPhoneHeld);
      RotationLock.addListener(_onScreenTurned);
    }
    orientationLocked.addListener(_pinOrientationWhileLocked);
    if (landscape) _freeOnceSideways();
  }

  /// When replaced by another episode's player, which owns the orientation
  /// by then, this one leaves it alone; when the player closes, the app
  /// rotates freely again.
  void stopOrientation() {
    if (onIpad) return;
    _settling?.cancel();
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
    if (!isFullscreen && _lockShows) RotationLock.sawOn();
    _holdingPortrait = isFullscreen && isIOS;
    _setFullscreenOnPhone(!isFullscreen);
  }

  /// Whether tapping the pill for fullscreen tells that the rotation lock is
  /// on: iOS has left the screen upright though the phone is held sideways, or
  /// the viewer wants fullscreen back that turning the phone has just ended.
  bool get _lockShows {
    final now = DateTime.now();
    if (_heldSideways == true) {
      return !_holdingPortrait &&
          !screenIsLandscape &&
          now.difference(_turnedAt) > const Duration(seconds: 1);
    }
    final left = _leftByTurn;
    return left != null && now.difference(left) < const Duration(seconds: 20);
  }

  void _setOrientation(bool landscape) {
    RotationLock.setOrientations(
      landscape && !_free
          ? _landscapeOnly
          : _holdingPortrait
          ? const [DeviceOrientation.portraitUp]
          : _anyOrientation,
    );
  }

  void _setFullscreenOnPhone(bool fullscreen, {bool free = false}) {
    _settling?.cancel();
    _free = free;
    ref.read(fullscreenProvider.notifier).state = fullscreen;
    _setOrientation(fullscreen);
    if (fullscreen) _freeOnceSideways();
  }

  /// Lets the screen turn again in fullscreen once the phone has been held
  /// sideways for a moment, so that iOS turns it as it would in any app.
  void _freeOnceSideways() {
    if (_free) return;
    _settling?.cancel();
    _settling = Timer(const Duration(seconds: 1), () {
      if (_holdsStill || RotationLock.on) return;
      if (_heldSideways != true || !ref.read(fullscreenProvider)) return;
      _free = true;
      _setOrientation(true);
    });
  }

  bool get _holdsStill =>
      !mounted ||
      orientationLocked.value ||
      ref.read(forceLandscapePlayerStateProvider);

  /// iOS turned the screen by itself. Not followed while the controls are
  /// locked or Force landscape is on.
  void _onScreenTurned(bool landscape) {
    if (_holdsStill) return;
    if (!landscape) {
      _onUprightInFullscreen();
    } else if (!ref.read(fullscreenProvider)) {
      _log('screen turned sideways by itself: fullscreen');
      _holdingPortrait = false;
      _setFullscreenOnPhone(true, free: true);
    }
  }

  /// In fullscreen iOS turns the screen upright with the phone, which it
  /// mostly reports first, or because of the rotation lock.
  void _onUprightInFullscreen() {
    if (!_free || screenIsLandscape || !ref.read(fullscreenProvider)) return;
    _settling?.cancel();
    _settling = Timer(const Duration(milliseconds: 500), () async {
      final sideways = await PhoneOrientation.sideways;
      if (_holdsStill || _away || !_free || screenIsLandscape) return;
      if (!ref.read(fullscreenProvider)) return;
      if (sideways) {
        RotationLock.sawOn();
        _free = false;
        _setOrientation(true);
      } else {
        _leaveByTurn();
      }
    });
  }

  /// How the phone is held, reported on each turn and when the app is back on
  /// the screen. The first turn after the pill's portrait frees the screen,
  /// for iOS to follow if the lock is off. With the lock on, a phone held
  /// upright, as when lying down, keeps the video sideways.
  void _onPhoneHeld(bool sideways) {
    if (_away) return;
    final was = _heldSideways;
    if (was != sideways) {
      _heldSideways = sideways;
      _turnedAt = DateTime.now();
      _leftByTurn = null;
    }
    if (_holdsStill) return;
    final fullscreen = ref.read(fullscreenProvider);
    if (was == sideways) {
      _onUprightInFullscreen();
    } else if (_holdingPortrait) {
      _holdingPortrait = false;
      _setOrientation(fullscreen);
    } else if (fullscreen && sideways) {
      _freeOnceSideways();
    } else if (fullscreen && was == true) {
      _leaveByTurn();
    }
  }

  void _leaveByTurn() {
    if (RotationLock.on) {
      _log('turned upright, lock on: stay in fullscreen');
      return;
    }
    _log('turned upright: leave fullscreen');
    _leftByTurn = DateTime.now();
    _setFullscreenOnPhone(false);
  }

  /// Off the screen, where iOS may turn the app as it likes.
  bool get _away => switch (WidgetsBinding.instance.lifecycleState) {
    AppLifecycleState.hidden ||
    AppLifecycleState.paused ||
    AppLifecycleState.detached => true,
    _ => false,
  };

  /// The padlock keeps the screen as it is: neither turning the phone nor the
  /// system rotates it while the controls are locked.
  void _pinOrientationWhileLocked() {
    if (!mounted) return;
    if (orientationLocked.value) {
      _settling?.cancel();
      _sidewaysWhenLocked = _heldSideways;
      RotationLock.setOrientations(
        screenIsLandscape
            ? _landscapeOnly
            : const [DeviceOrientation.portraitUp],
      );
      return;
    }
    // Once unlocked, the mode's orientations apply again: held sideways, iOS
    // then rotates the screen if the lock is off; turned upright while locked,
    // fullscreen ends as the turn would have ended it.
    final fullscreen = ref.read(fullscreenProvider);
    if (!ref.read(forceLandscapePlayerStateProvider) &&
        fullscreen &&
        _heldSideways == false &&
        _sidewaysWhenLocked == true &&
        !RotationLock.on) {
      _leaveByTurn();
    } else {
      _setOrientation(fullscreen);
      if (fullscreen) _freeOnceSideways();
    }
  }

  void _log(String message) => AppLogger.log('[player] $message');
}
