import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/track.dart';
import 'package:mangayomi/services/trackers/track_progress.dart';

Track _track({
  TrackStatus status = TrackStatus.reading,
  int read = 0,
  int total = 0,
}) => Track(
  status: status,
  lastChapterRead: read,
  totalChapter: total,
  startedReadingDate: 0,
  finishedReadingDate: 0,
);

void main() {
  test('reading moves an entry on, and dates its start and its end', () {
    const planned = TrackStatus.planToRead;
    const reading = TrackStatus.reading;
    const watching = TrackStatus.watching;
    const done = TrackStatus.completed;
    const held = TrackStatus.onHold;
    const dropped = TrackStatus.dropped;
    for (final (from, read, total, to, expected) in [
      // status, read, total, read up to -> read, status, started, finished
      (planned, 0, 0, null, (1, reading, 1000, 0)),
      (TrackStatus.planToWatch, 0, 0, null, (1, watching, 1000, 0)),
      (reading, 9, 10, null, (10, done, 0, 1000)),
      // Nothing moves past the total or once completed.
      (reading, 10, 10, null, (10, reading, 0, 0)),
      (done, 3, 0, null, (3, done, 0, 0)),
      // On hold and dropped stay; an unknown total never completes.
      (held, 4, 0, null, (5, held, 0, 0)),
      (dropped, 2, 0, 7, (7, dropped, 0, 0)),
      (reading, 2, 10, 12, (10, done, 0, 1000)),
    ]) {
      final anime = from == TrackStatus.planToWatch;
      final t = advanceTrack(
        _track(status: from, read: read, total: total),
        anime ? ItemType.anime : ItemType.manga,
        1000,
        to: to,
      );
      expect(
        (
          t.lastChapterRead,
          t.status,
          t.startedReadingDate,
          t.finishedReadingDate,
        ),
        expected,
        reason: '${from.name}, $read of $total, to $to',
      );
    }
  });

  test('the progress wheel runs to the total, or past what is read; with no '
      'total there is room to count', () {
    for (final (total, read, max) in [
      (12, 5, 12),
      (12, 20, 20),
      (0, 0, 10000),
      (0, 40, 10000),
    ]) {
      expect(progressPickerMax(total, read), max, reason: '$total, $read');
    }
  });
}
