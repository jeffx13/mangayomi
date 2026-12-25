import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mangayomi/modules/browse/sourceless/missing_sources.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/title/providers/state_providers.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/download_repository.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/services/local_books/audio_title.dart';
import 'package:mangayomi/services/reader/chapter_name.dart';
import 'package:mangayomi/services/reader/chapter_progress.dart';
import 'package:mangayomi/services/reader/next_chapter.dart';
import 'package:mangayomi/services/sourceless_titles.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:shiori/shiori.dart';

export 'package:mangayomi/services/reader/next_chapter.dart';

/// History is saved after what the page would otherwise rebuild on.
final titleHistoryProvider = StreamProvider.autoDispose.family<void, int>(
  (ref, mangaId) => historyRepository.watchLazyByMangaId(mangaId),
);

/// [chapters] are all of them, whatever the page's filters hide.
({Chapter chapter, bool again})? namedChapterOf(
  Manga manga,
  List<Chapter> chapters, {
  required bool incognito,
}) {
  if (chapters.isEmpty) return null;
  final resume = resumeTargetFor(manga, incognito: incognito);
  if (chapters.every((c) => c.isRead ?? false) &&
      (resume == null || isFinished(manga.itemType, resume))) {
    return (chapter: manga.chaptersInOrder().first, again: true);
  }
  if (resume != null) return (chapter: resume, again: false);
  // Without history (marked by hand or restored), the first unread.
  final next = firstUnreadChapterFor(manga);
  return next == null ||
          (next.isRead ?? false) ||
          !chapters.any((c) => c.isRead ?? false)
      ? null
      : (chapter: next, again: false);
}

class ReadActionButton extends ConsumerWidget {
  const ReadActionButton({super.key, required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (manga.id case final id?) ref.watch(titleHistoryProvider(id));
    final chapters = withoutTrailers(manga.chapters);
    final l10n = context.l10n;
    Widget padded(Widget child) => Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s8,
        ShioriSpace.s16,
        ShioriSpace.s4,
      ),
      child: child,
    );
    // Without its source the title opens only what was downloaded.
    Widget? install;
    if (lacksSource(manga)) {
      final offer = offeredSourceOf(manga);
      if (offer != null) {
        install = InstallSourcesButton(
          sources: [offer],
          label: l10n.install_named(offer.name ?? ''),
          expand: true,
        );
      } else if (manga.favorite ?? false) {
        // That page lists the library's titles only.
        install = ShioriButton(
          expand: true,
          icon: Symbols.swap_horiz_rounded,
          label: l10n.sourceless_find,
          onPressed: () => context.push('/sourcelessTitles'),
        );
      }
      if (install != null &&
          downloadRepository.getDownloadedIdsAmong([
            for (final chapter in chapters) chapter.id!,
          ]).isEmpty) {
        return padded(install);
      }
    }
    if (chapters.isEmpty) return const SizedBox.shrink();
    final incognito = ref.watch(incognitoModeStateProvider);
    final named = namedChapterOf(manga, chapters, incognito: incognito);
    final (start, startAgain) = isAudioTitle(manga)
        ? (l10n.play, l10n.play)
        : manga.itemType == ItemType.anime
        ? (l10n.watch, l10n.watch_again)
        : (l10n.read, l10n.read_again);
    final read = IconTheme.merge(
      data: const IconThemeData(fill: 1),
      child: ShioriButton(
        variant: install == null
            ? ShioriButtonVariant.primary
            : ShioriButtonVariant.secondary,
        expand: true,
        maxLines: 2,
        icon: Symbols.play_arrow_rounded,
        label: named == null
            ? start
            : '${named.again ? startAgain : l10n.continue_reading} · '
                  '${nameOfChapter(named.chapter, manga, l10n)}',
        // ignoreIsRead, or a read one skips to the first unread. Off, not gone,
        // while selecting: the list would move under the finger.
        onPressed: ref.watch(isLongPressedStateProvider)
            ? null
            : () => named != null
                  ? named.chapter.pushToReaderView(context, ignoreIsRead: true)
                  : (firstUnreadChapterFor(manga) ?? chapters.first)
                        .pushToReaderView(context),
      ),
    );
    return padded(
      install == null
          ? read
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ShioriSpace.s8,
              children: [install, read],
            ),
    );
  }
}
