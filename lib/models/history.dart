import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/models/manga.dart';
part 'history.g.dart';

@collection
@Name("History")
class History {
  Id? id;

  @Index()
  int? clientId;

  @Index()
  int? mangaId;

  @Index()
  int? chapterId;

  @Index()
  @enumerated
  late ItemType itemType;

  final chapter = IsarLink<Chapter>();

  String? date;

  @Index()
  int? updatedAt;

  int? readingTimeSeconds;

  /// Taken off the Continue row, until it is read again.
  bool? offContinue;

  History({
    this.id = Isar.autoIncrement,
    this.clientId,
    required this.itemType,
    required this.chapterId,
    required this.mangaId,
    required this.date,
    this.updatedAt = 0,
    this.readingTimeSeconds,
    this.offContinue,
  });

  History.fromJson(Map<String, dynamic> json) {
    chapterId = json['chapterId'];
    clientId = json['clientId'];
    date = json['date'];
    id = json['id'];
    itemType = ItemType.values[json['itemType'] ?? 0];
    mangaId = json['mangaId'];
    updatedAt = json['updatedAt'] ?? 0;
    readingTimeSeconds = json['readingTimeSeconds'];
    offContinue = json['offContinue'];
  }

  Map<String, dynamic> toJson() => {
    'chapterId': chapterId,
    'clientId': clientId,
    'date': date,
    'id': id,
    'itemType': itemType.index,
    'mangaId': mangaId,
    'updatedAt': updatedAt ?? 0,
    'readingTimeSeconds': readingTimeSeconds ?? 0,
    'offContinue': offContinue ?? false,
  };
}
