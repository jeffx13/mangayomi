import 'package:material_ui/material_ui.dart';

/// Hears which setting a person changed in the rows below it, by the row's
/// title. A control that is no settings row tells it itself, with [of].
class ShioriSettingChanges extends InheritedWidget {
  const ShioriSettingChanges({
    super.key,
    required this.onChanged,
    required super.child,
  });

  final ValueChanged<String> onChanged;

  /// Null where nobody listens. Keep it for the callback: a row may be gone
  /// by the time its value comes back.
  static ValueChanged<String>? of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ShioriSettingChanges>()
      ?.onChanged;

  @override
  bool updateShouldNotify(ShioriSettingChanges oldWidget) =>
      onChanged != oldWidget.onChanged;
}
