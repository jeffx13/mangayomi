import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/history_filters.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/history/history_entry.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';

const historyPageSize = 100;

typedef HistoryLine = ({History history, Chapter chapter, Manga manga});

typedef HistoryFeed = ({
  List<HistoryLine> lines,
  bool more,

  /// Whether there is a line at all, filtered ones counted.
  bool any,
});

/// Read by pages, so that a long history opens as fast as a short one.
HistoryFeed readHistory(
  ItemType kind, {
  String search = '',
  HistoryFilters filters = const HistoryFilters(),
  int count = historyPageSize,
  Set<int> without = const {},
}) {
  final lines = <HistoryLine>[];
  var any = false;
  var offset = 0;
  var size = historyPageSize;
  while (true) {
    final rows = historyRepository.page(
      kind,
      search: search,
      offset: offset,
      limit: size,
    );
    offset += rows.length;
    // One read each for the whole page, not one a row.
    final chapters = {
      for (final c in chapterRepository.getAllByIds([
        for (final e in rows) ?e.chapterId,
      ]).nonNulls)
        c.id!: c,
    };
    final mangas = {
      for (final m in mangaRepository.getAllByIds([
        for (final c in chapters.values) ?c.mangaId,
      ]).nonNulls)
        m.id!: m,
    };
    for (final row in rows) {
      // A chapter or a title that is gone leaves nothing to show.
      final chapter = chapters[row.chapterId];
      final manga = mangas[chapter?.mangaId];
      if (chapter == null || manga == null || manga.itemType != kind) continue;
      any = true;
      if (without.contains(row.id) || !filters.keeps(manga, chapter)) continue;
      // One past what was asked for tells that there is more.
      if (lines.length == count) return (lines: lines, more: true, any: true);
      lines.add((history: row, chapter: chapter, manga: manga));
    }
    if (rows.length < size) return (lines: lines, more: false, any: any);
    // Each page is a query over the whole history, so they grow.
    size *= 2;
  }
}

Set<String> historySources(ItemType kind) => {
  for (final manga
      in mangaRepository
          .getAllByIds(historyRepository.mangaIdsByItemType(kind).toList())
          .nonNulls)
    if (manga.source?.isNotEmpty ?? false) manga.source!,
};
