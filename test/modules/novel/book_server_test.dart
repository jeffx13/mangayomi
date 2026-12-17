// The loopback server decides who on the device can read the open book, so
// its access rules are checked against a real server, with the reader's
// pure helpers beside them.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/book_server.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BookServer', () {
    late BookServer server;
    late HttpClient client;
    late Directory dir;
    late File book;
    late Uri pageUri;

    setUpAll(() async {
      HttpOverrides.global = null; // flutter test refuses real requests
      server = await BookServer.instance;
      client = HttpClient();
      dir = Directory.systemTemp.createTempSync('book_server_test');
      book = File('${dir.path}/a.epub')..writeAsStringSync('epub bytes');
      pageUri = Uri.parse(server.page(web: false).toString());
    });

    tearDownAll(() {
      client.close(force: true);
      dir.deleteSync(recursive: true);
    });

    Future<HttpClientResponse> get(Uri uri, {String method = 'GET'}) async {
      final request = await client.openUrl(method, uri);
      final response = await request.close();
      return response;
    }

    Future<int> status(Uri uri, {String method = 'GET'}) async {
      final response = await get(uri, method: method);
      await response.drain<void>();
      return response.statusCode;
    }

    Uri atToken(String rest) {
      final token = pageUri.pathSegments.first;
      return pageUri.replace(path: '/$token/$rest', query: '');
    }

    test('a wrong token gets nothing', () async {
      expect(
        await status(pageUri.replace(path: '/wrong/reader/index.html')),
        404,
      );
    });

    test('a page request with the token is served', () async {
      expect(await status(atToken('reader/index.html')), 200);
    });

    test('a path that climbs out of the reader folder is refused', () async {
      expect(await status(atToken('reader/..%2Fpubspec.yaml')), 404);
      expect(await status(atToken('reader/..%5Cpubspec.yaml')), 404);
    });

    test('only GET is answered', () async {
      expect(await status(atToken('reader/index.html'), method: 'POST'), 404);
    });

    test('a registered book is served until it is unregistered', () async {
      final url = Uri.parse(server.register('t1', book));
      expect(await status(url), 200);
      server.unregister('t1');
      expect(await status(url), 404);
    });

    test(
      'a web picture is fetched by the app, only while registered',
      () async {
        final asked = <String>[];
        final prefix = server.registerPictures('t2', (url) async {
          asked.add(url);
          return Uint8List.fromList([
            0x89,
            0x50,
            0x4E,
            0x47,
            0x0D,
            0x0A,
            0x1A,
            0x0A,
          ]);
        });
        Uri picture(String src) =>
            Uri.parse('$prefix${Uri.encodeQueryComponent(src)}');

        final ok = await get(picture('https://img.test/a.png?x=1&y=2'));
        await ok.drain<void>();
        expect(ok.statusCode, 200);
        expect(ok.headers.contentType?.mimeType, 'image/png');
        expect(asked, ['https://img.test/a.png?x=1&y=2']);

        expect(await status(picture('file:///etc/hosts')), 404);
        expect(asked, hasLength(1));

        server.unregister('t2');
        expect(await status(picture('https://img.test/a.png')), 404);
      },
    );

    test(
      "a font for Chinese books is served once it's on the device",
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/path_provider'),
              (_) async => dir.path,
            );
        expect(await status(atToken('reader/fonts/kai')), 404);
        final font = chineseFonts.singleWhere((f) => f.id == 'kai').file!;
        (await font.file)
          ..createSync(recursive: true)
          ..writeAsStringSync('font');
        final response = await get(atToken('reader/fonts/kai'));
        expect(response.headers.contentType?.mimeType, 'font/ttf');
        expect(await utf8.decodeStream(response), 'font');
      },
    );

    test('the page without ?web may not load images from the web', () async {
      final app = await get(pageUri.replace(query: 'app'));
      await app.drain<void>();
      expect(app.headers.value('content-security-policy'), contains('img-src'));
      final web = await get(pageUri.replace(query: 'app&web'));
      await web.drain<void>();
      expect(web.headers.value('content-security-policy'), isNull);
    });
  });

  group('BookReaderOptions', () {
    test('a value of the wrong type falls back to its default', () {
      final o = BookReaderOptions.fromJson({
        'fontSize': 'big',
        'lineHeight': 'tall',
        'justify': 3,
        'theme': 'sepia',
      });
      final d = BookReaderOptions();
      expect(o.fontSize, d.fontSize);
      expect(o.lineHeight, d.lineHeight);
      expect(o.justify, d.justify);
      expect(o.theme, 'sepia');
    });

    test('corrupt voices and rules do not reset the rest', () {
      final o = BookReaderOptions.fromJson({
        'theme': 'night',
        'voices': {
          'en': 'Ava',
          'zh': {'name': 'Yue', 'locale': 'zh-CN'},
        },
        'speechRules': 'none',
      });
      expect(o.theme, 'night');
      expect(o.voices, {
        'zh': {'name': 'Yue', 'locale': 'zh-CN'},
      });
      expect(o.speechRules, isEmpty);
    });

    test('the one voice kept before goes to its language', () {
      final o = BookReaderOptions.fromJson({
        'voice': '{"name":"Sinji","locale":"zh-HK"}',
      });
      expect(o.voices, {
        'yue': {'name': 'Sinji', 'locale': 'zh-HK'},
      });
      expect(BookReaderOptions.fromJson({'voice': ''}).voices, isEmpty);
    });
  });
}
