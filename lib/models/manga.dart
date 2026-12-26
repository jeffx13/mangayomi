import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/listed_season.dart';
import 'package:mangayomi/models/release_plan.dart';
import 'package:mangayomi/models/tracker_ids.dart';
part 'manga.g.dart';

/// The source of the titles that only hold video files played from Files.
const openedVideoSource = 'opened-video';

@collection
@Name("Manga")
class Manga {
  Id? id;

  @Index()
  int? clientId;

  String? name;

  String? link;

  String? imageUrl;

  String? description;

  String? author;

  String? artist;

  @enumerated
  late Status status;

  @Index()
  @enumerated
  late ItemType itemType;

  List<String>? genre;

  @Index(composite: [CompositeIndex('itemType')])
  bool? favorite;

  @Index(type: IndexType.hash)
  String? source;

  String? lang;

  int? dateAdded;

  int? lastUpdate;

  int? lastRead;

  List<int>? categories;

  bool? isLocalArchive;

  List<byte>? customCoverImage;

  String? customCoverFromTracker;

  /// `folder:<stamp>`, `epub:<file>:<stamp>` or `derived`; null for a cover
  /// chosen in the app, which the scan never replaces.
  String? coverStamp;

  /// When the source says the next release comes, in epoch milliseconds;
  /// rewritten at every load.
  int? nextUpdate;

  /// When it gets something new, set by hand; read by [ownReleases].
  String? releasePlan;

  /// Its ids on trackers, as its source names them; read by [idsOnTrackers].
  String? trackerIds;

  /// The entries a tracker splits it into; read by [listedSeasons].
  String? seasons;

  /// The library title this one was opened for, from another source: what is
  /// watched here counts there.
  int? standsFor;

  @Index()
  int? updatedAt;

  int? sourceId;

  @Backlink(to: "manga")
  final chapters = IsarLinks<Chapter>();

  Manga({
    this.id = Isar.autoIncrement,
    this.clientId,
    required this.source,
    required this.author,
    required this.artist,
    this.favorite = false,
    required this.genre,
    required this.imageUrl,
    required this.lang,
    required this.link,
    required this.name,
    required this.status,
    required this.description,
    required this.sourceId,
    this.itemType = ItemType.manga,
    this.dateAdded,
    this.lastUpdate,
    this.categories,
    this.lastRead = 0,
    this.isLocalArchive = false,
    this.customCoverImage,
    this.customCoverFromTracker,
    this.coverStamp,
    this.nextUpdate,
    this.releasePlan,
    this.trackerIds,
    this.seasons,
    this.standsFor,
    this.updatedAt = 0,
  });

  Manga.fromJson(Map<String, dynamic> json) {
    author = json['author'];
    artist = json['artist'];
    categories = json['categories']?.cast<int>();
    clientId = json['clientId'];
    customCoverImage = json['customCoverImage']?.cast<int>();
    dateAdded = json['dateAdded'];
    description = json['description'];
    // A backup has what the app wrote at the time: a missing field takes the
    // constructor's default, since screens read some of them without checks.
    favorite = json['favorite'] ?? false;
    genre = json['genre']?.cast<String>() ?? [];
    id = json['id'];
    imageUrl = json['imageUrl'];
    isLocalArchive = json['isLocalArchive'] ?? false;
    itemType = ItemType.values[json['itemType'] ?? 0];
    lang = json['lang'];
    lastRead = json['lastRead'] ?? 0;
    lastUpdate = json['lastUpdate'];
    link = json['link'];
    name = json['name'];
    source = json['source'];
    status = Status.values[json['status']];
    customCoverFromTracker = json['customCoverFromTracker'];
    coverStamp = json['coverStamp'];
    nextUpdate = json['nextUpdate'];
    releasePlan = json['releasePlan'];
    trackerIds = json['trackerIds'];
    seasons = json['seasons'];
    standsFor = json['standsFor'];
    updatedAt = json['updatedAt'] ?? 0;
    sourceId = json['sourceId'];
  }

  Map<String, dynamic> toJson() => {
    'author': author,
    'artist': artist,
    'categories': categories,
    'clientId': clientId,
    'customCoverImage': customCoverImage,
    'dateAdded': dateAdded,
    'description': description,
    'favorite': favorite,
    'genre': genre,
    'id': id,
    'imageUrl': imageUrl,
    'isLocalArchive': isLocalArchive,
    'itemType': itemType.index,
    'lang': lang,
    'lastRead': lastRead,
    'lastUpdate': lastUpdate,
    'link': link,
    'name': name,
    'source': source,
    'status': status.index,
    'customCoverFromTracker': customCoverFromTracker,
    'coverStamp': coverStamp,
    'nextUpdate': nextUpdate,
    'releasePlan': releasePlan,
    'trackerIds': trackerIds,
    'seasons': seasons,
    'standsFor': standsFor,
    'updatedAt': updatedAt ?? 0,
    'sourceId': sourceId,
  };
}

extension ImportedManga on Manga {
  /// Nothing but the app's own copy of picked files: out of the library, it is
  /// gone.
  bool get isImported => (isLocalArchive ?? false) && source != 'local';
}

extension StoredAsText on Manga {
  ReleasePlan? get ownReleases => ReleasePlan.decode(releasePlan);

  /// Whether the person said that nothing more comes.
  bool get getsNothingMore => ownReleases?.days.isEmpty ?? false;

  /// The title's id on each tracker its source names one for, by sync id.
  Map<int, int> get idsOnTrackers => decodeTrackerIds(trackerIds);

  List<ListedSeason> get listedSeasons => ListedSeason.decode(seasons);
}

enum Status {
  ongoing,
  completed,
  canceled,
  unknown,
  onHiatus,
  publishingFinished,
}

/// The status Mihon numbers [idx], in its backups and details.json.
Status convertStatusFromTachiBk(int idx) {
  switch (idx) {
    case 1:
      return Status.ongoing;
    case 2:
      return Status.completed;
    case 4:
      return Status.publishingFinished;
    case 5:
      return Status.canceled;
    case 6:
      return Status.onHiatus;
    default:
      return Status.unknown;
  }
}

enum ItemType { manga, anime, novel }
