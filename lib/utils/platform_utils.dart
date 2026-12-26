import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

/// Set by [debugPlatformOverride]; wins over the host when non-null.
TargetPlatform? _platformOverride;

/// Lays the app out as [value]'s, so a test on any host can render the
/// iPhone's screens. Native calls still go to the host; null goes back to it.
@visibleForTesting
set debugPlatformOverride(TargetPlatform? value) => _platformOverride = value;

/// Whether this is [platform]: the overridden one in a test, else the host.
bool _isPlatform(TargetPlatform platform, bool host) =>
    _platformOverride == null ? host : _platformOverride == platform;

/// macOS, Linux or Windows
bool get isDesktop => switch (_platformOverride) {
  null => Platform.isMacOS || Platform.isLinux || Platform.isWindows,
  final p =>
    p == TargetPlatform.macOS ||
        p == TargetPlatform.linux ||
        p == TargetPlatform.windows,
};

/// Android or iOS
bool get isMobile => switch (_platformOverride) {
  null => Platform.isAndroid || Platform.isIOS,
  final p => p == TargetPlatform.android || p == TargetPlatform.iOS,
};

/// macOS or iOS
bool get isApple => switch (_platformOverride) {
  null => Platform.isMacOS || Platform.isIOS,
  final p => p == TargetPlatform.macOS || p == TargetPlatform.iOS,
};

/// An iPhone or iPad
bool get isIOS => _isPlatform(TargetPlatform.iOS, Platform.isIOS);

/// How a phone's or tablet's system is called in a text.
String get mobileSystem => isIOS ? 'iOS' : 'Android';

/// Android, its TVs included
bool get isAndroid => _isPlatform(TargetPlatform.android, Platform.isAndroid);

bool get isWindows => _isPlatform(TargetPlatform.windows, Platform.isWindows);

bool get isMacOS => _isPlatform(TargetPlatform.macOS, Platform.isMacOS);

/// Linux, which has no app lock
bool get isLinux => _isPlatform(TargetPlatform.linux, Platform.isLinux);

/// Whether this device can run Mihon (Java) extensions. The iOS build ships
/// without the runtime's jar, so its Mihon entries are hidden there.
bool get mihonRuntimeAvailable => switch (_platformOverride) {
  null => !Platform.isIOS,
  final p => p != TargetPlatform.iOS,
};

/// Linux with GTK talking to a Wayland compositor, XWayland excluded.
final bool isLinuxWayland =
    Platform.isLinux && isWaylandSession(Platform.environment);

/// The first backend in `GDK_BACKEND`, and Wayland only with a display, else
/// GDK falls back to X11.
@visibleForTesting
bool isWaylandSession(Map<String, String> environment) {
  final backends = environment['GDK_BACKEND']?.trim() ?? '';
  if (backends.isNotEmpty) {
    final first = backends.split(',').first.trim();
    if (first != 'wayland' && first != '*') return false;
  }
  return (environment['WAYLAND_DISPLAY'] ?? '').isNotEmpty;
}

/// What a text picks "this iPhone" by: iphone, ipad, computer or other.
String deviceWord(BuildContext context) => isIOS
    ? MediaQuery.sizeOf(context).shortestSide < 600
          ? 'iphone'
          : 'ipad'
    : isDesktop
    ? 'computer'
    : 'other';

/// Whether the device can read aloud: flutter_tts has no Linux side.
bool get readAloudAvailable =>
    !_isPlatform(TargetPlatform.linux, Platform.isLinux);

/// False outside the main shell.
class FloatingNavigationScope extends InheritedWidget {
  const FloatingNavigationScope({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  static bool enabledOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<FloatingNavigationScope>()
          ?.enabled ??
      false;

  @override
  bool updateShouldNotify(FloatingNavigationScope oldWidget) =>
      enabled != oldWidget.enabled;
}

/// What the device reported, hydrated once at startup by [initIsTv].
bool _isTvDetected = false;

/// Set by [debugIsTvOverride]; wins over detection when non-null.
bool? _isTvOverride;

/// The TV layout: a second layout mode more than a device flag.
bool get isTv => _isTvOverride ?? _isTvDetected;

@visibleForTesting
set debugIsTvOverride(bool? value) => _isTvOverride = value;

Future<void> initIsTv() async {
  if (!Platform.isAndroid) return;
  try {
    const channel = MethodChannel('com.kodjodevf.mangayomi.device');
    _isTvDetected = (await channel.invokeMethod<bool>('isTv')) ?? false;
  } catch (_) {
    _isTvDetected = false;
  }
  if (kDebugMode) {
    debugPrint('[platform] isTv = $isTv');
  }
}

/// What a backup says it was made on: a computer's settings don't suit a phone.
String get deviceKind => isTv ? 'tv' : (isMobile ? 'phone' : 'computer');

/// For a panel that overscans; zero off TV.
double tvHorizontalSafeInset(BuildContext context) {
  if (!isTv) return 0;
  return (MediaQuery.sizeOf(context).width * 0.05).clamp(24.0, 64.0);
}

EdgeInsets tvOverscanHorizontalInsets(BuildContext context) =>
    EdgeInsets.symmetric(horizontal: tvHorizontalSafeInset(context));

/// A list with padding of its own replaces what its Scaffold would give, and
/// runs under the system bar or the glass tab bar.
EdgeInsets pageBottomInsets(BuildContext context) => EdgeInsets.only(
  bottom:
      MediaQuery.paddingOf(context).bottom +
      (FloatingNavigationScope.enabledOf(context) ? 8 : 0),
);

/// The padding of a page's scroll view: the TV overscan inset at the sides, and
/// [pageBottomInsets] below the last row.
EdgeInsets pageInsets(BuildContext context) =>
    tvOverscanHorizontalInsets(context) + pageBottomInsets(context);

/// A tap on the iPhone's clock moves only the Scaffold's primary controller, so
/// [list] is made that.
Widget scrollsByClock(ScrollController list, {required Widget page}) =>
    PrimaryScrollController(
      controller: list,
      automaticallyInheritForPlatforms: const {},
      child: page,
    );
