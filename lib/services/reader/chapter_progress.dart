/// Whether showing page [pageIndex] (from 0) completes a chapter of
/// [pageLength] pages: only its last page does.
bool reachedChapterEnd(int pageIndex, int pageLength) =>
    pageLength > 0 && pageIndex >= pageLength - 1;
