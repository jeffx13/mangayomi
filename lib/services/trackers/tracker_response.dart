import 'package:http/http.dart' show Response;

/// A tracker answered a request with an error status.
class TrackerHttpException implements Exception {
  TrackerHttpException(this.message, this.statusCode);

  final String message;
  final int statusCode;

  /// Whether the tracker will never accept this request: a 4xx other than
  /// sign-in (401), timeout (408) and rate limit (429), which are worth
  /// retrying.
  bool get isRefusal =>
      statusCode >= 400 &&
      statusCode < 500 &&
      statusCode != 401 &&
      statusCode != 408 &&
      statusCode != 429;

  @override
  String toString() => message;
}

/// Throws a [TrackerHttpException] unless the tracker accepted an update.
void ensureTrackerUpdateAccepted(String tracker, Response response) {
  final status = response.statusCode;
  if (status < 200 || status >= 300) {
    throw TrackerHttpException('$tracker update: HTTP $status', status);
  }
}
