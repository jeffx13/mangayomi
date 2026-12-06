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

/// The read main episode with the highest number, the one to tell a tracker
/// of, since a tracker only moves forward.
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
