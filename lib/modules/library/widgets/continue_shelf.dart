import 'dart:convert';
import 'dart:math' as math;

import 'package:mangayomi/modules/history/history_entry.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:mangayomi/providers/settings_invalidation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/providers/isar_providers.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/utils/cached_network.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:mangayomi/modules/widgets/text_lines_height.dart';
import 'package:mangayomi/providers/downloaded_only_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/local_books/folder_rules.dart';
import 'package:mangayomi/services/local_books/removed_folders.dart';
import 'package:mangayomi/services/reader/chapter_progress.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/item_type_localization.dart';
import 'package:mangayomi/utils/platform_utils.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/modules/title/chapter_bulk_actions.dart';
import 'package:shiori/shiori.dart';

class ContinueShelfState extends Notifier<bool> {
  @override
  bool build() {
    ref.watch(settingsRowProvider);
    return settingsRepository.current.showContinueShelf ?? true;
  }

  void set(bool value) {
    state = value;
    settingsRepository.update((s) => s.showContinueShelf = value);
  }
}

final continueShelfProvider = NotifierProvider<ContinueShelfState, bool>(
  ContinueShelfState.new,
);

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

/// Most recently read first; [opens] leaves out the chapters it refuses.
List<ContinueEntry> continueEntries(
  List<History> history, {
  required Map<int, Chapter> chapterById,
  required Map<int, Manga> mangaById,
  Chapter Function(Manga manga, Chapter last)? pickUp,
  double Function(Manga manga)? progressOf,
  bool Function(Manga manga, Chapter chapter)? opens,
  Set<String> removedFolders = const {},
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
    if (h.offContinue ?? false) continue;
    if ((manga.isLocalArchive ?? false) &&
        inRemovedFolder(manga.link, removedFolders)) {
      continue;
    }
    final chapter = pickUp?.call(manga, last) ?? last;
    if (isFinished(manga.itemType, chapter)) continue;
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

/// In batches, so a long history is not read in full.
List<ContinueEntry> continueEntriesInBatches(
  List<History> Function(int count) newest, {
  required Map<int, Chapter> Function(List<int> ids) chaptersByIds,
  required Map<int, Manga> Function(List<int> ids) mangaByIds,
  Chapter Function(Manga manga, Chapter last)? pickUp,
  double Function(Manga manga)? progressOf,
  bool Function(Manga manga, Chapter chapter)? opens,
  Set<String> removedFolders = const {},
  int limit = 12,
  int batch = 24,
}) {
  var count = batch;
  while (true) {
    final rows = newest(count);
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
      removedFolders: removedFolders,
      limit: limit,
    );
    if (out.length >= limit || rows.length < count) return out;
    count *= 2;
  }
}

/// Loads every chapter of the title.
final _followingProvider = Provider.autoDispose
    .family<Map<int, (Object, Chapter)>, ItemType>((ref, itemType) => {});

/// Kept: the library rebuilds on each tap of a selection.
final _continueEntriesProvider = Provider.autoDispose
    .family<List<ContinueEntry>, ItemType>((ref, itemType) {
      final changes = [
        historyRepository.watchLazy().listen((_) => ref.invalidateSelf()),
        chapterRepository.watchReadChanges().listen(
          (_) => ref.invalidateSelf(),
        ),
      ];
      ref.onDispose(() {
        for (final change in changes) {
          change.cancel();
        }
      });
      ref.watch(
        getAllMangaStreamProvider(categoryId: null, itemType: itemType),
      );
      // A shared setting, or this device's chapter filters of a title.
      ref.watch(
        getSettingsStreamProvider.select(
          (settings) => switch (settings.value) {
            final s? => jsonEncode([
              s.updatedAt,
              s.filterScanlatorList,
              s.chapterFilterUnreadList,
              s.chapterFilterBookmarkedList,
              s.chapterFilterDownloadedList,
            ]),
            null => null,
          },
        ),
      );
      // Null unless only what is downloaded is shown.
      final onDevice = ref.watch(downloadedOnlyStateProvider)
          ? ref.watch(downloadedChapterIdsProvider).value ?? const <int>{}
          : null;
      final following = ref.watch(_followingProvider(itemType));
      final removed = ref.watch(removedLocalFoldersProvider);
      return continueEntriesInBatches(
        (count) => historyRepository.newestByItemType(itemType, count),
        chaptersByIds: (ids) => {
          for (final c in chapterRepository.getAllByIds(ids).nonNulls) c.id!: c,
        },
        mangaByIds: (ids) => {
          for (final m in mangaRepository.getAllByIds(ids).nonNulls) m.id!: m,
        },
        pickUp: (manga, last) => _pickUp(following, manga, last),
        progressOf: _progress,
        opens: (manga, chapter) =>
            onDevice == null ||
            (manga.isLocalArchive ?? false) ||
            onDevice.contains(chapter.id),
        removedFolders: removed,
      );
    });

Chapter _pickUp(
  Map<int, (Object, Chapter)> following,
  Manga manga,
  Chapter last,
) {
  if (!isFinished(manga.itemType, last)) return last;
  final total = chapterRepository.countedByMangaId(manga.id);
  final read = chapterRepository.countReadByMangaId(manga.id);
  if (read == total) return last;
  final settings = settingsRepository.current;
  final asOf = (
    last.id,
    total,
    read,
    settings.updatedAt,
    _ownFilters(settings, manga.id!),
  );
  if (following[manga.id] case (final known, final next) when known == asOf) {
    // Its place may have moved since, which the key doesn't tell.
    return chapterRepository.findByIdSync(next.id!) ?? next;
  }
  final next = pickUpAfter(manga, last);
  following[manga.id!] = (asOf, next);
  return next;
}

/// They stay on this device, so they move no `updatedAt`.
String _ownFilters(Settings settings, int id) => [
  settings.filterScanlatorList
      ?.where((e) => e.mangaId == id)
      .firstOrNull
      ?.scanlators,
  settings.chapterFilterUnreadList
      ?.where((e) => e.mangaId == id)
      .firstOrNull
      ?.type,
  settings.chapterFilterBookmarkedList
      ?.where((e) => e.mangaId == id)
      .firstOrNull
      ?.type,
  settings.chapterFilterDownloadedList
      ?.where((e) => e.mangaId == id)
      .firstOrNull
      ?.type,
].join();

double _progress(Manga manga) {
  if (isBookTitle(manga)) return (bookPercentRead(manga.chapters) ?? 0) / 100;
  final total = chapterRepository.countedByMangaId(manga.id);
  return total == 0
      ? 0
      : chapterRepository.countReadByMangaId(manga.id) / total;
}

/// Gives way on a page too low for it, as a phone on its side.
class ContinueShelf extends ConsumerWidget {
  const ContinueShelf({super.key, required this.itemType});

  final ItemType itemType;

  static const _coverWidth = 46.0;
  static const _coverHeight = 66.0;
  static const _wordsWidth = 150.0;

  /// Wider for what an episode is called.
  static const _episodeWordsWidth = 172.0;

  static const _lineHeight = 3.0;

  /// The lowest a page gets that still has the row.
  static const _leastPage = 500.0;

  /// Two lines of name and one of chapter over the line, or one and an
  /// episode with its time left, or the cover.
  static double heightOf(BuildContext context) {
    final text = context.shiori.text;
    final card = textLinesHeight(context, text.card, 1);
    final meta = textLinesHeight(context, text.meta, 1);
    return math.max(
      _coverHeight,
      card + math.max(card, meta) + meta + ShioriSpace.s4 + _lineHeight,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (MediaQuery.sizeOf(context).height < _leastPage) {
      return const SizedBox.shrink();
    }
    if (!ref.watch(continueShelfProvider)) return const SizedBox.shrink();
    final entries = ref.watch(_continueEntriesProvider(itemType));
    if (entries.isEmpty) return const SizedBox.shrink();

    final height = heightOf(context);
    // Larger words get more room; the next one must still show.
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
    final words = math.min(
      (itemType == ItemType.anime ? _episodeWordsWidth : _wordsWidth) * scale,
      MediaQuery.sizeOf(context).width -
          _coverWidth -
          ShioriSpace.s48 -
          ShioriSpace.s32,
    );
    // Without a heading to see, the row still has its name to hear.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.l10n.continue_reading,
      child: SizedBox(
        height: height + ShioriSpace.s8,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: ShioriSpace.s16,
            vertical: ShioriSpace.s4,
          ),
          itemCount: entries.length,
          separatorBuilder: (_, _) => const SizedBox(width: ShioriSpace.s12),
          itemBuilder: (context, i) => SizedBox(
            width: _coverWidth + ShioriSpace.s12 + words,
            child: _ContinueTile(entries[i], itemType: itemType, words: words),
          ),
        ),
      ),
    );
  }
}

