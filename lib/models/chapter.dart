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

  bool? isFiller;

  String? thumbnailUrl;

  String? description;

  /// video size
  String? downloadSize;

  /// video duration
  String? duration;

  int? updatedAt;

  /// The number the source gave the chapter, when it gave one: a variety
  /// show's place in its list, read in place of the number in the name.
  double? number;

  /// A variety show's extra (加更, 纯享, 花絮…), which reading order, the
  /// unread count and Updates leave out.
  bool? isExtra;

  /// A book chapter's nesting in the book's contents, 0 at the top.
  int? depth;

  /// Where the book reader was in this chapter, as JSON: `cfi` (the exact
  /// place), `f` (the fraction of the whole book read), `page` (the print
  /// page, when the book has them). Beside [lastPageRead], the fraction of
  /// this chapter, which older versions and the Linux reader read.
  String? position;

  /// Highlights, notes and place bookmarks in this chapter: a JSON list of
  /// `BookAnnotation` (lib/models/book_annotation.dart), tombstones kept.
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
    this.isFiller = false,
    this.thumbnailUrl,
    this.description,
    this.downloadSize,
    this.duration,
    this.updatedAt = 0,
    this.number,
    this.isExtra = false,
  });

  // A field a backup lacks takes the constructor's default, as in Manga.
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
    'depth': depth,
    'position': position,
    'annotations': annotations,
  };
}
