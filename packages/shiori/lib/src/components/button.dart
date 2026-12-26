import 'package:material_ui/material_ui.dart';

import '../alphas.dart';
import '../tokens.dart';

/// The three levels of action. A screen has at most one [primary].
enum ShioriButtonVariant {
  /// The action the screen exists for: "Resume", "Add to library".
  primary,

  /// An alternative to the primary: "Track", "Filter".
  secondary,

  /// A low-key action: "Cancel", "Show all".
  quiet,
}

class ShioriButton extends StatelessWidget {
  const ShioriButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ShioriButtonVariant.primary,
    this.icon,
    this.iconAtEnd = false,
    this.destructive = false,
    this.expand = false,
    this.autofocus = false,
    this.maxLines = 1,
  });

  const ShioriButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.destructive = false,
    this.expand = false,
    this.autofocus = false,
    this.maxLines = 1,
  }) : variant = ShioriButtonVariant.secondary,
       iconAtEnd = false;

  const ShioriButton.quiet({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.destructive = false,
    this.expand = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.iconAtEnd = false,
  }) : variant = ShioriButtonVariant.quiet;

  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final ShioriButtonVariant variant;

  /// An optional leading `Symbols.*_rounded` glyph.
  final IconData? icon;

  /// Puts [icon] after the label.
  final bool iconAtEnd;

  /// For actions that delete or discard: drawn in the error colours.
  final bool destructive;

  /// Fills the available width.
  final bool expand;
  final bool autofocus;

  /// More than one for a label that names something, which large text would
  /// otherwise cut off.
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final scheme = Theme.of(context).colorScheme;
    final c = tokens.color;

    final (Color bg, Color fg) = switch (variant) {
      ShioriButtonVariant.primary =>
        destructive ? (scheme.error, scheme.onError) : (c.accent, c.onAccent),
      // Over the ground, whatever it is: a sheet is darker than a page.
      ShioriButtonVariant.secondary => (
        c.fg.withValues(alpha: Alphas.tint),
        destructive ? c.error.foreground : c.fg,
      ),
      ShioriButtonVariant.quiet => (
        Colors.transparent,
        destructive ? c.error.foreground : c.fg,
      ),
    };

    final style = ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? (variant == ShioriButtonVariant.quiet
                  ? Colors.transparent
                  : c.fg.withValues(alpha: Alphas.tint))
            : bg,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? c.fg.withValues(alpha: Alphas.disabled)
            : fg,
      ),
      overlayColor: WidgetStatePropertyAll(fg.withValues(alpha: Alphas.focus)),
      minimumSize: WidgetStatePropertyAll(
        Size(tokens.density.minTarget, tokens.density.minTarget),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: ShioriSpace.s16,
          vertical: maxLines > 1 ? ShioriSpace.s8 : 0,
        ),
      ),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      textStyle: WidgetStatePropertyAll(
        tokens.text.row.copyWith(fontWeight: FontWeight.w700),
      ),
      elevation: const WidgetStatePropertyAll(0),
      animationDuration: ShioriMotion.fast,
    );

    final text = Text(
      label,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: maxLines > 1 ? TextAlign.center : null,
    );
    final child = icon == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: ShioriSpace.s8,
            children: [
              if (!iconAtEnd) Icon(icon, size: tokens.scaled(20)),
              Flexible(child: text),
              if (iconAtEnd) Icon(icon, size: tokens.scaled(20)),
            ],
          );

    final button = variant == ShioriButtonVariant.quiet
        ? TextButton(
            onPressed: onPressed,
            autofocus: autofocus,
            style: style,
            child: child,
          )
        : FilledButton(
            onPressed: onPressed,
            autofocus: autofocus,
            style: style,
            child: child,
          );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
