// A small WebDAV server over a map, with the faults a real one has.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

// A certificate of its own, which no device trusts; it guards nothing.
const _certificate = '''
-----BEGIN CERTIFICATE-----
MIIBkjCCATigAwIBAgIUChZ0O11+nhlo3My1ZL0yzzTyLxwwCgYIKoZIzj0EAwIw
FjEUMBIGA1UEAwwLd2ViZGF2IHRlc3QwHhcNMjYxMjI1MTYyNDIzWhcNNDYxMjIw
MTYyNDIzWjAWMRQwEgYDVQQDDAt3ZWJkYXYgdGVzdDBZMBMGByqGSM49AgEGCCqG
SM49AwEHA0IABKcJKleP0CpK2uEXOF5a+txHwNsTGmBDDdqSdH/OwrzS3Q7jqpKI
knN5gEnR3ZySMqOE6NaQvFHZnL91Vc1Kx1SjZDBiMB0GA1UdDgQWBBR1DD0M3lpl
eIIsh8Q7Ez8iwNNJ5jAfBgNVHSMEGDAWgBR1DD0M3lpleIIsh8Q7Ez8iwNNJ5jAP
BgNVHRMBAf8EBTADAQH/MA8GA1UdEQQIMAaHBH8AAAEwCgYIKoZIzj0EAwIDSAAw
RQIgTTyEjjCSMxekRBxzzXrqg2wMbOx9Ht3X+K56BhDiiskCIQC2TCTraEy5B/dy
RT574ofBw0OzID6ICpRG/0XjqgQrcg==
-----END CERTIFICATE-----
''';
const _key = '''
-----BEGIN PRIVATE KEY-----
MIGHAgEAMBMGByqGSM49AgEGCCqGSM49AwEHBG0wawIBAQQg1YMzs2q1ojiU8SQh
8YQ5esXk6qFnMj3nXiLdMsAQF7qhRANCAASnCSpXj9AqStrhFzheWvrcR8DbExpg
Qw3aknR/zsK80t0O46qSiJJzeYBJ0d2ckjKjhOjWkLxR2Zy/dVXNSsdU
-----END PRIVATE KEY-----
''';

class WebDavServer {
  WebDavServer._(this._server, this._secure, this.base);

  static Future<WebDavServer> start({
    bool secure = false,
    String base = '/remote.php/dav/files/my name/',
  }) async {
    final server = secure
        ? await HttpServer.bindSecure(
            InternetAddress.loopbackIPv4,
            0,
            SecurityContext()
              ..useCertificateChainBytes(utf8.encode(_certificate))
              ..usePrivateKeyBytes(utf8.encode(_key)),
          )
        : await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final made = WebDavServer._(server, secure, base);
    server.listen(made._serve);
    return made;
  }

  final HttpServer _server;
  final bool _secure;

  /// The path the user's files are under.
  final String base;

  /// Paths below [base]; a folder ends in `/`.
  final files = <String, Uint8List>{'': Uint8List(0)};

  /// `name` and `password` to ask for, or null for none.
  (String, String)? signIn;
  var digest = false;

  /// Whether hrefs are told as full addresses.
  var fullHrefs = false;

  /// The status a method gets, whatever it asks.
  final faults = <String, int>{};

  /// Each request's method and path below [base].
  final asked = <String>[];

  /// Sign-ins turned down for want of a right one.
  var challenged = 0;

  String get address => Uri(
    scheme: _secure ? 'https' : 'http',
    host: '127.0.0.1',
    port: _server.port,
    pathSegments: base.split('/').where((p) => p.isNotEmpty),
  ).toString();

  Future<void> close() => _server.close(force: true);

  String? _below(Uri uri) {
    final path = Uri.decodeComponent(uri.path);
    return path.startsWith(base)
        ? path.substring(base.length)
        : ('$path/' == base ? '' : null);
  }

