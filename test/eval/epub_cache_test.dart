import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/eval/javascript/epub_cache.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('epub_cache_'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('a failed download is not cached', () async {
    var status = 404;
    final client = MockClient(
      (_) async => http.Response('<html>nope</html>', status),
    );

    await expectLater(
      fetchEpubBytes(client, dir, 'https://x.test/a.epub', null),
      throwsA(isA<HttpException>()),
    );
    expect(dir.listSync(), isEmpty);

    status = 200;
    final bytes = await fetchEpubBytes(
      client,
      dir,
      'https://x.test/a.epub',
      null,
    );
    expect(bytes, '<html>nope</html>'.codeUnits);
  });

  test('a download is kept once, inside the folder', () async {
    var calls = 0;
    final client = MockClient((_) async {
      calls++;
      return http.Response('epub', 200);
    });
    const url = 'https://x.test/../../library/Book.epub';

    await fetchEpubBytes(client, dir, url, null);
    await fetchEpubBytes(client, dir, url, null);

    expect(calls, 1);
    final files = dir.listSync(recursive: true).whereType<File>().toList();
    expect(files, hasLength(1));
    expect(files.single.parent.path, dir.path);
  });
}
