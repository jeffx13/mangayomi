import 'package:flutter/foundation.dart';
import 'package:mangayomi/core/navigation/app_navigator.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/utils/log/logger.dart';

/// For errors handled short of the global handlers. [detail] goes on a second
/// line, so the fingerprint stays.
void recordError(
  Object error, {
  StackTrace? stack,
  required String source,
  String? detail,
  LogLevel level = LogLevel.error,
}) {
  keepError(detail == null ? error : '$error\n$detail', stack, source, level);
}

/// Where [recordError] takes an error: a worker hands it to the app's thread,
/// which has the reports and the log.
void Function(Object error, StackTrace? stack, String source, LogLevel level)
keepError = _keepError;

void _keepError(
  Object error,
  StackTrace? stack,
  String source,
  LogLevel level,
) {
  CrashReports.record(source: source, error: error, stack: stack);
  if (kDebugMode || _developerMode()) {
    debugPrint('[$source] $error${stack == null ? '' : '\n$stack'}');
  }
  final trace = stack == null ? '' : '\n${redact(stack.toString())}';
  AppLogger.log('$source: ${redact(error.toString())}$trace', logLevel: level);
}

bool _readingDeveloperMode = false;

/// Whether developer mode is on. Reading the settings can itself fail and
/// record that error, which comes back here: that inner call answers false.
bool _developerMode() {
  if (_readingDeveloperMode) return false;
  _readingDeveloperMode = true;
  try {
    return settingsRepository.currentOrNull?.developerMode ?? false;
  } finally {
    _readingDeveloperMode = false;
  }
}

/// The stack goes to [CrashReports] and the log, not on screen. [message]
/// replaces the error's first line.
void toastError(
  Object error, {
  StackTrace? stack,
  String source = 'caught',
  int seconds = 6,
  String? message,
  List<ShioriToastAction> actions = const [],
}) {
  recordError(error, stack: stack, source: source);
  botToast(
    message ?? errorToastMessage(error),
    tone: ShioriToastTone.error,
    second: seconds,
    maxLines: 3,
    detailsLabel: localizedMessage((l10n) => l10n.error_reports_banner_action),
    onDetails: AppNavigator.ready
        ? () => AppNavigator.push('/errorReports')
        : null,
    actions: actions,
  );
}

String errorToastMessage(Object error, {int maxLength = 180}) {
  final first = redact(error.toString())
      .split('\n')
      .map((line) => line.trim())
      .firstWhere((line) => line.isNotEmpty, orElse: () => '')
      // Dart's own word before what an exception says.
      .replaceFirst(RegExp('^Exception: '), '');
  if (first.isEmpty) return error.runtimeType.toString();
  return first.length <= maxLength
      ? first
      : '${first.substring(0, maxLength - 1)}…';
}
