import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/same_site.dart';

class MCookieManager extends InterceptorContract {
  MCookieManager(this.reqcopyWith, {this.useDefaultUserAgent = false});

  Map<String, dynamic>? reqcopyWith;
  final bool useDefaultUserAgent;

  @override
  Future<BaseRequest> interceptRequest({required BaseRequest request}) async {
    _ownCookie[request] = (request.headers[HttpHeaders.cookieHeader],);
    final settings = settingsRepository.currentOrNull;
    final cookie = MClient.getCookiesPref(
      request.url.toString(),
      cookiesList: settings?.cookiesList ?? const <MCookie>[],
    );
    applyStoredRequestHeaders(
      request,
      cookieHeaders: cookie,
      userAgent: settings?.userAgent ?? defaultUserAgent,
      earnedBy: MClient.cookieAgent(
        request.url.toString(),
        cookiesList: settings?.cookiesList ?? const <MCookie>[],
      ),
      useDefaultUserAgent: useDefaultUserAgent,
    );
    // Some sites (MangaDex) refuse a request that names no client. Dart's
    // own client already names one.
    if (reqcopyWith?['useDartHttpClient'] != true) {
      applyDefaultUserAgent(request, plainUserAgent);
    }
    try {
      if (reqcopyWith != null) {
        if (reqcopyWith!["followRedirects"] != null) {
          request.followRedirects = reqcopyWith!["followRedirects"];
        }
        if (reqcopyWith!["maxRedirects"] != null) {
          request.maxRedirects = reqcopyWith!["maxRedirects"];
        }
        if (reqcopyWith!["contentLength"] != null) {
          request.contentLength = reqcopyWith!["contentLength"];
        }
        if (reqcopyWith!["persistentConnection"] != null) {
          request.persistentConnection = reqcopyWith!["persistentConnection"];
        }
      }
    } catch (_) {}
    return request;
  }

  @override
  Future<BaseResponse> interceptResponse({
    required BaseResponse response,
  }) async {
    return response;
  }
}

/// The cookie each request came with, before the stored ones joined it.
final _ownCookie = Expando<(String?,)>();

/// The headers of [request] as the source at [site] may read them: its own
/// site's as they were sent, any other's without the cookies the app added.
Map<String, String> shownHeaders(BaseRequest request, {required String? site}) {
  final own = _ownCookie[request];
  final home = Uri.tryParse(site ?? '')?.host ?? '';
  if (own == null || sameSite(request.url.host, home)) return request.headers;
  return {
    for (final MapEntry(:key, :value) in request.headers.entries)
      if (key.toLowerCase() != HttpHeaders.cookieHeader)
        key: value
      else
        key: ?own.$1,
  };
}

/// Linux WebViews report strings as JSON, quotes included.
String unquoteJsString(String text) {
  final value = text.trim();
  if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is String) return decoded.trim();
    } catch (_) {}
  }
  return value;
}

/// Applies the configured browser identity as a fallback. Extensions that need
/// a source-specific user agent keep their explicit header.
@visibleForTesting
void applyDefaultUserAgent(BaseRequest request, String? userAgent) {
  if (hasUserAgentHeader(request.headers) || userAgent == null) return;

  final normalized = unquoteJsString(userAgent);
  if (normalized.isNotEmpty) {
    request.headers[HttpHeaders.userAgentHeader] = normalized;
  }
}

@visibleForTesting
bool hasUserAgentHeader(Map<String, String> headers) =>
    headers.keys.any((key) => key.toLowerCase() == HttpHeaders.userAgentHeader);

/// The user agent for a request the stored [cookie] goes with: the one that
/// earned it where a check hangs on it or none was set, else the [set] one.
String agentFor(String? cookie, {required String? set, String? earnedBy}) {
  final typed = unquoteJsString(set ?? '');
  final earned = unquoteJsString(earnedBy ?? '');
  if (earned.isEmpty) return typed;
  return _checkPairs(cookie).isNotEmpty || typed == defaultUserAgent
      ? earned
      : typed;
}

@visibleForTesting
void applyStoredRequestHeaders(
  BaseRequest request, {
  required Map<String, String> cookieHeaders,
  required String? userAgent,
  required bool useDefaultUserAgent,
  String? earnedBy,
}) {
  final stored = cookieHeaders[HttpHeaders.cookieHeader];
  final agent = agentFor(stored, set: userAgent, earnedBy: earnedBy);
  if (stored != null) {
    final cookie = _mergeCookies(
      request.headers[HttpHeaders.cookieHeader],
      stored,
    );
    request.headers[HttpHeaders.cookieHeader] = cookie;
    // A site's check honors its cookie only with the agent that earned it.
    final check = _checkPairs(stored);
    if (check.isNotEmpty &&
        _checkPairs(cookie).containsAll(check) &&
        agent.isNotEmpty) {
      request.headers.removeWhere(
        (key, _) => key.toLowerCase() == HttpHeaders.userAgentHeader,
      );
      request.headers[HttpHeaders.userAgentHeader] = agent;
      return;
    }
  }
  if (cookieHeaders.isNotEmpty || useDefaultUserAgent) {
    applyDefaultUserAgent(request, agent);
  }
}

/// The [stored] cookies beside a source's [own] (an age gate, say), whose
/// values win.
String _mergeCookies(String? own, String stored) {
  if (own == null || own.trim().isEmpty) return stored;
  String name(String pair) => pair.split('=').first.trim();
  final names = own.split(';').map(name).toSet();
  return [
    own.trim().replaceFirst(RegExp(r'[;\s]+$'), ''),
    for (final pair in stored.split('; '))
      if (!names.contains(name(pair))) pair,
  ].join('; ');
}

/// What passing Cloudflare's, Vercel's, Amazon's or DDoS-Guard's check leaves.
final _checkCookie = RegExp(r'^(cf_clearance|_vcrcs|aws-waf-token|__ddg\w*)=');

Set<String> _checkPairs(String? cookieHeader) => {
  for (final pair in (cookieHeader ?? '').split(';'))
    if (_checkCookie.hasMatch(pair.trim())) pair.trim(),
};

/// The `cf_clearance` value a Cookie header carries, if any.
String? clearanceIn(String? cookieHeader) {
  for (final pair in (cookieHeader ?? '').split(';')) {
    final i = pair.indexOf('=');
    if (i > 0 && pair.substring(0, i).trim() == 'cf_clearance') {
      return pair.substring(i + 1).trim();
    }
  }
  return null;
}
