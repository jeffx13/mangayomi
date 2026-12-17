import 'package:collection/collection.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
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

/// Marks [chapters] [read], to open at the start next, and returns what takes
/// it back. [toTrackers] is given the highest chapter read of each title, and
/// returns what keeps them from being told.
Future<void> Function() markChapters(
  Iterable<Chapter> chapters, {
  required bool read,
  required void Function() Function(List<Chapter> highest) toTrackers,
}) {
  final before = {
    for (final c in chapters) c.id!: (c.isRead, c.lastPageRead, c.position),
  };
  final byTitle = groupBy(chapters, (c) => c.mangaId!);
  final mangas = mangaRepository
      .getAllByIds(byTitle.keys.toList())
      .nonNulls
      .toList();
  final now = DateTime.now().millisecondsSinceEpoch;
  final highest = <Chapter>[];
  for (final manga in mangas) {
    final ofTitle = byTitle[manga.id]!;
    for (final c in ofTitle) {
      c
        ..isRead = read
        ..lastPageRead = '1'
        ..position = null
        ..updatedAt = now
        ..manga.value = manga;
    }
    highest.addAll([?highestReadEpisode(manga.name ?? '', ofTitle)]);
  }
  chapterRepository.writeTransaction(() {
    chapterRepository.putAllSync([
      for (final manga in mangas) ...byTitle[manga.id]!,
    ]);
    mangaRepository.putAllSync(mangas);
  });
  final keepFromTrackers = toTrackers(highest);
  return () {
    keepFromTrackers();
    return chapterRepository.writeTransaction(() {
      final stored = chapterRepository
          .getAllByIds(before.keys.toList())
          .nonNulls
          .toList();
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final c in stored) {
        final (isRead, lastPageRead, position) = before[c.id]!;
        c
          ..isRead = isRead
          // Never back to no mark at all: a sync would take that for a chapter
          // only listed here, and keep it read.
          ..lastPageRead = (lastPageRead ?? '').isEmpty ? '1' : lastPageRead
          ..position = position
          ..updatedAt = now;
      }
      chapterRepository.putAllSync(stored);
      mangaRepository.putAllSync(
        mangaRepository.getAllByIds(byTitle.keys.toList()).nonNulls.toList(),
      );
    });
  };
}
