import 'dart:typed_data';

import 'package:mangayomi/services/http/rhttp/src/model/request.dart';
import 'package:mangayomi/src/rust/api/rhttp/http.dart' as rust;

/// One value per name, repeated headers joined as `dart:io` does (`,` for
/// Set-Cookie, `, ` otherwise), so none of them is lost.
Map<String, String> joinHeaders(List<(String, String)> headers) {
  final map = <String, String>{};
  for (final (name, value) in headers) {
    final first = map[name];
    map[name] = first == null
        ? value
        : '$first${name.toLowerCase() == 'set-cookie' ? ',' : ', '}$value';
  }
  return map;
}

sealed class HttpResponse {
  final HttpRequest request;
  final HttpVersion version;
  final int statusCode;
  final List<(String, String)> headers;

  Map<String, String> get headerMap => joinHeaders(headers);

  const HttpResponse({
    required this.request,
    required this.version,
    required this.statusCode,
    required this.headers,
  });
}

class HttpBytesResponse extends HttpResponse {
  final Uint8List body;

  const HttpBytesResponse({
    required super.request,
    required super.version,
    required super.statusCode,
    required super.headers,
    required this.body,
  });

  @override
  String toString() {
    return 'HttpBytesResponse(${version.name}, status: $statusCode)';
  }
}

class HttpStreamResponse extends HttpResponse {
  final Stream<Uint8List> body;

  const HttpStreamResponse({
    required super.request,
    required super.version,
    required super.statusCode,
    required super.headers,
    required this.body,
  });

  @override
  String toString() {
    return 'HttpStreamResponse(${version.name}, status: $statusCode)';
  }
}

enum HttpVersion { http09, http1_0, http1_1, other }

HttpResponse parseHttpResponse(
  HttpRequest request,
  rust.HttpResponse response, {
  Stream<Uint8List>? bodyStream,
}) {
  assert(
    (response.body is rust.HttpResponseBody_Stream && bodyStream != null) ||
        (response.body is! rust.HttpResponseBody_Stream && bodyStream == null),
  );

  return HttpStreamResponse(
    request: request,
    version: parseHttpVersion(response.version),
    statusCode: response.statusCode,
    headers: response.headers,
    body: bodyStream!,
  );
}

HttpVersion parseHttpVersion(rust.HttpVersion version) {
  return switch (version) {
    rust.HttpVersion.http09 => HttpVersion.http09,
    rust.HttpVersion.http10 => HttpVersion.http1_0,
    rust.HttpVersion.http11 => HttpVersion.http1_1,
    rust.HttpVersion.other => HttpVersion.other,
  };
}
