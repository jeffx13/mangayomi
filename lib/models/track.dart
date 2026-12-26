import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';
part 'track.g.dart';

@collection
@Name("Track")
class Track {
  Id? id;

  @Index()
  int? clientId;

  int? libraryId;

  int? mediaId;

  @Index(composite: [CompositeIndex('itemType')])
  int? mangaId;

  @Index()
  int? syncId;

  String? title;

  int? lastChapterRead;

  int? totalChapter;

  /// Volumes read, where the tracker counts them beside chapters.
  int? volumes;

  int? totalVolumes;

  int? score;

  @enumerated
  late TrackStatus status;

  int? startedReadingDate;

  int? finishedReadingDate;

  String? trackingUrl;

  @enumerated
  late ItemType itemType;

  @Index()
  int? updatedAt;

  /// Still to be sent to the tracker: tried at once, at start and when the
  /// network returns. Not in backups or sync.
  bool? pendingSync;

  /// Linked, but not on the person's list on the tracker; null is on it.
  bool? unlisted;

  /// What of it was set on the card and not sent yet, which goes where the
  /// tracker has something else, too. Device-local, as [pendingSync] is.
  @enumerated
  List<TrackField>? changedByHand;

  /// The season the entry is of; null is the title as a whole, or its first.
  int? season;

  /// Also while its addition waits to be sent.
  @ignore
  bool get onList => unlisted != true || (pendingSync ?? false);

  Track({
    this.id = Isar.autoIncrement,
    this.clientId,
    this.libraryId,
    this.mediaId,
    this.mangaId,
    this.syncId,
    this.title,
    this.lastChapterRead,
    this.totalChapter,
    this.volumes,
    this.totalVolumes,
    this.score,
    required this.status,
    this.startedReadingDate,
    this.finishedReadingDate,
    this.trackingUrl,
    this.itemType = ItemType.manga,
    this.updatedAt = 0,
    this.unlisted,
    this.season,
  });
  Track.fromJson(Map<String, dynamic> json) {
    clientId = json['clientId'];
    finishedReadingDate = json['finishedReadingDate'];
    id = json['id'];
    lastChapterRead = json['lastChapterRead'];
    libraryId = json['libraryId'];
    mangaId = json['mangaId'];
    mediaId = json['mediaId'];
    score = json['score'];
    startedReadingDate = json['startedReadingDate'];
    status = TrackStatus.values[json['status']];
    syncId = json['syncId'];
    title = json['title'];
    totalChapter = json['totalChapter'];
    volumes = json['volumes'];
    totalVolumes = json['totalVolumes'];
    trackingUrl = json['trackingUrl'];
    final isManga = json['isManga'];
    if (json['itemType'] != null || isManga != null) {
      itemType = ItemType.values[json['itemType'] ?? (isManga! ? 0 : 1)];
    }
    updatedAt = json['updatedAt'] ?? 0;
    unlisted = json['unlisted'];
    season = json['season'];
  }

  /// Its own copy, with what is only kept on this device.
  Track copy() => Track.fromJson(toJson())
    ..pendingSync = pendingSync
    ..changedByHand = changedByHand;

  /// [field] as a number, 0 where it isn't set.
  int valueOf(TrackField field) => switch (field) {
    TrackField.status => status.index,
    TrackField.progress => lastChapterRead ?? 0,
    TrackField.score => score ?? 0,
    TrackField.started => startedReadingDate ?? 0,
    TrackField.finished => finishedReadingDate ?? 0,
    TrackField.volumes => volumes ?? 0,
  };

  Set<TrackField> differencesTo(Track other) => {
    for (final field in TrackField.values)
      if (valueOf(field) != other.valueOf(field)) field,
  };

  Map<String, dynamic> toJson() => {
    'clientId': clientId,
    'finishedReadingDate': finishedReadingDate,
    'id': id,
    'lastChapterRead': lastChapterRead,
    'libraryId': libraryId,
    'mangaId': mangaId,
    'mediaId': mediaId,
    'score': score,
    'startedReadingDate': startedReadingDate,
    'status': status.index,
    'syncId': syncId,
    'title': title,
    'totalChapter': totalChapter,
    'volumes': volumes,
    'totalVolumes': totalVolumes,
    'trackingUrl': trackingUrl,
    'itemType': itemType.index,
    'updatedAt': updatedAt ?? 0,
    'unlisted': unlisted,
    'season': season,
  };
}

/// What of an entry its card sets. Stored by their order.
enum TrackField { status, progress, score, started, finished, volumes }

enum TrackStatus {
  reading,
  completed,
  onHold,
  dropped,
  planToRead,
  reReading,
  watching,
  planToWatch,
  reWatching,
}

enum TrackerProviders {
  myAnimeList(syncId: 1, name: "MAL"),
  anilist(syncId: 2, name: "AL"),
  kitsu(syncId: 3, name: "Kitsu"),
  simkl(syncId: 4, name: "Simkl"),
  trakt(syncId: 5, name: "Trakt"),

  /// Kept on this device only: no account, no network.
  local(syncId: 6, name: "Local"),
  bangumi(syncId: 7, name: "BGM");

  const TrackerProviders({required this.syncId, required this.name});

  final int syncId;
  final String name;

  static TrackerProviders? of(int? syncId) {
    for (final tracker in values) {
      if (tracker.syncId == syncId) return tracker;
    }
    return null;
  }

  /// Bangumi's API takes nothing off a list, and has no dates to set.
  bool get canRemove => this != bangumi;
  bool get hasDates => this != bangumi;
}
