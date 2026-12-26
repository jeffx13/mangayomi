import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/save_download.dart';

void main() {
  late Directory folder;
  setUp(() async => folder = await Directory.systemTemp.createTemp('save'));
  tearDown(() => folder.delete(recursive: true));

  test('is in place only once it is whole', () async {
    final file = File('${folder.path}/app.apk');
    await expectLater(
      saveDownload(Stream.value([1, 2]), file, expected: 3),
      throwsA(isA<HttpException>()),
    );
    expect(folder.listSync(), isEmpty);

    final seen = <int>[];
    await saveDownload(
      Stream.fromIterable([
        [1, 2],
        [3],
      ]),
      file,
      expected: 3,
      onReceived: seen.add,
    );
    expect(file.readAsBytesSync(), [1, 2, 3]);
    expect(seen, [2, 3]);
    expect(folder.listSync(), hasLength(1));
  });
}
