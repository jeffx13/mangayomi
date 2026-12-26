import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mangayomi/services/discovery/anilist_limit.dart';
import 'package:mangayomi/services/discovery/service_availability.dart';
import 'package:mangayomi/utils/constant.dart';
import 'package:mangayomi/utils/error_toast.dart';

const String _anilistEndpoint = "https://graphql.anilist.co/";

/// What AniList's public API answers [query] with. Failures are not swallowed,
/// so callers can say why instead of showing an empty result.
Future<Map<String, dynamic>?> anilistQuery(
  String query,
  Map<String, dynamic> variables,
) async {
  // Fail immediately while AniList is known to be refusing, rather than
  // sending a request per screen build to a service that is shedding load.
  final known = ServiceAvailability.outage(DiscoveryService.anilist);
  if (known != null) throw known;

  // A fixed User-Agent, not the person's own, and no Referer: that would claim
  // to be AniList's own site.
  final client = http.Client();
  try {
    final res = await askAnilist(
      () => client.post(
        Uri.parse(_anilistEndpoint),
        headers: const {
          "Content-Type": "application/json",
          "Accept": "application/json",
          "User-Agent": metadataApiUserAgent,
        },
        body: jsonEncode({"query": query, "variables": variables}),
      ),
      longest: const Duration(seconds: 10),
    );
    if (res.statusCode == 429) {
      throw Exception("AniList is rate limiting requests, try again shortly");
    }

    final decoded = _decodeOrNull(res.body);
    final refusal = anilistRefusal(res.statusCode, decoded);
    if (refusal != null) {
      throw ServiceAvailability.markDown(DiscoveryService.anilist, refusal);
    }
    if (decoded == null) {
      throw Exception("AniList answered something unreadable");
    }
    if (decoded["errors"] != null) {
      throw Exception(
        "AniList error: ${anilistErrorMessage(decoded) ?? jsonEncode(decoded["errors"])}",
      );
    }
    ServiceAvailability.markUp(DiscoveryService.anilist);
    return decoded["data"] as Map<String, dynamic>?;
  } on DiscoveryUnavailable {
    rethrow;
  } on Exception catch (e) {
    // Not recorded as an outage: the failure may be this device's connection,
    // and the caller can still try Kitsu.
    if (isNetworkFailure(e)) {
      throw DiscoveryUnavailable(
        DiscoveryService.anilist,
        "network failure\n$e",
      );
    }
    rethrow;
  } finally {
    client.close();
  }
}

Map<String, dynamic>? _decodeOrNull(String body) {
  try {
    final decoded = jsonDecode(body);
    return decoded is Map<String, dynamic> ? decoded : null;
  } catch (error, stackTrace) {
    recordError(error, stack: stackTrace, source: 'anilist_discovery');
    return null;
  }
}
