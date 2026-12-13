import 'package:mangayomi/services/crash_native.dart';
import 'package:mangayomi/services/crash_report.dart';

/// Tells [CrashReports] which screen the app is on, so a recorded error says
/// where it happened.
///
/// Only the first path segment is kept, never ids or the extra, because those
/// say which manga or chapter the reader opened. Both reporters need it: the
/// Dart one reads it when it catches something, and the native one has to be
/// told ahead of time because a signal handler cannot call back into Dart.
void recordCrashScreen(String? location) {
  final segments = (location ?? '').split('?').first.split('/');
  final first = segments.where((e) => e.isNotEmpty).firstOrNull;
  final screen = location == null ? null : (first == null ? '/' : '/$first');
  CrashReports.screen = screen;
  NativeCrashHandler.setContext(screen ?? '');
}
