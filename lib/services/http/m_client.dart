import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart'
    as flutter_inappwebview;
import 'package:http_interceptor/http_interceptor.dart';
import 'package:mangayomi/eval/model/m_source.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/http/cloudflare_challenge.dart';
import 'package:mangayomi/services/http/dart_http_client.dart';
import 'package:mangayomi/services/http/doh/doh_custom_store.dart';
import 'package:mangayomi/services/http/doh/doh_providers.dart';
import 'package:mangayomi/services/http/doh/doh_resolver.dart';
import 'package:mangayomi/services/http/request_headers.dart';
import 'package:mangayomi/services/http/rhttp/rhttp.dart' as rhttp;
import 'package:mangayomi/services/http/rhttp/src/model/settings.dart';
import 'package:mangayomi/services/http/source_answers.dart';
import 'package:mangayomi/utils/platform_utils.dart';

flutter_inappwebview.WebViewEnvironment? webViewEnvironment;

/// Whether pages can be shown in a web view: Linux has none, and neither does
/// Windows without WebView2.
bool get hasWebView => isMobile || isApple || webViewEnvironment != null;

class MClient {
  MClient();
  static const defaultRequestTimeout = Duration(seconds: 60);
  static const defaultConnectTimeout = Duration(seconds: 15);

  /// For clients that stream large bodies: a connect deadline and no total
  /// one; the caller bounds the response headers and the idle time.
  static const downloadSettings = rhttp.ClientSettings(
    timeoutSettings: TimeoutSettings(connectTimeout: defaultConnectTimeout),
  );

  // Keyed by the options that shape a client, so equal options share one
  // native client with its connection pool and TLS sessions.
  static final Map<Object, Client> rhttpPool = {};

  @visibleForTesting
  static Client Function(rhttp.ClientSettings) createRhttpClient = (settings) =>
      rhttp.RhttpCompatibleClient.createSync(settings: settings);

  // One resolver per DoH endpoint: a fresh closure per call would never share.
  static final Map<String, DnsSettings> _dohDns = {};

  static Duration? _seconds(Object? value) =>
      value is num ? Duration(seconds: value.toInt()) : null;

  static Client httpClient({
    Map<String, dynamic>? reqcopyWith,
    rhttp.ClientSettings? settings,
    DnsSettings? dnsSettings,
  }) {
    final noProxy = reqcopyWith?["noProxy"] ?? false;
    final timeout = _seconds(reqcopyWith?["timeout"]) ?? defaultRequestTimeout;
    final connectTimeout =
        _seconds(reqcopyWith?["connectTimeout"]) ?? defaultConnectTimeout;
    final verify = reqcopyWith?["verifyCertificates"] ?? true;
    if (!(reqcopyWith?["useDartHttpClient"] ?? false)) {
      try {
        final key = settings == null
            ? (noProxy, timeout, connectTimeout, verify, dnsSettings)
            : (settings, dnsSettings);
        return rhttpPool.putIfAbsent(key, () {
          final built =
              settings ??
              rhttp.ClientSettings(
                proxySettings: noProxy
                    ? const rhttp.ProxySettings.noProxy()
                    : null,
                timeout: timeout,
                timeoutSettings: TimeoutSettings(
                  connectTimeout: connectTimeout,
                ),
                tlsSettings: rhttp.TlsSettings(verifyCertificates: verify),
              );
          return createRhttpClient(
            dnsSettings == null
                ? built
                : built.copyWith(dnsSettings: dnsSettings),
          );
        });
      } catch (_) {}
    }
    return rhttpPool.putIfAbsent(
      ('dart', noProxy, timeout, connectTimeout, verify, dnsSettings),
      () => createDartHttpClient(
        timeout: timeout,
        connectTimeout: connectTimeout,
        verifyCertificates: verify,
        noProxy: noProxy,
        resolver: dnsSettings is DynamicDnsSettings
            ? dnsSettings.resolver
            : null,
      ),
    );
  }

