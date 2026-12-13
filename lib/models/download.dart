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

  /// Whether the files have the chapter's id after its name, because another
  /// chapter of the title with the same name had the plain name when this
  /// download started. Null on older records, whose files are all plain.
  bool? namedById;

  /// Why the last attempt failed, in one line, shown in the queue.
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
