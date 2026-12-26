import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'button.dart';
import 'face.dart';

/// The app's face, why there is nothing, and the next step.
class ShioriEmptyState extends StatelessWidget {
  const ShioriEmptyState({
    super.key,
    required this.mood,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.thirdLabel,
    this.onThird,
    this.compact = false,
  });

  final ShioriMood mood;
  final String title;

  /// One or two sentences on why it is empty, or what fills it.
  final String? message;

  /// The next step, shown as the screen's primary button with [onAction].
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Another way on, under the first.
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// A third one, where two ways in are not all.
  final String? thirdLabel;
  final VoidCallback? onThird;

  /// Tighter, for use inside a list or a sheet rather than a whole page.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: ShioriSpace.s24,
          vertical: compact ? ShioriSpace.s16 : ShioriSpace.s32,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShioriFace(mood, width: tokens.scaled(compact ? 64 : 104)),
              SizedBox(height: compact ? ShioriSpace.s12 : ShioriSpace.s24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: tokens.text.section.copyWith(color: c.fg),
              ),
              if (message != null) ...[
                const SizedBox(height: ShioriSpace.s8),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: tokens.text.body.copyWith(color: c.fgMuted),
                ),
              ],
              if (actionLabel != null && onAction != null) ...[
                SizedBox(height: compact ? ShioriSpace.s16 : ShioriSpace.s24),
                ShioriButton(label: actionLabel!, onPressed: onAction),
              ],
              if (secondaryLabel != null && onSecondary != null) ...[
                const SizedBox(height: ShioriSpace.s8),
                ShioriButton.quiet(
                  label: secondaryLabel!,
                  onPressed: onSecondary,
                ),
              ],
              if (thirdLabel != null && onThird != null)
                ShioriButton.quiet(label: thirdLabel!, onPressed: onThird),
            ],
          ),
        ),
      ),
    );
  }
}
