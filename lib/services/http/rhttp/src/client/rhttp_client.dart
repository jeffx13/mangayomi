import 'dart:async';
import 'dart:typed_data';

import 'package:mangayomi/services/http/rhttp/src/model/cancel_token.dart';
import 'package:mangayomi/services/http/rhttp/src/model/request.dart';
import 'package:mangayomi/services/http/rhttp/src/model/response.dart';
import 'package:mangayomi/services/http/rhttp/src/model/settings.dart';
import 'package:mangayomi/services/http/rhttp/src/request.dart';
import 'package:mangayomi/src/rust/api/rhttp/client.dart' as rust_client;
import 'package:mangayomi/src/rust/api/rhttp/http.dart' as rust;

/// Holds a connection pool on the Rust side and is costly to make: reuse it.
class RhttpClient {
  /// Settings for the client.
  final ClientSettings settings;

  /// Internal reference to the Rust client.

  final rust_client.RequestClient ref;

  const RhttpClient._({required this.settings, required this.ref});

  /// Crashes with HTTP/3: https://github.com/Tienisto/rhttp/issues/10
  factory RhttpClient.createSync({ClientSettings? settings}) {
    settings ??= const ClientSettings();
    final ref = rust.registerClientSync(settings: settings.toRustType());
    return RhttpClient._(settings: settings, ref: ref);
  }

  /// Frees the native resources early; garbage collection does it too.
  void dispose({bool cancelRunningRequests = false}) async {
    if (ref.isDisposed) {
      return;
    }

    if (cancelRunningRequests) {
      await rust.cancelRunningRequests(client: ref);
    }
    ref.dispose();
  }

  /// Makes an HTTP request.
  /// Use [send] if you already have a [BaseHttpRequest] object.
  Future<HttpResponse> request({
    required rust.HttpMethod method,
    required String url,
    Map<String, String>? query,
    required rust.HttpHeaders headers,
    Uint8List? body,
    CancelToken? cancelToken,
  }) => requestInternalGeneric(
    HttpRequest(
      client: this,
      settings: settings,
      method: method,
      url: url,
      query: query,
      headers: headers,
      body: body,
      cancelToken: cancelToken,
    ),
  );

  /// Makes an HTTP request and returns the response as a stream.
  Future<HttpStreamResponse> requestStream({
    required rust.HttpMethod method,
    required String url,
    Map<String, String>? query,
    required rust.HttpHeaders headers,
    Uint8List? body,
    CancelToken? cancelToken,
  }) async {
    final response = await request(
      method: method,
      url: url,
      query: query,
      headers: headers,
      body: body,
      cancelToken: cancelToken,
    );
    return response as HttpStreamResponse;
  }
}
