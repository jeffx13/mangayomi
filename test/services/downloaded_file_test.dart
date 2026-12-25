import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/services/downloaded_file.dart';

void main() {
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('downloaded_file');
    TestWidgetsFlutterBinding.ensureInitialized();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => dir.path,
        );
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<void> download(DownloadedFile file, List<int> body) =>
      http.runWithClient(
        file.download,
        () => MockClient((r) async => http.Response.bytes(body, 200)),
      );

  test('a download cut short leaves the copy there was', () async {
    final file = DownloadedFile('fonts/a.otf', 'https://example.com/a.otf', 4);
    await download(file, [1, 2, 3, 4]);
    expect(await file.size(), 4);
    await expectLater(download(file, [9, 9]), throwsFormatException);
    expect((await file.file).readAsBytesSync(), [1, 2, 3, 4]);
    expect(dir.listSync(recursive: true).whereType<File>(), hasLength(1));
    expect((file.progress.value, file.changed.value), (null, 1));
    await file.delete();
    expect(await file.size(), isNull);
  });

  test('a packed one is unpacked', () async {
    final file = DownloadedFile('a.txt', 'https://example.com/a.txt.gz', 5);
    await download(file, gzip.encode(utf8.encode('whole')));
    expect((await file.file).readAsStringSync(), 'whole');
  });
}
