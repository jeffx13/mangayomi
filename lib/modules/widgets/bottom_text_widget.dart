import 'package:mangayomi/modules/widgets/text_lines_height.dart';
import 'package:mangayomi/modules/widgets/whole_text.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shiori/shiori.dart';

class BottomTextWidget extends StatelessWidget {
  final bool isLoading;
  final String text;
  final bool isComfortableGrid;
  final double? fontSize;
  final int? maxLines;
  final Color? textColor;
  final bool? isTorrent;

  /// Space kept at the end, over the cover, for a button.
  final double endInset;

  /// For a cover that fills its cell, three to a phone: the name is small over
  /// it too, and under it starts where the cover does.
  final bool tight;

  /// The size of a name, over a cover or under it.
  static const nameSize = 12.0;

  const BottomTextWidget({
    super.key,
    required this.text,
    this.isLoading = false,
    this.isComfortableGrid = false,
    this.fontSize = nameSize,
    this.maxLines = 2,
    this.textColor,
    this.isTorrent = false,
    this.endInset = 0,
    this.tight = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.shiori;
    final lines = isTorrent! ? 8 : maxLines;
    if (isComfortableGrid) {
      // Under the cover, on the page's own ground.
      final style = tokens.text.card.copyWith(
        fontSize: fontSize,
        color: textColor ?? tokens.color.fg,
      );
      return Padding(
        padding: EdgeInsetsDirectional.only(
          start: tight ? 0 : ShioriSpace.s4,
          bottom: ShioriSpace.s4,
        ),
        child: SizedBox(
          // A cover in a cell takes what the name leaves: the same for all.
          height: tight ? textLinesHeight(context, style, lines!) : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Expanded(child: _name(style, lines))],
          ),
        ),
      );
    }
    // Over the cover: the image is the ground, so the text is white on a
    // scrim, whatever the theme.
    final label = Padding(
      padding: EdgeInsetsDirectional.only(
        start: ShioriSpace.s4,
        end: ShioriSpace.s4 + endInset,
        bottom: ShioriSpace.s4,
      ),
      child: _name(
        tokens.text.card.copyWith(
          fontSize: tight ? fontSize : null,
          color: textColor ?? Colors.white,
          shadows: const [Shadow(color: ShioriScrim.shadow, blurRadius: 3)],
        ),
        lines,
      ),
    );
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: isLoading
          ? label
          : Container(
              constraints: BoxConstraints(minHeight: isTorrent! ? 200 : 70),
              alignment: AlignmentDirectional.bottomStart,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, ShioriScrim.underText],
                ),
              ),
              child: label,
            ),
    );
  }

  Widget _name(TextStyle style, int? lines) =>
      WholeText.name(text, style: style, maxLines: lines);
}
