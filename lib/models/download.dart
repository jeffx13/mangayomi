import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';

part 'download.g.dart';

@collection
@Name("Download")
class Download {
  Id? id;

  int? succeeded;

  int? failed;

  int? total;

  @Index()
  bool? isDownload;

  bool? isStartDownload;

  /// Whether the files carry the chapter's id after its name: another chapter
  /// of the title by that name held the plain name when this download began.
  /// Null on records from before it existed, whose files are all plain.
  bool? namedById;

  /// Why the last attempt failed, in a line, for the queue to show.
  String? error;

  final chapter = IsarLink<Chapter>();

  Download({
    this.id = 0,
    required this.succeeded,
    required this.failed,
    required this.total,
    required this.isDownload,
    required this.isStartDownload,
  });
  Download.fromJson(Map<String, dynamic> json) {
    failed = json['failed'];
    id = json['id'];
    isDownload = json['isDownload'];
    isStartDownload = json['isStartDownload'];
    namedById = json['namedById'];
    succeeded = json['succeeded'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() => {
    'failed': failed,
    'id': id,
    'isDownload': isDownload,
    'isStartDownload': isStartDownload,
    'namedById': namedById,
    'succeeded': succeeded,
    'total': total,
  };
}
