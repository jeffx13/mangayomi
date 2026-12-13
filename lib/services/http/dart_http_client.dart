import 'dart:async';
import 'dart:io';

import 'package:http/http.dart';
import 'package:http/io_client.dart';

/// A `dart:io` client with the options the native client takes: connect and
/// response-header timeouts, certificate checking, no proxy, and a [resolver]
/// (DoH) that picks the addresses to connect to.
Client createDartHttpClient({
  required Duration timeout,
  required Duration connectTimeout,
  bool verifyCertificates = true,
  bool noProxy = false,
  Future<List<String>> Function(String host)? resolver,
}) {
  final onBadCertificate = verifyCertificates ? null : (_) => true;
  final inner = HttpClient()
    ..connectionTimeout = connectTimeout
    ..badCertificateCallback = verifyCertificates ? null : (_, _, _) => true;
  if (noProxy) inner.findProxy = (_) => 'DIRECT';
  if (resolver != null) {
    inner.connectionFactory = (uri, proxyHost, proxyPort) {
      if (proxyHost != null) return Socket.startConnect(proxyHost, proxyPort!);
      return Future.value(
        ConnectionTask.fromSocket(
          _connectResolved(uri, resolver, onBadCertificate),
          () {},
        ),
      );
    };
  }
  return _HeaderTimeoutClient(IOClient(inner), timeout);
}

// A connection factory has to return the secured socket for https itself.
Future<Socket> _connectResolved(
  Uri uri,
  Future<List<String>> Function(String host) resolver,
  bool Function(X509Certificate)? onBadCertificate,
) async {
  final port = uri.port;
  final secure = uri.scheme == 'https';
  Object? lastError;
  for (final ip in await resolver(uri.host)) {
    try {
      final socket = await Socket.connect(InternetAddress(ip), port);
      return secure
          ? await SecureSocket.secure(
              socket,
              host: uri.host,
              onBadCertificate: onBadCertificate,
            )
          : socket;
    } on Object catch (e) {
      lastError = e;
    }
  }
  throw lastError ?? SocketException('No address for ${uri.host}');
}

/// Bounds the wait for response headers, as the native client's total timeout
/// does; a body that is still arriving is not cut off.
class _HeaderTimeoutClient extends BaseClient {
  _HeaderTimeoutClient(this._inner, this._timeout);

  final Client _inner;
  final Duration _timeout;

  @override
  Future<StreamedResponse> send(BaseRequest request) =>
      _inner.send(request).timeout(_timeout);

  @override
  void close() => _inner.close();
}
