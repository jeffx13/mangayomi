import 'dart:convert';

import 'package:http/http.dart' show Response;

/// A tracker answered a request with an error status.
class TrackerHttpException implements Exception {
  TrackerHttpException(this.message, this.statusCode);

  final String message;
  final int statusCode;

  /// 401, 408 and 429 are worth retrying.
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

/// Throws a [TrackerHttpException] in the tracker's own words when it refused
/// to answer: its error body otherwise reads as an empty list.
void ensureTrackerAnswered(String tracker, Response response) {
  final status = response.statusCode;
  if (status >= 200 && status < 300) return;
  final message = _errorMessage(response);
  throw TrackerHttpException(
    message == null
        ? '$tracker: HTTP $status'
        : '$tracker: $message (HTTP $status)',
    status,
  );
}

String? _errorMessage(Response response) {
  try {
    var body = jsonDecode(utf8.decode(response.bodyBytes));
    // Kitsu lists its errors, the others answer with one.
    if (body case {'errors': [final Map first, ...]}) body = first;
    if (body is! Map) return null;
    final message =
        body['message'] ?? body['detail'] ?? body['title'] ?? body['error'];
    return message is String && message.isNotEmpty ? message : null;
  } on FormatException {
    return null;
  }
}
