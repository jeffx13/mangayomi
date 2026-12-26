import 'dart:math' as math;

import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';

/// [track] one on, or up to [to], never past a known total or once completed.
Track advanceTrack(Track track, ItemType itemType, int now, {int? to}) {
  final read = track.lastChapterRead ?? 0;
  final total = track.totalChapter ?? 0;
  if (track.status == TrackStatus.completed || (total > 0 && read >= total)) {
    return track;
  }
  final isManga = itemType != ItemType.anime;
  final next = total > 0 ? (to ?? read + 1).clamp(0, total) : to ?? read + 1;
  track.lastChapterRead = next;
  if (read == 0 && (track.startedReadingDate ?? 0) <= 0) {
    track.startedReadingDate = now;
  }
  if (total > 0 && next == total) {
    track.status = TrackStatus.completed;
    if ((track.finishedReadingDate ?? 0) <= 0) track.finishedReadingDate = now;
  } else if (track.status == TrackStatus.planToRead ||
      track.status == TrackStatus.planToWatch) {
    track.status = isManga ? TrackStatus.reading : TrackStatus.watching;
  }
  return track;
}

/// Gives [track] the [status] picked for it: a completed one has all there is,
/// and a day it was finished on.
void setStatus(Track track, TrackStatus status, int now) {
  track.status = status;
  if (status != TrackStatus.completed) return;
  final total = track.totalChapter ?? 0;
  if (total > 0) track.lastChapterRead = total;
  if ((track.finishedReadingDate ?? 0) <= 0) track.finishedReadingDate = now;
}

/// The entry [held] by the tracker with what waits in [row] to go there:
/// progress that is further, dated as of then, and what was set by hand.
Track withWaiting(Track held, Track row, ItemType itemType) {
  final entry = held.copy();
  final read = row.lastChapterRead ?? 0;
  final byHand = row.changedByHand ?? const <TrackField>[];
  // Completed with no day known: moving on to the end would date it today.
  final undated =
      byHand.contains(TrackField.status) &&
      row.status == TrackStatus.completed &&
      (row.finishedReadingDate ?? 0) == 0;
  if (read > (entry.lastChapterRead ?? 0) && !undated) {
    advanceTrack(entry, itemType, row.updatedAt ?? 0, to: read);
  }
  for (final field in byHand) {
    switch (field) {
      case TrackField.status:
        entry.status = row.status;
      case TrackField.progress:
        entry.lastChapterRead = read;
      case TrackField.score:
        entry.score = row.score;
      case TrackField.started:
        entry.startedReadingDate = row.startedReadingDate;
      case TrackField.finished:
        entry.finishedReadingDate = row.finishedReadingDate;
      case TrackField.volumes:
        entry.volumes = row.volumes;
    }
  }
  return entry;
}

/// The top of the progress wheel: the tracker's [total], a large number when
/// it has none, and never below what is already [read].
int progressPickerMax(int total, int read) =>
    math.max(total > 0 ? total : 10000, read);
