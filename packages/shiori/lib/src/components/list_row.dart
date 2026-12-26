import 'package:material_ui/material_ui.dart';

import '../alphas.dart';
import '../tokens.dart';
import 'menu.dart';

/// A row's 2:3 cover, a quiet tile while missing; [onTap] makes it a target of
/// its own.
class ShioriThumbnail extends StatelessWidget {
  const ShioriThumbnail({
    super.key,
    required this.child,
    this.height,
    this.width,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;

  /// Defaults to the density's row height less the row's padding.
  final double? height;

  /// Defaults to [height] at 2:3.
  final double? width;
  final VoidCallback? onTap;

  /// Names the cover's own action, when it has one.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final h = height ?? tokens.density.rowHeight - ShioriSpace.s8;
    Widget thumb = ClipRRect(
      borderRadius: BorderRadius.circular(ShioriShape.cover),
      child: SizedBox(
        width: width ?? h * coverAspect,
        height: h,
        child: ColoredBox(color: tokens.color.ink2, child: child),
      ),
    );
    if (onTap != null) {
      thumb = Semantics(
        button: true,
        label: semanticLabel,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(ShioriShape.cover),
          child: thumb,
        ),
      );
    }
    return thumb;
  }
}

/// How far from the page's edge a row with [trailing] ends: a button's target
/// reaches beyond its icon, which is what stands at the margin.
double rowEnd(Widget? trailing) => switch (trailing) {
  IconButton() || ShioriMenuButton() => ShioriSpace.s4,
  Row(:final children) when children.isNotEmpty => rowEnd(children.last),
  _ => ShioriSpace.s16,
};

/// [dimmed] marks what was read or watched, [selected] a row of a
/// multi-selection.
class ShioriListRow extends StatelessWidget {
  const ShioriListRow({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.subtitleEnd,
    this.detail,
    this.trailing,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.dimmed = false,
    this.selected = false,
    this.titleMaxLines = 1,
  });

  final Widget? leading;
  final String title;

  /// One muted line, or two under large text: a chapter, a time, a source.
  final String? subtitle;

  /// What ends [subtitle]'s line and is never cut, such as a time.
  final String? subtitleEnd;

  /// A second muted line under [subtitle], where one would be cut short.
  final String? detail;
  final Widget? trailing;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;
  final bool dimmed;
  final bool selected;
  final int titleMaxLines;

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final c = tokens.color;
    final titleColor = dimmed ? c.fgMuted : c.fg;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.density.rowHeight),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          ShioriSpace.s16,
          ShioriSpace.s4,
          rowEnd(trailing),
          ShioriSpace.s4,
        ),
        child: Row(
          spacing: ShioriSpace.s12,
          children: [
            ?leading,
            Expanded(
              child: Padding(
                // Three lines fill the row's height, and more.
                padding: EdgeInsets.symmetric(
                  vertical: detail == null ? 0 : ShioriSpace.s4,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      title,
                      maxLines: titleMaxLines,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.text.row.copyWith(color: titleColor),
                    ),
                    for (final (line, end) in [
                      if (subtitle != null) (subtitle!, subtitleEnd),
                      if (detail != null) (detail!, null),
                    ])
                      if (line.isNotEmpty)
                        _line(
                          line,
                          end,
                          tokens.text.meta,
                          c.fgMuted,
                          // Large text leaves one line few words.
                          wrap: MediaQuery.textScalerOf(context).scale(10) > 13,
                        ),
                  ],
                ),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
    return Semantics(
      selected: selected,
      child: Material(
        color: selected ? c.chosen : Colors.transparent,
        child: onTap == null && onLongPress == null && onSecondaryTap == null
            ? content
            : InkWell(
                onTap: onTap,
                onLongPress: onLongPress,
                onSecondaryTap: onSecondaryTap,
                child: content,
              ),
      ),
    );
  }

  Widget _line(
    String line,
    String? end,
    TextStyle style,
    Color color, {
    required bool wrap,
  }) {
    final text = Text(
      wrap ? '$line${end ?? ''}' : line,
      maxLines: wrap ? 2 : 1,
      overflow: TextOverflow.ellipsis,
      style: style.copyWith(color: color),
    );
    if (end == null || wrap) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: text),
        Text(end, maxLines: 1, style: style.copyWith(color: color)),
      ],
    );
  }
}
