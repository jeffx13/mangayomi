import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/history/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/modules/library/widgets/library_entry_utils.dart';
import 'package:mangayomi/modules/manga/detail/widgets/read_action.dart';
import 'package:mangayomi/modules/widgets/text_lines_height.dart';
import 'package:mangayomi/providers/downloaded_only_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:shiori/shiori.dart';

/// Whether libraries open on the "Continue" row.
class ContinueShelfState extends Notifier<bool> {
  @override
  bool build() => settingsRepository.current.showContinueShelf ?? true;

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.showContinueShelf = value);
  }
}

final continueShelfProvider = NotifierProvider<ContinueShelfState, bool>(
  ContinueShelfState.new,
);

/// A series to pick up again: where the reader stopped, and how far through
/// the series that is.
class ContinueEntry {
  const ContinueEntry({
    required this.manga,
    required this.chapter,
    required this.progress,
  });

  final Manga manga;
  final Chapter chapter;

  /// Read chapters over all chapters, 0 to 1.
  final double progress;
}

/// The series to offer under "Continue": the most recently read first, each
/// once, only those still in the library, at most [limit]. Each opens at
/// the chapter [pickUp] gives for the last one read; a series with nothing
/// left to read there is left out.
///
/// [chapterById] and [mangaById] are resolved in one batch by the caller,
/// so building the shelf costs two reads rather than two per row,
/// [progressOf] gives the part of a series read, 0 to 1, and [opens] leaves
/// out the chapters it refuses.
List<ContinueEntry> continueEntries(
  List<History> history, {
  required Map<int, Chapter> chapterById,
  required Map<int, Manga> mangaById,
  Chapter Function(Manga manga, Chapter last)? pickUp,
  double Function(Manga manga)? progressOf,
  bool Function(Manga manga, Chapter chapter)? opens,
  int limit = 12,
}) {
  int when(History h) => int.tryParse(h.date ?? '') ?? 0;
  final sorted = [...history]..sort((a, b) => when(b).compareTo(when(a)));
  final seen = <int>{};
  final out = <ContinueEntry>[];
  for (final h in sorted) {
    final last = chapterById[h.chapterId];
    final manga = mangaById[last?.mangaId ?? h.mangaId];
    if (last == null || manga == null || manga.id == null) continue;
    if (!(manga.favorite ?? false) || !seen.add(manga.id!)) continue;
    final chapter = pickUp?.call(manga, last) ?? last;
    if (chapter.isRead ?? false) continue;
    if (!(opens?.call(manga, chapter) ?? true)) continue;
    out.add(
      ContinueEntry(
        manga: manga,
        chapter: chapter,
        progress: progressOf?.call(manga) ?? 0,
      ),
    );
    if (out.length == limit) break;
  }
  return out;
}

/// [continueEntries] over the newest history rows first, resolving chapters
/// and series a batch at a time until [limit] entries are found, so a long
/// history is not read in full to fill a shelf of twelve.
List<ContinueEntry> continueEntriesInBatches(
  List<History> history, {
  required Map<int, Chapter> Function(List<int> ids) chaptersByIds,
  required Map<int, Manga> Function(List<int> ids) mangaByIds,
  Chapter Function(Manga manga, Chapter last)? pickUp,
  double Function(Manga manga)? progressOf,
  bool Function(Manga manga, Chapter chapter)? opens,
  int limit = 12,
  int batch = 24,
}) {
  int when(History h) => int.tryParse(h.date ?? '') ?? 0;
  final sorted = [...history]..sort((a, b) => when(b).compareTo(when(a)));
  var count = batch;
  while (true) {
    final rows = sorted.take(count).toList();
    final chapterById = chaptersByIds(
      rows.map((h) => h.chapterId).nonNulls.toList(),
    );
    final mangaById = mangaByIds(
      {
        ...chapterById.values.map((c) => c.mangaId).nonNulls,
        ...rows.map((h) => h.mangaId).nonNulls,
      }.toList(),
    );
    final out = continueEntries(
      rows,
      chapterById: chapterById,
      mangaById: mangaById,
      pickUp: pickUp,
      progressOf: progressOf,
      opens: opens,
      limit: limit,
    );
    if (out.length >= limit || count >= sorted.length) return out;
    count *= 2;
  }
}

