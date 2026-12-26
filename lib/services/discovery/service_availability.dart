import 'dart:io';

import 'package:http/http.dart' show ClientException;

/// A metadata service that discovery can ask.
enum DiscoveryService {
  anilist('AniList'),
  kitsu('Kitsu'),
  mangaUpdates('MangaUpdates');

  const DiscoveryService(this.label);
  final String label;
}

/// [reason] is the service's own sentence, which says more than a timeout.
class DiscoveryUnavailable implements Exception {
  DiscoveryUnavailable(this.service, this.reason, {this.retryAfter});

  final DiscoveryService service;
  final String reason;

  /// When the service may be worth asking again.
  final DateTime? retryAfter;

  @override
  String toString() => '${service.label} is unavailable: $reason';
}

/// After a refusal, calls fail at once with its reason until the cooldown ends.
class ServiceAvailability {
  ServiceAvailability._();

  static const _cooldown = Duration(minutes: 10);
  static final Map<DiscoveryService, DiscoveryUnavailable> _down = {};

  /// The recorded refusal for [service], or null when it is worth asking.
  static DiscoveryUnavailable? outage(DiscoveryService service) {
    final recorded = _down[service];
    if (recorded == null) return null;
    final until = recorded.retryAfter;
    if (until != null && !until.isAfter(DateTime.now())) {
      _down.remove(service);
      return null;
    }
    return recorded;
  }

  /// Records that [service] refused, and returns the exception to throw.
  static DiscoveryUnavailable markDown(
    DiscoveryService service,
    String reason, {
    Duration? cooldown,
  }) {
    final outage = DiscoveryUnavailable(
      service,
      reason,
      retryAfter: DateTime.now().add(cooldown ?? _cooldown),
    );
    _down[service] = outage;
    return outage;
  }

  /// Records that [service] answered, clearing any refusal.
  static void markUp(DiscoveryService service) => _down.remove(service);

  /// Forgets every refusal: someone wants it asked again.
  static void forget() => _down.clear();
}

/// Only a refusal is remembered: a lost connection says nothing of the service.
bool isNetworkFailure(Object error) =>
    error is SocketException ||
    error is HttpException ||
    error is ClientException ||
    error.toString().toLowerCase().contains('failed host lookup');

/// AniList's own sentence for a 403 or 5xx, else null.
String? anilistRefusal(int statusCode, Map<String, dynamic>? body) {
  if (statusCode != 403 && statusCode < 500) return null;
  final message = anilistErrorMessage(body);
  if (message != null) return message;
  return statusCode == 403
      ? "refused the request (HTTP 403)"
      : "is having server trouble (HTTP $statusCode)";
}

/// The first message in a GraphQL answer's `errors`, or null when it has none.
String? anilistErrorMessage(Map<String, dynamic>? body) {
  final errors = body?["errors"];
  if (errors is! List) return null;
  for (final error in errors) {
    final message = (error is Map ? error["message"] : null) as String?;
    if (message != null && message.trim().isNotEmpty) return message.trim();
  }
  return null;
}
