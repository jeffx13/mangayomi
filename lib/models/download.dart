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

  /// Queued by itself, not asked for: it keeps to the limits on downloads.
  bool? byItself;

  /// Whether the files have the chapter's id after its name, because a namesake
  /// had the plain name. Null on older records, whose files are all plain.
  bool? namedById;

  /// Why the last attempt failed, in one line, shown in the queue.
  String? error;

  /// Set where the video is here but what plays along could not be fetched.
  bool? subtitlesMissing;
  bool? commentsMissing;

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
    subtitlesMissing = json['subtitlesMissing'];
    commentsMissing = json['commentsMissing'];
    byItself = json['byItself'];
    succeeded = json['succeeded'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() => {
    'failed': failed,
    'id': id,
    'isDownload': isDownload,
    'isStartDownload': isStartDownload,
    'namedById': namedById,
    'subtitlesMissing': subtitlesMissing,
    'commentsMissing': commentsMissing,
    'byItself': byItself,
    'succeeded': succeeded,
    'total': total,
  };
}
