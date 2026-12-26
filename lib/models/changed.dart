import 'package:isar_community/isar.dart';
part 'changed.g.dart';

@collection
@Name("ChangedPart")
class ChangedPart {
  Id? id;
  @enumerated
  late ActionType actionType;
  @Index()
  int? isarId;
  int? clientId;
  String data;
  int clientDate;

  ChangedPart({
    this.id = Isar.autoIncrement,
    required this.actionType,
    this.isarId,
    this.clientId,
    required this.data,
    required this.clientDate,
  });
}

enum ActionType {
  removeItem,
  removeCategory,
  removeChapter,
  removeHistory,
  removeUpdate,
  removeExtension,
  removeTrack,
  // Appended at the end: Isar stores the enum's index.
  removeWord,
}
