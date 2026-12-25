import 'package:material_ui/material_ui.dart';
import 'package:re_editor/re_editor.dart';

/// Re-Editor leaves the selection menu to the app: without one, iOS and Android
/// offer no Cut, Copy, Paste or Select all.
SelectionToolbarController createExtensionCodeSelectionToolbar() {
  return MobileSelectionToolbarController(
    builder:
        ({
          required context,
          required anchors,
          required controller,
          required onDismiss,
          required onRefresh,
        }) {
          final hasSelection = !controller.selection.isCollapsed;

          return AdaptiveTextSelectionToolbar.buttonItems(
            anchors: anchors,
            buttonItems: [
              if (hasSelection)
                ContextMenuButtonItem(
                  type: ContextMenuButtonType.cut,
                  onPressed: () {
                    controller.cut();
                    onDismiss();
                  },
                ),
              if (hasSelection)
                ContextMenuButtonItem(
                  type: ContextMenuButtonType.copy,
                  onPressed: () async {
                    await controller.copy();
                    onDismiss();
                  },
                ),
              ContextMenuButtonItem(
                type: ContextMenuButtonType.paste,
                onPressed: () {
                  controller.paste();
                  onDismiss();
                },
              ),
              if (!controller.isAllSelected)
                ContextMenuButtonItem(
                  type: ContextMenuButtonType.selectAll,
                  onPressed: () {
                    controller.selectAll();
                    onRefresh();
                  },
                ),
            ],
          );
        },
  );
}