/// "Continue" at the top of a library: the series in progress for this
/// media, one tap from the reader. Renders nothing when there is none.
class ContinueShelf extends ConsumerStatefulWidget {
  const ContinueShelf({super.key, required this.itemType});

  final ItemType itemType;

  @override
  ConsumerState<ContinueShelf> createState() => _ContinueShelfState();
}

class _ContinueShelfState extends ConsumerState<ContinueShelf> {
  static const double _coverWidth = 96;

  /// What follows a finished chapter, by title. Finding it loads every chapter
  /// of the title, and the library rebuilds on each tap of a selection.
  final _next = <int, (Object, Chapter)>{};

  Chapter _pickUp(Manga manga, Chapter last) {
    if (!(last.isRead ?? false)) return last;
    final total = chapterRepository.countByMangaId(manga.id);
    final read = chapterRepository.countReadByMangaId(manga.id);
    if (read == total) return last;
    final asOf = (last.id, total, read, settingsRepository.current.updatedAt);
    if (_next[manga.id] case (final known, final next) when known == asOf) {
      return next;
    }
    final next = pickUpAfter(manga, last);
    _next[manga.id!] = (asOf, next);
    return next;
  }

  static double _progress(Manga manga) {
    if (isBookTitle(manga)) return (bookPercentRead(manga.chapters) ?? 0) / 100;
    final total = chapterRepository.countByMangaId(manga.id);
    return total == 0
        ? 0
        : chapterRepository.countReadByMangaId(manga.id) / total;
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(continueShelfProvider)) return const SizedBox.shrink();
    final history = ref.watch(
      getAllHistoryStreamProvider(itemType: widget.itemType),
    );
    // Null unless only what is downloaded is shown.
    final onDevice = ref.watch(downloadedOnlyStateProvider)
        ? ref.watch(downloadedChapterIdsProvider).value ?? const <int>{}
        : null;
    final entries = history.whenOrNull(
      data: (rows) => continueEntriesInBatches(
        rows,
        chaptersByIds: (ids) => {
          for (final c in chapterRepository.getAllByIds(ids).nonNulls) c.id!: c,
        },
        mangaByIds: (ids) => {
          for (final m in mangaRepository.getAllByIds(ids).nonNulls) m.id!: m,
        },
        pickUp: _pickUp,
        progressOf: _progress,
        opens: (manga, chapter) =>
            onDevice == null ||
            (manga.isLocalArchive ?? false) ||
            onDevice.contains(chapter.id),
      ),
    );
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();

    final tokens = context.shiori;
    final text = tokens.text;
    // A cover, then two lines of title and one of chapter under it.
    final tileHeight =
        _coverWidth / coverAspect +
        ShioriSpace.s4 +
        textLinesHeight(context, text.card, 2) +
        textLinesHeight(context, text.meta, 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShioriSectionHeader(
          title: context.l10n.continue_reading,
          overline: true,
        ),
        SizedBox(
          height: tileHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: ShioriSpace.s16),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(width: ShioriSpace.s12),
            itemBuilder: (context, i) {
              final e = entries[i];
              return SizedBox(
                width: _coverWidth,
                child: ShioriCoverTile(
                  subtitle: e.chapter.name,
                  cover: ShioriCover(
                    image: resolveCoverImage(e.manga, ref),
                    title: e.manga.name ?? '',
                    progress: e.progress,
                    onTap: () =>
                        e.chapter.pushToReaderView(context, ignoreIsRead: true),
                    onLongPress: () =>
                        context.push('/manga-reader/detail', extra: e.manga.id),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: ShioriSpace.s8),
      ],
    );
  }
}
