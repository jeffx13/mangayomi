import 'package:isar_community/isar.dart';
import 'package:mangayomi/models/manga.dart';
part 'category.g.dart';

@collection
@Name("Category")
class Category {
  Id? id;
  @Index()
  int? clientId;
  String? name;
  int? pos;
  bool? hide;
  bool? shouldUpdate;
  @enumerated
  late ItemType forItemType;
  @Index()
  int? updatedAt;

  Category({
    this.id = Isar.autoIncrement,
    this.clientId,
    required this.name,
    required this.forItemType,
    this.pos,
    this.hide,
    this.shouldUpdate,
    this.updatedAt = 0,
  });

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    clientId = json['clientId'];
    name = json['name'];
    forItemType = ItemType.values[json['forItemType'] ?? 0];
    pos = json['pos'];
    hide = json['hide'];
    shouldUpdate = json['shouldUpdate'];
    updatedAt = json['updatedAt'] ?? 0;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'clientId': clientId,
    'name': name,
    'forItemType': forItemType.index,
    'pos': pos,
    'hide': hide,
    'shouldUpdate': shouldUpdate,
    'updatedAt': updatedAt ?? 0,
  };
}
