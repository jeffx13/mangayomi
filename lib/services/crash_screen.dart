import 'package:mangayomi/services/crash_native.dart';
import 'package:mangayomi/services/crash_report.dart';

/// Only the first path segment: ids and extras say what was read. A signal
/// handler can't call back, so native is told ahead.
void recordCrashScreen(String? location) {
  final segments = (location ?? '').split('?').first.split('/');
  final first = segments.where((e) => e.isNotEmpty).firstOrNull;
  final screen = location == null ? null : (first == null ? '/' : '/$first');
  CrashReports.screen = screen;
  NativeCrashHandler.setContext(screen ?? '');
}
