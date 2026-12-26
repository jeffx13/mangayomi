import 'dart:io';

/// A download exception that wraps the failure that caused it.
abstract interface class WrappedFailure implements Exception {
  String get message;
  Object? get originalError;
}

/// The innermost of the wrapped failures, which names the cause.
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

/// A download task that a worker could not do.
class DownloadPoolException implements WrappedFailure {
  @override
  final String message;
  @override
  final dynamic originalError;

  DownloadPoolException(this.message, [this.originalError]);

  @override
  String toString() =>
      'DownloadPoolException: $message${originalError != null ? ' ($originalError)' : ''}';
}