class _ContinueTile extends ConsumerWidget {
  const _ContinueTile(
    this.entry, {
    required this.itemType,
    required this.words,
  });

  final ContinueEntry entry;
  final ItemType itemType;

  final double words;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.shiori;
    final c = tokens.color;
    final quiet = tokens.text.meta.copyWith(color: c.fgMuted);
    final manga = entry.manga;
    final chapter = entry.chapter;
    final l10n = context.l10n;
    final height = ContinueShelf.heightOf(context);
    final left = itemType == ItemType.anime
        ? historyProgress(itemType, chapter, l10n)
        : null;
    void menu() => _showMenu(context, manga, chapter);
    return MergeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(ShioriShape.cover),
        onTap: () => chapter.pushToReaderView(context, ignoreIsRead: true),
        onLongPress: menu,
        onSecondaryTap: menu,
        child: Row(
          spacing: ShioriSpace.s12,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(ShioriShape.cover),
              child: ColoredBox(
                color: c.ink2,
                child: RetriedCover(
                  resolveCoverImage(manga, ref),
                  width: ContinueShelf._coverWidth,
                  height: ContinueShelf._coverHeight,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            Expanded(
              // The name at the cover's top, the rest at its foot, so that
              // neighbors line up.
              child: SizedBox(
                height: height,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WholeText.name(
                      manga.name ?? '',
                      width: words,
                      maxLines: left == null ? 2 : 1,
                      style: tokens.text.card.copyWith(color: c.fg),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final line in [
                          nameOfChapter(chapter, manga, l10n),
                          ?left,
                        ])
                          Text(
                            line,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: quiet,
                          ),
                        const SizedBox(height: ShioriSpace.s4),
                        ExcludeSemantics(
                          child: ShioriProgressBar(
                            value: entry.progress,
                            height: ContinueShelf._lineHeight,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _showMenu(BuildContext context, Manga manga, Chapter chapter) {
  final l10n = context.l10n;
  final container = ProviderScope.containerOf(context, listen: false);
  return showShioriSheet<void>(
    context,
    title: manga.name,
    builder: (sheet) {
      Widget action(
        IconData icon,
        String label,
        VoidCallback run, {
        bool autofocus = false,
      }) => ShioriSettingRow(
        autofocus: autofocus && isTv,
        icon: icon,
        title: label,
        onTap: () {
          Navigator.pop(sheet);
          run();
        },
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          action(
            Symbols.do_not_disturb_on_rounded,
            l10n.remove_from_continue,
            () => _removeFromContinue(l10n, manga),
            autofocus: true,
          ),
          action(
            Symbols.done_all_rounded,
            manga.itemType.markAs(l10n, read: true),
            () => markWithUndo(
              container,
              chapterRepository.getAllByIds([chapter.id!]).nonNulls,
              read: true,
              said: (l10n) => manga.itemType.markedAs(l10n, read: true),
            ),
          ),
          action(
            Symbols.info_rounded,
            l10n.title_page,
            () => context.push('/manga-reader/detail', extra: manga.id),
          ),
        ],
      );
    },
  );
}

Future<void> _removeFromContinue(AppLocalizations l10n, Manga manga) async {
  await historyRepository.setOffContinue(manga.id!, true);
  botToast(
    l10n.removed_from_continue,
    second: 10,
    tone: ShioriToastTone.success,
    actions: [
      ShioriToastAction(
        l10n.undo,
        () => historyRepository.setOffContinue(manga.id!, false),
      ),
    ],
  );
}
