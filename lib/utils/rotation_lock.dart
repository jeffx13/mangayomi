import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mangayomi/utils/log/logger.dart';
import 'package:mangayomi/utils/platform_utils.dart';

/// No API exposes the lock: it shows where the screen may stand both ways, so
/// orientation requests go through [setOrientations].
abstract final class RotationLock {
  static var _state = RotationLockState();
  static final _listeners = <void Function(bool landscape)>{};
  static _Observer? _observer;

  /// Whether the lock is known to be on. Not knowing counts as off.
  static bool get on => _state.on(DateTime.now());

  /// Starts watching the screen. iOS only, where the lock exists.
  static void start() {
    if (_observer != null || !isIOS) return;
    _state.seen(_screenIsLandscape);
    WidgetsBinding.instance.addObserver(_observer = _Observer());
  }

  @visibleForTesting
  static void reset() {
    if (_observer case final observer?) {
      WidgetsBinding.instance.removeObserver(observer);
    }
    _observer = null;
    _state = RotationLockState();
    _allowed = const [];
    _listeners.clear();
  }

  /// Calls [onTurned] with the new orientation each time iOS turns the
  /// screen by itself.
  static void addListener(void Function(bool landscape) onTurned) =>
      _listeners.add(onTurned);

  static void removeListener(void Function(bool landscape) onTurned) =>
      _listeners.remove(onTurned);

  /// iOS keeps the screen upright although the phone is held sideways.
  static void sawOn() {
    AppLogger.log('[rotation] the screen stays upright: the lock is on');
    _state.sawOn();
  }

  static int _requests = 0;
  static List<DeviceOrientation> _allowed = const [];

  /// Requests [orientations]; empty means all the app allows.
  static Future<void> setOrientations(List<DeviceOrientation> orientations) {
    _requests++;
    _state.asked(orientations, DateTime.now());
    final allowed = _allowed;
    _allowed = orientations;
    // Flutter asks iOS for a side before it allows it. iOS refuses one that is
    // not allowed yet, and once it may, turns back to the last it granted.
    if (isIOS &&
        allowed.isNotEmpty &&
        orientations.isNotEmpty &&
        !orientations.any(allowed.contains)) {
      SystemChrome.setPreferredOrientations(const []).ignore();
    }
    return SystemChrome.setPreferredOrientations(orientations);
  }

  /// Frees a screen the app turned sideways, standing it up first: iOS leaves
  /// it as it is until the phone moves, as one that lies flat doesn't.
  static Future<void> standUp() async {
    final upright = setOrientations(const [DeviceOrientation.portraitUp]);
    final request = _requests;
    await upright;
    await Future<void>.delayed(RotationLockState.forcedTurnWindow);
    // Another page may have asked for its own by now.
    if (request == _requests) await setOrientations(const []);
  }

  static const _screen = MethodChannel(
    'com.kodjodevf.mangayomi.device_orientation',
  );

  /// Landscape, turned as the phone is held. iOS under its lock would pick a
  /// side of its own, so the held [side] is asked for alone; Android goes by
  /// its sensor, lock or not.
  static Future<void> setLandscape(DeviceOrientation? side) =>
      _landscape(side, 'sensorLandscape');

  /// Landscape as the screen stands now, however the phone is turned.
  static Future<void> pinLandscape(DeviceOrientation? side) =>
      _landscape(side, 'locked');

  static Future<void> _landscape(DeviceOrientation? side, String android) {
    final asked = setOrientations(
      side != null
          ? [side]
          : const [
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ],
    );
    // After Flutter's request, which the lock of Android holds to one side.
    if (isAndroid) _screen.invokeMethod<void>(android).ignore();
    return asked;
  }

  static bool? get _screenIsLandscape {
    final size =
        WidgetsBinding.instance.platformDispatcher.implicitView?.physicalSize;
    if (size == null || size.isEmpty) return null;
    return size.width > size.height;
  }
}

class _Observer with WidgetsBindingObserver {
  bool _hidden = false;

  @override
  void didChangeMetrics() {
    final landscape = RotationLock._screenIsLandscape;
    if (landscape == null) return;
    if (!RotationLock._state.screenChanged(landscape, DateTime.now())) return;
    AppLogger.log(
      '[rotation] iOS turned the screen to '
      '${landscape ? 'landscape: the lock is off' : 'portrait'}',
    );
    for (final onTurned in [...RotationLock._listeners]) {
      onTurned(landscape);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.hidden) _hidden = true;
    if (state != AppLifecycleState.resumed) return;
    if (!_hidden) RotationLock._state.covered(DateTime.now());
    _hidden = false;
  }
}

/// [RotationLock]'s logic, separate from the platform for tests.
@visibleForTesting
class RotationLockState {
  /// Long enough for a forced turn to finish.
  static const forcedTurnWindow = Duration(milliseconds: 1500);

  /// How long after Control Center a lock that was on may have been switched
  /// off there.
  static const coveredWindow = Duration(seconds: 30);

  bool _on = false;

  /// Whether the screen may stand both ways.
  bool _free = true;
  bool? _landscape;
  DateTime? _forcedAt, _coveredAt;

  bool on(DateTime now) {
    final coveredAt = _coveredAt;
    return _on &&
        (coveredAt == null || now.difference(coveredAt) >= coveredWindow);
  }

  /// The screen orientation when watching starts.
  void seen(bool? landscape) => _landscape = landscape;

  void sawOn() {
    _on = true;
    _coveredAt = null;
  }

  /// Something covered the app without its leaving the screen: Control
  /// Center, where the lock is switched, or a notification.
  void covered(DateTime now) => _coveredAt = now;

  /// The app asks for [orientations], which turns the screen if it stands
  /// another way.
  void asked(List<DeviceOrientation> orientations, DateTime now) {
    bool allows(bool landscape) =>
        orientations.isEmpty ||
        orientations.any((o) => _isLandscape(o) == landscape);
    _free = allows(true) && allows(false);
    final landscape = _landscape;
    if (landscape != null && !allows(landscape)) _forcedAt = now;
  }

  /// The screen is now [landscape]; returns true when iOS turned it by
  /// itself.
  bool screenChanged(bool landscape, DateTime now) {
    final was = _landscape;
    _landscape = landscape;
    if (was == null || was == landscape) return false;
    final forcedAt = _forcedAt;
    _forcedAt = null;
    if (!_free ||
        (forcedAt != null && now.difference(forcedAt) < forcedTurnWindow)) {
      return false;
    }
    // Upright says nothing: it is also where the lock holds the screen.
    if (landscape) _on = false;
    return true;
  }

  static bool _isLandscape(DeviceOrientation o) =>
      o == DeviceOrientation.landscapeLeft ||
      o == DeviceOrientation.landscapeRight;
}
