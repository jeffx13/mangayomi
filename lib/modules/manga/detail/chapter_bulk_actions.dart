import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';

/// Chooses one uniform state for the bulk read/unread action.
///
/// If every selected chapter is read, the action marks all of them unread.
/// Otherwise it marks all selected chapters read.
bool bulkChapterTargetReadState(Iterable<Chapter> chapters) {
  final selected = chapters.toList(growable: false);
  return selected.isEmpty ||
      !selected.every((chapter) => chapter.isRead == true);
}

/// The highest-numbered read main episode, the one to report to a tracker,
/// since trackers only move forward.
Chapter? highestReadEpisode(String mangaTitle, Iterable<Chapter> chapters) {
  final recognition = ChapterRecognition();
  Chapter? highest;
  var highestNum = -1;
  for (final chapter in chapters) {
    if (!(chapter.isRead ?? false) || (chapter.isExtra ?? false)) continue;
    final num = recognition.episodeNumberOf(mangaTitle, chapter);
    if (num > highestNum) {
      highestNum = num;
      highest = chapter;
    }
  }
  return highest;
}
