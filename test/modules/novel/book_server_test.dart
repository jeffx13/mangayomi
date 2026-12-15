// The loopback server decides who on the device can read the open book, so
// its access rules are checked against a real server, with the reader's
// pure helpers beside them.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/novel/book_reader/book_reader_options.dart';
import 'package:mangayomi/modules/novel/book_reader/book_server.dart';
import 'package:mangayomi/modules/novel/book_reader/book_speech.dart';
import 'package:mangayomi/modules/novel/tts/novel_tts_service.dart';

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

  test('speakableHtml keeps the text after XHTML\'s self-closed tags', () {
    // A publisher's chapter: an anchor and page numbers written <x/>.
    final html = speakableHtml(
      '<html xmlns="http://www.w3.org/1999/xhtml"><head><title/></head><body>'
      '<a id="d1"/><span epub:type="pagebreak" id="p9" title="9"/>'
      '<p>One.<br/></p><p>Two<span epub:type="pagebreak" title="10"/> on.</p>'
      '</body></html>',
    );
    expect(NovelTtsService.instance.extractParagraphs(html), [
      'One.',
      'Two on.',
    ]);
  });

  test('guessLanguage tells Chinese from the rest', () {
    expect(guessLanguage('朱元璋出生在濠州钟离的一个农民家庭，原名朱重八。Zhu'), 'zh');
    expect(guessLanguage('It was a bright cold day in April.'), 'en');
    expect(guessLanguage(''), 'en');
  });

  test('firstReadable passes over sections with no text', () async {
    final sections = [
      '<body><img src="cover.jpg"/></body>',
      '<body><div><img src="title.png"/></div></body>',
      null,
      '<body><p>Chapter one.</p></body>',
    ];
    int? next(int i) => i + 1 < sections.length ? i + 1 : null;
    Future<String?> htmlOf(int i) async => sections[i];

    final found = await firstReadable(0, next, htmlOf);
    expect(found?.$1, 3);
    expect(found?.$3, ['Chapter one.']);
    expect(await firstReadable(0, (i) => i < 1 ? i + 1 : null, htmlOf), isNull);
  });
}
