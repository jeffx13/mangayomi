import 'package:material_ui/material_ui.dart';

/// How tall [count] lines of [style] are in the font and text size they are
/// drawn in: an estimate from the font size alone falls a few pixels short.
double textLinesHeight(BuildContext context, TextStyle style, int count) {
  final painter = TextPainter(
    text: TextSpan(
      // A Chinese title's line is a little taller than a Latin one.
      text: List.filled(count, 'Hg\u6F22').join('\n'),
      // Merged into the ambient style, as Text does, for the theme's font.
      style: DefaultTextStyle.of(context).style.merge(style),
    ),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}
