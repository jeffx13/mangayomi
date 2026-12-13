import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/http/doh/dns_wire.dart';
import 'package:mangayomi/services/http/doh/doh_providers.dart';
import 'package:mangayomi/services/http/rhttp/rhttp.dart'
    show RhttpCompatibleClient;
import 'package:mangayomi/services/http/rhttp/src/model/settings.dart';

class _CacheEntry {
  final List<String> ips;
  final DateTime expires;

  _CacheEntry(this.ips, int ttlSeconds)
    : expires = DateTime.now().add(Duration(seconds: ttlSeconds));

  bool get isFresh => DateTime.now().isBefore(expires);
}

/// One provider's HTTP client. A provider with bootstrap addresses is reached
/// at them (TLS still checks its hostname), so a network that poisons the
/// provider's name cannot break the lookup.
class _Endpoint {
  final HttpClient? _io;
  final http.Client? _http2;
  int _current = 0;

  _Endpoint(DoHProvider provider)
    : _http2 = provider.http2Only
          ? DoHResolver.createHttp2Client(provider)
          : null,
      _io = provider.http2Only ? null : HttpClient() {
    final io = _io;
    final bootstrapIPs = provider.bootstrapIPs;
    if (io == null) return;
    io.connectionTimeout = DoHResolver._requestTimeout;
    if (bootstrapIPs.isEmpty) return;
    io.connectionFactory = (uri, proxyHost, proxyPort) {
      if (proxyHost != null) return Socket.startConnect(proxyHost, proxyPort!);
      final ip = bootstrapIPs[_current % bootstrapIPs.length];
      return Socket.startConnect(InternetAddress(ip), uri.port).then(
        (task) => ConnectionTask.fromSocket(
          task.socket.then((s) => SecureSocket.secure(s, host: uri.host)),
          task.cancel,
        ),
      );
    };
  }

  void useNextAddress() => _current++;

  Future<Uint8List> get(Uri url, Map<String, String> headers) async {
    final http2 = _http2;
    if (http2 != null) {
      final response = await http2
          .get(url, headers: headers)
          .timeout(DoHResolver._requestTimeout);
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}', uri: url);
      }
      return response.bodyBytes;
    }
    final request = await _io!.getUrl(url);
    headers.forEach(request.headers.set);
    final response = await request.close().timeout(DoHResolver._requestTimeout);
    final body = await consolidateHttpClientResponseBytes(response)
        .timeout(DoHResolver._requestTimeout);
    if (response.statusCode != 200) {
      throw HttpException('HTTP ${response.statusCode}', uri: url);
    }
    return body;
  }

  void close() {
    _io?.close(force: true);
    _http2?.close();
  }
}

/// DoH (DNS-over-HTTPS, RFC 8484) resolver. The chosen provider is the only
/// one asked; whatever it cannot answer goes to the system resolver.
class DoHResolver {
  static final Map<String, _CacheEntry> _cache = {};
  static final Map<String, Future<List<String>>> _inFlight = {};
  static final Map<String, _Endpoint> _endpoints = {};
  static final Map<String, ({int count, DateTime last})> _failures = {};

  static const Duration _requestTimeout = Duration(seconds: 5);
  static const int _failuresToOpenCircuit = 3;
  static const Duration _circuitOpenFor = Duration(minutes: 1);
  static const int _missTtl = 30;

  /// Names a public resolver cannot know: IP literals, `localhost`, single
  /// labels and the usual local suffixes.
  @visibleForTesting
  static bool isLocalName(String host) {
    final name = host.toLowerCase();
    return InternetAddress.tryParse(name) != null ||
        !name.contains('.') ||
        name.endsWith('.local') ||
        name.endsWith('.lan') ||
        name.endsWith('.localhost') ||
        name.endsWith('.internal') ||
        name.endsWith('.home.arpa');
  }

