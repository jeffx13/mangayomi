import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';

/// Whether [saved], a chapter's saved position, is past its start: in a
/// finished chapter, a re-read in progress.
bool isPastStart(ItemType kind, String? saved) {
  final value = double.tryParse(saved ?? '') ?? 0;
  return switch (kind) {
    ItemType.manga => value > 1,
    // Milliseconds; its first second is the start.
    ItemType.anime => value >= 1000,
    // A fraction of the chapter, where 1 is the start over.
    ItemType.novel => value > 0 && value < 1,
  };
}

/// Whether [chapter] was read or watched and not taken up again.
bool isFinished(ItemType kind, Chapter chapter) =>
    (chapter.isRead ?? false) && !isPastStart(kind, chapter.lastPageRead);

/// Whether showing page [pageIndex] (from 0) completes a chapter of
/// [pageLength] pages: only its last page does.
bool reachedChapterEnd(int pageIndex, int pageLength) =>
    pageLength > 0 && pageIndex >= pageLength - 1;

/// The page (from 0) a chapter opens on, from its saved position counted
/// from 1. A finished chapter saves 1, so it opens at its start.
int resumePageIndex(String? lastPageRead) =>
    ((int.tryParse(lastPageRead ?? '') ?? 1) - 1).clamp(0, 1 << 30);
