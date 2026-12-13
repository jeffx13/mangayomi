import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

/// Text clamped to [maxLines] with a chevron under it; a tap on the text or
/// the chevron expands and collapses it.
class ExpandableText extends StatefulWidget {
  const ExpandableText(
    this.text, {
    super.key,
    this.expanded = false,
    this.onExpandedChanged,
    this.maxLines = 2,
    this.animationDuration,
  }) : assert(maxLines > 0);

  final String text;
  final bool expanded;
  final ValueChanged<bool>? onExpandedChanged;
  final int maxLines;
  final Duration? animationDuration;

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  late bool _expanded = widget.expanded;
  late final TapGestureRecognizer _tap = TapGestureRecognizer()
    ..onTap = _toggle;

  @override
  void dispose() {
    _tap.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    widget.onExpandedChanged?.call(_expanded);
  }

  Widget _toggleSemantics(BuildContext context, {required Widget child}) =>
      Semantics(
        button: true,
        expanded: _expanded,
        label: _expanded ? context.l10n.show_less : context.l10n.show_more,
        excludeSemantics: true,
        onTap: _toggle,
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final defaultTextStyle = DefaultTextStyle.of(context);
    final style = defaultTextStyle.style;

    // An invisible ellipsis reserves the room the truncated text leaves.
    final link = TextSpan(
      text: '… ',
      style: style.copyWith(color: Colors.transparent),
      recognizer: _tap,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        assert(constraints.hasBoundedWidth);
        final maxWidth = constraints.maxWidth;
        final textAlign = defaultTextStyle.textAlign ?? TextAlign.start;
        final textDirection = Directionality.of(context);
        final textScaler = MediaQuery.textScalerOf(context);

        final painter = TextPainter(
          text: link,
          textAlign: textAlign,
          textDirection: textDirection,
          textScaler: textScaler,
          maxLines: widget.maxLines,
          locale: Localizations.maybeLocaleOf(context),
        )..layout(minWidth: constraints.minWidth, maxWidth: maxWidth);
        final linkSize = painter.size;

        painter.text = TextSpan(text: widget.text, style: style);
        painter.layout(minWidth: constraints.minWidth, maxWidth: maxWidth);
        final textSize = painter.size;
        final exceeded = painter.didExceedMaxLines;

        TextSpan textSpan;
        if (exceeded) {
          final position = painter.getPositionForOffset(
            Offset(textSize.width - linkSize.width, textSize.height),
          );
          final endOffset = painter.getOffsetBefore(position.offset) ?? 0;
          textSpan = TextSpan(
            style: style,
            children: [
              TextSpan(
                text: _expanded
                    ? widget.text
                    : widget.text.substring(0, max(endOffset, 0)),
                recognizer: _tap,
              ),
              if (!_expanded) link,
            ],
          );
        } else {
          textSpan = TextSpan(text: widget.text, style: style);
        }
        painter.dispose();

        Widget text = SelectableText.rich(
          textSpan,
          textDirection: textDirection,
          textAlign: textAlign,
          textScaler: textScaler,
          onTap: _toggle,
        );
        text = AnimatedSize(
          duration: widget.animationDuration ?? ShioriMotion.exitSlow,
          curve: Curves.fastLinearToSlowEaseIn,
          alignment: Alignment.topLeft,
          child: text,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            text,
            if (exceeded)
              _toggleSemantics(
                context,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _toggle,
                  child: SizedBox(
                    height: context.shiori.density.minTarget,
                    child: Icon(
                      fill: 1,
                      _expanded
                          ? Symbols.keyboard_arrow_up_rounded
                          : Symbols.keyboard_arrow_down_rounded,
                      color: context.shiori.color.fgMuted,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
