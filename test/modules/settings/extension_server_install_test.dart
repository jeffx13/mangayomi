import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/extension_server_release.dart';
import 'package:mangayomi/modules/settings/browse/extension_server/extension_server_release_service.dart';
import 'package:path/path.dart' as path;

void main() {
  late Directory chosen;

  setUp(() => chosen = Directory.systemTemp.createTempSync('ext-server-'));
  tearDown(() => chosen.deleteSync(recursive: true));

  File file(String name) => File(path.join(chosen.path, name));

  test(
    'an update replaces its own folder and leaves the rest of the chosen one',
    () async {
      file('notes.txt').writeAsStringSync('mine');
      file('extension_server/old.jar')
        ..createSync(recursive: true)
        ..writeAsStringSync('old');

      final target = await ExtensionServerReleaseService.replaceInstall(
        chosen,
        (staging) async =>
            File(path.join(staging.path, 'new.jar')).writeAsStringSync('new'),
      );

      expect(target.path, path.join(chosen.path, 'extension_server'));
      expect(file('notes.txt').readAsStringSync(), 'mine');
      expect(file('extension_server/new.jar').existsSync(), isTrue);
      expect(file('extension_server/old.jar').existsSync(), isFalse);
      expect(Directory('${target.path}.new').existsSync(), isFalse);
    },
  );

  test('a failed extraction keeps the old install', () async {
    file('extension_server/old.jar')
      ..createSync(recursive: true)
      ..writeAsStringSync('old');

    await expectLater(
      ExtensionServerReleaseService.replaceInstall(
        chosen,
        (staging) async => throw Exception('bad bundle'),
      ),
      throwsException,
    );

    expect(file('extension_server/old.jar').readAsStringSync(), 'old');
    expect(
      Directory(path.join(chosen.path, 'extension_server.new')).existsSync(),
      isFalse,
    );
  });

  test('a download that breaks off leaves no file in use', () async {
    const release = ExtensionServerRelease(
      version: '1.0.0',
      assetName: 'bundle.zip',
      downloadUrl: 'https://example.org/bundle.zip',
    );
    final server = MockClient.streaming((_, _) async {
      final bytes = StreamController<List<int>>();
      bytes
        ..add([1])
        ..addError(const SocketException('gone'));
      unawaited(bytes.close());
      return http.StreamedResponse(bytes.stream, 200, contentLength: 2);
    });

    await expectLater(
      http.runWithClient(
        () => ExtensionServerReleaseService.downloadBundle(
          release: release,
          destinationZip: file('bundle.zip'),
          onProgress: (_, _) {},
        ),
        () => server,
      ),
      throwsA(isA<SocketException>()),
    );

    // Windows refuses to delete a file still open.
    expect(chosen.listSync(), isEmpty);
  });
}
