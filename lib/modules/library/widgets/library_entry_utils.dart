import 'package:mangayomi/services/sync/storage/book_files.dart';
import 'package:mangayomi/services/local_books/file_scanner.dart'
    show localScanReportStateProvider;
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/utils/haptics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/modules/library/providers/book_progress.dart';
import 'package:mangayomi/modules/library/providers/library_filter_provider.dart';
import 'package:mangayomi/modules/library/providers/library_state_provider.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/modules/title/widgets/read_action.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/router/push_router.dart';
import 'package:mangayomi/modules/title/widgets/manga_image_card_widget.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

import 'package:mangayomi/modules/widgets/entry_badge_chip.dart';

export 'package:mangayomi/modules/widgets/entry_badge_chip.dart';

void handleLongOrSecondaryTap(bool isLongPressed, WidgetRef ref, Manga entry) {
  ref.read(mangasListStateProvider.notifier).update(entry);
  if (!isLongPressed) {
    selectionHaptic();
    ref.read(isLongPressedStateProvider.notifier).update(!isLongPressed);
  }
}

Future<void> onTapEntry({
  required bool isLongPressed,
  required WidgetRef ref,
  required BuildContext context,
  required Manga entry,
}) async {
  if (isLongPressed) {
    ref.read(mangasListStateProvider.notifier).update(entry);
    return;
  }

  final isLocalArchive = entry.isLocalArchive ?? false;
  // A file that is gone opens the title page, where it can be removed.
  final missing = ref
      .read(localScanReportStateProvider)
      .missingIds
      .contains(entry.id);
  // One the storage has is fetched as the reader opens.
  final away = isLocalArchive && ref.read(booksAwayProvider).contains(entry.id);
  if (isLocalArchive &&
      entry.itemType == ItemType.novel &&
      (!missing || away)) {
    final chapter =
        resumeTargetFor(
          entry,
          incognito: ref.read(incognitoModeStateProvider),
        ) ??
        entry.getChapterListForReading().firstOrNull;
    if (chapter != null) {
      chapter.manga.value ??= entry;
      await pushMangaReaderView(context: context, chapter: chapter);
      return;
    }
  }
  await pushToMangaReaderDetail(
    ref: ref,
    archiveId: isLocalArchive ? entry.id : null,
    context: context,
    lang: entry.lang ?? '',
    mangaM: entry,
    source: entry.source ?? '',
    sourceId: entry.sourceId,
  );
}

class LibraryBadgeWidget extends ConsumerWidget {
  final Manga entry;
  final bool showLocal;
  final bool showDownloaded;

  /// How many of its chapters wait to be read.
  final int unread;

  const LibraryBadgeWidget({
    super.key,
    required this.entry,
    required this.showLocal,
    required this.showDownloaded,
    required this.unread,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLocalArchive = entry.isLocalArchive ?? false;
    final hasLocal = showLocal && isLocalArchive;
    final missing =
        isLocalArchive &&
        ref.watch(
          localScanReportStateProvider.select(
            (report) => report.missingIds.contains(entry.id),
          ),
        );

    final away =
        isLocalArchive &&
        ref.watch(booksAwayProvider.select((ids) => ids.contains(entry.id)));

    int downloadCount = 0;
    if (showDownloaded) {
      final downloadedIds =
          ref.watch(downloadedChapterIdsProvider).asData?.value ??
          const <int>{};
      if (downloadedIds.isNotEmpty) {
        downloadCount = chapterRepository
            .idsByMangaId(entry.id)
            .where(downloadedIds.contains)
            .length;
      }
    }

    // Books show percent read; their sections aren't chapters to count.
    final percentRead = isBookTitle(entry)
        ? bookPercentRead(entry.chapters)
        : null;
    final unreadCount = percentRead != null ? 0 : unread;
    final reading = percentRead != null && percentRead > 0 && percentRead < 100;
    final finished = percentRead == 100 && isBookFinished(entry.chapters);

    if (!hasLocal &&
        !missing &&
        !away &&
        downloadCount == 0 &&
        unreadCount == 0 &&
        !reading &&
        !finished) {
      return const SizedBox.shrink();
    }

    final c = context.shiori.color;
    return Wrap(
      spacing: 2,
      runSpacing: 2,
      children: [
        if (away)
          EntryBadgeChip(
            label: context.l10n.book_in_storage_badge,
            icon: Symbols.cloud_rounded,
          )
        else if (missing)
          EntryBadgeChip(
            label: context.l10n.local_missing_badge,
            tone: c.error,
          ),
        if (hasLocal) EntryBadgeChip(label: context.l10n.local),
        if (downloadCount > 0)
          EntryBadgeChip(
            label: downloadCount.toString(),
            semanticLabel: context.l10n.n_downloaded(downloadCount),
            tone: c.downloaded,
          ),
        if (unreadCount > 0)
          EntryBadgeChip(
            label: unreadCount.toString(),
            semanticLabel: entry.itemType == ItemType.anime
                ? context.l10n.n_unwatched(unreadCount)
                : context.l10n.n_unread(unreadCount),
            tone: c.unread,
          ),
        if (reading) EntryBadgeChip(label: '$percentRead%', tone: c.unread),
        if (finished)
          EntryBadgeChip(label: context.l10n.book_is_finished, tone: c.unread),
      ],
    );
  }
}
