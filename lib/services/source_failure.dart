import 'dart:async';

import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/source_answers.dart';
import 'package:mangayomi/utils/error_toast.dart';
import 'package:mangayomi/utils/localized_message.dart';

/// Why a source gave nothing, as far as the app can tell.
enum SourceProblem {
  empty,
  browserCheck,
  refused,
  busy,
  pageMissing,
  siteNotFound,
  noConnection,
  siteDown,
  timedOut,
  extension;

  String text(AppLocalizations l10n) => switch (this) {
    empty => l10n.source_problem_empty,
    browserCheck => l10n.source_problem_browser,
    refused => l10n.source_problem_refused,
    busy => l10n.source_problem_busy,
    pageMissing => l10n.source_problem_page_missing,
    siteNotFound => l10n.source_problem_site_not_found,
    noConnection => l10n.source_problem_no_connection,
    siteDown => l10n.source_problem_site_down,
    timedOut => l10n.source_problem_timed_out,
    extension => l10n.source_problem_extension,
  };

  /// What the reader can do about it; nothing for a list that is only empty.
  String? advice(AppLocalizations l10n) => switch (this) {
    empty => null,
    browserCheck =>
      hasWebView ? l10n.source_advice_browser : l10n.cloudflare_add_bypass_url,
    refused => l10n.source_advice_refused,
    busy => l10n.source_advice_busy,
    pageMissing => l10n.source_advice_page_missing,
    siteNotFound => l10n.source_advice_site_not_found,
    noConnection => l10n.source_advice_no_connection,
    siteDown => l10n.source_advice_site_down,
    timedOut => l10n.source_advice_timed_out,
    extension => l10n.source_advice_extension,
  };
}

/// A failure with what its requests told. Reads as the failure itself.
class SourceFailure implements Exception {
  SourceFailure(this.cause, this.problem, {this.status, this.check});

  final Object cause;
  final SourceProblem problem;
  final int? status;

  /// What was asked, where the site answered with its check.
  final String? check;

  @override
  String toString() => cause.toString();
}

/// Runs [body], its failure told apart by what its requests were answered.
/// [nothing] knows an empty result, which is a failure after a site's check,
/// and with [errorFails] after any error the site answered.
Future<T> explainingSourceFailures<T>(
  Future<T> Function() body, {
  bool Function(T result)? nothing,
  bool errorFails = false,
}) async {
  final log = SourceRequestLog();
  try {
    final result = await log.run(body);
    if (nothing?.call(result) ?? false) {
      if (log.check case final check?) throw 'HTTP ${log.status}: $check';
      if (log.status case final status? when errorFails) throw 'HTTP $status';
    }
    return result;
  } catch (e, stack) {
    Error.throwWithStackTrace(
      SourceFailure(
        e,
        sourceProblem(e, log),
        status: log.status,
        check: log.check,
      ),
      stack,
    );
  }
}

/// What was asked when [error] was a site's check that only a person passes, and
/// can here.
String? checkOf(Object? error) =>
    error is SourceFailure &&
        error.problem == SourceProblem.browserCheck &&
        hasWebView
    ? error.check
    : null;

/// [error] in the app's words, or in its own first line where the app can't
/// tell what it means.
String failureInWords(Object error) => switch (sourceProblem(error)) {
  SourceProblem.extension ||
  SourceProblem.empty => errorToastMessage(error, maxLength: 120),
  final problem => localizedMessage(problem.text),
};

/// What [error], or an empty list where there is none, means, going by what the
/// requests in [log] were answered.
SourceProblem sourceProblem(Object? error, [SourceRequestLog? log]) {
  if (error is SourceFailure) return error.problem;
  if (log?.check != null) return SourceProblem.browserCheck;
  if (error is TimeoutException) return SourceProblem.timedOut;
  if (_ofStatus(log?.status) case final problem?) return problem;
  if (error == null) return SourceProblem.empty;
  final text = '$error'.toLowerCase();
  bool says(List<String> words) => words.any(text.contains);
  if (says(const [
    'failed host lookup',
    'dns error',
    'nodename nor servname',
    'name or service not known',
  ])) {
    return SourceProblem.siteNotFound;
  }
  if (says(const [
    'socketexception',
    'connection refused',
    'connection reset',
    'connection closed',
    'connection error',
    'connect error',
    'connectionexception',
    'network is unreachable',
    'certificate',
  ])) {
    return SourceProblem.noConnection;
  }
  if (says(const ['timed out', 'timeoutexception', 'did not answer within'])) {
    return SourceProblem.timedOut;
  }
  if (says(const ['rate limit'])) return SourceProblem.busy;
  if (says(const ['something unreadable'])) return SourceProblem.siteDown;
  final status = _statusInText.firstMatch(text)?.group(1);
  if (status != null) {
    if (_ofStatus(int.parse(status)) case final problem?) return problem;
  }
  if (text.contains('cloudflare')) return SourceProblem.browserCheck;
  return SourceProblem.extension;
}

/// The status a source's own message names.
final _statusInText = RegExp(r'(?:http|status(?:\s*code)?)\W{0,3}([45]\d\d)\b');

SourceProblem? _ofStatus(int? status) => switch (status) {
  401 || 403 => SourceProblem.refused,
  429 => SourceProblem.busy,
  404 || 410 => SourceProblem.pageMissing,
  final other? when other >= 500 => SourceProblem.siteDown,
  _ => null,
};
