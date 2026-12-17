import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_inappwebview/flutter_inappwebview.dart' show WebUri;
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/utils/downloaded_page_file.dart';
import 'package:path/path.dart' as p;

/// Serves the book reader's page (`assets/reader`) and the open books on
/// 127.0.0.1, under a random token so nothing else on the device can
/// request them. The page needs http for its modules, and a secure context
/// (loopback is one) for the fonts some books obfuscate.
class BookServer {
  BookServer._(this._server, this._token) : _port = _server.port {
    _listen();
  }

  static Future<BookServer>? _instance;

  /// Started on first use and kept for the app's lifetime; it only costs a
  /// socket.
  static Future<BookServer> get instance =>
      _instance ??= _start().catchError((Object e, StackTrace s) {
        _instance = null; // tried again next time
        return Future<BookServer>.error(e, s);
      });

  HttpServer _server;
  final int _port; // read once: a closed server's may throw
  final String _token;
  final _books = <String, File>{};
  final _pictures = <String, Future<Uint8List?> Function(String url)>{};

  String get _base => 'http://127.0.0.1:$_port/$_token';

  /// The reader's page URL, flagged as running in the app. A book may only
  /// show its own images and media; a web novel's come from its site.
  WebUri page({required bool web}) =>
      WebUri('$_base/reader/index.html?app${web ? '&web' : ''}');

  /// Serves [file] as [id] until [unregister]. The URL ends with the file
  /// name, which the page uses to tell an FB2 or a comic from an EPUB.
  String register(String id, File file) {
    _books[id] = file;
    return '$_base/book/$id/${Uri.encodeComponent(p.basename(file.path))}';
  }

  /// Serves the web pictures [fetch] gets, as [id], until [unregister]. The
  /// result is a prefix: the picture's address, encoded, goes after it. The
  /// page cannot send a source's headers itself.
  String registerPictures(
    String id,
    Future<Uint8List?> Function(String url) fetch,
  ) {
    _pictures[id] = fetch;
    return '$_base/picture/$id?u=';
  }

  void unregister(String id) {
    _books.remove(id);
    _pictures.remove(id);
  }

  static Future<BookServer> _start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final random = Random.secure();
    final token = List.generate(
      24,
      (_) => random.nextInt(36).toRadixString(36),
    ).join();
    return BookServer._(server, token);
  }

  /// iOS can reclaim the socket while the app is in the background, so the
  /// same port is bound again and pages already open (or reloaded) still
  /// reach the server.
  void _listen() => _server.listen(
    (r) => unawaited(_handle(r)),
    onError: (Object _) {},
    onDone: () => unawaited(_bindAgain()),
  );

  Future<void> _bindAgain() async {
    try {
      _server = await HttpServer.bind(InternetAddress.loopbackIPv4, _port);
      _listen();
    } catch (_) {
      _instance = null; // the port is gone: a new one for the next book
    }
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
          await _sendFile(response, file);
        }
      } else if (path[1] == 'picture') {
        final url = request.uri.queryParameters['u'] ?? '';
        final scheme = Uri.tryParse(url)?.scheme;
        final bytes = scheme == 'http' || scheme == 'https'
            ? await _pictures[path[2]]?.call(url)
            : null;
        if (bytes == null) {
          response.statusCode = HttpStatus.notFound;
        } else {
          response.headers.contentType = ContentType.parse(
            imageMimeType(bytes),
          );
          response.add(bytes);
        }
      } else if (path[1] == 'reader' &&
          // Segments are decoded, so `..%2F` becomes a `../` inside one.
          !path.any((s) => s.contains('..') || s.contains(r'\'))) {
        final name = path.skip(2).join('/');
        final font = chineseFonts
            .where((f) => name == 'fonts/${f.id}')
            .firstOrNull
            ?.file;
        if (font != null) return await _sendFile(response, await font.file);
        // Serve the app's bundled OpenDyslexic instead of a second copy.
        final asset = name.startsWith('fonts/OpenDyslexic-')
            ? 'assets/fonts/OpenDyslexic/${p.basename(name)}'
            : 'assets/reader/$name';
        final data = await rootBundle.load(asset);
        response.headers
          ..contentType = _type(name)
          ..set(HttpHeaders.cacheControlHeader, 'no-cache');
        // Enforced by the page's own CSP, so an image a book links on the web
        // can't reveal that the book was opened.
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
      // A missing asset, or a book file deleted in the meantime.
      try {
        response.statusCode = HttpStatus.notFound;
      } catch (_) {}
    } finally {
      try {
        await response.close();
      } catch (_) {}
    }
  }

  /// Never kept by the web view, which would store another copy each time
  /// the app starts, under that start's address.
  static Future<void> _sendFile(HttpResponse response, File file) async {
    response.headers
      ..contentType = _type(file.path)
      ..contentLength = await file.length()
      ..set(HttpHeaders.cacheControlHeader, 'no-store');
    await response.addStream(file.openRead());
  }

  static ContentType _type(String name) =>
      switch (p.extension(name).toLowerCase()) {
        '.html' => ContentType.html,
        '.js' => ContentType('text', 'javascript', charset: 'utf-8'),
        '.css' => ContentType('text', 'css', charset: 'utf-8'),
        '.woff2' => ContentType('font', 'woff2'),
        '.otf' => ContentType('font', 'otf'),
        '.ttf' => ContentType('font', 'ttf'),
        '.epub' => ContentType('application', 'epub+zip'),
        _ => ContentType.binary,
      };
}
