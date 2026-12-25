import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/novel_reader/novel_reader_controller_provider.dart';
import 'package:mangayomi/modules/reader_common/reader_chapter_navigation.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:material_ui/material_ui.dart';

/// An EPUB reads straight on: pulling past a section's end opens the next,
/// without animation or a page between. A web novel keeps the page.
class NovelStraightOn {
  NovelStraightOn(this._context, this._readerController, this._chapter);

  final BuildContext _context;
  final NovelReaderController _readerController;
  final Chapter _chapter;

  /// Where this section opens when reached from the one before or after: 0
  /// at its start, 1 at its end; null where it was left.
  final double? openAt = ReaderChapterNavigation.consumeOpenAt();

  bool get _reads => (_chapter.archivePath ?? '').isNotEmpty;

  /// Whether to continue straight into the next section, with no page after
  /// this one; read once, from the first build on.
  late final bool atEnd = _reads && _readerController.hasNextChapter;

  bool _turning = false;
  double _pulled = 0;

  /// How far to pull past an edge before switching sections.
  static const _pull = 72.0;

  /// Switches sections when [notification], from the section's page or
  /// scroll view, pulls past its first or last page.
  void pull(ScrollNotification notification) {
    if (!_reads || _turning || notification.depth != 0) return;
    if (notification is ScrollStartNotification) _pulled = 0;
    final m = notification.metrics;
    final double past;
    if (notification is OverscrollNotification &&
        notification.dragDetails != null) {
      // Clamping physics: the pull is reported, not shown.
      past = _pulled += notification.overscroll;
    } else if (notification is ScrollUpdateNotification &&
        notification.dragDetails != null) {
      // Bouncing physics: the view scrolls past its edge.
      past = m.pixels > m.maxScrollExtent
          ? m.pixels - m.maxScrollExtent
          : m.pixels < m.minScrollExtent
          ? m.pixels - m.minScrollExtent
          : 0;
    } else {
      return;
    }
    if (past.abs() < _pull) return;
    open(past > 0);
  }

  bool open(bool next) {
    if (!_reads || _turning) return false;
    if (next ? !atEnd : !_readerController.hasPreviousChapter) return false;
    final target = next
        ? _readerController.getNextChapter()
        : _readerController.getPrevChapter();
    _turning = true;
    ReaderChapterNavigation.markNavigatingToChapter();
    ReaderChapterNavigation.openInstantly(at: next ? 0 : 1);
    pushReplacementMangaReaderView(context: _context, chapter: target);
    return true;
  }
}
