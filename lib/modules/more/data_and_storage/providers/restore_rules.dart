/// How a merge restore combines a backup's rows with the library's. Pure
/// Dart, so the restore and the tests share it.
library;

import 'package:mangayomi/models/book_annotation.dart';
import 'package:mangayomi/models/chapter.dart';

/// Whether a merge takes `favorite` from the backup's title. A deliberate
/// removal stamps the row, so a title the user took out stays out unless the
/// backup is newer; a local title outside the library never joins it by a
/// restore, since the scan makes those on every device.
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

/// Takes what [incoming] adds to [existing]: reading state from the newer
/// row and every highlight of either. The caller stamps a changed row, so
/// when the highlights are what changed the read marks and place of either
/// row come along: the stamp must not put an older read state ahead of newer
/// progress made elsewhere.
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

bool _reconcileProgress(Chapter existing, Chapter incoming) {
  final existingUpdatedAt = existing.updatedAt ?? 0;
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
