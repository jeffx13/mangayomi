import 'package:mangayomi/utils/haptics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// Lines of Updates or History picked by holding one, which the page around
/// the list shows in its head and in a bar at the foot.
mixin ActivitySelection<T extends StatefulWidget> on State<T> {
  final selected = <int>{};

  ValueChanged<int>? get onSelectionChanged;

  /// Every line the search and the filters keep, listed yet or not.
  void selectAll();

  /// What the bar offers for what is picked.
  List<ShioriBarAction> selectionActions(BuildContext context);

  void setSelection(Iterable<int> ids) {
    final next = ids.toSet();
    if (next.isEmpty && selected.isEmpty) return;
    setState(
      () => selected
        ..clear()
        ..addAll(next),
    );
    onSelectionChanged?.call(selected.length);
  }

  /// Picks [ids], or lets them go where all of them are picked.
  void toggle(Iterable<int> ids) {
    selectionHaptic();
    setSelection(
      selected.containsAll(ids)
          ? selected.difference(ids.toSet())
          : {...selected, ...ids},
    );
  }

  void clearSelection() => setSelection(const []);
}
