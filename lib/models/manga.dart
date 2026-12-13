import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
part 'manga.g.dart';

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

  /// Where the scan took [customCoverImage] from (`folder:<stamp>`,
  /// `epub:<file>:<stamp>` or `derived`); null for a cover chosen in the app,
  /// which the scan never replaces.
  String? coverStamp;

  /// only update X days after `lastUpdate`
  int? smartUpdateDays;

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
    this.smartUpdateDays,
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
    smartUpdateDays = json['smartUpdateDays'];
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
    'smartUpdateDays': smartUpdateDays,
    'updatedAt': updatedAt ?? 0,
    'sourceId': sourceId,
  };
}

enum Status {
  ongoing,
  completed,
  canceled,
  unknown,
  onHiatus,
  publishingFinished,
}

enum ItemType { manga, anime, novel }
