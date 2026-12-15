import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/web_chapter_files.dart';
import 'package:mangayomi/services/web_chapter_html.dart';

final _png = Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 0, //
]);

void main() {
  group('resolveImageSources', () {
    final page = chapterPageUrl('https://site.test', '/novel/1/ch-2');

    test('makes relative and protocol-relative addresses absolute', () async {
      final html = await resolveImageSources(
        '<p><img src="/uploads/1.jpg"><img src="2.jpg">'
        '<img src="//cdn.test/3.jpg"></p>',
        page,
      );
      expect(html, contains('src="https://site.test/uploads/1.jpg"'));
      expect(html, contains('src="https://site.test/novel/1/2.jpg"'));
      expect(html, contains('src="https://cdn.test/3.jpg"'));
    });

    test('leaves absolute and inline pictures and pictureless text', () async {
      const kept =
          '<img src="https://a.test/x.png"><img src="data:image/png;base64,AA==">';
      expect(await resolveImageSources(kept, page), kept);
      expect(await resolveImageSources('<p>text</p>', page), '<p>text</p>');
    });
  });

  group('cleanWebChapter', () {
    test(
      "uses the source's own cleaner, whose JSON answer is decoded",
      () async {
        final cleaned = await cleanWebChapter(
          '<p>a</p><div class="ad">buy</div>',
          (html) async =>
              jsonEncode(html.replaceAll(RegExp('<div.*?</div>'), '')),
        );
        expect(cleaned, '<p>a</p>');
      },
    );

    test('keeps the text when the cleaner fails or leaves nothing', () async {
      final errors = <Object>[];
      expect(
        await cleanWebChapter(
          '<p>a</p>',
          (_) async => throw 'boom',
          onError: errors.add,
        ),
        '<p>a</p>',
      );
      expect(errors, ['boom']);
      expect(
        await cleanWebChapter(
          '<p>a</p>',
          (_) async => ' ',
          onError: errors.add,
        ),
        '<p>a</p>',
      );
      await cleanWebChapter(
        '<p>a</p>',
        (_) async => throw Exception('cleanHtmlContent not implemented'),
        onError: errors.add,
      );
      expect(errors, hasLength(1));
    });
  });

  group('downloaded chapter pictures', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('chapter_files'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('are kept beside the text and inlined when it is read', () async {
      final saved = await keepChapterImages(
        '<p><img src="https://img.test/a.png"></p>',
        dir,
        (url) async => url.host == 'img.test' ? _png : null,
      );
      expect(saved, contains('src="image_1.png"'));
      expect(File('${dir.path}/image_1.png').existsSync(), isTrue);

      File('${dir.path}/c.html').writeAsStringSync(jsonEncode(saved));
      final read = await readDownloadedChapter(dir);
      expect(read, contains('src="data:image/png;base64,'));
      final out = Directory.systemTemp.createTempSync('chapter_out');
      addTearDown(() => out.deleteSync(recursive: true));
      final page = await exportDownloadedChapter(dir, out);
      final sent = page!.readAsStringSync();
      expect(sent, startsWith('<!DOCTYPE html>'));
      expect(sent, contains('<img src="data:image/png;base64,'));
    });

    test('that cannot be fetched stay links', () async {
      const html = '<img src="https://img.test/gone.png">';
      expect(await keepChapterImages(html, dir, (_) async => null), html);
    });

    /// Its waits between two attempts are over at once.
    Future<Uint8List?> Function(Uri) fetcher(
      Future<http.Response> Function(Uri) get, {
      required bool offline,
    }) {
      final fetch = pictureFetcher(get, offline: () async => offline);
      return (url) => runZoned(
        () => fetch(url),
        zoneSpecification: ZoneSpecification(
          createTimer: (self, parent, zone, _, f) =>
              parent.createTimer(zone, Duration.zero, f),
        ),
      );
    }

    test('are asked for again, until one was asked for in vain', () async {
      final asked = <String>[];
      final fetch = fetcher((url) async {
        asked.add(url.path);
        if (url.path == '/a' && asked.length < 3) throw 'timed out';
        return switch (url.path) {
          '/a' => http.Response.bytes(_png, 200),
          '/gone' => http.Response('', 404),
          _ => http.Response('', 500),
        };
      }, offline: false);
      expect(await fetch(Uri.parse('https://img.test/a')), _png);
      expect(asked, ['/a', '/a', '/a']);
      expect(await fetch(Uri.parse('https://img.test/gone')), isNull);
      expect(asked, hasLength(4));
      expect(await fetch(Uri.parse('https://img.test/down')), isNull);
      expect(asked, hasLength(7));
      expect(await fetch(Uri.parse('https://img.test/down')), isNull);
      expect(asked, hasLength(8));
    });

    test('are left for later without a connection', () async {
      final fetch = fetcher(
        (_) async => throw const SocketException('offline'),
        offline: true,
      );
      await expectLater(
        fetch(Uri.parse('https://img.test/a')),
        throwsA(isA<SocketException>()),
      );
    });
  });
}
