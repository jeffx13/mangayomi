import 'package:isar_community/isar.dart';
part 'track_search.g.dart';

@embedded
class TrackSearch {
  int? id;

  int? libraryId;

  int? mediaId;

  int? syncId;

  String? title;

  int? lastChapterRead;

  int? totalChapter;

  double? score;

  String? status;

  int? startedReadingDate;

  int? finishedReadingDate;

  String? trackingUrl;

  String? coverUrl;

  String? summary;

  String? publishingStatus;

  String? publishingType;

  String? startDate;

  TrackSearch({
    this.id,
    this.libraryId,
    this.mediaId,
    this.syncId,
    this.title,
    this.lastChapterRead,
    this.totalChapter,
    this.score,
    this.status = '',
    this.startedReadingDate,
    this.finishedReadingDate,
    this.trackingUrl,
    this.coverUrl = '',
    this.publishingStatus = '',
    this.publishingType = '',
    this.startDate = '',
    this.summary = '',
  });
}

extension TrackSearchScore on TrackSearch {
  /// The score for a badge, or null when the tracker has none.
  String? get scoreLabel {
    final s = score;
    return s == null || s <= 0 ? null : s.toStringAsFixed(1);
  }
}
