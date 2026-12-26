// A folder on a WebDAV server: Nextcloud, a NAS, one's own.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/sync/storage/sync_storage.dart';
import 'package:mangayomi/services/sync/sync_transport.dart';
import 'package:xml/xml.dart';

/// Basic or digest sign-in, whichever the server asks for.
class WebDavStorage implements SyncStorage {
  WebDavStorage({
    required this.address,
    required this.user,
    required this.password,
    required this._client,
    this.basic = false,
    Random? random,
  }) : _random = random ?? Random.secure();

  /// The folder everything goes under, in the folder [address] names.
  static const root = 'Tabiyomi';

  /// Where the server keeps files, such as
  /// `https://host/remote.php/dav/files/name/`.
  final Uri address;
  final String user;
  final String password;

  /// Whether the server takes basic sign-in: then it goes with the first try.
  bool basic;

  final http.Client _client;
  final Random _random;
  _Digest? _digest;

  /// [text] as an address: `https` unless it says `http`. Null when it is
  /// none.
  static Uri? parseAddress(String text) {
    var typed = text.trim();
    if (typed.isEmpty) return null;
    if (!typed.contains('://')) typed = 'https://$typed';
    final uri = Uri.tryParse(typed);
    if (uri == null ||
        (uri.scheme != 'https' && uri.scheme != 'http') ||
        uri.host.isEmpty ||
        uri.host.contains('%')) {
      return null;
    }
    return Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      pathSegments: [
        for (final part in uri.pathSegments)
          if (part.isNotEmpty) part,
      ],
    );
  }

  /// Looks whether files can be kept there, and makes the folder [folder].
  Future<void> prepare(String folder) async {
    final there = await _ask('PROPFIND', _url(const [], folder: true), {
      'Depth': '0',
    });
    if (there.statusCode != 207) {
      throw _refused(there.statusCode, listing: true);
    }
    await _makeFolders(folder.split('/'));
  }

  @override
  Future<List<StorageFile>> list(String folder) async {
    final url = _url(folder.split('/'), folder: true);
    return [
      for (final entry in await _listing(url))
        if (!entry.folder) entry.file,
    ];
  }

  @override
  Future<List<StorageFile>> listAll(String folder) async {
    final found = <StorageFile>[];
    // One level at a time: many servers refuse to list all at once.
    final waiting = [''];
    while (waiting.isNotEmpty) {
      final below = waiting.removeLast();
      final url = _url([
        ...folder.split('/'),
        ...below.split('/').where((part) => part.isNotEmpty),
      ], folder: true);
      for (final entry in await _listing(url)) {
        final name = '$below${entry.file.name}';
        if (entry.folder) {
          waiting.add('$name/');
        } else {
          found.add(
            StorageFile(
              name,
              size: entry.file.size,
              modified: entry.file.modified,
            ),
          );
        }
      }
    }
    return found;
  }

  Future<List<({StorageFile file, bool folder})>> _listing(Uri url) async {
    final response = await _ask(
      'PROPFIND',
      url,
      {'Depth': '1', 'Content-Type': 'application/xml; charset=utf-8'},
      body: utf8.encode(
        '<?xml version="1.0" encoding="utf-8"?>'
        '<d:propfind xmlns:d="DAV:"><d:prop><d:resourcetype/>'
        '<d:getcontentlength/><d:getlastmodified/></d:prop></d:propfind>',
      ),
    );
    if (response.statusCode == 404) return const [];
    if (response.statusCode != 207) {
      throw _refused(response.statusCode, listing: true);
    }
    return _files(response.bodyBytes, url);
  }

  @override
  Future<Uint8List> read(String path) async {
    final response = await _ask('GET', _url(path.split('/')), const {});
    if (response.statusCode != 200) throw _refused(response.statusCode);
    return response.bodyBytes;
  }

  @override
  Future<void> write(String path, Uint8List bytes) async {
    final parts = path.split('/');
    await _put(parts, () => _ask('PUT', _url(parts), _bytes, body: bytes));
  }

  static const _bytes = {'Content-Type': 'application/octet-stream'};

  @override
  Future<void> upload(String path, File from) async {
    final parts = path.split('/');
    final length = await from.length();
    await _put(
      parts,
      () => _ask('PUT', _url(parts), _bytes, from: (from, length)),
    );
  }

  Future<void> _put(
    List<String> parts,
    Future<http.Response> Function() put,
  ) async {
    var response = await put();
    // A folder on the way is missing.
    if (response.statusCode == 404 || response.statusCode == 409) {
      await _makeFolders(parts.sublist(0, parts.length - 1));
      response = await put();
    }
    if (!const [200, 201, 204].contains(response.statusCode)) {
      throw _refused(response.statusCode);
    }
  }

  @override
  Future<void> download(
    String path,
    File to, {
    void Function(int got, int? total)? onProgress,
    Future<void>? cancel,
  }) async {
    final response = await _send('GET', _url(path.split('/')), const {});
    if (response.statusCode != 200) {
      await response.stream.drain<void>();
      throw _refused(response.statusCode);
    }
    await saveStream(
      response.stream,
      to,
      total: response.contentLength,
      onProgress: onProgress,
      cancel: cancel,
    );
  }

  @override
  Future<void> move(String from, String to) async {
    final response = await _ask('MOVE', _url(from.split('/')), {
      'Destination': '${_url(to.split('/'))}',
      'Overwrite': 'T',
    });
    if (response.statusCode != 201 && response.statusCode != 204) {
      throw _refused(response.statusCode);
    }
  }

  @override
  Future<void> delete(String path) async {
    final response = await _ask('DELETE', _url(path.split('/')), const {});
    if (!const [200, 202, 204, 404].contains(response.statusCode)) {
      throw _refused(response.statusCode);
    }
  }

  Future<void> _makeFolders(List<String> parts) async {
    final folders = [root, ...parts];
    for (var at = 1; at <= folders.length; at++) {
      final response = await _ask(
        'MKCOL',
        _address(folders.sublist(0, at), folder: true),
        const {},
      );
      // 405: it is there already, 301 says so too.
      if (!const [201, 405, 301].contains(response.statusCode)) {
        throw _refused(response.statusCode);
      }
    }
  }

  Uri _url(List<String> parts, {bool folder = false}) =>
      _address(parts.isEmpty ? const [] : [root, ...parts], folder: folder);

  /// A folder's address ends in a slash, or some servers send it elsewhere.
  Uri _address(List<String> parts, {bool folder = false}) => address.replace(
    pathSegments: [...address.pathSegments, ...parts, if (folder) ''],
  );

  /// [_send] with the whole answer at hand.
  Future<http.Response> _ask(
    String method,
    Uri url,
    Map<String, String> headers, {
    List<int>? body,
    (File, int)? from,
  }) async {
    final response = await _send(method, url, headers, body: body, from: from);
    try {
      return await http.Response.fromStream(response);
    } catch (error, stack) {
      Error.throwWithStackTrace(_failure(error), stack);
    }
  }

  Future<http.StreamedResponse> _send(
    String method,
    Uri url,
    Map<String, String> headers, {
    List<int>? body,
    (File, int)? from,
  }) async {
    var target = url;
    var answered = false;
    var moved = false;
    while (true) {
      final http.BaseRequest request;
      if (from case (final file, final length)) {
        final streamed = http.StreamedRequest(method, target)
          ..contentLength = length;
        file.openRead().listen(
          streamed.sink.add,
          onError: streamed.sink.addError,
          onDone: streamed.sink.close,
          cancelOnError: true,
        );
        request = streamed;
      } else {
        final held = http.Request(method, target);
        if (body != null) held.bodyBytes = body;
        request = held;
      }
      request
        ..followRedirects = false
        ..headers.addAll(headers);
      final signIn = _authorization(method, target);
      if (signIn != null) request.headers['Authorization'] = signIn;
      final http.StreamedResponse response;
      try {
        response = await _client.send(request);
      } catch (error, stack) {
        Error.throwWithStackTrace(_failure(error), stack);
      }
      final location = response.headers['location'];
      // Only on the same server: the sign-in goes along.
      if (!moved &&
          location != null &&
          const [301, 302, 307, 308].contains(response.statusCode)) {
        final next = target.resolve(location);
        if (next.host == target.host &&
            (next.scheme == target.scheme || next.scheme == 'https')) {
          moved = true;
          target = next;
          await response.stream.drain<void>();
          continue;
        }
      }
      if (response.statusCode != 401) return response;
      await response.stream.drain<void>();
      if (answered || !_learn(response.headers['www-authenticate'])) {
        throw const StorageRefused(StorageProblem.signIn, 401);
      }
      answered = true;
    }
  }

  /// Takes up what the server asks for; false when another try would be the
  /// same.
  bool _learn(String? challenge) {
    if (challenge == null) return false;
    final digest = _Digest.parse(challenge);
    if (digest != null) {
      // The same nonce again means the sign-in itself is wrong.
      if (_digest?.nonce == digest.nonce) return false;
      _digest = digest;
      return true;
    }
    if (basic || !challenge.toLowerCase().contains('basic')) return false;
    return basic = true;
  }

  String? _authorization(String method, Uri url) {
    final digest = _digest;
    if (digest != null) {
      final path = url.hasQuery ? '${url.path}?${url.query}' : url.path;
      return digest.header(
        method,
        path,
        user: user,
        password: password,
        random: _random,
      );
    }
    return basic
        ? 'Basic ${base64Encode(utf8.encode('$user:$password'))}'
        : null;
  }

  static Object _failure(Object error) =>
      error is TlsException || '$error'.contains('CERTIFICATE_VERIFY')
      ? const StorageRefused(StorageProblem.certificate)
      : SyncHostUnreachable(error);

  static StorageRefused _refused(int status, {bool listing = false}) =>
      StorageRefused(switch (status) {
        403 => StorageProblem.forbidden,
        404 => StorageProblem.notFound,
        405 || 501 => StorageProblem.notStorage,
        409 => StorageProblem.conflict,
        423 => StorageProblem.locked,
        507 => StorageProblem.full,
        // A web page answers a listing with 200.
        200 when listing => StorageProblem.notStorage,
        _ => StorageProblem.other,
      }, status);

  /// The files and folders in the multistatus [body] of the folder [url].
  static List<({StorageFile file, bool folder})> _files(
    Uint8List body,
    Uri url,
  ) {
    final XmlDocument xml;
    try {
      xml = XmlDocument.parse(utf8.decode(body, allowMalformed: true));
    } on XmlException {
      throw const StorageRefused(StorageProblem.notStorage, 207);
    }
    Iterable<XmlElement> named(XmlNode node, String name) =>
        node.findAllElements(name, namespaceUri: '*');
    final folder = _parts(url.path);
    final files = <({StorageFile file, bool folder})>[];
    for (final entry in named(xml, 'response')) {
      final href = named(entry, 'href').firstOrNull?.innerText.trim();
      if (href == null) continue;
      // A full address or a path, depending on the server.
      final path = href.contains('://')
          ? Uri.tryParse(href)?.path ?? href
          : href;
      final parts = _parts(path);
      if (parts.isEmpty || parts.join('/') == folder.join('/')) continue;
      String? property(String name) =>
          named(entry, name).firstOrNull?.innerText.trim();
      files.add((
        file: StorageFile(
          parts.last,
          size: int.tryParse(property('getcontentlength') ?? '') ?? 0,
          modified: _date(property('getlastmodified')),
        ),
        folder: named(entry, 'collection').isNotEmpty,
      ));
    }
    return files;
  }

  static List<String> _parts(String path) => [
    for (final part in path.split('/'))
      if (part.isNotEmpty) _decoded(part),
  ];

  static String _decoded(String part) {
    try {
      return Uri.decodeComponent(part);
    } on ArgumentError {
      // A server that sends a name as it is.
      return part;
    }
  }

  static DateTime? _date(String? text) {
    if (text == null) return null;
    try {
      return HttpDate.parse(text);
    } on HttpException {
      return null;
    }
  }
}