  static InterceptedClient init({
    MSource? source,
    Map<String, dynamic>? reqcopyWith,
    bool showCloudFlareError = true,
    bool useDefaultUserAgent = false,
  }) {
    final appSettings = settingsRepository.currentOrNull;
    final useDoH = appSettings?.doHEnabled ?? false;
    final doHProviderId = appSettings?.doHProviderId;

    DnsSettings? dnsSettings;

    if (useDoH && doHProviderId != null) {
      // Use DoH resolver with the selected provider — either a preset or, when
      // the custom sentinel id is set, one built from the user's saved URL.
      final provider = doHProviderId == DoHProviders.customId
          ? (DohCustomStore.url.trim().isNotEmpty
                ? DoHProviders.custom(DohCustomStore.url.trim())
                : null)
          : DoHProviders.byId[doHProviderId];
      if (provider != null) {
        dnsSettings = _dohDns.putIfAbsent(
          provider.url,
          () => DnsSettings.dynamic(
            resolver: (host) => DoHResolver.resolve(host, provider: provider),
          ),
        );
      }
    }

    return InterceptedClient.build(
      client: httpClient(dnsSettings: dnsSettings, reqcopyWith: reqcopyWith),
      retryPolicy: ResolveCloudFlareChallenge(showCloudFlareError),
      interceptors: [
        MCookieManager(reqcopyWith, useDefaultUserAgent: useDefaultUserAgent),
        LoggerInterceptor(showCloudFlareError),
      ],
    );
  }

  // On a dot boundary either way, or a cookie from "www.example.com" never reaches
  // requests to "example.com" and Cloudflare asks again.
  static bool _hostsMatch(String a, String b) {
    return a == b || a.endsWith('.$b') || b.endsWith('.$a');
  }

  static Map<String, String> getCookiesPref(
    String url, {
    List<MCookie>? cookiesList,
  }) {
    cookiesList ??= settingsRepository.currentOrNull?.cookiesList ?? [];
    if (cookiesList.isEmpty) return {};
    final host = Uri.parse(url).host;
    final matching = cookiesList.where(
      (element) =>
          element.host != null &&
          element.cookie != null &&
          element.cookie!.isNotEmpty &&
          _hostsMatch(host, element.host!),
    );
    if (matching.isEmpty) return {};
    final cookieMap = <String, String>{};
    for (final entry in matching) {
      for (final pair in entry.cookie!.split(';')) {
        final trimmed = pair.trim();
        if (trimmed.isEmpty) continue;
        final parts = trimmed.split('=');
        if (parts.length >= 2) {
          final key = parts[0].trim();
          final val = parts.sublist(1).join('=').trim();
          cookieMap[key] = val;
        }
      }
    }
    if (cookieMap.isEmpty) return {};
    final combined = cookieMap.entries
        .map((e) => '${e.key}=${e.value}')
        .join('; ');
    return {HttpHeaders.cookieHeader: combined};
  }

  // A null or empty [ua] leaves the saved user agent alone: it is the one a
  // Cloudflare clearance is paired with, so only a solve should change it.
  static Future<void> setCookie(
    String url,
    String? ua,
    flutter_inappwebview.InAppWebViewController? webViewController, {
    String? cookie,
  }) async {
    List<String> cookies = [];
    // if incoming cookie is not empty, use it first
    if (cookie != null && cookie.isNotEmpty) {
      cookies = cookie
          .split(RegExp('(?<=)(,)(?=[^;]+?=)'))
          .where((cookie) => cookie.isNotEmpty)
          .toList();
    } else if (!Platform.isLinux) {
      cookies =
          (await flutter_inappwebview.CookieManager.instance(
                webViewEnvironment: webViewEnvironment,
              ).getCookies(
                url: flutter_inappwebview.WebUri(url),
                webViewController: webViewController,
              ))
              .map((e) => "${e.name}=${e.value}")
              .toList();
    }
    final normalizedUa = unquoteJsString(ua ?? '');
    if (cookies.isEmpty && normalizedUa.isEmpty) return;
    final host = Uri.parse(url).host;
    final newCookie = cookies.join("; ");
    // Changed inside the update so overlapping calls queue instead of each
    // writing over a list read before the other landed.
    await settingsRepository.update((s) {
      if (cookies.isNotEmpty) {
        s.cookiesList = [
          ...removeCookiesForHost(s.cookiesList ?? [], host),
          MCookie()
            ..host = host
            ..cookie = newCookie,
        ];
      }
      if (normalizedUa.isNotEmpty) s.userAgent = normalizedUa;
    });
  }

  static List<MCookie> removeCookiesForHost(
    List<MCookie> allCookies,
    String host,
  ) {
    return allCookies
        .where((c) => c.host != null && !_hostsMatch(host, c.host!))
        .toList();
  }

  static Future<void> deleteAllCookies(String url) async {
    final oldCookies = settingsRepository.current.cookiesList ?? [];
    final host = Uri.parse(url).host;
    final newCookies = removeCookiesForHost(oldCookies, host);
    await settingsRepository.update((s) => s.cookiesList = newCookies);
  }
}
