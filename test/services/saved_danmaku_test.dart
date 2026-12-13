import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/get_video_list.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('danmaku'));
  tearDown(() => dir.deleteSync(recursive: true));

  void write(String name, String content) =>
      File(p.join(dir.path, danmakuFileName(name))).writeAsStringSync(content);

  test('a saved file reads back as the comments it holds', () async {
    write(
      'Episode 1',
      '[{"time":12,"text":"hi"},{"time":3.5,"text":"yo","mode":5}]',
    );
    final comments = await readSavedDanmaku(dir, 'Episode 1');
    expect(comments!.map((c) => (c.time, c.text, c.mode)), [
      (12.0, 'hi', 1),
      (3.5, 'yo', 5),
    ]);
  });

  test(
    'no file is null, so the next directory or the source is asked',
    () async {
      expect(await readSavedDanmaku(dir, 'Episode 1'), isNull);
      write('Episode 2', '[]');
      expect(await readSavedDanmaku(dir, 'Episode 1'), isNull);
      expect(await readSavedDanmaku(dir, 'Episode 2'), isEmpty);
    },
  );

  test(
    'a corrupt file throws, which loadDanmaku turns into no comments',
    () async {
      write('Episode 1', '{"not":"a list"');
      await expectLater(
        readSavedDanmaku(dir, 'Episode 1'),
        throwsFormatException,
      );
      write('Episode 1', '{"time":1}');
      await expectLater(
        readSavedDanmaku(dir, 'Episode 1'),
        throwsA(isA<TypeError>()),
      );
    },
  );
}
