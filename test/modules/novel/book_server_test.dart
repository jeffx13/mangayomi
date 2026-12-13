// The loopback server decides who on the device can read the open book, so
// its access rules are checked against a real server, with the reader's
// pure helpers beside them.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/book_server.dart';
import 'package:mangayomi/modules/novel/book_reader/book_speech.dart';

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
  });

  group('paragraphOf', () {
    final lines = ['Intro', '"Yes."', 'He left.', '"Yes."', 'The end.'];

    test('finds the paragraph that starts like the text', () {
      expect(paragraphOf(lines, 'He  left.'), 2);
      expect(paragraphOf(lines, 'nothing like it'), 0);
    });

    test('a repeated line is found at its own place', () {
      expect(paragraphOf(lines, '"Yes."'), 1);
      expect(paragraphOf(lines, '"Yes."', before: 1), 3);
      expect(paragraphOf(lines, '"Yes."', before: 9), 3);
    });
  });

  test('speakableHtml drops note markers and page numbers', () {
    final out = speakableHtml(
      '<p>Text<a epub:type="noteref" href="#n">1</a><sup><a href="#m">2</a>'
      '</sup><span role="doc-pagebreak">9</span> more</p>',
    );
    expect(out, contains('Text'));
    expect(out, contains('more'));
    expect(out, isNot(contains('noteref')));
    expect(out, isNot(contains('<sup')));
    expect(out, isNot(contains('doc-pagebreak')));
  });
}
