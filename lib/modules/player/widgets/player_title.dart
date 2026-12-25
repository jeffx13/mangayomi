import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

/// A title's name in the player, as a button to its page. The arrow follows
/// the last word of a [child] that is plain text.
class PlayerTitle extends StatelessWidget {
  const PlayerTitle({super.key, required this.onTap, required this.child});

  /// Null while locked.
  final VoidCallback? onTap;
  final Widget child;

  static const double _arrow = 20;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ShioriShape.card),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: context.shiori.density.minTarget,
        ),
        child: switch (child) {
          Text(:final data?, :final style, :final maxLines) => LayoutBuilder(
            builder: (context, room) =>
                _words(context, data, style, maxLines, room.maxWidth),
          ),
          _ => _beside(context, child),
        },
      ),
    ),
  );

  Widget _icon(double size) => Icon(
    Symbols.chevron_right_rounded,
    size: size,
    color: Colors.white.withValues(alpha: Alphas.secondary),
  );

  Widget _beside(BuildContext context, Widget name) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: ShioriSpace.s4,
    children: [
      Flexible(child: name),
      _icon(context.shiori.scaled(_arrow)),
    ],
  );

  /// Text that wraps is as wide as its room, so an arrow beside it would
  /// stand far from the words.
  Widget _words(
    BuildContext context,
    String words,
    TextStyle? style,
    int? maxLines,
    double width,
  ) {
    final all = DefaultTextStyle.of(context).style.merge(style);
    TextSpan span(Widget arrow) => TextSpan(
      style: all,
      children: [
        // Joined, so the arrow never starts a line of its own.
        TextSpan(text: '$words\u2060'),
        WidgetSpan(alignment: PlaceholderAlignment.middle, child: arrow),
      ],
    );
    // The text's size grows what stands in it too.
    final scale = MediaQuery.textScalerOf(context).scale(_arrow) / _arrow;
    final painter =
        TextPainter(
            text: span(const SizedBox.shrink()),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            maxLines: maxLines,
          )
          ..setPlaceholderDimensions([
            PlaceholderDimensions(
              size: Size.square(_arrow * scale),
              alignment: PlaceholderAlignment.middle,
            ),
          ])
          ..layout(maxWidth: width);
    final cut = painter.didExceedMaxLines;
    painter.dispose();
    // Cut short, the words fill the line and the arrow would be cut off.
    if (cut) return _beside(context, child);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: Text.rich(span(_icon(_arrow)), maxLines: maxLines)),
      ],
    );
  }
}
