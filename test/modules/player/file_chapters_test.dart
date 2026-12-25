import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/cast/casting.dart';
import 'package:mangayomi/modules/player/utils/file_chapters.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';

import '../../support/test_app.dart';

void main() {
  // As mpv reads back a file's chapter-list.
  final marks = parseChapterList(
    '[{"title":"Leaving","time":0.000000},{"title":"","time":75.000000},'
    '{"title":"Far Shore","time":330.500000}]',
  );
  Duration at(int seconds) => Duration(seconds: seconds);

  test('reads mpv\'s chapter list', () {
    expect(marks, const [('Leaving', 0), ('', 75000), ('Far Shore', 330500)]);
    expect(parseChapterList(''), isEmpty);
    expect(parseChapterList('[]'), isEmpty);
    expect(parseChapterList('no'), isEmpty);
  });

  test(
    'Previous starts the chapter again, or the one before near its start',
    () {
      Duration? step(int seconds, {required bool next}) =>
          chapterStep(marks, at(seconds), next: next);

      expect(step(10, next: true), at(75));
      expect(step(100, next: true), const Duration(milliseconds: 330500));
      expect(step(400, next: true), isNull, reason: 'the next episode');
      expect(step(100, next: false), at(75));
      expect(step(76, next: false), at(0));
      expect(step(2, next: false), isNull, reason: 'the episode before');
      expect(chapterStep(const [], at(5), next: true), isNull);
    },
  );

  test('a chapter runs to the next, the last to the end', () {
    // The first also has what comes before its mark.
    expect(chapterSpan(marks, 0, at(600)), (at(0), at(75)));
    expect(chapterSpan(marks, 2, at(600)), (
      const Duration(milliseconds: 330500),
      at(600),
    ));
  });

  testWidgets('on a TV the chapters go by the TV\'s place, and their ends are '
      'told', (tester) async {
    await tester.pumpWidget(testApp(const SizedBox()));
    final tv = _Tv();
    var ranOut = 0;
    final steps = ChapterSteps(
      marks: ValueNotifier(marks),
      current: ValueNotifier(0),
      soundOnly: () => true,
      player: _Player(),
      remote: () => tv,
      onRanOut: () => ranOut++,
    );
    tv.position = at(100);
    expect(steps.go(next: true), isTrue);
    expect(tv.sought, const Duration(milliseconds: 330500));

    steps.follow(at(74));
    expect(ranOut, 0);
    steps.follow(at(76));
    expect(ranOut, 1);
  });

  test('only playing into a chapter counts, not a jump there', () {
    expect(ranIntoNextChapter(marks, at(74), at(75)), isTrue);
    expect(ranIntoNextChapter(marks, at(10), at(100)), isFalse);
    expect(ranIntoNextChapter(marks, at(76), at(74)), isFalse);
    expect(ranIntoNextChapter(marks, at(20), at(21)), isFalse);
  });
}

class _Player extends Fake implements Player {}

class _Tv extends Fake implements RemotePlayback {
  @override
  Duration position = Duration.zero;
  Duration? sought;

  @override
  void seek(Duration to) => sought = to;
}
