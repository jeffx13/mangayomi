import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/widgets/own_direction.dart';
import 'package:mangayomi/providers/l10n_providers.dart';
import 'package:shiori/shiori.dart';

class ExpandableText extends StatefulWidget {
  const ExpandableText(
    this.text, {
    super.key,
    this.expanded = false,
    this.onExpandedChanged,
    this.maxLines = 2,
    this.animationDuration,
    this.whenOpen,
  }) : assert(maxLines > 0);

  final String text;
  final bool expanded;
  final ValueChanged<bool>? onExpandedChanged;
  final int maxLines;
  final Duration? animationDuration;

  /// Stands under the text while all of it shows.
  final Widget? whenOpen;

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    var style = DefaultTextStyle.of(context).style;
    if (MediaQuery.boldTextOf(context)) {
      style = style.copyWith(fontWeight: FontWeight.bold);
    }
    TextSpan word(String text, String says) => TextSpan(
      text: text,
      style: const TextStyle(fontWeight: FontWeight.w700),
      semanticsLabel: says,
      recognizer: _tap,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        assert(constraints.hasBoundedWidth);
        final textAlign =
            DefaultTextStyle.of(context).textAlign ?? TextAlign.start;
        final textDirection = directionOf(widget.text);
        final textScaler = MediaQuery.textScalerOf(context);
        final painter = TextPainter(
          textAlign: textAlign,
          textDirection: textDirection,
          textScaler: textScaler,
          maxLines: widget.maxLines,
          locale: Localizations.maybeLocaleOf(context),
        );
        bool fits(InlineSpan span) {
          painter.text = TextSpan(style: style, children: [span]);
          // A selectable text keeps this much for its caret.
          painter.layout(maxWidth: constraints.maxWidth - 1);
          return !painter.didExceedMaxLines;
        }

        final whole = TextSpan(text: widget.text);
        TextSpan textSpan = TextSpan(style: style, text: widget.text);
        final cut = !fits(whole);
        if (cut) {
          final more = word(l10n.read_more, l10n.show_more);
          textSpan = TextSpan(
            style: style,
            children: _expanded
                ? [
                    TextSpan(text: widget.text, recognizer: _tap),
                    const TextSpan(text: ' '),
                    word(l10n.read_less, l10n.show_less),
                  ]
                : [
                    TextSpan(
                      text: _cut(
                        (start) => fits(
                          TextSpan(
                            children: [
                              TextSpan(text: '$start… '),
                              more,
                            ],
                          ),
                        ),
                      ),
                      recognizer: _tap,
                    ),
                    const TextSpan(text: '… '),
                    more,
                  ],
          );
        }
        painter.dispose();

        return AnimatedSize(
          duration: ShioriMotion.of(
            context,
            widget.animationDuration ?? ShioriMotion.exitSlow,
          ),
          curve: Curves.fastLinearToSlowEaseIn,
          alignment: Alignment.topLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              SelectableText.rich(
                textSpan,
                textDirection: textDirection,
                textAlign: textAlign,
                textScaler: textScaler,
                cursorWidth: 0,
                onTap: _toggle,
              ),
              if (!cut || _expanded) ?widget.whenOpen,
            ],
          ),
        );
      },
    );
  }

  /// Cut at a word where one is near.
  String _cut(bool Function(String start) fits) {
    final letters = widget.text.characters.toList();
    var (low, high) = (0, letters.length);
    while (low < high) {
      final middle = (low + high + 1) ~/ 2;
      fits(letters.take(middle).join()) ? low = middle : high = middle - 1;
    }
    var start = letters.take(low).join();
    final space = start.lastIndexOf(RegExp(r'\s'));
    if (low < letters.length &&
        letters[low].trim().isNotEmpty &&
        space > start.length - 16) {
      start = start.substring(0, space < 0 ? start.length : space);
    }
    return start.trimRight();
  }
}
