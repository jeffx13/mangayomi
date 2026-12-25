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

  /// Where the list it came with names them.
  List<String>? genres;

  /// The entry's id on MyAnimeList, where another tracker names it.
  int? malId;

  /// TV, MOVIE and the like, where [publishingType] does not say.
  String? format;

  /// Its name in the language it was made in.
  String? originalTitle;

  /// Episodes out so far, of one still going on.
  int? aired;

  /// Every name the tracker found it by.
  @ignore
  List<String> names = const [];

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
    this.genres,
    this.malId,
    this.format,
    this.originalTitle,
    this.aired,
    this.names = const [],
  });
}

extension TrackSearchScore on TrackSearch {
  /// The score for a badge, or null when the tracker has none.
  String? get scoreLabel {
    final s = score;
    return s == null || s <= 0 ? null : s.toStringAsFixed(1);
  }
}
