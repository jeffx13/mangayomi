import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/services/download_manager/subtitle_download.dart';

void main() {
  test('names are safe, keep the extension and stay apart', () {
    expect(
      subtitleFileNames([
        Track(label: 'English / CC', file: 'https://a.test/en.vtt?x=1'),
        Track(label: 'English', file: 'https://a.test/en'),
        Track(label: 'english', file: 'https://a.test/en2'),
        Track(label: 'Spanish: LatAm', file: 'WEBVTT\n\n'),
        Track(label: '', file: 'https://a.test/x.ass'),
      ]),
      [
        'English _ CC.vtt',
        'English.srt',
        'english 2.srt',
        'Spanish_ LatAm.srt',
        'subtitle.ass',
      ],
    );
  });

  test(
    'a failing track does not stop the others and no folder is nested',
    () async {
      final dir = await Directory.systemTemp.createTemp('subs');
      addTearDown(() => dir.delete(recursive: true));
      final logs = <String>[];
      final all = await downloadSubtitles(
        [Track(label: 'a/b', file: 'bad'), Track(label: 'good', file: 'ok')],
        dir.path,
        (file) async {
          if (file == 'bad') throw StateError('offline');
          return [1, 2, 3];
        },
        logs.add,
      );
      expect(dir.listSync().map((e) => e.uri.pathSegments.last), ['good.srt']);
      expect(logs, hasLength(2));
      // What the download then says it lacks.
      expect(all, isFalse);
    },
  );
}
