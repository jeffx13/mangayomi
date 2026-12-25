import 'package:mangayomi/models/changed.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/download.dart';
import 'package:mangayomi/models/history.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/models/update.dart';
import 'package:mangayomi/repositories/changed_part_repository.dart';
import 'package:mangayomi/repositories/chapter_consolidation.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/db.dart';
import 'package:mangayomi/repositories/db_write_queue.dart';
import 'package:mangayomi/repositories/history_repository.dart';
import 'package:mangayomi/repositories/track_repository.dart';
import 'package:mangayomi/repositories/update_repository.dart';
import 'package:mangayomi/utils/extensions/string_extensions.dart';

/// Folds [others] into [primary] and deletes them; where both have a chapter's
/// address, [primary]'s stays and takes over the progress.
Future<void> mergeTitles(Manga primary, List<Manga> others) => dbWriteQueue.run(
  () {
    isar.writeTxnSync(() {
      final now = DateTime.now().millisecondsSinceEpoch;
      final byUrl = <String, Chapter>{
        for (final c in chapterRepository.getAllByMangaId(primary.id))
          ?_dedupKey(c): c,
      };
      for (final other in others) {
        final (kept, duplicates) = _moveChapters(other, primary, byUrl, now);
        _moveHistory(other.id!, primary, kept, now);
        _moveUpdates(other.id!, primary, kept, now);
        _moveTracks(other.id!, primary, now);
        _moveOwnWords(other, primary, now);
        _dropChapters(duplicates, kept, sameFolder: other.name == primary.name);
        isar.mangas.deleteSync(other.id!);
        changedPartRepository.recordRemoval(
          ActionType.removeItem,
          other.id,
          other.clientId,
        );
      }
      _foldHistory(primary.id!, now);
    });
  },
);

String? _dedupKey(Chapter c) =>
    (c.url ?? '').isNotEmpty ? c.url!.getUrlWithoutDomain : null;

/// Returns what stands for each of [other]'s chapters by old id, and copies.
(Map<int, Chapter>, List<Chapter>) _moveChapters(
  Manga other,
  Manga primary,
  Map<String, Chapter> byUrl,
  int now,
) {
  final kept = <int, Chapter>{};
  final duplicates = <Chapter>[];
  final merged = <Chapter>[];
  for (final chapter in chapterRepository.getAllByMangaId(other.id!)) {
    final key = _dedupKey(chapter);
    final existing = key != null ? byUrl[key] : null;
    if (existing != null) {
      final place = existing.lastPageRead;
      mergeChapterProgress(existing, [existing, chapter]);
      if (existing.lastPageRead != place) existing.position = chapter.position;
      existing.updatedAt = now;
      merged.add(existing);
      kept[chapter.id!] = existing;
      duplicates.add(chapter);
    } else {
      chapter.mangaId = primary.id;
      chapter.updatedAt = now;
      chapter.manga.value = primary;
      isar.chapters.putSync(chapter);
      chapter.manga.saveSync();
      if (key != null) byUrl[key] = chapter;
      kept[chapter.id!] = chapter;
    }
  }
  if (merged.isNotEmpty) isar.chapters.putAllSync(merged);
  return (kept, duplicates);
}

void _moveHistory(int from, Manga to, Map<int, Chapter> kept, int now) {
  for (final h in historyRepository.getAllByMangaId(from)) {
    final chapter = h.chapterId != null ? kept[h.chapterId] : null;
    if (chapter == null) {
      _removeHistory(h);
      continue;
    }
    h.mangaId = to.id;
    h.updatedAt = now;
    h.chapterId = chapter.id;
    h.chapter.value = chapter;
    isar.historys.putSync(h);
    h.chapter.saveSync();
  }
}

void _removeHistory(History history) {
  isar.historys.deleteSync(history.id!);
  changedPartRepository.recordRemoval(
    ActionType.removeHistory,
    history.id,
    history.clientId,
  );
}

void _moveUpdates(int from, Manga to, Map<int, Chapter> kept, int now) {
  for (final u in updateRepository.getAllByMangaId(from)) {
    u.chapter.loadSync();
    final old = u.chapter.value;
    final chapter = old != null ? kept[old.id] : null;
    if (chapter == null) {
      isar.updates.deleteSync(u.id!);
      changedPartRepository.recordRemoval(
        ActionType.removeUpdate,
        u.id,
        u.clientId,
      );
      continue;
    }
    u.mangaId = to.id;
    u.updatedAt = now;
    u.chapter.value = chapter;
    isar.updates.putSync(u);
    u.chapter.saveSync();
  }
}

/// One link a tracker and season; [primary]'s unless only linked.
void _moveTracks(int from, Manga to, int now) {
  final links = {
    for (final t in trackRepository.getAllByMangaId(to.id))
      if (t.syncId != null) (t.syncId, t.season): t,
  };
  for (final t in trackRepository.getAllByMangaId(from)) {
    final same = links[(t.syncId, t.season)];
    final moves = same == null || !same.onList && t.onList;
    if (moves ? same : t case final gone?) {
      isar.tracks.deleteSync(gone.id!);
      changedPartRepository.recordRemoval(
        ActionType.removeTrack,
        gone.id,
        gone.clientId,
      );
    }
    if (!moves) continue;
    t.mangaId = to.id;
    t.updatedAt = now;
    isar.tracks.putSync(t);
    if (t.syncId != null) links[(t.syncId, t.season)] = t;
  }
}

/// What was set for the title here, beside its source's details.
void _moveOwnWords(Manga from, Manga to, int now) {
  if (from.releasePlan == null && from.seasons == null) return;
  isar.mangas.putSync(
    to
      ..releasePlan ??= from.releasePlan
      ..seasons ??= from.seasons
      ..updatedAt = now,
  );
}

/// A download goes along where both titles keep files in one folder.
void _dropChapters(
  List<Chapter> duplicates,
  Map<int, Chapter> kept, {
  required bool sameFolder,
}) {
  for (final chapter in duplicates) {
    final download = isar.downloads.getSync(chapter.id!);
    final stays = kept[chapter.id!]!;
    if (download != null &&
        download.namedById != true &&
        sameFolder &&
        isar.downloads.getSync(stays.id!) == null) {
      isar.downloads.putSync(
        download
          ..id = stays.id
          ..chapter.value = stays,
      );
    }
    isar.downloads.deleteSync(chapter.id!);
    isar.chapters.deleteSync(chapter.id!);
    changedPartRepository.recordRemoval(
      ActionType.removeChapter,
      chapter.id,
      chapter.clientId,
    );
  }
}

/// One history row a title: the latest place, with the time of them all.
void _foldHistory(int mangaId, int now) {
  final histories = historyRepository.getAllByMangaIdSortedByDate(mangaId);
  if (histories.length < 2) return;
  final seconds = histories.fold(
    0,
    (sum, h) => sum + (h.readingTimeSeconds ?? 0),
  );
  isar.historys.putSync(
    histories.removeLast()
      ..readingTimeSeconds = seconds
      ..updatedAt = now,
  );
  histories.forEach(_removeHistory);
}
