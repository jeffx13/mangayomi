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

/// Whether this device can run Mihon (Java) extensions. The iOS build ships
/// without the runtime's jar, so its Mihon entries are hidden there.
bool get mihonRuntimeAvailable => switch (_platformOverride) {
  null => !Platform.isIOS,
  final p => p != TargetPlatform.iOS,
};

/// Linux with GTK talking to a Wayland compositor, XWayland excluded.
final bool isLinuxWayland =
    Platform.isLinux && isWaylandSession(Platform.environment);

/// Whether GDK picks Wayland with [environment]: the first backend
/// `GDK_BACKEND` lists when it is set, and then only with a Wayland display
/// to connect to, or GDK falls back to X11.
@visibleForTesting
bool isWaylandSession(Map<String, String> environment) {
  final backends = environment['GDK_BACKEND']?.trim() ?? '';
  if (backends.isNotEmpty) {
    final first = backends.split(',').first.trim();
    if (first != 'wayland' && first != '*') return false;
  }
  return (environment['WAYLAND_DISPLAY'] ?? '').isNotEmpty;
}

/// Whether this device can use the floating capsule navigation bar.
///
/// Everywhere touch-first plus the two desktops that already match it: Apple,
/// Android and Linux. Windows is left on the material bar and the rail for
/// now, and a TV never takes the capsule at all. The capsule is driven by
/// pointer events and holds no focus handling, so a remote could not reach it;
/// leaving TV out is what keeps it on the rail it is actually navigable with.
///
/// A getter rather than a final, because [isTv] is hydrated asynchronously by
/// [initIsTv]. A top-level final is initialised on first read and cached for
/// the rest of the process, so on a TV it would latch whatever detection had
/// answered by then, which early in startup is "not a TV".
bool get supportsFloatingNav =>
    (isApple ||
        _isPlatform(TargetPlatform.android, Platform.isAndroid) ||
        _isPlatform(TargetPlatform.linux, Platform.isLinux)) &&
    !isTv;

/// Whether the device can read aloud: flutter_tts has no Linux side.
bool get readAloudAvailable =>
    !_isPlatform(TargetPlatform.linux, Platform.isLinux);

/// Resolves the opt-in preference against platform and input support.
bool shouldUseFloatingNav({required bool enabled}) =>
    enabled && supportsFloatingNav;

/// Shares the shell's effective navigation mode with screens and overlays.
///
/// It defaults to false outside the main shell, so a standalone route or test
/// never gains floating-bar spacing just because it runs on a supported host.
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

/// Whether the app should use the Android TV / leanback layout.
///
/// False on every non-Android platform. Roughly 125 call sites branch on this,
/// so it is effectively a second layout mode rather than a device flag.
/// [debugIsTvOverride] drives the TV layout from a test or a desktop debug
/// build.
bool get isTv => _isTvOverride ?? _isTvDetected;

/// Forces the TV layout on or off regardless of what the device reported.
///
/// Pass null to go back to detection. Intended for tests and for exercising the
/// TV layout on a desktop debug build; production code should read [isTv].
@visibleForTesting
set debugIsTvOverride(bool? value) => _isTvOverride = value;

/// Asks the native side whether this is a TV / leanback device and caches the
/// answer. No-op (and leaves [isTv] false) on non-Android platforms or if the
/// channel isn't available. Safe to call once the engine is up.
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

/// Horizontal inset for a TV screen's content, which a panel may overscan.
///
/// Five percent of the width, clamped to 24-64 logical pixels. Zero off TV, so
/// phone and desktop layouts keep their own padding.
double tvHorizontalSafeInset(BuildContext context) {
  if (!isTv) return 0;
  return (MediaQuery.sizeOf(context).width * 0.05).clamp(24.0, 64.0);
}

EdgeInsets tvOverscanHorizontalInsets(BuildContext context) =>
    EdgeInsets.symmetric(horizontal: tvHorizontalSafeInset(context));

/// Bottom room a scrolling page should leave clear.
///
/// A scroll view that sets its own padding *replaces* the padding it would
/// otherwise take from its Scaffold rather than adding to it, which is how a
/// list ends up running underneath what covers the bottom of the screen;
/// adding this back is what fixes it. What covers it is:
///
/// - the system's navigation bar or home indicator, as Android draws the app
///   edge to edge since Android 15. A settings page passed its padding and
///   left its last row under the navigation buttons;
/// - the floating nav bar of the shell, which sets `extendBody` so the
///   Scaffold reports the bar's height here, with a little room above it.
///
/// Where a Scaffold's bottom bar already took that room, the padding here is
/// zero and so is this.
EdgeInsets pageBottomInsets(BuildContext context) => EdgeInsets.only(
  bottom:
      MediaQuery.paddingOf(context).bottom +
      (FloatingNavigationScope.enabledOf(context) ? 8 : 0),
);

/// The padding of a page's scroll view: the TV overscan inset at the sides, and
/// [pageBottomInsets] below the last row.
EdgeInsets pageInsets(BuildContext context) =>
    tvOverscanHorizontalInsets(context) + pageBottomInsets(context);

/// [page] with [list] answering to the iPhone's clock: a tap there brings it
/// back to its top. A Scaffold moves the primary controller alone, which a
/// list with a controller of its own is not on; the page's other lists keep
/// off this one.
Widget scrollsByClock(ScrollController list, {required Widget page}) =>
    PrimaryScrollController(
      controller: list,
      automaticallyInheritForPlatforms: const {},
      child: page,
    );
