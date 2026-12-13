import 'dart:math' as math;

import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';

/// [track] one chapter or episode further, or up to [to], as reading it would
/// move it: a planned entry becomes in progress, the last one completes it,
/// and the first one or the last one dates it. Other statuses stay.
///
/// Nothing moves past a known total, nor once the entry is completed.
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

/// The top of the progress wheel: the tracker's [total], a large number when
/// it has none, and never below what is already [read].
int progressPickerMax(int total, int read) =>
    math.max(total > 0 ? total : 10000, read);
