import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';
import 'package:mangayomi/providers/incognito_mode_state_provider.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';
import 'package:shiori/shiori.dart';

/// The chapter the reader last opened in [manga], or null when there is
/// none, or while incognito (whose reading is not remembered).
Chapter? resumeChapterFor(Manga manga, {required bool incognito}) {
  if (incognito || manga.id == null) return null;
  final history = historyRepository.findByMangaId(manga.id!);
  if (history == null) return null;
  if (!history.chapter.isLoaded) history.chapter.loadSync();
  return history.chapter.value;
}

/// Where resuming [manga] leads: the last opened chapter while it is in
/// progress, the one right after it once it is finished.
Chapter? resumeTargetFor(Manga manga, {required bool incognito}) {
  final last = resumeChapterFor(manga, incognito: incognito);
  return last == null ? null : pickUpAfter(manga, last);
}

/// Where to resume [manga] after [last] was opened: [last] while it's in
/// progress, the next chapter once it's read, and [last] itself, read, when
/// nothing comes after.
Chapter pickUpAfter(Manga manga, Chapter last) {
  if (!(last.isRead ?? false)) return last;
  final ordered = manga.getChapterListForReading(current: last);
  final i = ordered.indexWhere((c) => c.id == last.id);
  return i >= 0 && i + 1 < ordered.length ? ordered[i + 1] : last;
}

/// The chapter to open when there is no history: the first unread one in
/// reading order (by number, under the series' filters), else the first.
Chapter? firstUnreadChapterFor(Manga manga) {
  final ordered = manga.getChapterListForReading();
  if (ordered.isEmpty) return null;
  return ordered.firstWhere(
    (c) => !(c.isRead ?? false),
    orElse: () => ordered.first,
  );
}

/// Changes to the title's history. The button follows them, since history
/// is saved after the chapters and the title it would otherwise rebuild on.
final _historyChanged = StreamProvider.autoDispose.family<void, int>(
  (ref, mangaId) => historyRepository.watchLazyByMangaId(mangaId),
);

/// The page's one main action, under the header: resume where the reader
/// stopped, or start the series. It replaces a floating button that covered
/// the chapter list it was about.
class ReadActionButton extends ConsumerWidget {
  const ReadActionButton({super.key, required this.manga});

  final Manga manga;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (manga.id case final id?) ref.watch(_historyChanged(id));
    final chapters = manga.chapters.toList();
    if (chapters.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final resume = resumeTargetFor(
      manga,
      incognito: ref.watch(incognitoModeStateProvider),
    );
    final start = manga.itemType == ItemType.anime ? l10n.watch : l10n.read;
    // With no history (chapters marked by hand, or brought in by a tracker
    // or a backup), the first unread chapter in reading order; it used to
    // open the list's first chapter, the newest on most sources.
    final next = resume == null ? firstUnreadChapterFor(manga) : null;
    final anyRead = chapters.any((c) => c.isRead ?? false);
    // Every chapter is read, whatever the page's filters hide: start from the
    // first again.
    final again = chapters.every((c) => c.isRead ?? false)
        ? manga.chaptersByNumber().first
        : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ShioriSpace.s16,
        ShioriSpace.s8,
        ShioriSpace.s16,
        ShioriSpace.s4,
      ),
      child: ShioriButton(
        expand: true,
        icon: Symbols.play_arrow_rounded,
        label: again != null
            ? '${manga.itemType == ItemType.anime ? l10n.watch_again : l10n.read_again} · ${again.name}'
            : resume != null
            ? '${l10n.resume} · ${resume.name}'
            : next != null && anyRead && !(next.isRead ?? false)
            ? '${l10n.continue_reading} · ${next.name}'
            : start,
        // The label names the chapter, so open exactly that one: without
        // ignoreIsRead a read chapter would skip ahead to the first unread.
        // Off while chapters are selected, not gone: the list would move from
        // under the finger that holds one.
        onPressed: ref.watch(isLongPressedStateProvider)
            ? null
            : () => again != null
                  ? again.pushToReaderView(context, ignoreIsRead: true)
                  : resume != null
                  ? resume.pushToReaderView(context, ignoreIsRead: true)
                  : (next ?? chapters.first).pushToReaderView(context),
      ),
    );
  }
}
