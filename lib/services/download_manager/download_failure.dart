/// A download exception that wraps the failure that caused it.
abstract interface class WrappedFailure implements Exception {
  String get message;
  Object? get originalError;
}

/// The text that says why a download failed: the innermost failure of a chain
/// of wrapping exceptions, which alone names the cause (a status code, a full
/// disk, a timeout).
String downloadFailureReason(Object error) {
  var cause = error;
  while (cause is WrappedFailure && cause.originalError != null) {
    cause = cause.originalError!;
  }
  return cause is WrappedFailure ? cause.message : cause.toString();
}
