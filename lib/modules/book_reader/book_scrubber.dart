import 'dart:math';

import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mangayomi/modules/book_reader/book_place.dart';
import 'package:mangayomi/modules/book_reader/book_themes.dart';

/// Dragging shows the chapter there, and releasing goes there.
class BookScrubber extends StatefulWidget {
  const BookScrubber({
    super.key,
    required this.at,
    required this.starts,
    required this.ticks,
    required this.rtl,
    required this.colors,
    required this.onJump,
    required this.onHeld,
  });

  final Map<String, dynamic>? at;

  final List<double> starts;

  final List<BookTick> ticks;
  final bool rtl;
  final BookTheme colors;
  final ValueChanged<double> onJump;

  final ValueChanged<String?> onHeld;

  @override
  State<BookScrubber> createState() => _BookScrubberState();
}

class _BookScrubberState extends State<BookScrubber> {
  /// The thumb's position while held, until the page reports a new position.
  double? _held;

  @override
  void didUpdateWidget(BookScrubber old) {
    super.didUpdateWidget(old);
    if (!identical(old.at, widget.at)) _held = null;
  }

  String? _chapterAt(double f) =>
      widget.ticks.lastWhereOrNull((t) => t.f <= f + 1e-6)?.label;

  /// How much of the book one screen holds.
  double get _screen {
    final index = (widget.at?['index'] as num?)?.toInt() ?? -1;
    if (index < 0 || index + 1 >= widget.starts.length) return 0;
    final share = (widget.at?['share'] as num?)?.toDouble() ?? 0;
    return share * (widget.starts[index + 1] - widget.starts[index]);
  }

  @override
  void dispose() {
    // Gone under the thumb, it says no more; not while the tree is locked.
    if (_held != null) {
      final onHeld = widget.onHeld;
      WidgetsBinding.instance.addPostFrameCallback((_) => onHeld(null));
    }
    super.dispose();
  }

  void _jumpTo(double v) {
    setState(() => _held = v);
    widget.onJump(v);
    // A short move may not make the page report a position.
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) setState(() => _held = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = widget.colors;
    final f = _held ?? ((widget.at?['fraction'] as num?)?.toDouble() ?? 0);
    final label = (widget.at?['toc'] as Map?)?['label'] as String? ?? '';
    String said(double v) => [
      _chapterAt(v) ?? label,
      '${(v * 100 + 1e-6).floor()}%',
    ].where((s) => s.isNotEmpty).join(' · ');
    // At least past the screen shown, whose end the page reports.
    final on = (f + max(0.01, _screen / 2)).clamp(0.0, 1.0);
    final back = (f - max(0.01, _screen * 1.5)).clamp(0.0, 1.0);
    return SizedBox(
      height: 40,
      child: CustomPaint(
        painter: _Ticks(
          widget.ticks,
          colors.fg.withValues(alpha: 0.35),
          widget.rtl,
        ),
        child: Semantics(
          container: true,
          slider: true,
          value: said(f),
          increasedValue: said(on),
          decreasedValue: said(back),
          onIncrease: () => _jumpTo(on),
          onDecrease: () => _jumpTo(back),
          excludeSemantics: true,
          child: Directionality(
            textDirection: widget.rtl ? TextDirection.rtl : TextDirection.ltr,
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                overlayShape: const RoundSliderOverlayShape(
                  overlayRadius: _Ticks.pad,
                ),
              ),
              child: Slider(
                value: f.clamp(0, 1),
                activeColor: colors.link,
                inactiveColor: colors.fg.withValues(alpha: 0.15),
                onChanged: (v) {
                  setState(() => _held = v);
                  widget.onHeld(said(v));
                },
                onChangeEnd: (v) {
                  widget.onHeld(null);
                  _jumpTo(v);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Ticks extends CustomPainter {
  _Ticks(this.ticks, this.color, this.rtl);
  final List<BookTick> ticks;
  final Color color;
  final bool rtl;

  /// The room the slider leaves at each end of its track.
  static const pad = 12.0;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width - pad * 2;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    final mid = size.height / 2;
    // A web novel's hundreds of marks would merge into a bar.
    const apart = 3;
    var drawn = 0;
    for (final (depth, h) in const [(0, 7.0), (1, 4.0)]) {
      final marks = [
        for (final t in ticks)
          if (t.depth == depth && t.f > 0 && t.f < 1) t.f,
      ];
      if ((drawn += marks.length) * apart > width) return;
      for (final f in marks) {
        final x = pad + (rtl ? 1 - f : f) * width;
        canvas.drawLine(Offset(x, mid - h), Offset(x, mid + h), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Ticks old) => old.ticks != ticks || old.color != color;
}
