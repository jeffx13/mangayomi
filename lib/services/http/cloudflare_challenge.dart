import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/services/http/cf_proxy_store.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/services/http/request_headers.dart';
import 'package:mangayomi/services/http/source_answers.dart';
import 'package:mangayomi/services/http/webview_server.dart';
import 'package:mangayomi/utils/error_toast.dart';

class ResolveCloudFlareChallenge extends RetryPolicy {
  bool showCloudFlareError;
  ResolveCloudFlareChallenge(this.showCloudFlareError);
  @override
  int get maxRetryAttempts => 2;
  @override
  Future<bool> shouldAttemptRetryOnResponse(BaseResponse response) async {
    if (!showCloudFlareError) return false;
    if (!isSiteCheck(response)) return false;
    // Told now, in case the solve outlasts whoever is waiting.
    hearAnswer(answerOf(response, alert: false));
    final url = response.request!.url.toString();
    return solveOncePerHost(
      response.request!.url.host,
      () => _solve(response, url),
    );
  }

  static final Map<String, Future<bool>> _solving = {};

  /// Requests that meet one host's challenge together wait for one solve
  /// instead of each starting a webview or proxy job.
  @visibleForTesting
  static Future<bool> solveOncePerHost(
    String host,
    Future<bool> Function() solve,
  ) => _solving[host] ??= solve().whenComplete(() {
    _solving.remove(host);
  });

  Future<bool> _solve(BaseResponse response, String url) async {
    // An external bypass proxy (FlareSolverr / Byparr) first, when one is
    // configured: it also works on Linux, which has no webview resolver.
    final proxyUrl = CfProxyStore.url.trim();
    if (proxyUrl.isNotEmpty && await solveWithCfProxy(proxyUrl, url)) {
      return true;
    }

    if (Platform.isLinux) return false;
    try {
      return await http
          .post(
            Uri.parse('http://localhost:$cfPort/resolve_cf'),
            headers: webviewServerHeaders,
            body: jsonEncode({
              'url': url,
              'refused': clearanceIn(
                response.request?.headers[HttpHeaders.cookieHeader],
              ),
            }),
          )
          .then((res) {
            if (res.statusCode == 200) {
              final data = jsonDecode(res.body) as Map<String, dynamic>;
              return data['result'] as bool;
            }
            return false;
          });
    } catch (e, stackTrace) {
      recordError(e, stack: stackTrace, source: 'm_client');
      return false;
    }
  }
}

/// Whether [url] still answers the app with its check. [headers] stand for
/// what is saved; one that gives no answer says nothing, and counts as asking.
Future<bool> siteStillAsks(String url, {Map<String, String>? headers}) async {
  try {
    final answer = await MClient.init(showCloudFlareError: false)
        .get(Uri.parse(url), headers: headers)
        .timeout(const Duration(seconds: 10));
    return isSiteCheck(answer);
  } catch (_) {
    return true;
  }
}

/// Solves [targetUrl]'s challenge through the proxy at [proxyUrl] and keeps its
/// cookies and user agent; true means retry.
Future<bool> solveWithCfProxy(String proxyUrl, String targetUrl) async {
  // Given up on well before whoever waits for the source does.
  final client = IOClient(
    HttpClient()..connectionTimeout = const Duration(seconds: 5),
  );
  try {
    final res = await client
        .post(
          Uri.parse(proxyUrl),
          headers: {HttpHeaders.contentTypeHeader: 'application/json'},
          body: jsonEncode({
            'cmd': 'request.get',
            'url': targetUrl,
            'maxTimeout': 60000,
          }),
        )
        .timeout(const Duration(seconds: 70));
    final data = res.statusCode == 200
        ? jsonDecode(res.body) as Map<String, dynamic>
        : null;
    if (data?['status'] != 'ok') {
      throw StateError(
        'the bypass proxy answered ${res.statusCode}: '
        '${data?['message'] ?? 'no solution'}',
      );
    }

    final solution = data!['solution'] as Map<String, dynamic>?;
    if (solution == null) return false;

    final cookieList = (solution['cookies'] as List?) ?? [];
    final cookie = cookieList
        .whereType<Map>()
        .map((c) => "${c['name']}=${c['value']}")
        .join('; ');
    if (cookie.isEmpty) return false;

    final ua = (solution['userAgent'] as String?) ?? '';
    await MClient.setCookie(targetUrl, ua, null, cookie: cookie);
    return true;
  } catch (e, stackTrace) {
    recordError(e, stack: stackTrace, source: 'cf_proxy');
    return false;
  } finally {
    client.close();
  }
}
