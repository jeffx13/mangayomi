import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';
part 'chapter.g.dart';

@collection
@Name("Chapter")
class Chapter {
  Id? id;

  @Index()
  int? clientId;

  @Index(composite: [CompositeIndex('isRead')])
  int? mangaId;

  String? name;

  String? url;

  String? dateUpload;

  String? scanlator;

  @Index()
  bool? isBookmarked;

  @Index()
  bool? isRead;

  String? lastPageRead;

  /// How many pages the chapter had when it was last read on this device.
  int? pageCount;

  /// How far into the page read a strip was left, from 0 to 1, and the
  /// [updatedAt] that goes with it: progress from anywhere else drops it.
  double? pageSpot;
  int? pageSpotAt;
  double? spotToResume() => pageSpotAt == updatedAt ? pageSpot : null;

  ///Only for local archive Comic
  String? archivePath;

  /// `size:ms` of the file as the scan last saw it. Local books, this device
  /// only.
  String? fileStamp;

  bool? isFiller;

  String? thumbnailUrl;

  String? description;

  String? downloadSize;

  String? duration;

  @Index()
  int? updatedAt;

  /// The chapter number the source gave, if any: for a variety show, its
  /// position in the list, used instead of the number in the name.
  double? number;

  /// A variety show extra (加更, 纯享, 花絮…): an episode like the others, but
  /// one that doesn't advance a tracker.
  bool? isExtra;

  /// A trailer, listed until its episode is there: an extra that counts as
  /// watched, so nothing waits for it.
  bool? isTrailer;

  /// Where the source lists the chapter, counted from the first one. Null in
  /// a local title, and until a refresh has seen it.
  int? place;

  /// A book chapter's nesting depth in the contents, 0 at the top.
  int? depth;

  /// As JSON: `cfi`, `f` (fraction of the book) and `page` (print page).
  /// [lastPageRead] stays for older versions and the Linux reader.
  String? position;

  /// Highlights, notes and bookmarks in this chapter: a JSON list of
  /// `BookAnnotation` (lib/models/book_annotation.dart), with tombstones.
  String? annotations;

  final manga = IsarLink<Manga>();

  Chapter({
    this.id = Isar.autoIncrement,
    this.clientId,
    required this.mangaId,
    required this.name,
    this.url = '',
    this.dateUpload = '',
    this.isBookmarked = false,
    this.scanlator = '',
    this.isRead = false,
    this.lastPageRead = '',
    this.pageCount,
    this.archivePath = '',
    this.fileStamp,
    this.isFiller = false,
    this.thumbnailUrl,
    this.description,
    this.downloadSize,
    this.duration,
    this.updatedAt = 0,
    this.number,
    this.isExtra = false,
    this.isTrailer = false,
  });

  /// Taking it away still counts as touched: a sync would take an unmarked
  /// chapter for one only listed here, and bring the bookmark back.
  void setBookmarked(bool value) {
    isBookmarked = value;
    if (!value && (lastPageRead ?? '').isEmpty) lastPageRead = '1';
  }

  // Fields missing from a backup take the constructor's default, as in Manga.
  Chapter.fromJson(Map<String, dynamic> json) {
    archivePath = json['archivePath'] ?? '';
    clientId = json['clientId'];
    dateUpload = json['dateUpload'] ?? '';
    id = json['id'];
    isBookmarked = json['isBookmarked'] ?? false;
    isRead = json['isRead'] ?? false;
    lastPageRead = json['lastPageRead'] ?? '';
    pageCount = json['pageCount'];
    mangaId = json['mangaId'];
    name = json['name'];
    scanlator = json['scanlator'] ?? '';
    url = json['url'] ?? '';
    isFiller = json['isFiller'] ?? false;
    thumbnailUrl = json['thumbnailUrl'];
    description = json['description'];
    downloadSize = json['downloadSize'];
    duration = json['duration'];
    updatedAt = json['updatedAt'] ?? 0;
    number = (json['number'] as num?)?.toDouble();
    isExtra = json['isExtra'] ?? false;
    isTrailer = json['isTrailer'] ?? false;
    place = json['place'];
    depth = json['depth'];
    position = json['position'];
    annotations = json['annotations'];
  }

  Map<String, dynamic> toJson() => {
    'archivePath': archivePath,
    'clientId': clientId,
    'dateUpload': dateUpload,
    'id': id,
    'isBookmarked': isBookmarked,
    'isRead': isRead,
    'lastPageRead': lastPageRead,
    'pageCount': pageCount,
    'mangaId': mangaId,
    'name': name,
    'scanlator': scanlator,
    'url': url,
    'isFiller': isFiller,
    'thumbnailUrl': thumbnailUrl,
    'description': description,
    'downloadSize': downloadSize,
    'duration': duration,
    'updatedAt': updatedAt ?? 0,
    'number': number,
    'isExtra': isExtra ?? false,
    'isTrailer': isTrailer ?? false,
    'place': place,
    'depth': depth,
    'position': position,
    'annotations': annotations,
  };
}
