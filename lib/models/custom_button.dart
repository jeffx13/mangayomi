import 'package:isar_community/isar.dart';
part 'custom_button.g.dart';

@collection
@Name("CustomButton")
class CustomButton {
  Id? id;

  String? title;

  String? codePress;

  String? codeLongPress;

  String? codeStartup;

  bool? isFavourite;

  int? pos;

  int? updatedAt;

  CustomButton({
    this.id = Isar.autoIncrement,
    required this.title,
    required this.codePress,
    this.codeLongPress = "",
    this.codeStartup = "",
    this.isFavourite = false,
    required this.pos,
    this.updatedAt = 0,
  });

  String getButtonStartup(int primaryId) {
    final isPrimary = primaryId == id ? "true" : "false";
    return codeStartup
            ?.replaceAll("\$id", "$id")
            .replaceAll("\$isPrimary", isPrimary) ??
        "";
  }

  String getButtonPress(int primaryId) {
    final isPrimary = primaryId == id ? "true" : "false";
    return codePress
            ?.replaceAll("\$id", "$id")
            .replaceAll("\$isPrimary", isPrimary) ??
        "";
  }

  String getButtonLongPress(int primaryId) {
    final isPrimary = primaryId == id ? "true" : "false";
    return codeLongPress
            ?.replaceAll("\$id", "$id")
            .replaceAll("\$isPrimary", isPrimary) ??
        "";
  }

  CustomButton.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    codePress = json['codePress'];
    codeLongPress = json['codeLongPress'];
    codeStartup = json['codeStartup'];
    isFavourite = json['isFavourite'];
    pos = json['pos'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'codePress': codePress,
    'codeLongPress': codeLongPress,
    'codeStartup': codeStartup,
    'isFavourite': isFavourite,
    'pos': pos,
    'updatedAt': updatedAt ?? 0,
  };
}

class ActiveCustomButton {
  final String currentTitle;
  final bool visible;
  final CustomButton button;
  final Function() onPress;
  final Function() onLongPress;

  const ActiveCustomButton({
    required this.currentTitle,
    required this.visible,
    required this.button,
    required this.onPress,
    required this.onLongPress,
  });

  /// A copy with a new title or visibility. The player's notifier redraws
  /// the button only for a new object, so a change is always a copy.
  ActiveCustomButton copyWith({String? currentTitle, bool? visible}) =>
      ActiveCustomButton(
        currentTitle: currentTitle ?? this.currentTitle,
        visible: visible ?? this.visible,
        button: button,
        onPress: onPress,
        onLongPress: onLongPress,
      );
}
