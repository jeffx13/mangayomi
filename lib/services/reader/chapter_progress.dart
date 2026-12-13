/// Whether showing page [pageIndex] (from 0) completes a chapter of
/// [pageLength] pages: only its last page does.
bool reachedChapterEnd(int pageIndex, int pageLength) =>
    pageLength > 0 && pageIndex >= pageLength - 1;

/// The page (from 0) a chapter opens on, from its saved position counted
/// from 1. A finished chapter saves 1, so it opens at its start.
int resumePageIndex(String? lastPageRead) =>
    ((int.tryParse(lastPageRead ?? '') ?? 1) - 1).clamp(0, 1 << 30);
