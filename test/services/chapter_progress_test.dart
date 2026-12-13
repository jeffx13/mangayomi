import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/reader/chapter_progress.dart';

void main() {
  test('a chapter ends on its last page, however short it is', () {
    expect(reachedChapterEnd(0, 1), isTrue);
    expect(reachedChapterEnd(0, 2), isFalse);
    expect(reachedChapterEnd(1, 2), isTrue);
    expect(reachedChapterEnd(0, 3), isFalse);
    expect(reachedChapterEnd(1, 3), isFalse);
    expect(reachedChapterEnd(28, 30), isFalse);
    expect(reachedChapterEnd(29, 30), isTrue);
  });

  test('a chapter with no pages is never finished', () {
    expect(reachedChapterEnd(0, 0), isFalse);
  });

  test('a chapter opens on its saved page, a finished one at its start', () {
    expect(resumePageIndex('7'), 6);
    expect(resumePageIndex('1'), 0);
    expect(resumePageIndex(''), 0);
    expect(resumePageIndex(null), 0);
    expect(resumePageIndex('0'), 0);
    expect(resumePageIndex('-4'), 0);
  });
}
