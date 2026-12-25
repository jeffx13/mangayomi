import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/services/http/cf_proxy_store.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/site_checks.dart';
import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/log/log.dart';
import 'package:mangayomi/utils/toast.dart';

const _redactedHeaders = {
  'authorization',
  'proxy-authorization',
  'cookie',
  'set-cookie',
  'x-api-key',
  'simkl-api-key',
  'trakt-api-key',
};

/// Logs end up in a file users share on bug reports, so tracker bearer
/// tokens and site session cookies must never be written there.
@visibleForTesting
Map<String, String> redactHeaders(Map<String, String> headers) => {
  for (final MapEntry(:key, :value) in headers.entries)
    key: _redactedHeaders.contains(key.toLowerCase()) ? '<redacted>' : value,
};

class LoggerInterceptor extends InterceptorContract {
  LoggerInterceptor(this.showCloudFlareError);
  bool showCloudFlareError;
  @override
  Future<BaseRequest> interceptRequest({required BaseRequest request}) async {
    final head = "----- Request -----\n${request.toString()}\nheaders: ";

    if (kDebugMode || useLogger) {
      // The console keeps the real headers; only the shared log file redacts them.
      // ignore: avoid_print
      print("$head${request.headers}");
      Logger.add(LoggerLevel.info, "$head${redactHeaders(request.headers)}");
    }

    return request;
  }

  @override
  Future<BaseResponse> interceptResponse({
    required BaseResponse response,
  }) async {
    final answer = answerOf(response, alert: showCloudFlareError);
    if (showCloudFlareError && (kDebugMode || useLogger)) {
      final content =
          "----- Response -----\n${response.request?.method}: ${answer.url}, statusCode: ${answer.status} ${answer.challenged ? "The site asks for a person" : ""}";
      // ignore: avoid_print
      print(content);
      Logger.add(LoggerLevel.info, content);
    }
    hearAnswer(answer);
    return response;
  }
}

/// What a site answered a source: whether with a check that a person is asking,
/// and whether the person is to be told of one that was not passed.
typedef SourceAnswer = ({String url, int status, bool challenged, bool alert});

SourceAnswer answerOf(BaseResponse response, {required bool alert}) => (
  url: '${response.request?.url}',
  status: response.statusCode,
  challenged: isSiteCheck(response),
  alert: alert,
);

final _tellKey = Object();

/// Runs [body] in a worker, where nobody listens: [tell] takes each [SourceAnswer]
/// to the app's thread, for [hearAnswer] there.
Future<T> tellingAnswers<T>(
  void Function(SourceAnswer answer) tell,
  Future<T> Function() body,
) => runZoned(body, zoneValues: {_tellKey: tell});

/// Tells whoever listens in this zone of [answer]: a [SourceRequestLog], and a
/// [SiteCheckScope] or the person of a check that was not passed.
void hearAnswer(SourceAnswer answer) {
  final tell = Zone.current[_tellKey] as void Function(SourceAnswer)?;
  if (tell != null) return tell(answer);
  final log = SourceRequestLog._current;
  log?._heard(answer);
  if (!answer.alert || !answer.challenged || (log?.quiet ?? false)) return;
  final scope = Zone.current[_checkScopeKey] as SiteCheckScope?;
  scope == null ? _tellOfCheck(answer) : scope._last = answer;
}

final _requestLogKey = Object();

/// What the requests made inside [run] were answered, for telling why a
/// source failed.
class SourceRequestLog {
  SourceRequestLog({this.quiet = false});

  /// Whether a site's check met here is kept off the screen.
  final bool quiet;

  /// The last answer's status, when it was an error.
  int? status;

  /// What was asked last, where the answer was a site's check.
  String? check;

  static SourceRequestLog? get _current =>
      Zone.current[_requestLogKey] as SourceRequestLog?;

  Future<T> run<T>(Future<T> Function() body) =>
      runZoned(body, zoneValues: {_requestLogKey: this});

  void _heard(SourceAnswer answer) {
    check = answer.challenged ? answer.url : null;
    status = answer.status >= 400 ? answer.status : null;
  }
}

final _checkScopeKey = Object();

/// Tells of a site's check only once a higher-level operation knows whether the
/// request that met it kept it from a usable result.
class SiteCheckScope {
  SiteCheckScope({void Function(SourceAnswer)? onShow})
    : _onShow = onShow ?? _tellOfCheck;

  final void Function(SourceAnswer) _onShow;
  SourceAnswer? _last;

  Future<T> run<T>(
    Future<T> Function() operation, {
    required bool Function(T result) hasUsableResult,
  }) async {
    _last = null;
    try {
      final result = await runZoned(
        operation,
        zoneValues: {_checkScopeKey: this},
      );
      _complete(hasUsableResult: hasUsableResult(result));
      return result;
    } catch (_) {
      _complete(hasUsableResult: false);
      rethrow;
    }
  }

  void _complete({required bool hasUsableResult}) {
    final answer = _last;
    _last = null;
    if (answer != null && !hasUsableResult) _onShow(answer);
  }
}

void _tellOfCheck(SourceAnswer answer) {
  if (hasWebView) return siteChecks.met(answer.url);
  // Without a web view that gives its cookies back only a proxy helps.
  botToast(
    localizedMessage(
      (l10n) => CfProxyStore.url.trim().isEmpty
          ? l10n.cloudflare_add_bypass_url
          : l10n.site_check_title(siteOf(answer.url)),
    ),
  );
}

/// Whether [response] is a site's check that a person is asking. Cloudflare,
/// Vercel and Amazon name theirs in a header: `server: cloudflare` only means
/// that the site stands behind it. DDoS-Guard names itself in the page.
bool isSiteCheck(BaseResponse response) {
  final headers = {
    for (final MapEntry(:key, :value) in response.headers.entries)
      key.trim().toLowerCase(): value.trim().toLowerCase(),
  };
  if (headers['cf-mitigated'] case final said?) return said == 'challenge';
  return headers['x-vercel-mitigated'] == 'challenge' ||
      const {'challenge', 'captcha'}.contains(headers['x-amzn-waf-action']) ||
      response.statusCode == HttpStatus.forbidden &&
          response is Response &&
          (headers['server'] ?? '').contains('ddos-guard') &&
          latin1
              .decode(response.bodyBytes)
              .toLowerCase()
              .contains('/ddos-guard/');
}
