import 'package:flutter/widgets.dart';

/// As many whole sentences as [maxLines] hold; the first is cut where even it
/// is longer.
class WholeSentences extends StatelessWidget {
  const WholeSentences(
    this.text, {
    super.key,
    required this.maxLines,
    required this.style,
  });

  final String text;
  final int maxLines;
  final TextStyle style;

  static final _end = RegExp(
    r"""(?<!\b(?:Mr|Mrs|Ms|Dr|St|vs|No|[A-Z]))[.!?…]+["'”’)\]]*(?=\s)|"""
    '[。！？]+[”’」』）]*',
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        maxLines: maxLines,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: box.maxWidth);
      var shown = text;
      if (painter.didExceedMaxLines) {
        final last = painter
            .getPositionForOffset(Offset(box.maxWidth, painter.height))
            .offset;
        final ends = _end.allMatches(text).where((end) => end.end <= last);
        if (ends.isNotEmpty) shown = text.substring(0, ends.last.end);
      }
      painter.dispose();
      return Text(
        shown,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    },
  );
}