  Future<void> _serve(HttpRequest request) async {
    final body = await request.fold<List<int>>([], (a, b) => a..addAll(b));
    final response = request.response;
    Future<void> answer(int status, [String? text]) async {
      response.statusCode = status;
      if (text != null) response.add(utf8.encode(text));
      await response.close();
    }

    if (!_signedIn(request)) {
      challenged++;
      response.headers.set(
        'WWW-Authenticate',
        digest
            ? 'Digest realm="dav", nonce="abc123", qop="auth", opaque="xyz"'
            : 'Basic realm="dav"',
      );
      return answer(401);
    }
    final method = request.method;
    final path = _below(request.uri);
    asked.add('$method $path');
    if (faults[method] case final status?) return answer(status);
    if (path == null) return answer(404);
    final folder = path.isEmpty || path.endsWith('/') ? path : '$path/';
    final isFolder = files.containsKey(folder);
    bool parentThere(String of) {
      final trimmed = of.endsWith('/') ? of.substring(0, of.length - 1) : of;
      return files.containsKey(
        trimmed.substring(0, trimmed.lastIndexOf('/') + 1),
      );
    }

    switch (method) {
      case 'PROPFIND':
        if (!isFolder && !files.containsKey(path)) return answer(404);
        final deep = request.headers.value('Depth') == '1';
        final listed = [
          isFolder ? folder : path,
          if (deep && isFolder)
            for (final other in files.keys)
              if (other != folder &&
                  other.startsWith(folder) &&
                  !other
                      .substring(folder.length)
                      .replaceFirst(RegExp(r'/$'), '')
                      .contains('/'))
                other,
        ];
        response.headers.contentType = ContentType('application', 'xml');
        return answer(207, _multistatus(listed));
      case 'MKCOL':
        if (isFolder) return answer(405);
        if (!parentThere(folder)) return answer(409);
        files[folder] = Uint8List(0);
        return answer(201);
      case 'PUT':
        if (!parentThere(path)) return answer(409);
        files[path] = Uint8List.fromList(body);
        return answer(201);
      case 'GET':
        final bytes = files[path];
        if (bytes == null) return answer(404);
        response.add(bytes);
        return response.close();
      case 'MOVE':
        final to = _below(Uri.parse(request.headers.value('Destination')!));
        final bytes = files.remove(path);
        if (bytes == null || to == null) return answer(404);
        files[to] = bytes;
        return answer(201);
      case 'DELETE':
        return answer(files.remove(path) == null ? 404 : 204);
      default:
        return answer(405);
    }
  }

  String _multistatus(List<String> paths) {
    final entries = StringBuffer();
    for (final path in paths) {
      final folder = path.isEmpty || path.endsWith('/');
      final href = Uri(path: '$base$path').toString();
      entries.write(
        '<D:response><D:href>${fullHrefs ? address.split('/remote')[0] : ''}'
        '$href</D:href><D:propstat><D:prop>'
        '<D:resourcetype>${folder ? '<D:collection/>' : ''}</D:resourcetype>'
        '<D:getcontentlength>${files[path]?.length ?? 0}</D:getcontentlength>'
        '<D:getlastmodified>${HttpDate.format(DateTime.utc(2026, 5, 1))}'
        '</D:getlastmodified></D:prop></D:propstat></D:response>',
      );
    }
    return '<?xml version="1.0"?><D:multistatus xmlns:D="DAV:">$entries'
        '</D:multistatus>';
  }

  bool _signedIn(HttpRequest request) {
    final wanted = signIn;
    if (wanted == null) return true;
    final (name, password) = wanted;
    final given = request.headers.value('Authorization');
    if (given == null) return false;
    if (!digest) {
      return given == 'Basic ${base64Encode(utf8.encode('$name:$password'))}';
    }
    final fields = {
      for (final m in RegExp(r'(\w+)="?([^",]+)"?').allMatches(given))
        m[1]!: m[2]!,
    };
    String h(String text) => '${md5.convert(utf8.encode(text))}';
    final first = h('$name:dav:$password');
    final second = h('${request.method}:${fields['uri']}');
    return fields['uri'] == request.uri.path &&
        fields['response'] ==
            h('$first:abc123:${fields['nc']}:${fields['cnonce']}:auth:$second');
  }
}
