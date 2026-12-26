import 'package:flutter/rendering.dart' show RenderProxyBox;
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A setting with a few short values, chosen in place: beside [title] where
/// both fit, else under it.
class SettingSegments<T> extends StatelessWidget {
  const SettingSegments({
    super.key,
    this.title,
    required this.value,
    required this.values,
    required this.onChanged,
    this.below = false,
  });

  /// Null when the group's label already says what is chosen.
  final String? title;
  final T value;
  final Map<T, String> values;
  final ValueChanged<T> onChanged;

  /// Under the title whatever the width, for values too long to sit beside it.
  final bool below;

  @override
  Widget build(BuildContext context) {
    final tell = ShioriSettingChanges.of(context);
    final control = ShioriSegmentedControl<T>(
      segments: [
        for (final e in values.entries)
          ShioriSegment(value: e.key, label: e.value),
      ],
      selected: value,
      onSelected: (v) {
        if (title case final title?) tell?.call(title);
        onChanged(v);
      },
    );
    final under = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ShioriSpace.s16,
        vertical: ShioriSpace.s4,
      ),
      child: control,
    );
    final name = title;
    if (name == null) return under;
    return _Unmeasured(
      child: LayoutBuilder(
        builder: (context, box) =>
            !below &&
                box.maxWidth >= MediaQuery.textScalerOf(context).scale(340)
            // Room between the controls of two such rows.
            ? Padding(
                padding: const EdgeInsets.symmetric(vertical: ShioriSpace.s4),
                child: ShioriSettingRow(
                  title: name,
                  trailing: IntrinsicWidth(child: control),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ShioriSettingRow(title: name),
                  under,
                ],
              ),
      ),
    );
  }
}

/// Answers for its child when a menu asks how big the content would be: a
/// LayoutBuilder cannot tell, and throws in a debug build.
class _Unmeasured extends SingleChildRenderObjectWidget {
  const _Unmeasured({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderUnmeasured();
}

class _RenderUnmeasured extends RenderProxyBox {
  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;

  @override
  double computeMinIntrinsicHeight(double width) => 0;

  @override
  double computeMaxIntrinsicHeight(double width) => 0;
}
