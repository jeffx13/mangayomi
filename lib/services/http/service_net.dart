import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:mangayomi/services/crash_report.dart';
import 'package:mangayomi/services/http/doh/doh_providers.dart';
import 'package:mangayomi/services/http/m_client.dart';
import 'package:mangayomi/utils/constant.dart';

/// Why a search service gave nothing: its key was refused, it says to wait, it
/// said no, it could not be reached, or it took too long.
enum ServiceTrouble { keyRefused, limit, refused, unreachable, timeout }

class ServiceFailure implements Exception {
  const ServiceFailure(this.trouble, [this.detail = '']);

  /// What any [error] of a request comes to, without the address's secrets.
  factory ServiceFailure.of(Object error) => switch (error) {
    ServiceFailure() => error,
    TimeoutException() => const ServiceFailure(ServiceTrouble.timeout),
    http.ClientException() || IOException() => ServiceFailure(
      ServiceTrouble.unreachable,
      redact('$error'),
    ),
    // A changed or broken answer.
    _ => ServiceFailure(ServiceTrouble.refused, redact('$error')),
  };

  final ServiceTrouble trouble;
  final String detail;

  /// Whether it did not answer at all, which the next moment may change.
  bool get unreached =>
      trouble == ServiceTrouble.unreachable ||
      trouble == ServiceTrouble.timeout;

  @override
  String toString() => detail.isEmpty ? trouble.name : detail;
}

/// The requests of one search service, through the app's own client and with a
/// browser's name; a connection that fails is tried once more, its address
/// asked for elsewhere: a router can fail to look up a site for minutes.
class ServiceNet {
  /// [elsewhere] is what asks for the addresses the network doesn't know.
  ServiceNet({
    http.Client? client,
    this._elsewhere,
    this.limit = const Duration(seconds: 8),
  }) : _given = client;

  final http.Client? _given, _elsewhere;
  final Duration limit;

  /// The hosts whose address had to be asked for elsewhere.
  static final _unfound = <String>{};

  http.Client _clientFor(Uri uri) {
    final unfound = _unfound.contains(uri.host);
    return (unfound ? _elsewhere : null) ??
        _given ??
        MClient.httpClient(
          dnsSettings: MClient.dnsOf(
            MClient.dohProvider ?? (unfound ? DoHProviders.cloudflare : null),
          ),
        );
  }

  Future<http.Response> send(
    Uri uri, {
    String method = 'GET',
    Map<String, String> headers = const {},
    Object? body,
    Duration? within,
  }) async {
    for (var attempt = 0; ; attempt++) {
      try {
        final request = http.Request(method, uri)
          ..headers['User-Agent'] = metadataApiUserAgent
          ..headers.addAll(headers);
        if (body != null) {
          if (body is String) {
            request.body = body;
          } else {
            request.headers['Content-Type'] = 'application/json';
            request.body = jsonEncode(body);
          }
        }
        return await _clientFor(uri)
            .send(request)
            .then(http.Response.fromStream)
            .timeout(within ?? limit);
      } catch (e) {
        final failure = ServiceFailure.of(e);
        if (attempt > 0 || failure.trouble != ServiceTrouble.unreachable) {
          throw failure;
        }
        _unfound.add(uri.host);
      }
    }
  }

  /// [send] for an answer that has to be 200.
  Future<List<int>> bytes(
    Uri uri, {
    String method = 'GET',
    Map<String, String> headers = const {},
    Object? body,
    Duration? within,
  }) async {
    final answer = await send(
      uri,
      method: method,
      headers: headers,
      body: body,
      within: within,
    );
    return _body(uri, answer);
  }

  static List<int> _body(Uri uri, http.Response answer) {
    if (answer.statusCode == 200) return answer.bodyBytes;
    throw ServiceFailure(switch (answer.statusCode) {
      401 || 403 => ServiceTrouble.keyRefused,
      429 => ServiceTrouble.limit,
      _ => ServiceTrouble.refused,
    }, 'HTTP ${answer.statusCode} from ${uri.host}');
  }

  /// A page's text.
  Future<String> text(Uri uri, {Duration? within}) async =>
      utf8.decode(await bytes(uri, within: within), allowMalformed: true);

  /// A JSON answer; null for a status in [absent].
  Future<dynamic> json(
    Uri uri, {
    String method = 'GET',
    Map<String, String> headers = const {},
    Object? body,
    Duration? within,
    Set<int> absent = const {},
  }) async {
    final answer = await send(
      uri,
      method: method,
      headers: headers,
      body: body,
      within: within,
    );
    if (absent.contains(answer.statusCode)) return null;
    try {
      return jsonDecode(utf8.decode(_body(uri, answer), allowMalformed: true));
    } on FormatException {
      throw ServiceFailure(ServiceTrouble.refused, 'not JSON from ${uri.host}');
    }
  }

  /// Opens a connection to [host] for what will be asked of it soon.
  Future<void> warm(String host) async {
    try {
      await send(Uri.https(host, '/'), method: 'HEAD');
    } on ServiceFailure {
      // Told when it is asked for something.
    }
  }
}
