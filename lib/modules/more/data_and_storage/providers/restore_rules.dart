/// How a merge restore combines a backup's rows with the library's. Pure
/// Dart, so the restore and the tests share it.
library;

import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi_sync/mangayomi_sync.dart' show isChapterUntouched;

/// The date of rows a restore adds; null keeps the file's. Unpaired, the dates
/// say which device changed a row last: today's would let an old backup win.
int? restoredAt({required bool syncs}) =>
    syncs ? DateTime.now().millisecondsSinceEpoch : null;

/// A removal stamps the row, so it stays out unless the backup is newer; a
/// local title outside the library never joins, as every scan makes those.
bool takesBackupFavorite({
  required bool backupFavorite,
  required bool existingFavorite,
  required int backupUpdatedAt,
  required int existingUpdatedAt,
  required bool isLocal,
}) =>
    backupFavorite &&
    !existingFavorite &&
    !isLocal &&
    (existingUpdatedAt == 0 || backupUpdatedAt > existingUpdatedAt);

/// The caller stamps a changed row, so where highlights changed it, the newer
/// read state comes too: the stamp must not put an older one ahead.
bool reconcileChapterReadingState(Chapter existing, Chapter incoming) {
  var changed = _reconcileProgress(existing, incoming);
  final notes = mergeAnnotations(existing.annotations, incoming.annotations);
  if (!identical(notes, existing.annotations)) {
    existing.annotations = notes;
    if (incoming.isRead == true) existing.isRead = true;
    if (incoming.isBookmarked == true) existing.isBookmarked = true;
    if ((existing.lastPageRead ?? '').isEmpty) {
      existing.lastPageRead = incoming.lastPageRead;
    }
    if ((existing.position ?? '').isEmpty) {
      existing.position = incoming.position;
    }
    changed = true;
  }
  return changed;
}

bool _untouched(Chapter c) => isChapterUntouched(
  isRead: c.isRead,
  isBookmarked: c.isBookmarked,
  lastPageRead: c.lastPageRead,
  position: c.position,
  annotations: c.annotations,
);

bool _reconcileProgress(Chapter existing, Chapter incoming) {
  // One only listed here knows nothing of the reader, however new it is.
  final listed = _untouched(existing);
  if (listed && _untouched(incoming)) return false;
  final existingUpdatedAt = listed ? 0 : existing.updatedAt ?? 0;
  final incomingUpdatedAt = incoming.updatedAt ?? 0;
  if (existingUpdatedAt > incomingUpdatedAt) return false;

  var changed = false;
  if (incomingUpdatedAt > existingUpdatedAt) {
    if (incoming.isRead != null && existing.isRead != incoming.isRead) {
      existing.isRead = incoming.isRead;
      changed = true;
    }
    if (incoming.isBookmarked != null &&
        existing.isBookmarked != incoming.isBookmarked) {
      existing.isBookmarked = incoming.isBookmarked;
      changed = true;
    }
    if ((incoming.lastPageRead ?? '').isNotEmpty &&
        existing.lastPageRead != incoming.lastPageRead) {
      existing.lastPageRead = incoming.lastPageRead;
      changed = true;
    }
    if ((incoming.position ?? '').isNotEmpty &&
        existing.position != incoming.position) {
      existing.position = incoming.position;
      changed = true;
    }
    if (existing.updatedAt != incoming.updatedAt) {
      existing.updatedAt = incoming.updatedAt;
      changed = true;
    }
    return changed;
  }

  // Equal timestamps (including both 0): merge reading progress additively.
  if (incoming.isRead == true && existing.isRead != true) {
    existing.isRead = true;
    changed = true;
  }
  if (incoming.isBookmarked == true && existing.isBookmarked != true) {
    existing.isBookmarked = true;
    changed = true;
  }
  if ((existing.lastPageRead ?? '').isEmpty &&
      (incoming.lastPageRead ?? '').isNotEmpty) {
    existing.lastPageRead = incoming.lastPageRead;
    changed = true;
  }
  if ((existing.position ?? '').isEmpty &&
      (incoming.position ?? '').isNotEmpty) {
    existing.position = incoming.position;
    changed = true;
  }
  return changed;
}