/// A digest challenge (RFC 7616), answered for as long as its nonce holds.
class _Digest {
  _Digest(this._given) : nonce = _given['nonce']!;

  final Map<String, String> _given;
  final String nonce;
  var _count = 0;

  static _Digest? parse(String challenge) {
    final at = challenge.toLowerCase().indexOf('digest ');
    if (at < 0) return null;
    final given = {
      for (final match in RegExp(
        r'(\w+)=(?:"([^"]*)"|([^\s,]+))',
      ).allMatches(challenge.substring(at + 7)))
        match[1]!.toLowerCase(): match[2] ?? match[3]!,
    };
    return given['nonce'] == null ? null : _Digest(given);
  }

  String header(
    String method,
    String path, {
    required String user,
    required String password,
    required Random random,
  }) {
    final algorithm = _given['algorithm'] ?? 'MD5';
    final hash = algorithm.toUpperCase().startsWith('SHA-256') ? sha256 : md5;
    String h(String text) => '${hash.convert(utf8.encode(text))}';
    final realm = _given['realm'] ?? '';
    final cnonce = [
      for (var i = 0; i < 8; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    var first = h('$user:$realm:$password');
    if (algorithm.toLowerCase().endsWith('-sess')) {
      first = h('$first:$nonce:$cnonce');
    }
    final second = h('$method:$path');
    final counted = (++_count).toRadixString(16).padLeft(8, '0');
    final qop = (_given['qop'] ?? '').split(',').map((q) => q.trim());
    final auth = qop.contains('auth');
    final response = auth
        ? h('$first:$nonce:$counted:$cnonce:auth:$second')
        : h('$first:$nonce:$second');
    // A header takes ASCII alone.
    final named = user.codeUnits.every((c) => c >= 32 && c < 127)
        ? 'username="${user.replaceAll('"', r'\"')}"'
        : "username*=UTF-8''${Uri.encodeComponent(user)}";
    return [
      'Digest $named',
      'realm="$realm"',
      'nonce="$nonce"',
      'uri="$path"',
      'response="$response"',
      'algorithm=$algorithm',
      if (auth) ...['qop=auth', 'nc=$counted', 'cnonce="$cnonce"'],
      if (_given['opaque'] case final opaque?) 'opaque="$opaque"',
    ].join(', ');
  }
}
