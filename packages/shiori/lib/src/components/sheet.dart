import 'package:material_ui/material_ui.dart';

import '../alphas.dart';
import '../tokens.dart';

/// Sized to its content, above the keyboard. Pass [scrollable] false where the
/// content scrolls by itself.
Future<T?> showShioriSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  String? title,
  double maxHeightFactor = 0.9,
  double maxWidth = 640,
  bool useRootNavigator = true,
  bool scrollable = true,
}) {
  final tokens = context.shiori;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: useRootNavigator,
    useSafeArea: true,
    backgroundColor: tokens.color.ink1,
    showDragHandle: false,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(ShioriShape.sheet),
      ),
    ),
    constraints: BoxConstraints(
      maxWidth: maxWidth,
      maxHeight: MediaQuery.sizeOf(context).height * maxHeightFactor,
    ),
    builder: (sheetContext) => ShioriSheet(
      title: title,
      scrollable: scrollable,
      child: builder(sheetContext),
    ),
  );
}

/// For a sheet opened otherwise than by [showShioriSheet].
class ShioriSheet extends StatelessWidget {
  const ShioriSheet({
    super.key,
    this.title,
    this.scrollable = true,
    required this.child,
  });

  final String? title;

  /// Whether [child] scrolls when it is taller than the sheet.
  final bool scrollable;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: ShioriSpace.s8),
              child: Container(
                width: 36,
                height: ShioriSpace.s4,
                decoration: BoxDecoration(
                  color: tokens.color.fg.withValues(alpha: Alphas.hairline * 2),
                  borderRadius: BorderRadius.circular(ShioriShape.pill),
                ),
              ),
            ),
          ),
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ShioriSpace.s16,
                ShioriSpace.s16,
                ShioriSpace.s16,
                ShioriSpace.s8,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  title!,
                  style: tokens.text.section.copyWith(color: tokens.color.fg),
                ),
              ),
            ),
          Flexible(
            // The padding above already clears the keyboard.
            child: MediaQuery(
              data: media
                  .removeViewInsets(removeBottom: true)
                  .removePadding(removeBottom: scrollable),
              child: scrollable
                  ? SingleChildScrollView(
                      padding: EdgeInsets.only(bottom: media.padding.bottom),
                      child: child,
                    )
                  : child,
            ),
          ),
        ],
      ),
    );
  }
}
