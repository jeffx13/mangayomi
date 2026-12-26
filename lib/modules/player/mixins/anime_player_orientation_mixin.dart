import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as riv;
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/player/providers/anime_player_controller_provider.dart';
import 'package:mangayomi/modules/player/utils/phone_orientation.dart';
import 'package:mangayomi/providers/player_state_provider.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/rotation_lock.dart';
import 'package:mangayomi/utils/system_ui.dart';

/// Frees the rotation a replaced player handed on, when the player that was
/// to take it over never started.
void releaseHandedOverOrientation() =>
    RotationLock.setOrientations(AnimePlayerOrientationMixin._anyOrientation);

/// On a desktop, whether the next player opened is the first since one was
/// left, which starts as Use fullscreen says.
bool _firstPlayer = true;

/// The viewer left the player, not for another episode's.
void forgetPlayerFullscreen() => _firstPlayer = true;

/// An iPhone's player follows the phone's turns, but stays fullscreen while
/// the rotation lock is on ([RotationLock]). An iPad rotates freely.
mixin AnimePlayerOrientationMixin<T extends riv.ConsumerStatefulWidget>
    on riv.ConsumerState<T> {
  /// The player's orientation lock (the padlock).
  ValueNotifier<bool> get orientationLocked;

  static const _anyOrientation = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  /// The side the last request for landscape named.
  DeviceOrientation? _sideAsked;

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

  /// The page of a file of sound follows the phone, and the player never turns
  /// it.
  bool _sound = false;

  bool get screenIsLandscape {
    final size =
        WidgetsBinding.instance.platformDispatcher.implicitView?.physicalSize;
    return size != null && size.width > size.height;
  }

  /// Whether this is an iPad: iPadOS locks no multitasking app's orientation,
  /// so it rotates freely and fullscreen only hides the bars.
  bool get onIpad {
    if (!isIOS) return false;
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    if (view == null) return false;
    return view.physicalSize.shortestSide / view.devicePixelRatio >= 600;
  }

  bool get _openLandscape =>
      ref.read(forceLandscapePlayerStateProvider) ||
      ref.read(fullScreenPlayerStateProvider) ||
      (screenIsLandscape && !onIpad);

  /// Sets the screen as the player opens; [onFullscreen] is told of it.
  /// [continuing] is in place of the previous or next episode's player.
  void startScreen({
    required bool continuing,
    required ValueChanged<bool> onFullscreen,
    bool sound = false,
  }) {
    if (!isDesktop) {
      _sound = sound;
      // Landscape only, which iOS's portrait lock can't undo. Next keeps
      // the mode; one opened from its page takes the phone's.
      final landscape =
          !sound &&
          (continuing
              ? ref.read(forceLandscapePlayerStateProvider) ||
                    ref.read(fullscreenProvider)
              : _openLandscape);
      startOrientation(landscape);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(fullscreenProvider.notifier).state = landscape;
      });
    } else if (_firstPlayer) {
      final global =
          !sound &&
          ref.read(fullScreenPlayerStateProvider) &&
          mayEnterFullScreenOnItsOwn;
      // Delayed until after the first frame so the window is ready.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setFullScreen(value: global);
        ref.read(fullscreenProvider.notifier).state = global;
        onFullscreen(global);
      });
      _firstPlayer = false;
    } else {
      // The next episode stays in the mode the viewer left it in.
      onFullscreen(ref.read(fullscreenProvider));
    }
  }

  /// mpv's tracks say otherwise than what [startScreen] was told.
  void turnScreenFor({required bool sound}) {
    if (isDesktop) return;
    _sound = sound;
    final landscape = !sound && _openLandscape;
    if (onIpad) {
      ref.read(fullscreenProvider.notifier).state = landscape;
      return;
    }
    _holdingPortrait = false;
    _setFullscreenOnPhone(landscape);
  }

  /// The fullscreen button.
  Future<void> switchFullscreen(
    bool isFullscreen,
    ValueChanged<bool> onFullscreen,
  ) async {
    if (isDesktop) {
      final now = await setFullScreen(value: !isFullscreen);
      ref.read(fullscreenProvider.notifier).state = now;
      onFullscreen(now);
    } else {
      toggleFullscreenOnPhone(isFullscreen);
      onFullscreen(!isFullscreen);
    }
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
    // The padlock can be shut already, by the episode before.
    if (orientationLocked.value) {
      _pinOrientationWhileLocked();
    } else if (landscape) {
      _freeOnceSideways();
    }
  }

  /// Replaced, the next player owns the orientation; closed, it is free again.
  void stopOrientation() {
    if (onIpad) return;
    _settling?.cancel();
    PhoneOrientation.cancel(this);
    RotationLock.removeListener(_onScreenTurned);
    orientationLocked.removeListener(_pinOrientationWhileLocked);
    if (ReaderChapterNavigation.isNavigatingToChapter) return;
    if (isIOS && screenIsLandscape && _heldSideways != true) {
      RotationLock.standUp();
    } else {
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

  /// Whether the pill's tap for fullscreen tells the rotation lock is on.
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
    if (landscape && !_free) {
      RotationLock.setLandscape(_sideAsked = PhoneOrientation.side);
      return;
    }
    RotationLock.setOrientations(
      _holdingPortrait ? const [DeviceOrientation.portraitUp] : _anyOrientation,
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
      _sound ||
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

  /// The first turn after the pill's portrait frees the screen; locked, a
  /// phone held upright, as lying down, keeps the video sideways.
  void _onPhoneHeld(bool sideways) {
    if (_away) return;
    final was = _heldSideways;
    if (was != sideways) {
      _heldSideways = sideways;
      _turnedAt = DateTime.now();
      _leftByTurn = null;
    }
    // Turned round, the picture turns over too: iOS leaves a side asked for
    // alone as it is.
    if (sideways &&
        PhoneOrientation.side != _sideAsked &&
        !_free &&
        !_sound &&
        !orientationLocked.value &&
        ref.read(fullscreenProvider)) {
      _setOrientation(true);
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
      if (screenIsLandscape) {
        RotationLock.pinLandscape(PhoneOrientation.side);
      } else {
        RotationLock.setOrientations(const [DeviceOrientation.portraitUp]);
      }
      return;
    }
    // Unlocked, the mode's orientations apply again.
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
