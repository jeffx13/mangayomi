import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/app_identity.dart';
import 'package:mangayomi/utils/constant.dart';

class MCookieManager extends InterceptorContract {
  MCookieManager(this.reqcopyWith, {this.useDefaultUserAgent = false});

  Map<String, dynamic>? reqcopyWith;
  final bool useDefaultUserAgent;

  @override
  Future<BaseRequest> interceptRequest({required BaseRequest request}) async {
    final settings = settingsRepository.currentOrNull;
    final cookie = MClient.getCookiesPref(
      request.url.toString(),
      cookiesList: settings?.cookiesList ?? const <MCookie>[],
    );
    applyStoredRequestHeaders(
      request,
      cookieHeaders: cookie,
      userAgent: settings?.userAgent ?? defaultUserAgent,
      useDefaultUserAgent: useDefaultUserAgent,
    );
    // Some sites (MangaDex) refuse a request that names no client. Dart's
    // own client already names one.
    if (reqcopyWith?['useDartHttpClient'] != true) {
      applyDefaultUserAgent(request, appUserAgent);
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

/// Not a browser's name: some sites answer one with a page instead of data.
const appUserAgent = appName;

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

@visibleForTesting
void applyStoredRequestHeaders(
  BaseRequest request, {
  required Map<String, String> cookieHeaders,
  required String? userAgent,
  required bool useDefaultUserAgent,
}) {
  final stored = cookieHeaders[HttpHeaders.cookieHeader];
  if (stored != null) {
    final cookie = _mergeCookies(
      request.headers[HttpHeaders.cookieHeader],
      stored,
    );
    request.headers[HttpHeaders.cookieHeader] = cookie;
    // Cloudflare honors a clearance only with the user agent that earned it.
    final ua = unquoteJsString(userAgent ?? '');
    final clearance = clearanceIn(stored);
    if (clearance != null &&
        clearanceIn(cookie) == clearance &&
        ua.isNotEmpty) {
      request.headers.removeWhere(
        (key, _) => key.toLowerCase() == HttpHeaders.userAgentHeader,
      );
      request.headers[HttpHeaders.userAgentHeader] = ua;
      return;
    }
  }
  if (cookieHeaders.isNotEmpty || useDefaultUserAgent) {
    applyDefaultUserAgent(request, userAgent);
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
