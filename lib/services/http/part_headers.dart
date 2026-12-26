import 'dart:io';

const _signIns = {HttpHeaders.cookieHeader, HttpHeaders.authorizationHeader};

/// Said by whoever makes the request, whatever a source gave.
const _transport = {
  HttpHeaders.acceptEncodingHeader,
  HttpHeaders.connectionHeader,
  HttpHeaders.contentLengthHeader,
  HttpHeaders.hostHeader,
  HttpHeaders.transferEncodingHeader,
  'keep-alive',
};

/// Those of the [headers] of [video] that go with a request for a part of it,
/// such as a segment or a subtitle: a sign-in only to its own site.
Map<String, String> partHeaders(
  Map<String, String> headers,
  Uri part, {
  required Uri video,
}) {
  final home = part.host == video.host || part.host.endsWith('.${video.host}');
  return {
    for (final MapEntry(:key, :value) in headers.entries)
      if (!_transport.contains(key.toLowerCase()) &&
          (home || !_signIns.contains(key.toLowerCase())))
        key: value,
  };
}
