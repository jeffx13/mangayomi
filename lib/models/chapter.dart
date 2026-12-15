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

  ///Only for local archive Comic
  String? archivePath;

  /// The size and modification time (`size:ms`) the scan last saw on this
  /// chapter's file; empty until it has seen one. Local books only, kept on
  /// this device.
  String? fileStamp;

  bool? isFiller;

  String? thumbnailUrl;

  String? description;

  /// video size
  String? downloadSize;

  /// video duration
  String? duration;

  @Index()
  int? updatedAt;

  /// The chapter number the source gave, if any: for a variety show, its
  /// position in the list, used instead of the number in the name.
  double? number;

  /// A variety show extra (加更, 纯享, 花絮…): an episode like the others, but
  /// one that doesn't advance a tracker.
  bool? isExtra;

  /// Where the source lists the chapter, counted from the first one. Null in
  /// a local title, and until a refresh has seen it.
  int? place;

  /// A book chapter's nesting depth in the contents, 0 at the top.
  int? depth;

  /// The book reader's position in this chapter, as JSON: `cfi` (exact),
  /// `f` (fraction of the whole book read) and `page` (print page, when the
  /// book has them). [lastPageRead] keeps the fraction of this chapter, for
  /// older versions and the Linux reader.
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
  });

  /// Bookmarks it, or not. Without its bookmark it still counts as touched:
  /// a sync takes a chapter with no mark at all for one this device only
  /// lists, and would bring the bookmark back.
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
    'place': place,
    'depth': depth,
    'position': position,
    'annotations': annotations,
  };
}
