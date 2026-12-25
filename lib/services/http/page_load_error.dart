import 'package:http/http.dart';
import 'package:mangayomi/services/download_manager/download_retry.dart';
import 'package:mangayomi/services/http/source_answers.dart';

/// Why a reader's page could not be loaded: [other] covers what trying again
/// does not mend, a picture that does not decode among them.
enum PageFailure { noConnection, busy, notFound, other }

class PageLoadError implements Exception {
  const PageLoadError(
    this.reason, {
    this.status,
    this.retryAfter,
    this.cause,
    this.check,
  });

  /// What a [response] other than 200 stands for.
  factory PageLoadError.response(BaseResponse response) {
    final status = response.statusCode;
    final check = isSiteCheck(response);
    return PageLoadError(
      switch (status) {
        // It waits for a person, however often it is asked.
        _ when check => PageFailure.other,
        401 || 403 || 404 || 410 => PageFailure.notFound,
        408 || 429 || >= 500 => PageFailure.busy,
        _ => PageFailure.other,
      },
      status: status,
      retryAfter: parseRetryAfter(response.headers['retry-after']),
      check: check ? '${response.request?.url}' : null,
    );
  }

  static PageLoadError from(Object error) => error is PageLoadError
      ? error
      : PageLoadError(PageFailure.other, cause: error);

  final PageFailure reason;
  final int? status;
  final Duration? retryAfter;
  final Object? cause;

  /// What was asked, where the site answered with its check.
  final String? check;

  /// Whether the same link may answer a moment later.
  bool get retryable =>
      reason == PageFailure.noConnection || reason == PageFailure.busy;

  /// Whether only a new link can mend it.
  bool get linkDead => reason == PageFailure.notFound;

  @override
  String toString() =>
      'PageLoadError: ${reason.name}'
      '${status == null ? '' : ', status $status'}'
      '${cause == null ? '' : '. Cause: $cause'}';
}
