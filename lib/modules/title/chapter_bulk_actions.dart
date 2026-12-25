import 'package:mangayomi/utils/localized_message.dart';
import 'package:mangayomi/utils/toast.dart';
import 'package:shiori/shiori.dart';
import 'package:mangayomi/services/trackers/tell_after_undo.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/manga_repository.dart';
import 'package:mangayomi/utils/chapter_recognition.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// Read all, unless all of them are read already.
bool bulkChapterTargetReadState(Iterable<Chapter> chapters) {
  final selected = chapters.toList(growable: false);
  return selected.isEmpty ||
      !selected.every((chapter) => chapter.isRead == true);
}

/// Per season for episodes: trackers only move forward.
Iterable<Chapter> highestRead(Manga manga, Iterable<Chapter> chapters) {
  final recognition = ChapterRecognition();
  final highest = <int, (double, Chapter)>{};
  for (final chapter in chapters) {
    if (!(chapter.isRead ?? false) || (chapter.isExtra ?? false)) continue;
    final (season, number) = recognition.seasonAndNumberOf(
      manga.name ?? '',
      chapter,
    );
    final of = manga.itemType == ItemType.anime ? season : 0;
    if ((number ?? 0) > (highest[of]?.$1 ?? -1)) {
      highest[of] = (number ?? 0, chapter);
    }
  }
  return [
    for (final season in highest.keys.sorted((a, b) => a - b))
      highest[season]!.$2,
  ];
}

/// [toTrackers] gets each title's highest chapter; its result stops that.
Future<void> Function() markChapters(
  Iterable<Chapter> chapters, {
  required bool read,
  required void Function() Function(List<Chapter> highest) toTrackers,
}) {
  final byTitle = groupBy(chapters, (c) => c.mangaId!);
  final mangas = mangaRepository
      .getAllByIds(byTitle.keys.toList())
      .nonNulls
      .toList();
  for (final manga in mangas) {
    final ofTitle = byTitle[manga.id]!;
    ofTitle.addAll(manga.copiesToMark(ofTitle, read: read));
  }
  final ids = [
    for (final ofTitle in byTitle.values)
      for (final c in ofTitle) c.id!,
  ];
  // Read when its turn comes: a page's copy may be older than a highlight.
  Future<void> write(void Function(Chapter c) mark) =>
      chapterRepository.writeTransaction(() {
        final now = DateTime.now().millisecondsSinceEpoch;
        final stored = chapterRepository.getAllByIds(ids).nonNulls.toList();
        for (final c in stored) {
          mark(c..updatedAt = now);
        }
        chapterRepository.putAllSync(stored);
        mangaRepository.putAllSync(
          mangaRepository.getAllByIds(byTitle.keys.toList()).nonNulls.toList(),
        );
      });
  void mark(Chapter c) => c
    ..isRead = read
    ..lastPageRead = '1'
    ..position = null;

  final before = {
    for (final c in chapterRepository.getAllByIds(ids).nonNulls)
      c.id!: (c.isRead, c.lastPageRead, c.position),
  };
  write(mark);
  final highest = <Chapter>[];
  for (final manga in mangas) {
    final ofTitle = byTitle[manga.id]!;
    for (final c in ofTitle) {
      mark(c..manga.value = manga);
    }
    highest.addAll(highestRead(manga, ofTitle));
  }
  final keepFromTrackers = toTrackers(highest);
  return () {
    keepFromTrackers();
    return write((c) {
      final (isRead, lastPageRead, position) = before[c.id]!;
      c
        ..isRead = isRead
        // Never to no mark: a sync would read it as only listed, and keep read.
        ..lastPageRead = (lastPageRead ?? '').isEmpty ? '1' : lastPageRead
        ..position = position;
    });
  };
}

/// The trackers are told once the message is gone.
void markWithUndo(
  ProviderContainer container,
  Iterable<Chapter> chapters, {
  required bool read,
  required String Function(AppLocalizations l10n) said,
}) {
  if (chapters.isEmpty) return;
  final undo = markChapters(
    chapters,
    read: read,
    toTrackers: (highest) => tellTrackersAfterUndo(container, highest),
  );
  botToast(
    localizedMessage(said),
    tone: ShioriToastTone.success,
    actions: [ShioriToastAction(localizedMessage((l10n) => l10n.undo), undo)],
  );
}