  static Future<List<String>> resolve(String host, {DoHProvider? provider}) {
    if (isLocalName(host)) return systemLookup(host);
    provider ??= DoHProviders.cloudflare;
    final key = '${provider.url}|$host';
    final cached = _cache[key];
    if (cached != null && cached.isFresh) return Future.value(cached.ips);
    return _inFlight.putIfAbsent(key, () {
      // Block body: whenComplete waits on a Future the callback returns.
      return _lookup(host, provider!, key).whenComplete(() {
        _inFlight.remove(key);
      });
    });
  }

  static Future<List<String>> _lookup(
    String host,
    DoHProvider provider,
    String key,
  ) async {
    final answers = await _askProvider(host, provider);
    if (answers.isNotEmpty) {
      final ttl = answers.map((a) => a.ttl).reduce(min).clamp(_missTtl, 300);
      final ips = [for (final a in answers) a.ip];
      _cache[key] = _CacheEntry(ips, ttl);
      return ips;
    }
    final ips = await systemLookup(host);
    _cache[key] = _CacheEntry(ips, _missTtl);
    return ips;
  }

  /// A and, when there is none, AAAA records; empty when the provider has
  /// no answer, errs, or has failed too often lately.
  static Future<List<DnsAnswer>> _askProvider(
    String host,
    DoHProvider provider,
  ) async {
    final failures = _failures[provider.url];
    if (failures != null &&
        failures.count >= _failuresToOpenCircuit &&
        DateTime.now().difference(failures.last) < _circuitOpenFor) {
      return [];
    }
    try {
      final endpoint = _endpoints.putIfAbsent(
        provider.url,
        () => _Endpoint(provider),
      );
      var answers = await _query(endpoint, provider, host, dnsTypeA);
      if (answers.isEmpty) {
        answers = await _query(endpoint, provider, host, dnsTypeAAAA);
      }
      _failures.remove(provider.url);
      return answers;
    } catch (e) {
      _failures[provider.url] = (
        count: (failures?.count ?? 0) + 1,
        last: DateTime.now(),
      );
      _endpoints[provider.url]?.useNextAddress();
      _log('${provider.name} failed for $host: $e');
      return [];
    }
  }

  static Future<List<DnsAnswer>> _query(
    _Endpoint endpoint,
    DoHProvider provider,
    String host,
    int type,
  ) async {
    final url = Uri.parse(provider.url);
    final body = await endpoint.get(
      url.replace(
        queryParameters: {
          ...url.queryParameters,
          'dns': encodeDnsQuery(host, type),
        },
      ),
      {'Accept': 'application/dns-message', 'User-Agent': 'Mangayomi/1.0'},
    );
    return decodeDnsResponse(body);
  }

  /// The native client for providers that need HTTP/2, bound to the
  /// provider's bootstrap addresses.
  @visibleForTesting
  static http.Client Function(DoHProvider provider) createHttp2Client =
      (provider) => RhttpCompatibleClient.createSync(
        settings: ClientSettings(
          throwOnStatusCode: false,
          timeout: _requestTimeout,
          timeoutSettings: const TimeoutSettings(
            connectTimeout: _requestTimeout,
          ),
          dnsSettings: DnsSettings.static(
            overrides: {Uri.parse(provider.url).host: provider.bootstrapIPs},
          ),
        ),
      );

  @visibleForTesting
  static Future<List<String>> Function(String host) systemLookup =
      (host) async {
        try {
          final found = await InternetAddress.lookup(host)
              .timeout(const Duration(seconds: 10));
          return [for (final a in found) a.address];
        } catch (_) {
          return [];
        }
      };

  static void _log(String message) {
    if (kDebugMode) debugPrint('DoH: $message');
  }

  @visibleForTesting
  static void reset() {
    _cache.clear();
    _inFlight.clear();
    _failures.clear();
    for (final e in _endpoints.values) {
      e.close();
    }
    _endpoints.clear();
  }
}
