import 'package:flutter/rendering.dart';
import 'package:mangayomi/modules/lookup/dictionary.dart';
import 'package:mangayomi/modules/lookup/lookup_sources.dart';
import 'package:material_ui/material_ui.dart';

/// A tap on an English or Chinese word looks it up.
class TappableText extends StatefulWidget {
  const TappableText(
    this.text, {
    super.key,
    this.lead,
    this.style,
    this.maxLines,
    required this.onWord,
  });

  final String text;

  /// A part of speech, before [text] and not tappable.
  final InlineSpan? lead;
  final TextStyle? style;
  final int? maxLines;
  final ValueChanged<String> onWord;

  @override
  State<TappableText> createState() => _TappableTextState();
}

class _TappableTextState extends State<TappableText> {
  final _key = GlobalKey();

  Future<void> _onTap(TapUpDetails d) async {
    final box = _key.currentContext?.findRenderObject();
    if (box is! RenderParagraph) return;
    final finger = box.globalToLocal(d.globalPosition);
    final range = box.getWordBoundary(box.getPositionForOffset(finger));
    final skip = widget.lead?.toPlainText().length ?? 0;
    final text = widget.text;
    final (start, end) = (range.start - skip, range.end - skip);
    if (start < 0 || end > text.length) return;
    // Beside the text the nearest word is none the finger meant.
    final place = TextSelection(
      baseOffset: range.start,
      extentOffset: range.end,
    );
    if (!box
        .getBoxesForSelection(place)
        .any((b) => b.toRect().inflate(6).contains(finger))) {
      return;
    }
    var word = text.substring(start, end);
    if (isChinese('', word)) {
      // Flutter finds only the character; iOS, the word around it.
      word =
          await lookupChannel<String>('wordAt', {
            'text': text,
            'at': start,
          }).then<String?>((w) => w, onError: (Object _) => null) ??
          word;
      if (!mounted || widget.text != text) return;
    } else if (!RegExp(r"^[A-Za-z][A-Za-z'’\-]*$").hasMatch(word)) {
      return;
    }
    widget.onWord(word);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapUp: _onTap,
    child: Text.rich(
      TextSpan(
        children: [
          ?widget.lead,
          TextSpan(text: widget.text),
        ],
      ),
      key: _key,
      style: widget.style,
      maxLines: widget.maxLines,
      overflow: widget.maxLines == null ? null : TextOverflow.ellipsis,
    ),
  );
}
