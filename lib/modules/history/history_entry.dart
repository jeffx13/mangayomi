import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history_filters.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/services/reader/chapter_progress.dart';
import 'package:mangayomi/utils/duration_text.dart';

/// How far one got in [chapter], or null when it was only opened.
String? historyProgress(ItemType kind, Chapter chapter, AppLocalizations l10n) {
  if (isFinished(kind, chapter)) {
    return kind == ItemType.anime ? l10n.watched_count : l10n.read_count;
  }
  final saved = chapter.lastPageRead;
  if (!isPastStart(kind, saved)) return null;
  final value = double.parse(saved!);
  switch (kind) {
    case ItemType.manga:
      final page = value.round();
      final total = chapter.pageCount;
      return total != null && page <= total
          ? l10n.page_of(page, total)
          : l10n.page('$page');
    case ItemType.anime:
      final at = Duration(milliseconds: value.round());
      final all = int.tryParse(chapter.duration ?? '') ?? 0;
      return all > at.inMilliseconds
          ? l10n.audio_time_left(
              listeningTime(l10n, Duration(milliseconds: all) - at),
            )
          : l10n.episode_progress(clockTime(at));
    case ItemType.novel:
      final percent = (value * 100).round();
      return percent > 0 ? '$percent%' : null;
  }
}

String historyLine(
  Manga manga,
  Chapter chapter,
  Chapter? next,
  AppLocalizations l10n,
) {
  final kind = manga.itemType;
  final name = nameOfChapter(chapter, manga, l10n);
  if (isFinished(kind, chapter)) {
    if (next != null && next.id != chapter.id) {
      return l10n.history_line_next(name, nameOfChapter(next, manga, l10n));
    }
    return kind == ItemType.anime
        ? l10n.history_line_watched(name)
        : l10n.history_line_read(name);
  }
  final progress = historyProgress(kind, chapter, l10n);
  if (progress == null) return name;
  if (kind == ItemType.manga) {
    final page = double.parse(chapter.lastPageRead!).round();
    final total = chapter.pageCount;
    return total != null && page <= total
        ? l10n.history_line_page_of(name, page, total)
        : l10n.history_line_page(name, page);
  }
  return l10n.history_line(name, progress);
}

extension HistoryFiltering on HistoryFilters {
  bool keeps(Manga manga, Chapter chapter) {
    bool wanted(int filter, bool value) =>
        filter == 0 || (filter == 1) == value;
    return wanted(unfinished, !isFinished(manga.itemType, chapter)) &&
        wanted(inLibrary, manga.favorite ?? false) &&
        (sources.isEmpty || sources.contains(manga.source));
  }
}
