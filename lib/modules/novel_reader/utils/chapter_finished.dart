import 'dart:async';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/novel_reader/utils/novel_progress.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// Chapters written that the write queue hasn't stored yet.
final _queued = <int, Chapter>{};

/// A scan or a sync may have changed or deleted the row since it was read:
/// [change] goes onto the stored one, and a deleted one is not written. Nor is
/// one that [change] leaves as it was: dated anew, it would win over what
/// another device has read since.
void writeChapter(Chapter row, void Function(Chapter c) change) {
  final id = row.id;
  // Build on a write that is still queued; reading the store would undo it.
  final stored = id == null
      ? null
      : _queued[id] ?? chapterRepository.findByIdSync(id);
  if (stored == null) return;
  Object marks() => (
    stored.isRead,
    stored.isBookmarked,
    stored.lastPageRead,
    stored.position,
    stored.annotations,
  );
  final before = marks();
  change(stored);
  if (marks() != before) {
    _queued[id!] = stored;
    unawaited(
      chapterRepository.save(stored).whenComplete(() {
        if (identical(_queued[id], stored)) _queued.remove(id);
      }),
    );
  }
  row
    ..isRead = stored.isRead
    ..isBookmarked = stored.isBookmarked
    ..lastPageRead = stored.lastPageRead
    ..position = stored.position
    ..annotations = stored.annotations;
}

/// Stores [at], how far into [c] one is. A finished chapter stays finished on
/// its first screen, and is being read again past it.
void keepFraction(Chapter c, double at) =>
    c.lastPageRead = c.isRead == true ? savedPosition(at, 1) : '$at';

/// [at], a fraction of the book, as one into [row] when [section] is a file
/// after its own; null elsewhere. [starts] ends with the book's end.
double? fractionInLaterFile(
  Chapter row, {
  required int section,
  required double at,
  required List<Chapter> rows,
  required List<String> sectionIds,
  required List<double> starts,
}) {
  final first = sectionIds.indexOf(row.url ?? '');
  if (first < 0 ||
      section <= first ||
      rows.elementAtOrNull(section)?.id != row.id) {
    return null;
  }
  final end = rows.lastIndexWhere((r) => r.id == row.id) + 1;
  if (end >= starts.length || starts[end] <= starts[first]) return null;
  return (at - starts[first]) / (starts[end] - starts[first]);
}

/// Read, with its place back at the start. [web]: a web novel's chapter; [ref]
/// is a Ref or a WidgetRef.
void finishChapter(dynamic ref, Chapter row, {required bool web}) {
  final wasRead = row.isRead == true;
  if (wasRead && row.position == null && savedFraction(row.lastPageRead) == 0) {
    return;
  }
  writeChapter(
    row,
    (c) => c
      ..isRead = true
      ..lastPageRead = '1'
      ..position = null,
  );
  if (!wasRead) row.updateTrackChapterRead(ref);
  if (web) afterWebChapterFinished(row);
}

/// A finished web chapter's copies are read too when that is on, and its
/// download is queued for Delete after reading.
void afterWebChapterFinished(Chapter finished) {
  final copies = finished.manga.value?.copiesToMark([finished], read: true);
  for (final c in copies ?? const <Chapter>[]) {
    c.isRead = true;
    c.lastPageRead = '1';
    c.position = null;
    chapterRepository.save(c);
  }
  queueDeleteAfterReading(finished);
}
