// The transport every dictionary and translation lookup shares.
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

const lookupUserAgent =
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/139.0.0.0 Safari/537.36';

/// One client for all lookups, so connections are reused.
final lookupClient = http.Client();

/// A lookup the server answered with an error [status].
class LookupStatusException extends HttpException {
  LookupStatusException(this.status, String host) : super('$host: $status');
  final int status;
}

/// Where a page sent [lookupGet] when it was told not to follow.
class LookupRedirect implements Exception {
  const LookupRedirect(this.to);
  final Uri to;
}

/// The body at [uri], or null on 404. Pages over a few megabytes are
/// refused, since parsing them would take seconds. Without
/// [followRedirects], a redirect throws [LookupRedirect].
Future<String?> lookupGet(
  Uri uri, {
  Map<String, String>? headers,
  bool followRedirects = true,
}) async {
  final request = http.Request('GET', uri)
    ..followRedirects = followRedirects
    ..headers.addAll({'User-Agent': lookupUserAgent, ...?headers});
  final response = await lookupClient
      .send(request)
      .then(http.Response.fromStream)
      .timeout(const Duration(seconds: 12));
  if (!followRedirects && response.isRedirect) {
    throw LookupRedirect(uri.resolve(response.headers['location'] ?? ''));
  }
  if (response.statusCode == 404) return null;
  if (response.statusCode != 200) {
    throw LookupStatusException(response.statusCode, uri.host);
  }
  if (response.bodyBytes.length > 4 << 20) {
    throw HttpException('${uri.host}: too large');
  }
  return utf8.decode(response.bodyBytes, allowMalformed: true);
}

/// A page that has none of the dictionary's own markup: the site changed,
/// which is not the same as the word being missing.
class LookupPageChanged extends HttpException {
  LookupPageChanged(String host) : super('$host: page layout changed');
}
