import 'package:mangayomi/services/http/rhttp/src/model/request.dart';
import 'package:mangayomi/src/rust/api/rhttp/error.dart' as rust;

/// What the `rhttp` library throws; not sealed, so others can extend it.
class RhttpException {
  /// The associated request when the exception was thrown.
  final HttpRequest request;

  const RhttpException(this.request);
}

/// An exception thrown when a request is canceled.
class RhttpCancelException extends RhttpException {
  const RhttpCancelException(super.request);

  @override
  String toString() =>
      '[$runtimeType] Request was canceled. URL: ${request.url}';
}

/// An exception thrown when a request times out.
class RhttpTimeoutException extends RhttpException {
  const RhttpTimeoutException(super.request);

  @override
  String toString() => '[$runtimeType] Request timed out. URL: ${request.url}';
}

/// An exception thrown when there are issues related to redirects.
class RhttpRedirectException extends RhttpException {
  const RhttpRedirectException(super.request);

  @override
  String toString() => '[$runtimeType] Redirect error. URL: ${request.url}';
}

/// An exception thrown when the server's certificate is invalid.
class RhttpInvalidCertificateException extends RhttpException {
  /// The more detailed error message.
  final String message;

  const RhttpInvalidCertificateException({
    required HttpRequest request,
    required this.message,
  }) : super(request);

  @override
  String toString() =>
      '[$runtimeType] Invalid certificate. $message URL: ${request.url}';
}

/// An exception thrown when a connection error occurs.
/// For example, when the server is unreachable or internet is not available.
class RhttpConnectionException extends RhttpException {
  final String message;

  const RhttpConnectionException(super.request, this.message);

  @override
  String toString() =>
      '[$runtimeType] Connection error. URL: ${request.url} ($message)';
}

/// An exception thrown a request is made with an invalid client.
class RhttpClientDisposedException extends RhttpException {
  const RhttpClientDisposedException(super.request);

  @override
  String toString() =>
      '[$runtimeType] Client is already disposed. URL: ${request.url}';
}

/// An exception thrown when an unknown error occurs.
class RhttpUnknownException extends RhttpException {
  /// The error message
  final String message;

  const RhttpUnknownException(super.request, this.message);

  @override
  String toString() => '[$runtimeType] $message';
}

RhttpException parseError(HttpRequest request, rust.RhttpError error) {
  return switch (error) {
    rust.RhttpError_RhttpCancelError() => RhttpCancelException(request),
    rust.RhttpError_RhttpTimeoutError() => RhttpTimeoutException(request),
    rust.RhttpError_RhttpRedirectError() => RhttpRedirectException(request),
    // The client is never asked to throw on a status.
    rust.RhttpError_RhttpStatusCodeError(field0: final code) =>
      RhttpUnknownException(request, 'status $code'),
    rust.RhttpError_RhttpInvalidCertificateError(field0: final message) =>
      RhttpInvalidCertificateException(request: request, message: message),
    rust.RhttpError_RhttpConnectionError(field0: final message) =>
      RhttpConnectionException(request, message),
    rust.RhttpError_RhttpUnknownError(field0: final message) =>
      RhttpUnknownException(request, message),
  };
}
