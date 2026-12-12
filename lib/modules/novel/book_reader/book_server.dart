import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_inappwebview/flutter_inappwebview.dart' show WebUri;
import 'package:path/path.dart' as p;

/// Serves the book reader's page (`assets/reader`) and the books open in it
/// on 127.0.0.1, under a random token so nothing else on the device can ask
/// for them. The page needs http for its modules, and a secure context
/// (loopback is one) for the fonts some books obfuscate.
class BookServer {
  BookServer._(this._server, this._token);

  static Future<BookServer>? _instance;

  /// Started on first use and kept for the app's life: it costs a socket.
  static Future<BookServer> get instance =>
      _instance ??= _start().catchError((Object e, StackTrace s) {
        _instance = null; // tried again next time
        return Future<BookServer>.error(e, s);
      });

  final HttpServer _server;
  final String _token;
  final _books = <String, File>{};

  String get _base => 'http://127.0.0.1:${_server.port}/$_token';

  /// The reader's page, told it runs in the app. A book's own pictures and
  /// media are all it may show; a web novel's come from its site.
  WebUri page({required bool web}) =>
      WebUri('$_base/reader/index.html?app${web ? '&web' : ''}');

  /// Serves [file] as [id] until [unregister]. The URL ends in the file's
  /// name: the page tells an FB2 or a comic from an EPUB by it.
  String register(String id, File file) {
    _books[id] = file;
    return '$_base/book/$id/${Uri.encodeComponent(p.basename(file.path))}';
  }

  void unregister(String id) => _books.remove(id);

  static Future<BookServer> _start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final random = Random.secure();
    final token = List.generate(
      24,
      (_) => random.nextInt(36).toRadixString(36),
    ).join();
    final books = BookServer._(server, token);
    server.listen((r) => unawaited(books._handle(r)), onError: (Object _) {});
    return books;
  }

  Future<void> _handle(HttpRequest request) async {
    final response = request.response;
    try {
      final path = request.uri.pathSegments;
      if (request.method != 'GET' || path.length < 3 || path[0] != _token) {
        response.statusCode = HttpStatus.notFound;
      } else if (path[1] == 'book') {
        final file = _books[path[2]];
        if (file == null) {
          response.statusCode = HttpStatus.notFound;
        } else {
          response.headers
            ..contentType = _type(file.path)
            ..contentLength = await file.length()
            ..set(HttpHeaders.cacheControlHeader, 'no-store');
          await response.addStream(file.openRead());
        }
      } else if (path[1] == 'reader' &&
          // segments come decoded: `..%2F` is a `../` inside one
          !path.any((s) => s.contains('..') || s.contains(r'\'))) {
        final name = path.skip(2).join('/');
        // the app's own OpenDyslexic, not a second copy
        final asset = name.startsWith('fonts/OpenDyslexic-')
            ? 'assets/fonts/OpenDyslexic/${p.basename(name)}'
            : 'assets/reader/$name';
        final data = await rootBundle.load(asset);
        response.headers
          ..contentType = _type(name)
          ..set(HttpHeaders.cacheControlHeader, 'no-cache');
        // enforced with the page's own policy, so a picture a book file
        // links on the web cannot tell anyone the book was opened
        if (name == 'index.html' &&
            !request.uri.queryParameters.containsKey('web')) {
          response.headers.set(
            'content-security-policy',
            "img-src 'self' blob: data:; media-src 'self' blob: data:",
          );
        }
        response.add(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        );
      } else {
        response.statusCode = HttpStatus.notFound;
      }
    } catch (_) {
      // an asset that is not there, or a book file gone meanwhile
      try {
        response.statusCode = HttpStatus.notFound;
      } catch (_) {}
    } finally {
      try {
        await response.close();
      } catch (_) {}
    }
  }

  static ContentType _type(String name) =>
      switch (p.extension(name).toLowerCase()) {
        '.html' => ContentType.html,
        '.js' => ContentType('text', 'javascript', charset: 'utf-8'),
        '.css' => ContentType('text', 'css', charset: 'utf-8'),
        '.woff2' => ContentType('font', 'woff2'),
        '.otf' => ContentType('font', 'otf'),
        '.epub' => ContentType('application', 'epub+zip'),
        _ => ContentType.binary,
      };
}
