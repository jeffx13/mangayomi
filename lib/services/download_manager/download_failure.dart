import 'dart:io';

/// A download exception that wraps the failure that caused it.
abstract interface class WrappedFailure implements Exception {
  String get message;
  Object? get originalError;
}

/// The text that says why a download failed: the innermost failure of a chain
/// of wrapping exceptions, which alone names the cause (a status code, a full
/// disk, a timeout).
String downloadFailureReason(Object error) {
  final cause = downloadFailureCause(error);
  return cause is WrappedFailure ? cause.message : cause.toString();
}

/// Whether a download failed because the disk is full.
bool isDiskFull(Object error) {
  final cause = downloadFailureCause(error);
  final code = cause is FileSystemException ? cause.osError?.errorCode : null;
  // ENOSPC; on Windows, the two names it has for it.
  return Platform.isWindows ? code == 112 || code == 39 : code == 28;
}

/// The innermost error of [error].
Object downloadFailureCause(Object error) {
  var cause = error;
  while (cause is WrappedFailure && cause.originalError != null) {
    cause = cause.originalError!;
  }
  return cause;
}
