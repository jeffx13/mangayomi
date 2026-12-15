import 'dart:async';

import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/repositories/chapter_repository.dart';
import 'package:mangayomi/repositories/settings_repository.dart';
import 'package:mangayomi/services/download_manager/delete_after_reading.dart';
import 'package:mangayomi/utils/extensions/chapter_extensions.dart';
import 'package:mangayomi/utils/extensions/manga_extensions.dart';

/// Chapters written that the write queue hasn't stored yet.
final _queued = <int, Chapter>{};

/// Applies [change] to [row] as currently stored, and to the caller's copy.
/// A library scan or a sync may have changed or deleted the row since it was
/// read; a deleted row is not written.
void writeChapter(Chapter row, void Function(Chapter c) change) {
  final id = row.id;
  // Build on a write that is still queued; reading the store would undo it.
  final stored = id == null
      ? null
      : _queued[id] ?? chapterRepository.findByIdSync(id);
  if (stored == null) return;
  change(stored);
  _queued[id!] = stored;
  unawaited(
    chapterRepository.save(stored).whenComplete(() {
      if (identical(_queued[id], stored)) _queued.remove(id);
    }),
  );
  row
    ..isRead = stored.isRead
    ..isBookmarked = stored.isBookmarked
    ..lastPageRead = stored.lastPageRead
    ..position = stored.position
    ..annotations = stored.annotations;
}

/// Marks [row], read or heard to its end, read, with its position back at the
/// start, where it opens next time. [web] is whether it is a web novel's
/// chapter, and [ref] a Ref or a WidgetRef.
void finishChapter(dynamic ref, Chapter row, {required bool web}) {
  final wasRead = row.isRead == true;
  if (wasRead && row.position == null) return;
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

/// What reading a web chapter to its end sets off besides marking it read:
/// its copies from other groups are read too when Auto-read duplicates is on,
/// and its download is queued for Delete after reading.
void afterWebChapterFinished(Chapter finished) {
  if (settingsRepository.current.autoReadDuplicateChapters ?? false) {
    for (final c in finished.manga.value?.copiesOf(finished) ?? <Chapter>[]) {
      if (c.isRead ?? false) continue;
      c.isRead = true;
      c.lastPageRead = '1';
      c.position = null;
      chapterRepository.save(c);
    }
  }
  queueDeleteAfterReading(finished);
}
