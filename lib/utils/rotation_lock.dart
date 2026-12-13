import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// What the app can tell about iOS's rotation lock, which no API exposes.
///
/// iOS rotating the screen by itself proves the lock is off. The app going
/// inactive (Control Center, where the lock is toggled, a call, the
/// notification shade, leaving the app) makes it unknown again. An
/// orientation the app forces applies whatever the lock says, so every
/// request goes through [setOrientations], which keeps the rotations it
/// causes from counting.
abstract final class RotationLock {
  static final _state = RotationLockState();
  static final _listeners = <void Function(bool landscape)>{};
  static bool _started = false;

  /// True once iOS has rotated the screen by itself since the app was last
  /// inactive.
  static bool get knownOff => _state.knownOff;

  /// Starts watching the screen. iOS only, where the lock exists.
  static void start() {
    if (_started || !Platform.isIOS) return;
    _started = true;
    _state.seen(_screenIsLandscape);
    WidgetsBinding.instance.addObserver(_Observer());
  }

  /// Calls [onTurned] with the new orientation each time iOS rotates the
  /// screen by itself.
  static void addListener(void Function(bool landscape) onTurned) =>
      _listeners.add(onTurned);

  static void removeListener(void Function(bool landscape) onTurned) =>
      _listeners.remove(onTurned);

  /// Requests [orientations]; empty means all the app allows.
  static Future<void> setOrientations(List<DeviceOrientation> orientations) {
    final landscape = _screenIsLandscape;
    if (landscape != null &&
        orientations.isNotEmpty &&
        !orientations.any((o) => _isLandscape(o) == landscape)) {
      _state.forced(DateTime.now());
    }
    return SystemChrome.setPreferredOrientations(orientations);
  }

  static bool _isLandscape(DeviceOrientation o) =>
      o == DeviceOrientation.landscapeLeft ||
      o == DeviceOrientation.landscapeRight;

  static bool? get _screenIsLandscape {
    final size =
        WidgetsBinding.instance.platformDispatcher.implicitView?.physicalSize;
    if (size == null || size.isEmpty) return null;
    return size.width > size.height;
  }
}

class _Observer with WidgetsBindingObserver {
  @override
  void didChangeMetrics() {
    final landscape = RotationLock._screenIsLandscape;
    if (landscape == null) return;
    if (!RotationLock._state.screenChanged(landscape, DateTime.now())) return;
    AppLogger.log(
      '[rotation] iOS turned the screen to '
      '${landscape ? 'landscape' : 'portrait'}: the lock is off',
    );
    for (final onTurned in [...RotationLock._listeners]) {
      onTurned(landscape);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.inactive || !RotationLock.knownOff) return;
    RotationLock._state.inactive();
    AppLogger.log('[rotation] app inactive: the lock may have changed');
  }
}

/// [RotationLock]'s logic, separate from the platform for tests.
@visibleForTesting
class RotationLockState {
  /// Long enough for a forced turn to finish.
  static const forcedTurnWindow = Duration(milliseconds: 1500);

  bool knownOff = false;
  bool? _landscape;
  DateTime? _forcedAt;

  /// The screen orientation when watching starts.
  void seen(bool? landscape) => _landscape = landscape;

  /// The app just forced a rotation.
  void forced(DateTime now) => _forcedAt = now;

  /// The screen is now [landscape]; returns true when iOS rotated it by
  /// itself.
  bool screenChanged(bool landscape, DateTime now) {
    final was = _landscape;
    _landscape = landscape;
    if (was == null || was == landscape) return false;
    final forcedAt = _forcedAt;
    if (forcedAt != null && now.difference(forcedAt) < forcedTurnWindow) {
      _forcedAt = null;
      return false;
    }
    knownOff = true;
    return true;
  }

  void inactive() => knownOff = false;
}
