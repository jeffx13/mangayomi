import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Smaller where there is no room, never cut or broken inside a word; with more
/// [maxLines] it wraps first.
class WholeText extends StatelessWidget {
  const WholeText(
    this.text, {
    super.key,
    this.style,
    this.maxLines = 1,
    this.textAlign = TextAlign.start,
  }) : width = null,
       _isName = false;

  /// A title's name: only its large letters give way, down to their normal
  /// size, and past that it breaks, and loses its middle: a season or a part
  /// stands at its end.
  const WholeText.name(
    this.text, {
    super.key,
    required TextStyle this.style,
    this.maxLines,
    this.width,
  }) : textAlign = TextAlign.start,
       _isName = true;

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextAlign textAlign;

  /// The room of a name, where the caller knows it: inside an IntrinsicWidth
  /// nothing can ask for it.
  final double? width;
  final bool _isName;

  @override
  Widget build(BuildContext context) {
    if (_isName) {
      return switch (width) {
        final room? => _name(context, room),
        null => LayoutBuilder(
          builder: (context, box) => _name(context, box.maxWidth),
        ),
      };
    }
    if (maxLines == 1) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(text, style: style, softWrap: false),
      );
    }
    final longestWord = _longestWord(context).ceilToDouble();
    final wrapped = _wrapped();
    return LayoutBuilder(
      builder: (context, constraints) => longestWord <= constraints.maxWidth
          ? wrapped
          : FittedBox(
              child: SizedBox(width: longestWord, child: wrapped),
            ),
    );
  }

  Widget _name(BuildContext context, double room) {
    var scaler = MediaQuery.textScalerOf(context);
    final size = style!.fontSize!;
    final scale = scaler.scale(size) / size;
    if (scale > 1) {
      final word = _longestWord(context);
      if (word > room) {
        scaler = TextScaler.linear(math.max(1, scale * room / word));
      }
    }
    final lines = maxLines;
    return _wrapped(
      scaler,
      lines == null || !room.isFinite
          ? text
          : _keepingEnd(context, room, lines, scaler),
    );
  }

  static final _kept = <Object, String>{};

  String _keepingEnd(
    BuildContext context,
    double room,
    int lines,
    TextScaler scaler,
  ) {
    var look = DefaultTextStyle.of(context).style.merge(style);
    if (MediaQuery.boldTextOf(context)) {
      look = look.copyWith(fontWeight: FontWeight.bold);
    }
    final key = (text, room, lines, scaler, look);
    if (_kept[key] case final known?) return known;
    if (_kept.length > 500) _kept.clear();
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: scaler,
    );
    bool fits(String words, int lines) {
      painter
        ..text = TextSpan(text: words, style: look)
        ..maxLines = lines
        ..layout(maxWidth: room);
      return !painter.didExceedMaxLines;
    }

    final shown = fits(text, lines) ? text : _withoutMiddle(fits, lines);
    painter.dispose();
    return _kept[key] = shown;
  }

  // Between words, and between any two characters of a script without spaces.
  static final _between = RegExp(
    r'\s+|(?<=[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af])'
    r'(?=[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af])',
  );
  static final _lastFigure = RegExp(r' (?=\d+$)');
  static final _joint = RegExp(r'^[\s\-–—:：·,.|/]+');

  String _withoutMiddle(
    bool Function(String words, int lines) fits,
    int lines,
  ) {
    final cuts = [for (final m in _between.allMatches(text)) m.end];
    // The longest first.
    final ends = [
      for (final at in cuts)
        // A season's figure stays with its word.
        if (text
                .substring(at)
                .replaceFirst(_joint, '')
                .replaceFirst(_lastFigure, '\u00a0')
            case final end when end.isNotEmpty && fits(end, 1))
          (at, end),
    ];
    if (ends.isEmpty) return text;
    String? joined(Iterable<int> starts, String end) => starts
        .map((at) => '${text.substring(0, at).trimRight()}\u00a0… $end')
        .where((name) => fits(name, lines))
        .firstOrNull;
    for (final (at, end) in ends) {
      final name = joined(cuts.reversed.where((cut) => cut < at), end);
      if (name != null) return name;
    }
    // A first word too long for that.
    return joined([
          for (var at = cuts.first - 1; at > 0; at--) at,
        ], ends.first.$2) ??
        text;
  }

  Widget _wrapped([TextScaler? textScaler, String? shown]) => Text(
    shown ?? text,
    semanticsLabel: shown == null || shown == text ? null : text,
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: TextOverflow.ellipsis,
    textScaler: textScaler,
  );

  double _longestWord(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.minIntrinsicWidth;
    painter.dispose();
    return width;
  }
}
